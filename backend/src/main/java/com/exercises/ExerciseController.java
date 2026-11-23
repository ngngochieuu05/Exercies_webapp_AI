package com.exercises;

import jakarta.validation.Valid;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import org.springframework.http.HttpStatus;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

@RestController
@Validated
public class ExerciseController {
    private final ExerciseRepository repo;
    private final ChatService chat;

    public ExerciseController(ExerciseRepository repo, ChatService chat) {
        this.repo = repo;
        this.chat = chat;
    }

    @GetMapping("/exercises")
    public Dto.Page list(@RequestParam(defaultValue = "1") @Min(1) int page,
                         @RequestParam(defaultValue = "20") @Min(1) @Max(100) int limit,
                         @RequestParam(required = false) String category,
                         @RequestParam(name = "body_part", required = false) String bodyPart,
                         @RequestParam(required = false) String equipment,
                         @RequestParam(required = false) String target,
                         @RequestParam(name = "muscle_group", required = false) String muscleGroup) {
        Map<String, String> f = new LinkedHashMap<>();
        f.put("category", category);
        f.put("body_part", bodyPart);
        f.put("equipment", equipment);
        f.put("target", target);
        f.put("muscle_group", muscleGroup);
        return repo.page(page, limit, f);
    }

    @GetMapping("/exercises/random")
    public Map<String, Object> random() {
        return repo.random().orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "No exercises found"));
    }

    @GetMapping("/exercises/{id}")
    public Map<String, Object> get(@PathVariable String id) {
        return repo.find(id).orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Exercise not found"));
    }

    @GetMapping("/exercises/{id}/rules")
    public Object rule(@PathVariable String id) {
        return repo.rule(id).orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Rule not found"));
    }

    @GetMapping("/pose-rules")
    public Map<String, Object> poseRules() { return Map.of("version", 1, "rules", repo.rules()); }

    @GetMapping("/categories")
    public List<String> categories() { return repo.distinct("category"); }

    @GetMapping("/body-parts")
    public List<String> bodyParts() { return repo.distinct("body_part"); }

    @GetMapping("/equipment")
    public List<String> equipment() { return repo.distinct("equipment"); }

    @GetMapping("/notifications")
    public List<Map<String, Object>> notifications(@RequestParam(defaultValue = "50") @Min(1) @Max(200) int limit) {
        return repo.notifications(limit);
    }

    @GetMapping("/a2ui/dashboard")
    public List<String> dashboard(@RequestParam(required = false) String lang) { return chat.dashboard(lang); }

    /** /a2ui/chat is the old FastAPI path, kept for compatibility. */
    @PostMapping({"/chat", "/a2ui/chat"})
    public Dto.ChatResponse chat(@Valid @RequestBody Dto.ChatRequest req) {
        return chat.chat(req.message(), req.lang());
    }
}
