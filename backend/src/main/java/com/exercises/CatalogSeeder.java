package com.exercises;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import java.nio.file.Path;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.CommandLineRunner;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Component;

/** Explicit, repeatable import of bundled public catalog data into PostgreSQL. */
@Component
@ConditionalOnProperty(name="seed.enabled",havingValue="true")
public class CatalogSeeder implements CommandLineRunner {
    private final JdbcTemplate jdbc;
    private final ObjectMapper json;
    private final Path dir;
    public CatalogSeeder(JdbcTemplate jdbc,ObjectMapper json,@Value("${seed.data-dir}") String dir) {
        this.jdbc=jdbc; this.json=json; this.dir=Path.of(dir);
    }
    @Override public void run(String... args) throws Exception {
        int exercises=0, rules=0, foods=0;
        for(JsonNode e:json.readTree(dir.resolve("exercises.json").toFile())) {
            String id=e.path("id").asText();
            if(jdbc.queryForObject("SELECT COUNT(*) FROM exercises WHERE id=?",Integer.class,id)>0) continue;
            jdbc.update("INSERT INTO exercises(id,name,category,body_part,equipment,muscle_group,target,"
                    +"secondary_muscles,instructions,instruction_steps,image,gif_url) VALUES (?,?,?,?,?,?,?,?,?,?,?,?)",
                    id,text(e,"name"),text(e,"category"),text(e,"body_part"),text(e,"equipment"),
                    text(e,"muscle_group"),text(e,"target"),json(e.path("secondary_muscles"),"[]"),
                    json(e.path("instructions"),"{}"),json(e.path("instruction_steps"),"{}"),
                    text(e,"image"),text(e,"gif_url"));
            exercises++;
        }
        for(JsonNode e:json.readTree(dir.resolve("pose_rules.json").toFile()).path("rules")) {
            String id=e.path("exercise_id").asText();
            if(jdbc.queryForObject("SELECT COUNT(*) FROM exercise_rules WHERE exercise_id=?",Integer.class,id)>0) continue;
            jdbc.update("INSERT INTO exercise_rules(exercise_id,\"rule\",verified) VALUES (?,?,?)",
                    id,json.writeValueAsString(e),e.path("verified").asBoolean(false));
            rules++;
        }
        for(JsonNode e:json.readTree(dir.resolve("foods_usda_provenance.json").toFile())) {
            long id=e.path("id").asLong();
            if(jdbc.queryForObject("SELECT COUNT(*) FROM foods WHERE id=?",Integer.class,id)>0) continue;
            jdbc.update("INSERT INTO foods(id,name_vi,name_en,image,kcal_100g,protein_100g,fat_100g,carbs_100g,source_url)"
                    +" VALUES (?,?,?,?,?,?,?,?,?)",id,text(e,"name_vi"),text(e,"name_en"),text(e,"image"),
                    e.path("kcal_100g").asDouble(),e.path("protein_100g").asDouble(),
                    e.path("fat_100g").asDouble(),e.path("carbs_100g").asDouble(),text(e,"source_url"));
            foods++;
        }
        System.out.printf("Catalog import: %d exercises, %d rules, %d foods inserted%n",exercises,rules,foods);
    }
    private String text(JsonNode n,String key) {
        JsonNode v=n.path(key);
        return v.isMissingNode()||v.isNull()?null:v.asText();
    }
    private String json(JsonNode n,String fallback) throws Exception {
        return n.isMissingNode()||n.isNull()?fallback:json.writeValueAsString(n);
    }
}
