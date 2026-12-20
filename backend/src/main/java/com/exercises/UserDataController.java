package com.exercises;

import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.databind.ObjectMapper;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

/** User-owned data formerly accessed directly from the mobile client. */
@RestController
@RequestMapping("/data")
public class UserDataController {
    private final JdbcTemplate jdbc;
    private final AppAuth auth;
    private final ObjectMapper json;
    public UserDataController(JdbcTemplate jdbc, AppAuth auth, ObjectMapper json) {
        this.jdbc = jdbc; this.auth = auth; this.json = json;
    }

    private String uid(String bearer) { return auth.resolve(bearer, null, false); }
    private LocalDate day(String value) { return LocalDate.parse(value); }
    private LocalDateTime dateTime(String value) { return LocalDateTime.parse(value.replaceFirst("Z$", "")); }
    private String json(Object value) {
        try { return json.writeValueAsString(value); }
        catch (JsonProcessingException e) { throw new IllegalArgumentException("Invalid JSON", e); }
    }
    private static void required(boolean ok) {
        if (!ok) throw new ResponseStatusException(HttpStatus.NOT_FOUND, "Record not found");
    }

    @GetMapping("/foods")
    public List<Map<String,Object>> foods() {
        return jdbc.queryForList("SELECT id,name_vi,name_en,image,kcal_100g,protein_100g,fat_100g,carbs_100g,source_url FROM foods ORDER BY id");
    }

    public record Meal(String id, Long food_id, Double grams, String name, String image,
                       String slot, String at, Integer kcal, Integer protein, Integer fat,
                       Integer carbs, Boolean remind, Boolean completed) {}
    @GetMapping("/meals")
    public List<Map<String,Object>> meals(@RequestHeader("Authorization") String bearer) {
        return jdbc.queryForList("SELECT id,food_id,grams,name,image,slot,CONCAT(CONVERT(varchar(33),at,126),'Z') AS at,"
                + "kcal,protein,fat,carbs,remind,completed FROM meal_entries WHERE user_id=? ORDER BY at", uid(bearer));
    }
    @PutMapping("/meals/{id}")
    @Transactional
    public void saveMeal(@RequestHeader("Authorization") String bearer, @PathVariable String id, @RequestBody Meal m) {
        String user = uid(bearer);
        if (!id.equals(m.id()) || !List.of("breakfast","lunch","snack","dinner").contains(m.slot()))
            throw new IllegalArgumentException("Invalid meal");
        int n = jdbc.update("UPDATE meal_entries SET food_id=?,grams=?,name=?,image=?,slot=?,at=?,"
                + "kcal=?,protein=?,fat=?,carbs=?,remind=?,completed=? WHERE user_id=? AND id=?",
                m.food_id(),m.grams(),m.name(),m.image(),m.slot(),dateTime(m.at()),
                m.kcal(),m.protein(),m.fat(),m.carbs(),m.remind(),Boolean.TRUE.equals(m.completed()),user,id);
        if (n == 0) jdbc.update("INSERT INTO meal_entries(user_id,id,food_id,grams,name,image,slot,at,kcal,protein,fat,carbs,remind,completed)"
                + " VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?)",user,id,m.food_id(),m.grams(),m.name(),m.image(),
                m.slot(),dateTime(m.at()),m.kcal(),m.protein(),m.fat(),m.carbs(),m.remind(),Boolean.TRUE.equals(m.completed()));
    }
    @DeleteMapping("/meals/{id}")
    public void deleteMeal(@RequestHeader("Authorization") String bearer,@PathVariable String id) {
        jdbc.update("DELETE FROM meal_entries WHERE user_id=? AND id=?",uid(bearer),id);
    }

    public record Alarm(String id,Integer bed_h,Integer bed_m,Integer sleep_min,List<Integer> days,
                        String once_date,Integer utc_offset_min,Boolean vibrate,Boolean enabled) {}
    @GetMapping("/sleep-alarms")
    public List<Map<String,Object>> alarms(@RequestHeader("Authorization") String bearer) {
        return jdbc.query("SELECT id,bed_h,bed_m,sleep_min,days,once_date,utc_offset_min,vibrate,enabled"
                + " FROM sleep_alarms WHERE user_id=?", (rs,i) -> {
            Map<String,Object> row = new java.util.LinkedHashMap<>();
            for (String key : List.of("id","bed_h","bed_m","sleep_min","once_date","utc_offset_min","vibrate","enabled"))
                row.put(key,rs.getObject(key));
            try { row.put("days",json.readValue(rs.getString("days"),List.class)); }
            catch (JsonProcessingException e) { throw new IllegalStateException(e); }
            var once=rs.getDate("once_date");
            row.put("once_date",once==null?null:once.toLocalDate().toString());
            return row;
        },uid(bearer));
    }
    @PutMapping("/sleep-alarms/{id}")
    @Transactional
    public void saveAlarm(@RequestHeader("Authorization") String bearer,@PathVariable String id,@RequestBody Alarm a) {
        String user=uid(bearer);
        if (!id.equals(a.id())) throw new IllegalArgumentException("Invalid alarm");
        LocalDate once=a.once_date()==null?null:day(a.once_date());
        String days=json(a.days()==null?List.of():a.days());
        int n=jdbc.update("UPDATE sleep_alarms SET bed_h=?,bed_m=?,sleep_min=?,days=?,once_date=?,"
                + "utc_offset_min=?,vibrate=?,enabled=? WHERE user_id=? AND id=?",
                a.bed_h(),a.bed_m(),a.sleep_min(),days,once,a.utc_offset_min(),a.vibrate(),a.enabled(),user,id);
        if(n==0) jdbc.update("INSERT INTO sleep_alarms(user_id,id,bed_h,bed_m,sleep_min,days,once_date,utc_offset_min,vibrate,enabled)"
                +" VALUES (?,?,?,?,?,?,?,?,?,?)",user,id,a.bed_h(),a.bed_m(),a.sleep_min(),days,once,
                a.utc_offset_min(),a.vibrate(),a.enabled());
    }
    @DeleteMapping("/sleep-alarms/{id}")
    public void deleteAlarm(@RequestHeader("Authorization") String bearer,@PathVariable String id) {
        jdbc.update("DELETE FROM sleep_alarms WHERE user_id=? AND id=?",uid(bearer),id);
    }

    public record Sleep(String date,Integer min) {}
    @GetMapping("/sleep-entries")
    public List<Map<String,Object>> sleeps(@RequestHeader("Authorization") String bearer) {
        return jdbc.queryForList("SELECT CONVERT(varchar(10),[date],23) AS [date],[min] FROM sleep_entries"
                +" WHERE user_id=? ORDER BY [date]",uid(bearer));
    }
    @PutMapping("/sleep-entries/{date}")
    @Transactional
    public void saveSleep(@RequestHeader("Authorization") String bearer,@PathVariable String date,@RequestBody Sleep e) {
        String user=uid(bearer);
        if (!date.equals(e.date())) throw new IllegalArgumentException("Invalid date");
        int n=jdbc.update("UPDATE sleep_entries SET [min]=? WHERE user_id=? AND [date]=?",e.min(),user,day(date));
        if(n==0) jdbc.update("INSERT INTO sleep_entries(user_id,[date],[min]) VALUES (?,?,?)",user,day(date),e.min());
    }

    public record Metric(String recorded_on,Double weight_kg,Double height_cm) {}
    @GetMapping("/body-metrics")
    public List<Map<String,Object>> metrics(@RequestHeader("Authorization") String bearer) {
        return jdbc.queryForList("SELECT CONVERT(varchar(10),recorded_on,23) AS recorded_on,weight_kg,height_cm"
                +" FROM body_metrics WHERE user_id=? ORDER BY recorded_on",uid(bearer));
    }
    @PutMapping("/body-metrics/{date}")
    @Transactional
    public void saveMetric(@RequestHeader("Authorization") String bearer,@PathVariable String date,@RequestBody Metric m) {
        String user=uid(bearer);
        if (!date.equals(m.recorded_on())) throw new IllegalArgumentException("Invalid date");
        int n=jdbc.update("UPDATE body_metrics SET weight_kg=?,height_cm=? WHERE user_id=? AND recorded_on=?",
                m.weight_kg(),m.height_cm(),user,day(date));
        if(n==0) jdbc.update("INSERT INTO body_metrics(user_id,recorded_on,weight_kg,height_cm) VALUES (?,?,?,?)",
                user,day(date),m.weight_kg(),m.height_cm());
    }
    @DeleteMapping("/body-metrics/{date}")
    public void deleteMetric(@RequestHeader("Authorization") String bearer,@PathVariable String date) {
        jdbc.update("DELETE FROM body_metrics WHERE user_id=? AND recorded_on=?",uid(bearer),day(date));
    }

    public record Settings(Integer weekly_goal_days) {}
    @GetMapping("/settings")
    public Map<String,Object> settings(@RequestHeader("Authorization") String bearer) {
        var rows=jdbc.queryForList("SELECT weekly_goal_days,CASE WHEN avatar_bytes IS NULL THEN CAST(0 AS bit)"
                +" ELSE CAST(1 AS bit) END AS has_avatar FROM user_settings WHERE user_id=?",uid(bearer));
        return rows.isEmpty()?Map.of("weekly_goal_days",3,"has_avatar",false):rows.get(0);
    }
    @PutMapping("/settings")
    @Transactional
    public void saveSettings(@RequestHeader("Authorization") String bearer,@RequestBody Settings s) {
        String user=uid(bearer);
        int n=jdbc.update("UPDATE user_settings SET weekly_goal_days=?,updated_at=SYSUTCDATETIME() WHERE user_id=?",
                s.weekly_goal_days(),user);
        if(n==0) jdbc.update("INSERT INTO user_settings(user_id,weekly_goal_days) VALUES (?,?)",user,s.weekly_goal_days());
    }
}
