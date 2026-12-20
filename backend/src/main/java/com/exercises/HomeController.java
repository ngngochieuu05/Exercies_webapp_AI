package com.exercises;

import jakarta.validation.Valid;
import jakarta.validation.constraints.*;
import java.time.LocalDate;
import java.util.Map;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.*;

@RestController
public class HomeController {
    private final JdbcTemplate jdbc;
    private final AppAuth auth;
    public HomeController(JdbcTemplate jdbc, AppAuth auth) {
        this.jdbc = jdbc;
        this.auth = auth;
    }

    public record Daily(@Min(0) @Max(20000) Integer water_ml,
                        @Min(0) @Max(1440) Integer sleep_minutes,
                        @Min(20) @Max(250) Integer heart_rate,
                        @Min(0) @Max(20000) Integer calories_burned,
                        @NotNull @Min(100) @Max(20000) Integer water_target_ml,
                        @NotNull @Min(1) @Max(1440) Integer workout_target_minutes) {}

    @GetMapping("/home-daily/{day}")
    public Map<String, Object> get(@RequestHeader("Authorization") String authorization,
                                   @PathVariable LocalDate day) {
        String uid = auth.resolve(authorization, null, false);
        var rows = jdbc.queryForList("SELECT water_ml,sleep_minutes,heart_rate,calories_burned,"
                + "water_target_ml,workout_target_minutes FROM user_home_daily WHERE user_id=? AND day=?", uid, day);
        return rows.isEmpty() ? Map.of() : rows.get(0);
    }

    @PutMapping("/home-daily/{day}")
    @Transactional
    public Map<String, String> put(@RequestHeader("Authorization") String authorization,
                                   @PathVariable LocalDate day, @Valid @RequestBody Daily data) {
        String uid = auth.resolve(authorization, null, false);
        int updated = jdbc.update("""
            UPDATE user_home_daily SET water_ml=?,sleep_minutes=?,heart_rate=?,calories_burned=?,
              water_target_ml=?,workout_target_minutes=?,updated_at=(NOW() AT TIME ZONE 'UTC')
            WHERE user_id=? AND day=?
            """, data.water_ml(), data.sleep_minutes(), data.heart_rate(), data.calories_burned(),
                data.water_target_ml(), data.workout_target_minutes(), uid, day);
        if (updated == 0) jdbc.update("""
            INSERT INTO user_home_daily(user_id,day,water_ml,sleep_minutes,heart_rate,calories_burned,
              water_target_ml,workout_target_minutes) VALUES (?,?,?,?,?,?,?,?)
            """, uid, day, data.water_ml(), data.sleep_minutes(), data.heart_rate(), data.calories_burned(),
                data.water_target_ml(), data.workout_target_minutes());
        return Map.of("status", "saved");
    }
}
