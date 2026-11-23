package com.exercises;

import com.google.firebase.messaging.FirebaseMessagingException;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;
import org.springframework.web.server.ResponseStatusException;

@Service
public class NotificationService {
    private static final Logger log = LoggerFactory.getLogger(NotificationService.class);
    private final FirebaseService fcm;
    private final JdbcTemplate jdbc;
    private final String topic;
    private final String title;
    private final String body;

    public NotificationService(FirebaseService fcm, JdbcTemplate jdbc,
                               @Value("${reminder.topic}") String topic,
                               @Value("${reminder.title}") String title,
                               @Value("${reminder.body}") String body) {
        this.fcm = fcm;
        this.jdbc = jdbc;
        this.topic = topic;
        this.title = title;
        this.body = body;
    }

    /** Sends and records the outcome in notification_log. The 503 (no Firebase) case is not logged. */
    public Dto.SendResult send(Dto.NotificationSend r) {
        boolean byToken = r.token() != null && !r.token().isBlank();
        if (!byToken && (r.topic() == null || r.topic().isBlank())) {
            throw new IllegalArgumentException("token or topic is required");
        }
        String target = byToken ? "token:" + r.token() : "topic:" + r.topic();
        try {
            String id = fcm.send(r.title(), r.body(), byToken ? r.token() : null, r.topic());
            record(r.title(), r.body(), target, "sent", null);
            return new Dto.SendResult("sent", id);
        } catch (FirebaseMessagingException e) {
            record(r.title(), r.body(), target, "failed", e.getMessage());
            throw new ResponseStatusException(HttpStatus.BAD_GATEWAY, "FCM error: " + e.getMessage());
        }
    }

    // REMINDER_CRON="-" disables the job.
    @Scheduled(cron = "${reminder.cron}", zone = "${reminder.zone}")
    public void dailyReminder() {
        if (!fcm.enabled()) return;
        try {
            send(new Dto.NotificationSend(title, body, null, topic));
        } catch (Exception e) {
            log.warn("Daily reminder failed: {}", e.getMessage());
        }
    }

    private void record(String t, String b, String target, String status, String err) {
        try {
            jdbc.update("INSERT INTO notification_log(title, body, target, status, error) VALUES (?,?,?,?,?)", t, b, target, status, err);
        } catch (Exception e) {
            log.warn("notification_log insert failed: {}", e.getMessage());
        }
    }
}
