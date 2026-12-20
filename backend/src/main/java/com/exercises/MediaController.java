package com.exercises;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

@RestController
@RequestMapping("/data")
public class MediaController {
    private final JdbcTemplate jdbc;
    private final AppAuth auth;
    public MediaController(JdbcTemplate jdbc, AppAuth auth) { this.jdbc=jdbc; this.auth=auth; }
    private String uid(String bearer) { return auth.resolve(bearer,null,false); }
    private static void size(byte[] data) {
        if (data.length > 10_485_760) throw new ResponseStatusException(HttpStatus.PAYLOAD_TOO_LARGE,"Image exceeds 10 MB");
    }
    @GetMapping(value="/avatar",produces=MediaType.IMAGE_JPEG_VALUE)
    public ResponseEntity<byte[]> avatar(@RequestHeader("Authorization") String bearer) {
        var rows=jdbc.queryForList("SELECT avatar_bytes FROM user_settings WHERE user_id=?",uid(bearer));
        if(rows.isEmpty() || rows.get(0).get("avatar_bytes")==null)
            throw new ResponseStatusException(HttpStatus.NOT_FOUND,"Avatar not found");
        return ResponseEntity.ok().contentType(MediaType.IMAGE_JPEG).body((byte[])rows.get(0).get("avatar_bytes"));
    }
    @PutMapping(value="/avatar",consumes=MediaType.IMAGE_JPEG_VALUE)
    @Transactional
    public void saveAvatar(@RequestHeader("Authorization") String bearer,@RequestBody byte[] bytes) {
        size(bytes);
        String user=uid(bearer);
        int n=jdbc.update("UPDATE user_settings SET avatar_bytes=?,updated_at=SYSUTCDATETIME() WHERE user_id=?",bytes,user);
        if(n==0) jdbc.update("INSERT INTO user_settings(user_id,avatar_bytes) VALUES (?,?)",user,bytes);
    }
    @DeleteMapping("/avatar")
    public void deleteAvatar(@RequestHeader("Authorization") String bearer) {
        jdbc.update("UPDATE user_settings SET avatar_bytes=NULL,updated_at=SYSUTCDATETIME() WHERE user_id=?",uid(bearer));
    }

    public record Photo(String id,String taken_at,String angle,Double weight_kg,
                        Double height_cm,Double bmi,Double body_fat_pct) {}
    @GetMapping("/progress-photos")
    public List<Map<String,Object>> photos(@RequestHeader("Authorization") String bearer) {
        return jdbc.queryForList("SELECT id,CONCAT(CONVERT(varchar(33),taken_at,126),'Z') AS taken_at,angle,"
                +"weight_kg,height_cm,bmi,body_fat_pct,CASE WHEN photo_bytes IS NULL THEN CAST(0 AS bit)"
                +" ELSE CAST(1 AS bit) END AS has_image FROM progress_photos WHERE user_id=? ORDER BY taken_at DESC",uid(bearer));
    }
    @PutMapping("/progress-photos/{id}")
    @Transactional
    public void savePhoto(@RequestHeader("Authorization") String bearer,@PathVariable String id,@RequestBody Photo p) {
        String user=uid(bearer);
        if(!id.equals(p.id()) || !List.of("front","back","left","right").contains(p.angle()))
            throw new IllegalArgumentException("Invalid photo");
        LocalDateTime at=LocalDateTime.parse(p.taken_at().replaceFirst("Z$",""));
        int n=jdbc.update("UPDATE progress_photos SET taken_at=?,angle=?,weight_kg=?,height_cm=?,bmi=?,body_fat_pct=?"
                +" WHERE user_id=? AND id=?",at,p.angle(),p.weight_kg(),p.height_cm(),p.bmi(),p.body_fat_pct(),user,id);
        if(n==0) jdbc.update("INSERT INTO progress_photos(id,user_id,taken_at,angle,weight_kg,height_cm,bmi,body_fat_pct)"
                +" VALUES (?,?,?,?,?,?,?,?)",id,user,at,p.angle(),p.weight_kg(),p.height_cm(),p.bmi(),p.body_fat_pct());
    }
    @GetMapping(value="/progress-photos/{id}/image",produces=MediaType.IMAGE_JPEG_VALUE)
    public ResponseEntity<byte[]> photo(@RequestHeader("Authorization") String bearer,@PathVariable String id) {
        var rows=jdbc.queryForList("SELECT photo_bytes FROM progress_photos WHERE user_id=? AND id=?",uid(bearer),id);
        if(rows.isEmpty() || rows.get(0).get("photo_bytes")==null)
            throw new ResponseStatusException(HttpStatus.NOT_FOUND,"Photo not found");
        return ResponseEntity.ok().contentType(MediaType.IMAGE_JPEG).body((byte[])rows.get(0).get("photo_bytes"));
    }
    @PutMapping(value="/progress-photos/{id}/image",consumes=MediaType.IMAGE_JPEG_VALUE)
    public void savePhotoImage(@RequestHeader("Authorization") String bearer,@PathVariable String id,@RequestBody byte[] bytes) {
        size(bytes);
        int n=jdbc.update("UPDATE progress_photos SET photo_bytes=? WHERE user_id=? AND id=?",bytes,uid(bearer),id);
        if(n==0) throw new ResponseStatusException(HttpStatus.NOT_FOUND,"Photo metadata not found");
    }
    @DeleteMapping("/progress-photos/{id}")
    public void deletePhoto(@RequestHeader("Authorization") String bearer,@PathVariable String id) {
        jdbc.update("DELETE FROM progress_photos WHERE user_id=? AND id=?",uid(bearer),id);
    }
}
