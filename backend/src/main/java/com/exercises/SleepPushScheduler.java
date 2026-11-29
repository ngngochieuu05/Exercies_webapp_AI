package com.exercises;

import java.time.*;
import java.util.*;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;
import org.slf4j.LoggerFactory;

/** Per-user sleep pushes. Delivery ledger prevents duplicate sends across scheduler workers. */
@Service
public class SleepPushScheduler {
    private final JdbcTemplate jdbc;
    private final FirebaseService fcm;
    public SleepPushScheduler(JdbcTemplate jdbc, FirebaseService fcm) { this.jdbc = jdbc; this.fcm = fcm; }

    static List<LocalDateTime> due(LocalDateTime now, int hour, int minute, int duration,
                                   Set<Integer> days, LocalDate once) {
        var out = new ArrayList<LocalDateTime>();
        for (int back = 0; back <= 1; back++) {
            var date = now.toLocalDate().minusDays(back);
            if (days.isEmpty() ? !date.equals(once) : !days.contains(date.getDayOfWeek().getValue())) continue;
            var bed = date.atTime(hour, minute);
            for (var event : List.of(bed, bed.plusMinutes(duration)))
                if (!event.isAfter(now) && event.isAfter(now.minusMinutes(5))) out.add(event);
        }
        return out;
    }

    @Scheduled(fixedDelay = 30000)
    public void tick() {
        if (!fcm.enabled()) return;
        try {
            var rows = jdbc.queryForList("""
                SELECT a.*, d.id AS device_id, d.fcm_token FROM sleep_alarms a
                JOIN device_tokens d ON d.user_id = a.user_id::text
                LEFT JOIN user_profiles p ON p.user_id = a.user_id::text
                WHERE a.enabled AND COALESCE(p.notifications_enabled,true)
                """);
            for (var r : rows) {
                var offset = ZoneOffset.ofTotalSeconds(((Number)r.get("utc_offset_min")).intValue()*60);
                var now = LocalDateTime.now(offset);
                var days = new HashSet<Integer>();
                for (var d : (Object[])((java.sql.Array)r.get("days")).getArray()) days.add(((Number)d).intValue());
                var once = r.get("once_date") == null ? null : LocalDate.parse(r.get("once_date").toString());
                int hour = ((Number)r.get("bed_h")).intValue(), minute = ((Number)r.get("bed_m")).intValue();
                for (var event : due(now, hour, minute, ((Number)r.get("sleep_min")).intValue(), days, once)) {
                    var key = event.toString();
                    int inserted = jdbc.update("INSERT INTO sleep_push_deliveries(user_id,alarm_id,occurrence,device_id) VALUES (?,?,?,?) ON CONFLICT DO NOTHING",
                        r.get("user_id"),r.get("id"),key,r.get("device_id"));
                    if (inserted == 0) continue;
                    boolean bed = event.getHour() == hour && event.getMinute() == minute;
                    try {
                        fcm.sendSleep(bed ? "Đến giờ đi ngủ" : "Đến giờ thức dậy",
                            bed ? "Hãy nghỉ ngơi theo lịch ngủ của bạn." : "Chào buổi sáng! Hãy ghi lại giấc ngủ của bạn.",
                            r.get("fcm_token").toString(), Boolean.TRUE.equals(r.get("vibrate")));
                    } catch (Exception e) {
                        jdbc.update("DELETE FROM sleep_push_deliveries WHERE user_id=? AND alarm_id=? AND occurrence=? AND device_id=?",
                            r.get("user_id"),r.get("id"),key,r.get("device_id"));
                        LoggerFactory.getLogger(getClass()).warn("Sleep push failed; retry within delivery window ({})", e.getClass().getSimpleName());
                    }
                }
            }
        } catch (Exception e) {
            LoggerFactory.getLogger(getClass()).warn("Sleep scheduler unavailable ({})", e.getClass().getSimpleName());
        }
    }
}
