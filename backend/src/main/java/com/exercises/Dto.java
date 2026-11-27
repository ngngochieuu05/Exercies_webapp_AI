package com.exercises;

import com.fasterxml.jackson.annotation.JsonInclude;
import com.fasterxml.jackson.annotation.JsonProperty;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import java.util.List;
import java.util.Map;

public final class Dto {
    private Dto() {}

    public record ChatRequest(@NotBlank String message, String lang) {}

    /** a2ui_messages is null when there is no UI (same as the FastAPI version). */
    public record ChatResponse(String reply, @JsonProperty("a2ui_messages") List<String> a2uiMessages) {}

    public record Page(List<Map<String, Object>> data, long total, int page, int limit, long totalPages) {}

    public record DeviceRegister(@JsonProperty("fcm_token") @NotBlank String fcmToken,
                                 @NotBlank String platform,
                                 @JsonProperty("user_id") String userId) {}

    public record WorkoutCreate(@JsonProperty("user_id") String userId,
                                @JsonProperty("exercise_id") @NotBlank String exerciseId,
                                @Min(0) int reps, @Min(0) int sets,
                                @JsonProperty("duration_sec") @Min(0) int durationSec) {}

    /** user_id is only used in guest mode; with a Bearer token the token's sub wins. */
    public record ProfileUpsert(@JsonProperty("user_id") String userId,
                                @JsonProperty("display_name") String displayName,
                                String gender,
                                @JsonProperty("birth_year") Integer birthYear,
                                @JsonProperty("height_cm") Double heightCm,
                                @JsonProperty("weight_kg") Double weightKg,
                                String goal,
                                @JsonProperty("notifications_enabled") Boolean notificationsEnabled) {}

    public record NotificationSend(@NotBlank String title, @NotBlank String body, String token, String topic) {}

    @JsonInclude(JsonInclude.Include.NON_NULL)
    public record SendResult(String status, @JsonProperty("message_id") String messageId) {}
}
