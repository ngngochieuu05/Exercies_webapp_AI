package com.exercises;

import jakarta.validation.Valid;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

@RestController
public class DeviceWorkoutController {
    private static final String AUTH = "Authorization";
    private final JdbcTemplate jdbc;
    private final NotificationService notifications;
    private final AppAuth auth;

    public DeviceWorkoutController(JdbcTemplate jdbc, NotificationService notifications, AppAuth auth) {
        this.jdbc = jdbc;
        this.notifications = notifications;
        this.auth = auth;
    }

    @PostMapping("/devices/register")
    @Transactional
    public Map<String, String> register(@RequestHeader(value = AUTH, required = false) String authz,
                                        @Valid @RequestBody Dto.DeviceRegister r) {
        String userId = auth.resolve(authz, r.userId(), true);
        int updated = jdbc.update("UPDATE device_tokens SET user_id=?,platform=?,updated_at=(NOW() AT TIME ZONE 'UTC') WHERE fcm_token=?",
                userId, r.platform(), r.fcmToken());
        if (updated == 0) jdbc.update("INSERT INTO device_tokens(user_id,fcm_token,platform) VALUES (?,?,?)",
                userId, r.fcmToken(), r.platform());
        return Map.of("status", "registered");
    }

    @DeleteMapping("/devices/{token}")
    public Map<String, String> unregister(@RequestHeader(value = AUTH, required = false) String authz,
                                          @PathVariable String token) {
        String userId = auth.resolve(authz, null, false);
        jdbc.update("DELETE FROM device_tokens WHERE fcm_token=? AND user_id=?", token, userId);
        return Map.of("status", "deleted");
    }

    @PostMapping("/workouts")
    @ResponseStatus(HttpStatus.CREATED)
    public Map<String, Object> logWorkout(@RequestHeader(value = AUTH, required = false) String authz,
                                          @Valid @RequestBody Dto.WorkoutCreate w) {
        String userId = auth.resolve(authz, w.userId(), false);
        UUID id = UUID.randomUUID();
        jdbc.update("INSERT INTO workout_logs(id,user_id,exercise_id,reps,sets,duration_sec) VALUES (?,?,?,?,?,?)",
                id, userId, w.exerciseId(), w.reps(), w.sets(), w.durationSec());
        return jdbc.queryForMap("SELECT CAST(id AS TEXT) AS id,user_id,exercise_id,reps,sets,duration_sec,"
                + "TO_CHAR(completed_at, 'YYYY-MM-DD\"T\"HH24:MI:SS.MS\"Z\"') AS completed_at FROM workout_logs WHERE id=?", id);
    }

    @GetMapping("/workouts")
    public List<Map<String, Object>> workouts(@RequestHeader(value = AUTH, required = false) String authz,
                                              @RequestParam(value = "user_id", required = false) String clientUserId) {
        String userId = auth.resolve(authz, clientUserId, false);
        return jdbc.queryForList("SELECT CAST(id AS TEXT) AS id,user_id,exercise_id,reps,sets,duration_sec,"
                + "TO_CHAR(completed_at, 'YYYY-MM-DD\"T\"HH24:MI:SS.MS\"Z\"') AS completed_at FROM workout_logs WHERE user_id=? ORDER BY completed_at DESC", userId);
    }

    @GetMapping("/profile")
    public Map<String, Object> profile(@RequestHeader(value = AUTH, required = false) String authz,
                                       @RequestParam(value = "user_id", required = false) String clientUserId) {
        String userId = auth.resolve(authz, clientUserId, false);
        List<Map<String, Object>> rows = jdbc.queryForList("SELECT user_id,display_name,gender,birth_year,height_cm,weight_kg,"
                + "goal,notifications_enabled,TO_CHAR(updated_at, 'YYYY-MM-DD\"T\"HH24:MI:SS.MS') AS updated_at FROM user_profiles WHERE user_id=?", userId);
        if (rows.isEmpty()) throw new ResponseStatusException(HttpStatus.NOT_FOUND, "Profile not found");
        return rows.get(0);
    }

    @PutMapping("/profile")
    @Transactional
    public Map<String, Object> saveProfile(@RequestHeader(value = AUTH, required = false) String authz,
                                           @Valid @RequestBody Dto.ProfileUpsert p) {
        String userId = auth.resolve(authz, p.userId(), false);
        if (p.heightCm() != null && (p.heightCm() < 50 || p.heightCm() > 250))
            throw new IllegalArgumentException("height_cm must be between 50 and 250");
        if (p.weightKg() != null && (p.weightKg() < 20 || p.weightKg() > 400))
            throw new IllegalArgumentException("weight_kg must be between 20 and 400");
        if (p.birthYear() != null && (p.birthYear() < 1900 || p.birthYear() > java.time.Year.now().getValue()))
            throw new IllegalArgumentException("birth_year out of range");
        int updated = jdbc.update("""
                UPDATE user_profiles SET display_name=?,gender=?,birth_year=?,height_cm=?,weight_kg=?,goal=?,
                  notifications_enabled=COALESCE(?,notifications_enabled),updated_at=(NOW() AT TIME ZONE 'UTC')
                WHERE user_id=?
                """, p.displayName(), p.gender(), p.birthYear(), p.heightCm(), p.weightKg(), p.goal(),
                p.notificationsEnabled(), userId);
        if (updated == 0) jdbc.update("""
                INSERT INTO user_profiles(user_id,display_name,gender,birth_year,height_cm,weight_kg,goal,notifications_enabled)
                VALUES (?,?,?,?,?,?,?,COALESCE(?,TRUE))
                """, userId, p.displayName(), p.gender(), p.birthYear(), p.heightCm(), p.weightKg(), p.goal(),
                p.notificationsEnabled());
        return profile(authz, userId);
    }

    @PostMapping("/notifications/send")
    public Dto.SendResult send(@Valid @RequestBody Dto.NotificationSend r) {
        return notifications.send(r);
    }
}
