package com.exercises;

import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

import java.util.List;
import java.util.Map;
import org.junit.jupiter.api.Test;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;

class AuthControllerTest {
    @Test
    void migratedAccountMustChangePasswordAndRotatesSession() throws Exception {
        var jdbc=mock(JdbcTemplate.class);
        var auth=mock(AppAuth.class);
        String hash=new BCryptPasswordEncoder().encode("old-password");
        when(jdbc.queryForList(anyString(),eq("person@example.com")))
            .thenReturn(List.of(Map.of("id","old-user-id","password_hash",hash,"reset_required",true)));
        when(auth.resolveForPasswordChange("Bearer temporary")).thenReturn("old-user-id");
        when(jdbc.queryForMap(anyString(),eq("old-user-id")))
            .thenReturn(Map.of("email","person@example.com","password_hash",hash));
        var mvc=MockMvcBuilders.standaloneSetup(new AuthController(jdbc,auth))
            .setControllerAdvice(new ApiExceptionHandler()).build();
        mvc.perform(post("/auth/signin").contentType("application/json")
            .content("{\"email\":\"person@example.com\",\"password\":\"old-password\"}"))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.user_id").value("old-user-id"))
            .andExpect(jsonPath("$.reset_required").value(true))
            .andExpect(jsonPath("$.access_token").isNotEmpty());
        mvc.perform(post("/auth/change-password").header("Authorization","Bearer temporary")
            .contentType("application/json")
            .content("{\"currentPassword\":\"old-password\",\"newPassword\":\"new-password\"}"))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.reset_required").value(false))
            .andExpect(jsonPath("$.access_token").isNotEmpty());
        verify(jdbc).update(contains("reset_required=FALSE"),any(),eq("old-user-id"));
        verify(jdbc).update(contains("DELETE FROM app_sessions"),eq("old-user-id"));
    }
}
