package com.exercises;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import java.net.URI;
import java.net.URLEncoder;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.charset.StandardCharsets;
import java.sql.*;
import java.time.*;
import java.util.*;

/**
 * One-time, source-read-only transfer from Supabase PostgreSQL to SQL Server.
 * Run with the legacy-migration Maven profile after applying sqlserver/schema.sql.
 * Existing destination rows are left untouched so a failed transfer can be retried.
 */
public final class LegacyMigration {
    private final Connection source;
    private final Connection target;
    private final ObjectMapper json = new ObjectMapper();
    private final HttpClient http = HttpClient.newHttpClient();
    private final String storageUrl;
    private final String storageKey;

    private LegacyMigration(Connection source,Connection target,String storageUrl,String storageKey) {
        this.source=source; this.target=target; this.storageUrl=storageUrl; this.storageKey=storageKey;
    }
    public static void main(String[] args) throws Exception {
        String pg=require("LEGACY_POSTGRES_JDBC_URL"), pgUser=require("LEGACY_POSTGRES_USER");
        String sql=require("SQLSERVER_JDBC_URL"), sqlUser=require("SQLSERVER_DB_USER");
        try(Connection src=DriverManager.getConnection(pg,pgUser,require("LEGACY_POSTGRES_PASSWORD"));
            Connection dst=DriverManager.getConnection(sql,sqlUser,require("SQLSERVER_DB_PASSWORD"))) {
            LegacyMigration m=new LegacyMigration(src,dst,System.getenv("LEGACY_SUPABASE_URL"),
                    System.getenv("LEGACY_SUPABASE_SERVICE_ROLE_KEY"));
            m.run();
        }
    }
    private static String require(String key) {
        String value=System.getenv(key);
        if(value==null || value.isBlank()) throw new IllegalArgumentException("Missing "+key);
        return value;
    }
    private void run() throws Exception {
        if(count(source,"SELECT COUNT(*) FROM public.progress_photos")>0
            ||count(source,"SELECT COUNT(*) FROM public.user_settings WHERE avatar_path IS NOT NULL")>0) {
            if(storageUrl==null || storageUrl.isBlank() || storageKey==null || storageKey.isBlank())
                throw new IllegalArgumentException("Storage export requires LEGACY_SUPABASE_URL and LEGACY_SUPABASE_SERVICE_ROLE_KEY");
        }
        validateAccounts();
        users();
        copy("exercises","id","id,name,category,body_part,equipment,muscle_group,target,secondary_muscles,"
                +"instructions,instruction_steps,image,gif_url,created_at");
        copy("exercise_rules","exercise_id","exercise_id,rule,verified,updated_at");
        copy("foods","id","id,name_vi,name_en,image,kcal_100g,protein_100g,fat_100g,carbs_100g,source_url");
        copy("user_profiles","user_id","user_id,display_name,gender,birth_year,height_cm,weight_kg,goal,notifications_enabled,updated_at");
        copy("user_home_daily","user_id,day","user_id,day,water_ml,sleep_minutes,heart_rate,calories_burned,"
                +"water_target_ml,workout_target_minutes,updated_at");
        copy("device_tokens","id","id,user_id,fcm_token,platform,created_at,updated_at");
        copy("workout_logs","id","id,user_id,exercise_id,reps,sets,duration_sec,completed_at");
        copy("notification_log","id","id,title,body,target,status,error,sent_at");
        copy("meal_entries","user_id,id","user_id,id,name,image,slot,at,kcal,protein,fat,carbs,remind,food_id,grams");
        copy("sleep_alarms","user_id,id","user_id,id,bed_h,bed_m,sleep_min,days,once_date,utc_offset_min,vibrate,enabled");
        copy("sleep_entries","user_id,date","user_id,date,min");
        copy("sleep_push_deliveries","user_id,alarm_id,occurrence,device_id",
                "user_id,alarm_id,occurrence,device_id,sent_at");
        copy("body_metrics","user_id,recorded_on","user_id,recorded_on,weight_kg,height_cm,created_at");
        copy("user_settings","user_id","user_id,weekly_goal_days,updated_at");
        copy("progress_photos","id","id,user_id,taken_at,angle,weight_kg,height_cm,bmi,body_fat_pct,created_at");
        images();
        System.out.println("Migration finished. Verify per-table counts and login before switching clients.");
    }
    private void validateAccounts() throws Exception {
        try(PreparedStatement q=source.prepareStatement("SELECT id,encrypted_password FROM auth.users");
            ResultSet rows=q.executeQuery()) {
            while(rows.next()) {
                String hash=rows.getString("encrypted_password");
                if(hash==null || !hash.matches("^\\$2[aby]\\$.*"))
                    throw new IllegalStateException("Account "+rows.getString("id")+" has no portable BCrypt password hash; migration stopped before writing data");
            }
        }
    }
    private void users() throws Exception {
        int imported=0;
        try(PreparedStatement q=source.prepareStatement(
            "SELECT id,email,encrypted_password,raw_user_meta_data,created_at FROM auth.users");
            ResultSet rows=q.executeQuery()) {
            while(rows.next()) {
                String id=rows.getString("id");
                if(exists("app_users","id",new Object[]{id})) continue;
                String email=rows.getString("email");
                if(email==null || email.isBlank()) email="legacy-"+id+"@invalid.local";
                email=email.trim().toLowerCase(Locale.ROOT);
                String hash=rows.getString("encrypted_password");
                if(hash==null || !hash.matches("^\\$2[aby]\\$.*"))
                    throw new IllegalStateException("Account "+id+" has no portable BCrypt password hash; add a reset-by-email flow before importing it");
                String name=null;
                String metadata=rows.getString("raw_user_meta_data");
                if(metadata!=null) {
                    JsonNode node=json.readTree(metadata);
                    name=node.path("name").asText(null);
                }
                try(PreparedStatement insert=target.prepareStatement(
                    "INSERT INTO app_users(id,email,password_hash,display_name,reset_required,created_at) VALUES (?,?,?,?,1,?)")) {
                    bind(insert,new Object[]{id,email,hash,name,value(rows,"created_at")});
                    insert.executeUpdate();
                }
                imported++;
            }
        }
        System.out.println("app_users: "+imported+" inserted");
    }
    private void copy(String table,String keys,String columns) throws Exception {
        List<String> cols=Arrays.asList(columns.split(","));
        List<String> pk=Arrays.asList(keys.split(","));
        String sql="INSERT INTO dbo."+table+"("+quoted(cols)+") VALUES ("+"?,".repeat(cols.size()).replaceAll(",$","")+")";
        int imported=0;
        try(PreparedStatement q=source.prepareStatement("SELECT "+columns+" FROM public."+table);
            ResultSet rows=q.executeQuery();
            PreparedStatement insert=target.prepareStatement(sql)) {
            while(rows.next()) {
                Object[] key=new Object[pk.size()];
                for(int i=0;i<pk.size();i++) key[i]=value(rows,pk.get(i));
                if(exists(table,keys,key)) continue;
                Object[] values=new Object[cols.size()];
                for(int i=0;i<cols.size();i++) {
                    String col=cols.get(i);
                    Object v=value(rows,col);
                    if(table.equals("sleep_alarms") && col.equals("days")) {
                        java.sql.Array a=rows.getArray(col);
                        v=a==null?"[]":json.writeValueAsString((Object[])a.getArray());
                    }
                    if(table.equals("workout_logs") && List.of("reps","sets","duration_sec").contains(col) && v==null) v=0;
                    values[i]=v;
                }
                bind(insert,values);
                insert.executeUpdate();
                imported++;
            }
        }
        System.out.println(table+": "+imported+" inserted");
    }
    private String quoted(List<String> cols) {
        return String.join(",",cols.stream().map(c -> "["+c+"]").toList());
    }
    private boolean exists(String table,String keys,Object[] values) throws Exception {
        List<String> cols=Arrays.asList(keys.split(","));
        String where=String.join(" AND ",cols.stream().map(c -> "["+c+"]=?").toList());
        try(PreparedStatement q=target.prepareStatement("SELECT COUNT(*) FROM dbo."+table+" WHERE "+where)) {
            bind(q,values);
            try(ResultSet r=q.executeQuery()) { r.next(); return r.getInt(1)>0; }
        }
    }
    private Object value(ResultSet rows,String col) throws Exception {
        Object v=rows.getObject(col);
        if(v==null) return null;
        if(v instanceof UUID) return v.toString();
        if(v instanceof OffsetDateTime dt) return LocalDateTime.ofInstant(dt.toInstant(),ZoneOffset.UTC);
        if(v instanceof java.sql.Timestamp ts) return LocalDateTime.ofInstant(ts.toInstant(),ZoneOffset.UTC);
        if(v.getClass().getName().equals("org.postgresql.util.PGobject")) return v.toString();
        return v;
    }
    private void bind(PreparedStatement p,Object[] values) throws Exception {
        for(int i=0;i<values.length;i++) p.setObject(i+1,values[i]);
    }
    private long count(Connection c,String sql) throws Exception {
        try(Statement s=c.createStatement();ResultSet r=s.executeQuery(sql)) { r.next(); return r.getLong(1); }
    }
    private void images() throws Exception {
        if(storageKey==null || storageKey.isBlank()) return;
        int photos=0, avatars=0;
        try(Statement s=source.createStatement();
            ResultSet r=s.executeQuery("SELECT id,user_id,storage_path FROM public.progress_photos")) {
            while(r.next()) {
                String id=r.getString("id"),user=r.getString("user_id");
                byte[] bytes=download("progress-photos",r.getString("storage_path"));
                try(PreparedStatement p=target.prepareStatement(
                    "UPDATE dbo.progress_photos SET photo_bytes=? WHERE id=? AND user_id=? AND photo_bytes IS NULL")) {
                    p.setBytes(1,bytes);p.setString(2,id);p.setString(3,user);
                    photos+=p.executeUpdate();
                }
            }
        }
        try(Statement s=source.createStatement();
            ResultSet r=s.executeQuery("SELECT user_id,avatar_path FROM public.user_settings WHERE avatar_path IS NOT NULL")) {
            while(r.next()) {
                byte[] bytes=download("avatars",r.getString("avatar_path"));
                try(PreparedStatement p=target.prepareStatement(
                    "UPDATE dbo.user_settings SET avatar_bytes=? WHERE user_id=? AND avatar_bytes IS NULL")) {
                    p.setBytes(1,bytes);p.setString(2,r.getString("user_id"));
                    avatars+=p.executeUpdate();
                }
            }
        }
        System.out.println("Images: "+photos+" progress, "+avatars+" avatars inserted");
    }
    private byte[] download(String bucket,String path) throws Exception {
        String encoded=Arrays.stream(path.split("/")).map(s->URLEncoder.encode(s,StandardCharsets.UTF_8).replace("+","%20"))
                .collect(java.util.stream.Collectors.joining("/"));
        URI uri=URI.create(storageUrl.replaceAll("/$","")+"/storage/v1/object/authenticated/"+bucket+"/"+encoded);
        HttpRequest req=HttpRequest.newBuilder(uri).header("Authorization","Bearer "+storageKey)
                .header("apikey",storageKey).GET().build();
        HttpResponse<byte[]> response=http.send(req,HttpResponse.BodyHandlers.ofByteArray());
        if(response.statusCode()!=200) throw new IllegalStateException(
            "Storage export failed for "+bucket+"/"+path+": HTTP "+response.statusCode());
        return response.body();
    }
}
