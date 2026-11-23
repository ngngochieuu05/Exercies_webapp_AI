"""Sinh supabase/seed_rules.sql tu assets/data/pose_rules.json. Chay: python -I tools/gen_rules_seed.py"""
import json, pathlib

root = pathlib.Path(__file__).resolve().parent.parent
rules = json.loads((root / "assets/data/pose_rules.json").read_text(encoding="utf-8"))["rules"]
rows = []
for r in rules:
    t = json.dumps(r, ensure_ascii=False, separators=(",", ":"))
    assert "$j$" not in t
    rows.append(f"('{r['exercise_id']}',$j${t}$j$::jsonb,{str(r['verified']).lower()})")
(root / "supabase/seed_rules.sql").write_text(
    "insert into exercise_rules (exercise_id, rule, verified) values\n" + ",\n".join(rows)
    + "\non conflict (exercise_id) do update set rule = excluded.rule, verified = excluded.verified, updated_at = now();\n",
    encoding="utf-8")
print(len(rows), "rows")
