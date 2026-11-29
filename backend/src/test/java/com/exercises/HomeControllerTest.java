package com.exercises;

import static org.mockito.Mockito.*;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;
import java.time.LocalDate;
import java.util.List;
import java.util.Map;
import org.junit.jupiter.api.Test;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;

class HomeControllerTest {
    @Test
    void scopesToVerifiedSubjectAndValidatesMeasurements() throws Exception {
        var jdbc = mock(JdbcTemplate.class);
        var auth = mock(SupabaseAuth.class);
        when(auth.resolve("Bearer valid", null, false)).thenReturn("verified-user");
        when(jdbc.queryForList(anyString(), eq("verified-user"), eq(LocalDate.of(2026, 11, 28))))
            .thenReturn(List.of(Map.of("water_ml", 800)));
        var mvc = MockMvcBuilders.standaloneSetup(new HomeController(jdbc, auth))
            .setControllerAdvice(new ApiExceptionHandler()).build();
        mvc.perform(get("/home-daily/2026-11-28").header("Authorization", "Bearer valid"))
            .andExpect(status().isOk()).andExpect(jsonPath("$.water_ml").value(800));
        verify(jdbc).queryForList(anyString(), eq("verified-user"), eq(LocalDate.of(2026, 11, 28)));
        mvc.perform(put("/home-daily/2026-11-28").header("Authorization", "Bearer valid")
            .contentType("application/json").content("{\"heart_rate\":999,\"water_target_ml\":2000,\"workout_target_minutes\":30}"))
            .andExpect(status().isUnprocessableEntity());
        mvc.perform(get("/home-daily/2026-11-28")).andExpect(status().is4xxClientError());
    }
}
