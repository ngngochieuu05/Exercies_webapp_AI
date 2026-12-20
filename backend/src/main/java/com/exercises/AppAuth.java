package com.exercises;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.util.HexFormat;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Component;
import org.springframework.web.server.ResponseStatusException;

/** Looks up opaque bearer sessions stored as SHA-256 hashes in PostgreSQL. */
@Component
public class AppAuth {
    private final JdbcTemplate jdbc;

    public AppAuth(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    static boolean isGuest(String userId) {
        return userId != null && (userId.equals("local") || userId.matches("guest-[0-9a-f]{16}"));
    }

    static String hash(String token) {
        try {
            return HexFormat.of().formatHex(MessageDigest.getInstance("SHA-256")
                    .digest(token.getBytes(StandardCharsets.UTF_8)));
        } catch (NoSuchAlgorithmException e) {
            throw new IllegalStateException(e);
        }
    }

    /** A caller-supplied id is accepted only for local guest sessions. */
    public String resolve(String authorization, String clientUserId, boolean optional) {
        return resolveSession(authorization, clientUserId, optional, false);
    }

    public String resolveForPasswordChange(String authorization) {
        return resolveSession(authorization, null, false, true);
    }

    private String resolveSession(String authorization, String clientUserId, boolean optional, boolean allowReset) {
        if (authorization == null || authorization.isBlank()) {
            if (optional && clientUserId == null) return null;
            if (isGuest(clientUserId)) return clientUserId;
            throw new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Sign in required");
        }
        if (!authorization.regionMatches(true, 0, "Bearer ", 0, 7))
            throw new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Authorization must be a Bearer token");
        String token = authorization.substring(7).trim();
        if (token.isEmpty()) throw new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Missing token");
        var users = jdbc.queryForList(
                "SELECT s.user_id FROM app_sessions s JOIN app_users u ON u.id=s.user_id "
                + "WHERE s.token_hash=? AND s.expires_at>(NOW() AT TIME ZONE 'UTC')"
                + (allowReset ? "" : " AND u.reset_required=FALSE"),
                String.class, hash(token));
        if (users.isEmpty()) throw new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Invalid or expired token");
        return users.get(0);
    }

    public void revoke(String authorization) {
        if (authorization != null && authorization.regionMatches(true, 0, "Bearer ", 0, 7))
            jdbc.update("DELETE FROM app_sessions WHERE token_hash=?", hash(authorization.substring(7).trim()));
    }
}
