package com.exercises;

import com.nimbusds.jose.JWSAlgorithm;
import com.nimbusds.jose.jwk.source.ImmutableSecret;
import com.nimbusds.jose.jwk.source.JWKSourceBuilder;
import com.nimbusds.jose.proc.JWSKeySelector;
import com.nimbusds.jose.proc.JWSVerificationKeySelector;
import com.nimbusds.jose.proc.SecurityContext;
import com.nimbusds.jwt.proc.DefaultJWTClaimsVerifier;
import com.nimbusds.jwt.proc.DefaultJWTProcessor;
import java.net.URL;
import java.nio.charset.StandardCharsets;
import java.util.List;
import java.util.Set;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Component;
import org.springframework.web.server.ResponseStatusException;

/**
 * Resolves the effective user id: from a verified Supabase access token (sub claim) when an
 * Authorization header is present, otherwise only guest ids ("guest-..." or legacy "local") are trusted.
 */
@Component
public class SupabaseAuth {
    private final DefaultJWTProcessor<SecurityContext> processor; // null = verification not configured

    public SupabaseAuth(@Value("${supabase.url:}") String url, @Value("${supabase.jwt-secret:}") String secret) {
        JWSKeySelector<SecurityContext> jwks = null, hs = null;
        try {
            if (url != null && !url.isBlank()) {
                var src = JWKSourceBuilder.<SecurityContext>create(
                        new URL(url.replaceAll("/+$", "") + "/auth/v1/.well-known/jwks.json")).build();
                jwks = new JWSVerificationKeySelector<>(Set.of(JWSAlgorithm.ES256, JWSAlgorithm.RS256), src);
            }
        } catch (java.net.MalformedURLException e) {
            throw new IllegalStateException("Invalid SUPABASE_URL", e);
        }
        if (secret != null && !secret.isBlank())
            hs = new JWSVerificationKeySelector<>(JWSAlgorithm.HS256,
                    new ImmutableSecret<>(secret.getBytes(StandardCharsets.UTF_8)));
        if (jwks == null && hs == null) { processor = null; return; }
        final JWSKeySelector<SecurityContext> asym = jwks, sym = hs;
        processor = new DefaultJWTProcessor<>();
        processor.setJWSKeySelector((header, ctx) -> {
            JWSKeySelector<SecurityContext> s = JWSAlgorithm.HS256.equals(header.getAlgorithm()) ? sym : asym;
            return s == null ? List.of() : s.selectJWSKeys(header, ctx);
        });
        processor.setJWTClaimsSetVerifier(new DefaultJWTClaimsVerifier<>("authenticated", null, Set.of("sub", "exp")));
    }

    static boolean isGuest(String userId) {
        return userId != null && (userId.startsWith("guest-") || userId.equals("local"));
    }

    /** @param optional when true and there is neither a token nor a user id, returns null (anonymous). */
    public String resolve(String authorization, String clientUserId, boolean optional) {
        if (authorization == null || authorization.isBlank()) {
            if (optional && clientUserId == null) return null;
            if (isGuest(clientUserId)) return clientUserId;
            throw new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Sign in required (Bearer token) for non-guest user_id");
        }
        if (!authorization.regionMatches(true, 0, "Bearer ", 0, 7))
            throw new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Authorization must be a Bearer token");
        if (processor == null)
            throw new ResponseStatusException(HttpStatus.SERVICE_UNAVAILABLE,
                    "Token verification not configured: set SUPABASE_URL or SUPABASE_JWT_SECRET on the backend");
        try {
            return processor.process(authorization.substring(7).trim(), null).getSubject();
        } catch (com.nimbusds.jose.KeySourceException e) { // JWKS endpoint unreachable
            throw new ResponseStatusException(HttpStatus.SERVICE_UNAVAILABLE, "Cannot fetch Supabase signing keys");
        } catch (Exception e) { // parse/signature/expiry/audience errors; never log the token
            throw new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Invalid or expired token");
        }
    }
}
