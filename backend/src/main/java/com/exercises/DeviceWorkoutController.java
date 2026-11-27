package com.exercises;

import jakarta.validation.Valid;
import java.util.List;
import java.util.Map;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

@RestController
public class DeviceWorkoutController {
    private static final String WORKOUT_COLS =
            "id::text AS id, user_id, exercise_id, reps, sets, duration_sec, completed_at::text AS completed_at";
    private static final String PROFILE_COLS =
            "user_id, display_name, gender, birth_year, height_cm, weight_kg, goal, notifications_enabled, updated_at::text AS updated_at";
    private static final String AUTH = "Authorization";
    private final JdbcTemplate jdbc;
    private final NotificationService notifications;
    private final SupabaseAuth auth;

    public DeviceWorkoutController(JdbcTemplate jdbc, NotificationService notifications, SupabaseAuth auth) {
        this.jdbc = jdbc;
        this.notifications = notifications;
        this.auth = auth;
    }

    @PostMapping("/devices/register")
    public Map<String, String> register(@RequestHeader(value = AUTH, required = false) String authz,
                                        @Valid @RequestBody Dto.DeviceRegister r) {
        String userId = auth.resolve(authz, r.userId(), true);
        jdbc.update("""
                INSERT INTO device_tokens(user_id, fcm_token, platform) VALUES (?,?,?)
                ON CONFLICT (fcm_token) DO UPDATE SET platform = EXCLUDED.platform,
                  user_id = COALESCE(EXCLUDED.user_id, device_tokens.user_id), updated_at = now()""",
                userId, r.fcmToken(), r.platform());
        return Map.of("status", "registered");
    }

    @DeleteMapping("/devices/{token}")
    public Map<String, String> unregister(@PathVariable String token) {
        jdbc.update("DELETE FROM device_tokens WHERE fcm_token = ?", token);
        return Map.of("status", "deleted");
    }

    @PostMapping("/workouts")
    @ResponseStatus(HttpStatus.CREATED)
    public Map<String, Object> logWorkout(@RequestHeader(value = AUTH, required = false) String authz,
                                          @Valid @RequestBody Dto.WorkoutCreate w) {
        String userId = auth.resolve(authz, w.userId(), false);
        return jdbc.queryForMap("INSERT INTO workout_logs(user_id, exercise_id, reps, sets, duration_sec) VALUES (?,?,?,?,?) RETURNING "
                + WORKOUT_COLS, userId, w.exerciseId(), w.reps(), w.sets(), w.durationSec());
    }

    @GetMapping("/workouts")
    public List<Map<String, Object>> workouts(@RequestHeader(value = AUTH, required = false) String authz,
                                              @RequestParam(value = "user_id", required = false) String clientUserId) {
        String userId = auth.resolve(authz, clientUserId, false);
        return jdbc.queryForList("SELECT " + WORKOUT_COLS + " FROM workout_logs WHERE user_id = ? ORDER BY completed_at DESC", userId);
    }

    @GetMapping("/profile")
    public Map<String, Object> profile(@RequestHeader(value = AUTH, required = false) String authz,
                                       @RequestParam(value = "user_id", required = false) String clientUserId) {
        String userId = auth.resolve(authz, clientUserId, false);
        List<Map<String, Object>> rows = jdbc.queryForList("SELECT " + PROFILE_COLS + " FROM user_profiles WHERE user_id = ?", userId);
        if (rows.isEmpty()) throw new ResponseStatusException(HttpStatus.NOT_FOUND, "Profile not found");
        return rows.get(0);
    }

    @PutMapping("/profile")
    public Map<String, Object> saveProfile(@RequestHeader(value = AUTH, required = false) String authz,
                                           @Valid @RequestBody Dto.ProfileUpsert p) {
        String userId = auth.resolve(authz, p.userId(), false);
        if (p.heightCm() != null && (p.heightCm() < 50 || p.heightCm() > 250))
            throw new IllegalArgumentException("height_cm must be between 50 and 250");
        if (p.weightKg() != null && (p.weightKg() < 20 || p.weightKg() > 400))
            throw new IllegalArgumentException("weight_kg must be between 20 and 400");
        if (p.birthYear() != null && (p.birthYear() < 1900 || p.birthYear() > java.time.Year.now().getValue()))
            throw new IllegalArgumentException("birth_year out of range");
        return jdbc.queryForMap("""
                INSERT INTO user_profiles(user_id, display_name, gender, birth_year, height_cm, weight_kg, goal, notifications_enabled)
                VALUES (?,?,?,?,?,?,?,COALESCE(?, true))
                ON CONFLICT (user_id) DO UPDATE SET display_name = EXCLUDED.display_name, gender = EXCLUDED.gender,
                  birth_year = EXCLUDED.birth_year, height_cm = EXCLUDED.height_cm, weight_kg = EXCLUDED.weight_kg,
                  goal = EXCLUDED.goal, notifications_enabled = COALESCE(?, user_profiles.notifications_enabled),
                  updated_at = now()
                RETURNING """ + " " + PROFILE_COLS,
                userId, p.displayName(), p.gender(), p.birthYear(), p.heightCm(), p.weightKg(), p.goal(),
                p.notificationsEnabled(), p.notificationsEnabled());
    }

    @PostMapping("/notifications/send")
    public Dto.SendResult send(@Valid @RequestBody Dto.NotificationSend r) {
        return notifications.send(r);
    }
}
