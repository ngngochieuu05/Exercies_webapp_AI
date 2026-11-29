package com.exercises;

import com.google.auth.oauth2.GoogleCredentials;
import com.google.firebase.FirebaseApp;
import com.google.firebase.FirebaseOptions;
import com.google.firebase.messaging.FirebaseMessaging;
import com.google.firebase.messaging.FirebaseMessagingException;
import com.google.firebase.messaging.Message;
import com.google.firebase.messaging.Notification;
import java.io.FileInputStream;
import java.io.InputStream;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.web.server.ResponseStatusException;

@Service
public class FirebaseService {
    private static final Logger log = LoggerFactory.getLogger(FirebaseService.class);
    private FirebaseMessaging messaging;

    public FirebaseService(@Value("${firebase.credentials-path:}") String path) {
        if (path == null || path.isBlank()) {
            log.warn("FIREBASE_CREDENTIALS_PATH not set: push endpoints return 503");
            return;
        }
        try (InputStream in = new FileInputStream(path)) {
            FirebaseApp app = FirebaseApp.initializeApp(
                    FirebaseOptions.builder().setCredentials(GoogleCredentials.fromStream(in)).build());
            messaging = FirebaseMessaging.getInstance(app);
        } catch (Exception e) {
            log.warn("Firebase init failed ({}): push endpoints return 503", e.getMessage());
        }
    }

    public boolean enabled() { return messaging != null; }

    /** Sends to a device token or, when token is null, to a topic. Returns the FCM message id. */
    public String send(String title, String body, String token, String topic) throws FirebaseMessagingException {
        if (messaging == null) {
            throw new ResponseStatusException(HttpStatus.SERVICE_UNAVAILABLE, "Firebase is not configured (set FIREBASE_CREDENTIALS_PATH)");
        }
        Message.Builder b = Message.builder().setNotification(Notification.builder().setTitle(title).setBody(body).build());
        if (token != null && !token.isBlank()) b.setToken(token); else b.setTopic(topic);
        return messaging.send(b.build());
    }
    public String sendSleep(String title, String body, String token, boolean vibrate) throws FirebaseMessagingException {
        if (messaging == null) throw new IllegalStateException("Firebase not configured");
        return messaging.send(Message.builder().setToken(token)
            .setNotification(Notification.builder().setTitle(title).setBody(body).build())
            .putData("type", "sleep").putData("vibrate", Boolean.toString(vibrate))
            .setAndroidConfig(com.google.firebase.messaging.AndroidConfig.builder()
                .setPriority(com.google.firebase.messaging.AndroidConfig.Priority.HIGH)
                .setTtl(300000)
                .setNotification(com.google.firebase.messaging.AndroidNotification.builder()
                    .setChannelId(vibrate ? "sleep_reminder" : "sleep_reminder_quiet").build()).build())
            .build());
    }
}
