package com.exercises;

import jakarta.validation.Valid;
import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import java.security.SecureRandom;
import java.time.LocalDateTime;
import java.util.Base64;
import java.util.Locale;
import java.util.Map;
import java.util.UUID;
import org.springframework.dao.DuplicateKeyException;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

@RestController
@RequestMapping("/auth")
public class AuthController {
    private final JdbcTemplate jdbc;
    private final AppAuth auth;
    private final BCryptPasswordEncoder passwords = new BCryptPasswordEncoder(12);
    private final SecureRandom random = new SecureRandom();

    public AuthController(JdbcTemplate jdbc, AppAuth auth) {
        this.jdbc = jdbc;
        this.auth = auth;
    }

    public record Credentials(@NotBlank @Email String email,
                              @NotBlank @Size(min = 8, max = 72) String password,
                              String name) {}
    public record ChangePassword(@NotBlank String currentPassword,
                                 @NotBlank @Size(min = 8, max = 72) String newPassword) {}
    public record AuthResult(String user_id, String email, String access_token,
                             boolean reset_required) {}

    @PostMapping("/signup")
    @Transactional
    public AuthResult signUp(@Valid @RequestBody Credentials request) {
        String email = request.email().trim().toLowerCase(Locale.ROOT);
        String id = UUID.randomUUID().toString();
        try {
            jdbc.update("INSERT INTO app_users(id,email,password_hash,display_name) VALUES (?,?,?,?)",
                    id, email, passwords.encode(request.password()), request.name());
        } catch (DuplicateKeyException e) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "Email already registered");
        }
        return issue(id, email, false);
    }

    @PostMapping("/signin")
    @Transactional
    public AuthResult signIn(@Valid @RequestBody Credentials request) {
        String email = request.email().trim().toLowerCase(Locale.ROOT);
        var rows = jdbc.queryForList("SELECT id,password_hash,reset_required FROM app_users WHERE email=?", email);
        if (rows.isEmpty()) throw new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Invalid credentials");
        Map<String, Object> row = rows.get(0);
        String hash = (String) row.get("password_hash");
        if (hash == null || !passwords.matches(request.password(), hash))
            throw new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Invalid credentials");
        return issue((String) row.get("id"), email, Boolean.TRUE.equals(row.get("reset_required")));
    }

    @GetMapping("/me")
    public Map<String, Object> me(@RequestHeader("Authorization") String authorization) {
        String id = auth.resolveForPasswordChange(authorization);
        return jdbc.queryForMap("SELECT id AS user_id,email,display_name,reset_required FROM app_users WHERE id=?", id);
    }

    @PostMapping("/change-password")
    @Transactional
    public AuthResult changePassword(@RequestHeader("Authorization") String authorization,
                                     @Valid @RequestBody ChangePassword request) {
        String id = auth.resolveForPasswordChange(authorization);
        var account = jdbc.queryForMap("SELECT email,password_hash FROM app_users WHERE id=?", id);
        String old = (String) account.get("password_hash");
        if (old == null || !passwords.matches(request.currentPassword(), old))
            throw new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Invalid current password");
        jdbc.update("UPDATE app_users SET password_hash=?,reset_required=0 WHERE id=?",
                passwords.encode(request.newPassword()), id);
        jdbc.update("DELETE FROM app_sessions WHERE user_id=?", id);
        return issue(id, (String) account.get("email"), false);
    }

    @PostMapping("/signout")
    public Map<String, String> signOut(@RequestHeader("Authorization") String authorization) {
        auth.revoke(authorization);
        return Map.of("status", "signed_out");
    }

    private AuthResult issue(String id, String email, boolean resetRequired) {
        byte[] bytes = new byte[32];
        random.nextBytes(bytes);
        String token = Base64.getUrlEncoder().withoutPadding().encodeToString(bytes);
        jdbc.update("INSERT INTO app_sessions(token_hash,user_id,expires_at) "
                + "VALUES (?,?,DATEADD(day,30,SYSUTCDATETIME()))", AppAuth.hash(token), id);
        return new AuthResult(id, email, token, resetRequired);
    }
}
