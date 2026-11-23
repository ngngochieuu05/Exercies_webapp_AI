package com.exercises;

import com.exercises.Dto.ChatResponse;
import java.util.List;
import java.util.Map;
import org.springframework.stereotype.Service;

/** Keyword chat + A2UI v0.10 payloads, copied from the FastAPI backend. */
@Service
public class ChatService {
    private static final String CREATE_DASH = """
        {"version": "v0.10", "createSurface": {"surfaceId": "dashboard_surface", "catalogId": "https://a2ui.org/specification/v0_10/standard_catalog.json"}}""";
    private static final String DASH_COMPONENTS = """
        {"version": "v0.10", "updateComponents": {"surfaceId": "dashboard_surface", "components": [
        {"id": "root", "component": "Column", "children": ["header", "stats_card", "divider", "tip_card"], "justify": "start", "align": "stretch"},
        {"id": "header", "component": "Text", "text": "{{dash_title}}", "variant": "h2"},
        {"id": "stats_card", "component": "Card", "child": "stats_content"},
        {"id": "stats_content", "component": "Column", "children": ["stats_title", "calories_text", "time_text"], "justify": "start", "align": "stretch"},
        {"id": "stats_title", "component": "Text", "text": "{{stats_title}}", "variant": "subtitle"},
        {"id": "calories_text", "component": "Text", "text": "{{calories}}", "variant": "body"},
        {"id": "time_text", "component": "Text", "text": "{{time}}", "variant": "body"},
        {"id": "divider", "component": "Divider"},
        {"id": "tip_card", "component": "Card", "child": "tip_content"},
        {"id": "tip_content", "component": "Column", "children": ["tip_title", "tip_text"], "justify": "start", "align": "stretch"},
        {"id": "tip_title", "component": "Text", "text": "{{tip_title}}", "variant": "subtitle"},
        {"id": "tip_text", "component": "Text", "text": "{{tip}}", "variant": "body"}
        ]}}""";
    private static final String CREATE_CHAT = """
        {"version": "v0.10", "createSurface": {"surfaceId": "chat_surface", "catalogId": "https://a2ui.org/specification/v0_10/standard_catalog.json"}}""";
    private static final String EXERCISE_UI = """
        {"version": "v0.10", "updateComponents": {"surfaceId": "chat_surface", "components": [
        {"id": "root", "component": "Card", "child": "exercise_card_content"},
        {"id": "exercise_card_content", "component": "Column", "children": ["ex_title", "ex_desc", "ex_action"], "justify": "start", "align": "stretch"},
        {"id": "ex_title", "component": "Text", "text": "{{ex_title}}", "variant": "subtitle"},
        {"id": "ex_desc", "component": "Text", "text": "{{ex_desc}}", "variant": "body"},
        {"id": "ex_action", "component": "Button", "text": "{{ex_btn}}", "variant": "primary", "action": {"event": {"name": "complete_exercise", "context": {"exerciseId": "push_up"}}}}
        ]}}""";
    private static final String REST_UI = """
        {"version": "v0.10", "updateComponents": {"surfaceId": "chat_surface", "components": [
        {"id": "root", "component": "Card", "child": "rest_card_content"},
        {"id": "rest_card_content", "component": "Column", "children": ["rest_title", "rest_desc"], "justify": "start", "align": "stretch"},
        {"id": "rest_title", "component": "Text", "text": "{{rest_title}}", "variant": "subtitle"},
        {"id": "rest_desc", "component": "Text", "text": "{{rest_desc}}", "variant": "body"}
        ]}}""";

    private static final Map<String, String> VI = Map.ofEntries(
        Map.entry("dash_title", "Thống kê Thể thao Hôm nay"),
        Map.entry("stats_title", "Tiến độ hoạt động"),
        Map.entry("calories", "Lượng calo tiêu thụ: 350 kcal"),
        Map.entry("time", "Thời gian tập luyện: 45 phút"),
        Map.entry("tip_title", "Lời khuyên tập luyện"),
        Map.entry("tip", "Bạn đang thực hiện rất tốt! Hãy duy trì uống ít nhất 2 lít nước mỗi ngày và khởi động kỹ trước khi tập cardio nhé."),
        Map.entry("ex_title", "Bài tập đề xuất: Push-Up (Hít đất)"),
        Map.entry("ex_desc", "Tác động chính vào cơ ngực, vai và cơ tay sau. Thực hiện 3 hiệp, mỗi hiệp 12-15 lần."),
        Map.entry("ex_btn", "Báo cáo hoàn thành"),
        Map.entry("rest_title", "Đề xuất: Ngày Nghỉ Ngơi (Rest Day)"),
        Map.entry("rest_desc", "Hãy tập trung vào việc ngủ đủ giấc, ăn uống giàu protein và uống đủ nước để cơ bắp phục hồi tốt nhất."),
        Map.entry("reply_ex", "Chào bạn! Đây là một bài tập rất phù hợp cho bạn hôm nay: Push-up (Hít đất). Bạn có thể xem chi tiết bài tập và nhấn nút hoàn thành bên dưới để tôi ghi nhận nhé!"),
        Map.entry("reply_rest", "Tôi hiểu rồi. Bạn nên dành hôm nay để nghỉ ngơi (Rest Day) hoặc thực hiện các bài giãn cơ nhẹ nhàng. Tránh nâng tạ nặng nhé!"),
        Map.entry("reply_default", "Chào bạn! Tôi là trợ lý AI Coach. Bạn có thể hỏi tôi về các bài tập, nhờ tôi đề xuất bài tập hôm nay, hoặc báo cáo tình trạng thể lực để nhận lời khuyên nhé!"));
    private static final Map<String, String> EN = Map.ofEntries(
        Map.entry("dash_title", "Today's Fitness Stats"),
        Map.entry("stats_title", "Activity progress"),
        Map.entry("calories", "Calories burned: 350 kcal"),
        Map.entry("time", "Workout time: 45 minutes"),
        Map.entry("tip_title", "Training tip"),
        Map.entry("tip", "You're doing great! Keep drinking at least 2 liters of water a day and warm up well before cardio."),
        Map.entry("ex_title", "Suggested exercise: Push-Up"),
        Map.entry("ex_desc", "Mainly works the chest, shoulders and triceps. Do 3 sets of 12-15 reps."),
        Map.entry("ex_btn", "Report completion"),
        Map.entry("rest_title", "Suggestion: Rest Day"),
        Map.entry("rest_desc", "Focus on getting enough sleep, eating protein-rich food and drinking plenty of water so your muscles recover best."),
        Map.entry("reply_ex", "Hi! Here is a great exercise for you today: Push-up. You can see the details and tap the complete button below so I can record it!"),
        Map.entry("reply_rest", "Understood. You should spend today resting (Rest Day) or doing light stretching. Avoid heavy lifting!"),
        Map.entry("reply_default", "Hi! I'm your AI Coach. You can ask me about exercises, ask me to suggest today's workout, or tell me how you feel to get advice!"));

    private static final List<String> EX_KEYS = List.of("bài tập", "gợi ý", "tập", "exercise", "workout", "suggest", "train");
    private static final List<String> REST_KEYS = List.of("mệt", "đau", "mỏi", "tired", "sore", "pain", "rest", "fatigue", "exhaust");

    /** Unknown or missing lang falls back to Vietnamese. */
    private static String tr(String lang, String json) {
        Map<String, String> m = "en".equalsIgnoreCase(lang == null ? null : lang.trim()) ? EN : VI;
        for (var e : m.entrySet()) json = json.replace("{{" + e.getKey() + "}}", e.getValue());
        return json;
    }

    private static boolean has(String msg, List<String> keys) { return keys.stream().anyMatch(msg::contains); }

    public List<String> dashboard() { return dashboard(null); }

    public List<String> dashboard(String lang) {
        return List.of(CREATE_DASH, tr(lang, DASH_COMPONENTS));
    }

    public ChatResponse chat(String message) { return chat(message, null); }

    public ChatResponse chat(String message, String lang) {
        String msg = message.toLowerCase();
        if (has(msg, EX_KEYS)) return new ChatResponse(tr(lang, "{{reply_ex}}"), List.of(CREATE_CHAT, tr(lang, EXERCISE_UI)));
        if (has(msg, REST_KEYS)) return new ChatResponse(tr(lang, "{{reply_rest}}"), List.of(CREATE_CHAT, tr(lang, REST_UI)));
        return new ChatResponse(tr(lang, "{{reply_default}}"), null);
    }
}
