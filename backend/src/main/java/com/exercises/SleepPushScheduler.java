package com.exercises;

import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import java.time.*;
import java.util.*;
import org.springframework.dao.DuplicateKeyException;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;
import org.slf4j.LoggerFactory;

@Service
public class SleepPushScheduler {
    private final JdbcTemplate jdbc;
    private final FirebaseService fcm;
    private final ObjectMapper json;
    public SleepPushScheduler(JdbcTemplate jdbc, FirebaseService fcm, ObjectMapper json) {
        this.jdbc = jdbc; this.fcm = fcm; this.json = json;
    }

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
                SELECT a.*,d.id AS device_id,d.fcm_token FROM sleep_alarms a
                JOIN device_tokens d ON d.user_id=a.user_id
                LEFT JOIN user_profiles p ON p.user_id=a.user_id
                WHERE a.enabled=TRUE AND COALESCE(p.notifications_enabled,TRUE)=TRUE
                """);
            for (var r : rows) {
                var offset = ZoneOffset.ofTotalSeconds(((Number)r.get("utc_offset_min")).intValue()*60);
                var now = LocalDateTime.now(offset);
                var days = new HashSet<>(json.readValue((String)r.get("days"), new TypeReference<List<Integer>>() {}));
                var once = r.get("once_date") == null ? null : LocalDate.parse(r.get("once_date").toString());
                int hour = ((Number)r.get("bed_h")).intValue(), minute = ((Number)r.get("bed_m")).intValue();
                for (var event : due(now, hour, minute, ((Number)r.get("sleep_min")).intValue(), days, once)) {
                    var key = event.toString();
                    try {
                        jdbc.update("INSERT INTO sleep_push_deliveries(user_id,alarm_id,occurrence,device_id) VALUES (?,?,?,?)",
                            r.get("user_id"),r.get("id"),key,r.get("device_id"));
                    } catch (DuplicateKeyException alreadySent) { continue; }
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
