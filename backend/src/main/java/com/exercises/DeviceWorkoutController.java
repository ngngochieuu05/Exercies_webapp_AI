package com.exercises;

import jakarta.validation.Valid;
import java.util.List;
import java.util.Map;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.web.bind.annotation.*;

@RestController
public class DeviceWorkoutController {
    private static final String WORKOUT_COLS =
            "id::text AS id, user_id, exercise_id, reps, sets, duration_sec, completed_at::text AS completed_at";
    private final JdbcTemplate jdbc;
    private final NotificationService notifications;

    public DeviceWorkoutController(JdbcTemplate jdbc, NotificationService notifications) {
        this.jdbc = jdbc;
        this.notifications = notifications;
    }

    @PostMapping("/devices/register")
    public Map<String, String> register(@Valid @RequestBody Dto.DeviceRegister r) {
        jdbc.update("""
                INSERT INTO device_tokens(user_id, fcm_token, platform) VALUES (?,?,?)
                ON CONFLICT (fcm_token) DO UPDATE SET platform = EXCLUDED.platform,
                  user_id = COALESCE(EXCLUDED.user_id, device_tokens.user_id), updated_at = now()""",
                r.userId(), r.fcmToken(), r.platform());
        return Map.of("status", "registered");
    }

    @DeleteMapping("/devices/{token}")
    public Map<String, String> unregister(@PathVariable String token) {
        jdbc.update("DELETE FROM device_tokens WHERE fcm_token = ?", token);
        return Map.of("status", "deleted");
    }

    @PostMapping("/workouts")
    @ResponseStatus(HttpStatus.CREATED)
    public Map<String, Object> logWorkout(@Valid @RequestBody Dto.WorkoutCreate w) {
        return jdbc.queryForMap("INSERT INTO workout_logs(user_id, exercise_id, reps, sets, duration_sec) VALUES (?,?,?,?,?) RETURNING "
                + WORKOUT_COLS, w.userId(), w.exerciseId(), w.reps(), w.sets(), w.durationSec());
    }

    @GetMapping("/workouts")
    public List<Map<String, Object>> workouts(@RequestParam("user_id") String userId) {
        return jdbc.queryForList("SELECT " + WORKOUT_COLS + " FROM workout_logs WHERE user_id = ? ORDER BY completed_at DESC", userId);
    }

    @PostMapping("/notifications/send")
    public Dto.SendResult send(@Valid @RequestBody Dto.NotificationSend r) {
        return notifications.send(r);
    }
}
