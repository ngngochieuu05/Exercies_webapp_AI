package com.exercises;

import static org.junit.jupiter.api.Assertions.*;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

import org.junit.jupiter.api.Test;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;

/** No DB or Spring context needed: standalone MockMvc with a null repository (chat/dashboard never touch it). */
class ApiTest {
    private final ChatService chat = new ChatService();
    private final MockMvc mvc = MockMvcBuilders
            .standaloneSetup(new ExerciseController(null, chat))
            .setControllerAdvice(new ApiExceptionHandler()).build();

    @Test
    void chatKeywords() {
        assertEquals(2, chat.chat("Gợi ý bài tập").a2uiMessages().size());
        assertTrue(chat.chat("tôi bị MỆT").reply().contains("Rest Day"));
        assertNull(chat.chat("xin chào").a2uiMessages());
    }

    @Test
    void chatLanguages() throws Exception {
        assertTrue(chat.chat("tired", "en").reply().contains("Rest Day"));
        assertTrue(chat.chat("tired", "en").a2uiMessages().get(1).contains("Suggestion: Rest Day"));
        assertTrue(chat.chat("sore and pain").a2uiMessages().get(1).contains("Ngày Nghỉ Ngơi"));
        assertTrue(chat.chat("Gợi ý bài tập", "en").a2uiMessages().get(1).contains("Report completion"));
        assertTrue(chat.chat("workout", "vi").a2uiMessages().get(1).contains("Báo cáo hoàn thành"));
        assertTrue(chat.chat("workout", "fr").a2uiMessages().get(1).contains("Báo cáo hoàn thành"));
        assertTrue(chat.chat("workout", null).reply().startsWith("Chào bạn"));
        assertTrue(chat.chat("hello", "en").reply().startsWith("Hi!"));
        assertTrue(chat.dashboard("en").get(1).contains("Training tip"));
        assertTrue(chat.dashboard("xx").get(1).contains("Lời khuyên tập luyện"));
        var om = new com.fasterxml.jackson.databind.ObjectMapper();
        for (String s : chat.dashboard("en")) assertDoesNotThrow(() -> om.readTree(s));
        for (String s : chat.chat("rest", "en").a2uiMessages()) assertDoesNotThrow(() -> om.readTree(s));
        mvc.perform(post("/chat").contentType("application/json").content("{\"message\":\"exercise\",\"lang\":\"en\"}"))
                .andExpect(jsonPath("$.reply").value(org.hamcrest.Matchers.startsWith("Hi!")));
        mvc.perform(post("/chat").contentType("application/json").content("{\"message\":\"exercise\"}"))
                .andExpect(jsonPath("$.reply").value(org.hamcrest.Matchers.startsWith("Chào bạn")));
        mvc.perform(get("/a2ui/dashboard").param("lang", "en")).andExpect(jsonPath("$[1]").value(org.hamcrest.Matchers.containsString("Activity progress")));
        mvc.perform(get("/a2ui/dashboard")).andExpect(jsonPath("$[1]").value(org.hamcrest.Matchers.containsString("Tiến độ hoạt động")));
    }

    @Test
    void totalPages() {
        assertEquals(0, ExerciseRepository.totalPages(0, 20));
        assertEquals(1, ExerciseRepository.totalPages(20, 20));
        assertEquals(2, ExerciseRepository.totalPages(21, 20));
    }

    @Test
    void chatEndpoint() throws Exception {
        mvc.perform(post("/chat").contentType("application/json").content("{\"message\":\"hello\"}"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.reply").exists())
                .andExpect(jsonPath("$.a2ui_messages").isEmpty());
        mvc.perform(post("/a2ui/chat").contentType("application/json").content("{\"message\":\"exercise\"}"))
                .andExpect(jsonPath("$.a2ui_messages.length()").value(2));
    }

    @Test
    void chatValidation() throws Exception {
        mvc.perform(post("/chat").contentType("application/json").content("{}"))
                .andExpect(status().isUnprocessableEntity())
                .andExpect(jsonPath("$.detail").exists());
    }

    @Test
    void dashboardIsValidJsonList() throws Exception {
        mvc.perform(get("/a2ui/dashboard")).andExpect(status().isOk())
                .andExpect(jsonPath("$.length()").value(2));
        var om = new com.fasterxml.jackson.databind.ObjectMapper();
        for (String s : chat.dashboard()) assertDoesNotThrow(() -> om.readTree(s));
    }

    @Test
    void notificationsEndpoint() throws Exception {
        var repo = new ExerciseRepository(null, null) {
            @Override public java.util.List<java.util.Map<String, Object>> notifications(int limit) {
                var all = java.util.List.of(
                        java.util.Map.<String, Object>of("id", "2", "title", "t2", "body", "b", "target", "topic:x", "status", "sent", "sent_at", "2026-01-02T00:00:00Z"),
                        java.util.Map.<String, Object>of("id", "1", "title", "t1", "body", "b", "target", "topic:x", "status", "failed", "sent_at", "2026-01-01T00:00:00Z"));
                return all.subList(0, Math.min(limit, all.size()));
            }
        };
        // standalone MockMvc has no AOP, so apply @Validated's method validation by hand like the real app does
        var pf = new org.springframework.aop.framework.ProxyFactory(new ExerciseController(repo, chat));
        pf.setProxyTargetClass(true);
        pf.addAdvice(new org.springframework.validation.beanvalidation.MethodValidationInterceptor());
        var m = MockMvcBuilders.standaloneSetup(pf.getProxy())
                .setControllerAdvice(new ApiExceptionHandler()).build();
        m.perform(get("/notifications")).andExpect(status().isOk())
                .andExpect(jsonPath("$.length()").value(2))
                .andExpect(jsonPath("$[0].id").value("2"))
                .andExpect(jsonPath("$[0].sent_at").value("2026-01-02T00:00:00Z"))
                .andExpect(jsonPath("$[0].error").doesNotExist());
        m.perform(get("/notifications").param("limit", "1")).andExpect(jsonPath("$.length()").value(1));
        for (String bad : new String[] {"0", "201", "abc"})
            m.perform(get("/notifications").param("limit", bad)).andExpect(status().isUnprocessableEntity());
    }

    @Test
    void ruleEndpoints() throws Exception {
        var repo = new ExerciseRepository(null, null) {
            @Override public java.util.Optional<Object> rule(String id) {
                return "1".equals(id) ? java.util.Optional.of(java.util.Map.of("exercise_id", "1")) : java.util.Optional.empty();
            }
            @Override public java.util.List<Object> rules() { return java.util.List.of(java.util.Map.of("exercise_id", "1")); }
        };
        var m = MockMvcBuilders.standaloneSetup(new ExerciseController(repo, chat))
                .setControllerAdvice(new ApiExceptionHandler()).build();
        m.perform(get("/exercises/1/rules")).andExpect(status().isOk()).andExpect(jsonPath("$.exercise_id").value("1"));
        m.perform(get("/exercises/2/rules")).andExpect(status().isNotFound());
        m.perform(get("/pose-rules")).andExpect(jsonPath("$.rules.length()").value(1));
    }

    @Test
    void profileValidation() throws Exception {
        var m = MockMvcBuilders.standaloneSetup(new DeviceWorkoutController(null, null, new SupabaseAuth("", "")))
                .setControllerAdvice(new ApiExceptionHandler()).build();
        m.perform(put("/profile").contentType("application/json").content("{}"))
                .andExpect(status().isUnauthorized());
        m.perform(put("/profile").contentType("application/json").content("{\"user_id\":\"guest-u\",\"height_cm\":10}"))
                .andExpect(status().isUnprocessableEntity());
    }

    private static final String SECRET = "test-secret-test-secret-test-secret-0123456789";

    private static String hs256(String sub, String aud, long expInSec) throws Exception {
        var claims = new com.nimbusds.jwt.JWTClaimsSet.Builder().subject(sub).audience(aud)
                .expirationTime(new java.util.Date(System.currentTimeMillis() + expInSec * 1000)).build();
        var jwt = new com.nimbusds.jwt.SignedJWT(new com.nimbusds.jose.JWSHeader(com.nimbusds.jose.JWSAlgorithm.HS256), claims);
        jwt.sign(new com.nimbusds.jose.crypto.MACSigner(SECRET.getBytes(java.nio.charset.StandardCharsets.UTF_8)));
        return "Bearer " + jwt.serialize();
    }

    @Test
    void userIdFromTokenOrGuest() throws Exception {
        // fake JDBC: echo the user_id the controller queried with
        var jdbc = new org.springframework.jdbc.core.JdbcTemplate() {
            @Override public java.util.List<java.util.Map<String, Object>> queryForList(String sql, Object... args) {
                return java.util.List.of(java.util.Map.of("user_id", args[0]));
            }
        };
        var m = MockMvcBuilders.standaloneSetup(new DeviceWorkoutController(jdbc, null, new SupabaseAuth("", SECRET)))
                .setControllerAdvice(new ApiExceptionHandler()).build();
        m.perform(get("/workouts").param("user_id", "guest-123")).andExpect(status().isOk())
                .andExpect(jsonPath("$[0].user_id").value("guest-123"));
        m.perform(get("/profile").param("user_id", "local")).andExpect(status().isOk());
        m.perform(get("/workouts").param("user_id", "someone-else")).andExpect(status().isUnauthorized());
        m.perform(get("/workouts")).andExpect(status().isUnauthorized());
        m.perform(get("/workouts").param("user_id", "guest-1").header("Authorization", "Bearer garbage"))
                .andExpect(status().isUnauthorized());
        m.perform(get("/workouts").header("Authorization", hs256("u-1", "authenticated", -60)))
                .andExpect(status().isUnauthorized()); // expired
        m.perform(get("/workouts").header("Authorization", hs256("u-1", "anon", 300)))
                .andExpect(status().isUnauthorized()); // wrong audience
        m.perform(get("/workouts").param("user_id", "guest-x").header("Authorization", hs256("u-1", "authenticated", 300)))
                .andExpect(status().isOk()).andExpect(jsonPath("$[0].user_id").value("u-1"));
        m.perform(get("/profile").header("Authorization", hs256("u-2", "authenticated", 300)))
                .andExpect(jsonPath("$.user_id").value("u-2"));
        m.perform(put("/profile").contentType("application/json").content("{\"user_id\":\"bob\"}"))
                .andExpect(status().isUnauthorized());
        m.perform(post("/devices/register").contentType("application/json").content("{\"fcm_token\":\"t\",\"platform\":\"android\",\"user_id\":\"bob\"}"))
                .andExpect(status().isUnauthorized());

        var unconfigured = MockMvcBuilders.standaloneSetup(new DeviceWorkoutController(jdbc, null, new SupabaseAuth("", "")))
                .setControllerAdvice(new ApiExceptionHandler()).build();
        unconfigured.perform(get("/workouts").header("Authorization", hs256("u-1", "authenticated", 300)))
                .andExpect(status().isServiceUnavailable());
        unconfigured.perform(get("/workouts").param("user_id", "guest-1")).andExpect(status().isOk());
    }
}
