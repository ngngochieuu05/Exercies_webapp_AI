"""Sinh supabase/seed_NN.sql (moi file <4MB) tu assets/data/exercises.json. Chay: python -I tools/gen_seed.py"""
import json, pathlib

root = pathlib.Path(__file__).resolve().parent.parent
data = json.loads((root / "assets/data/exercises.json").read_text(encoding="utf-8"))
LIMIT = 4_000_000
COLS = "id,name,category,body_part,equipment,muscle_group,target,secondary_muscles,instructions,instruction_steps,image,gif_url"

def q(s):  # text literal; None -> NULL
    return "NULL" if s is None else "'" + s.replace("'", "''") + "'"

def j(v):  # jsonb literal bang dollar-quoting
    t = json.dumps(v, ensure_ascii=False, separators=(",", ":"))
    assert "$j$" not in t
    return f"$j${t}$j$::jsonb"

for old in (root / "supabase").glob("seed_[0-9]*.sql"):
    old.unlink()
chunks, cur, size = [], [], 0
for e in data:
    row = "(" + ",".join([q(e["id"]), q(e["name"]), q(e.get("category")), q(e.get("body_part")),
        q(e.get("equipment")), q(e.get("muscle_group")), q(e.get("target")),
        j(e.get("secondary_muscles") or []), j(e.get("instructions") or {}),
        j(e.get("instruction_steps") or {}), q(e.get("image")), q(e.get("gif_url"))]) + ")"
    if cur and size + len(row) > LIMIT:
        chunks.append(cur); cur, size = [], 0
    cur.append(row); size += len(row.encode())
chunks.append(cur)
for i, rows in enumerate(chunks, 1):
    upd = ",".join(f"{c}=excluded.{c}" for c in COLS.split(",")[1:])
    sql = f"insert into exercises ({COLS}) values\n" + ",\n".join(rows) + f"\non conflict (id) do update set {upd};\n"
    (root / f"supabase/seed_{i:02d}.sql").write_text(sql, encoding="utf-8")
print(len(data), "rows,", len(chunks), "files")
