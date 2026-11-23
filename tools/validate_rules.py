"""Kiem tra assets/data/pose_rules.json. Chay: python -I tools/validate_rules.py"""
import json, pathlib, sys

root = pathlib.Path(__file__).resolve().parent.parent
ex = {e["id"]: e for e in json.loads((root / "assets/data/exercises.json").read_text(encoding="utf-8"))}
rules = json.loads((root / "assets/data/pose_rules.json").read_text(encoding="utf-8"))["rules"]
errs = []

def tri(t, where):
    if not (isinstance(t, list) and len(t) == 3 and all(isinstance(i, int) and 0 <= i <= 16 for i in t)):
        errs.append(f"{where}: triplet sai {t}")

seen = set()
for r in rules:
    i = r.get("exercise_id"); w = f"[{i}]"
    if i in seen: errs.append(f"{w} trung")
    seen.add(i)
    if i not in ex:
        errs.append(f"{w} khong co trong exercises.json"); continue
    if ex[i]["equipment"] != "body weight": errs.append(f"{w} khong phai body weight")
    if r.get("view") not in ("side", "front"): errs.append(f"{w} view sai")
    p = r["primary"]
    for t in p["triplets"]: tri(t, w + " primary")
    d, u = p["down_threshold"], p["up_threshold"]
    if not all(0 < x < 180 for x in (d, u)): errs.append(f"{w} nguong ngoai (0,180)")
    if p["down"] == "below" and not d < u: errs.append(f"{w} below can down<up")
    elif p["down"] == "above" and not u < d: errs.append(f"{w} above can up<down")
    elif p["down"] not in ("below", "above"): errs.append(f"{w} down sai")
    if not p.get("basis"): errs.append(f"{w} thieu basis")
    for c in r.get("checks", []):
        tri(c["triplet"], w + " check")
        if not 0 <= c["min"] < c["max"] <= 180: errs.append(f"{w} check {c['name']} min/max sai")
        if c["phase"] not in ("down", "up"): errs.append(f"{w} phase sai")
        if not c.get("message_vi") or not c.get("message_en") or not c.get("basis"): errs.append(f"{w} check thieu message/basis")
    n = len(ex[i]["instruction_steps"]["en"])
    if len(r["steps_vi"]) != n: errs.append(f"{w} steps_vi {len(r['steps_vi'])} != {n}")
    if len(r.get("steps_en", [])) != n: errs.append(f"{w} steps_en != {n}")
    if not r.get("tips_en") or not r.get("label_en"): errs.append(f"{w} thieu tips_en/label_en")
    if r.get("verified") is not False: errs.append(f"{w} verified phai false")

print(f"{len(rules)} luat, {len(errs)} loi")
for e in errs: print(" -", e)
sys.exit(1 if errs else 0)
