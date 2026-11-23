package com.exercises;

import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.*;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

@Repository
public class ExerciseRepository {
    private static final List<String> LANGS = List.of("en", "es", "it", "tr", "ru", "zh", "vi");
    private static final String COLS = "id, name, category, body_part, equipment, muscle_group, target, "
            + "secondary_muscles::text AS secondary_muscles, instructions::text AS instructions, image, gif_url, created_at";

    private final JdbcTemplate jdbc;
    private final ObjectMapper json;

    public ExerciseRepository(JdbcTemplate jdbc, ObjectMapper json) {
        this.jdbc = jdbc;
        this.json = json;
    }

    /** filters: column -> value; column names come from a fixed list in the controller, values are bound. */
    public Dto.Page page(int page, int limit, Map<String, String> filters) {
        StringBuilder where = new StringBuilder();
        List<Object> args = new ArrayList<>();
        filters.forEach((col, val) -> {
            if (val != null && !val.isEmpty()) {
                where.append(where.length() == 0 ? " WHERE " : " AND ").append(col).append(" ILIKE ?");
                args.add("%" + val + "%");
            }
        });
        Long total = jdbc.queryForObject("SELECT count(*) FROM exercises" + where, Long.class, args.toArray());
        long t = total == null ? 0 : total;
        args.add(limit);
        args.add((long) (page - 1) * limit);
        List<Map<String, Object>> data = jdbc.query(
                "SELECT " + COLS + " FROM exercises" + where + " ORDER BY id LIMIT ? OFFSET ?", this::map, args.toArray());
        return new Dto.Page(data, t, page, limit, totalPages(t, limit));
    }

    public static long totalPages(long total, int limit) {
        return (total + limit - 1) / limit;
    }

    public Optional<Map<String, Object>> find(String id) {
        return jdbc.query("SELECT " + COLS + " FROM exercises WHERE id = ?", this::map, id).stream().findFirst();
    }

    public Optional<Object> rule(String id) {
        return jdbc.query("SELECT rule::text FROM exercise_rules WHERE exercise_id = ?",
                (rs, i) -> parse(rs.getString(1), new TypeReference<Object>() {}, null), id).stream().findFirst();
    }

    public List<Object> rules() {
        return jdbc.query("SELECT rule::text FROM exercise_rules ORDER BY exercise_id",
                (rs, i) -> parse(rs.getString(1), new TypeReference<Object>() {}, null));
    }

    public Optional<Map<String, Object>> random() {
        return jdbc.query("SELECT " + COLS + " FROM exercises ORDER BY random() LIMIT 1", this::map).stream().findFirst();
    }

    public List<Map<String, Object>> notifications(int limit) {
        return jdbc.query("SELECT id::text AS id, title, body, target, status, sent_at FROM notification_log "
                + "ORDER BY sent_at DESC LIMIT ?", (rs, i) -> {
            Map<String, Object> m = new LinkedHashMap<>();
            for (String c : List.of("id", "title", "body", "target", "status")) m.put(c, rs.getString(c));
            var ts = rs.getTimestamp("sent_at");
            m.put("sent_at", ts == null ? null : ts.toInstant().toString());
            return m;
        }, limit);
    }

    public List<String> distinct(String column) { // column is a constant from the controller
        return jdbc.queryForList("SELECT DISTINCT " + column + " FROM exercises WHERE " + column
                + " IS NOT NULL AND " + column + " <> '' ORDER BY " + column, String.class);
    }

    private Map<String, Object> map(ResultSet rs, int i) throws SQLException {
        Map<String, Object> m = new LinkedHashMap<>();
        for (String c : List.of("id", "name", "category", "body_part", "equipment")) m.put(c, rs.getString(c));
        Map<String, Object> raw = parse(rs.getString("instructions"), new TypeReference<Map<String, Object>>() {}, Map.of());
        Map<String, Object> ins = new LinkedHashMap<>();
        LANGS.forEach(l -> ins.put(l, raw.get(l)));
        m.put("instructions", ins);
        m.put("muscle_group", rs.getString("muscle_group"));
        m.put("secondary_muscles", parse(rs.getString("secondary_muscles"), new TypeReference<List<Object>>() {}, List.of()));
        m.put("target", rs.getString("target"));
        m.put("image", rs.getString("image"));
        m.put("gif_url", rs.getString("gif_url"));
        var ts = rs.getTimestamp("created_at");
        m.put("created_at", ts == null ? null : ts.toInstant().toString());
        return m;
    }

    private <T> T parse(String s, TypeReference<T> type, T fallback) {
        if (s == null) return fallback;
        try {
            T v = json.readValue(s, type);
            return v == null ? fallback : v;
        } catch (Exception e) {
            return fallback;
        }
    }
}
