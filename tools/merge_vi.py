"""Ghep ban dich vi (tools/vi_out) vao assets/data/exercises.json va xuat CSV."""
import csv, glob, json, os, re, sys
root = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
P = lambda *a: os.path.join(root, *a)
d = json.load(open(P('assets/data/exercises.json'), encoding='utf-8'))
terms = json.load(open(P('tools/vi_terms.json'), encoding='utf-8'))
rules = {r['exercise_id']: r for r in json.load(open(P('assets/data/pose_rules.json'), encoding='utf-8'))['rules']}
tr = {}
for f in sorted(glob.glob(P('tools/vi_out/chunk_*.json'))):
    for it in json.load(open(f, encoding='utf-8')): tr[it['id']] = it
miss = [x['id'] for x in d if x['id'] not in tr]
if miss: sys.exit(f'Thieu {len(miss)} bai: {miss[:10]}')
t = lambda v: terms.get(v, v) if v else v
def sec(x):
    s = x.get('secondary_muscles') or []
    return json.loads(s.replace("'", '"')) if isinstance(s, str) else s
errs = []
for x in d:
    en = x['instruction_steps']['en']; it = tr[x['id']]
    steps = rules[x['id']]['steps_vi'] if x['id'] in rules else it['steps_vi']
    if len(steps) != len(en) or not all(s.strip() for s in steps): errs.append(x['id'])
    x['name_vi'] = it['name_vi']
    x['instruction_steps']['vi'] = steps
    x['instructions']['vi'] = ' '.join(steps)
    for f in ('category', 'body_part', 'equipment', 'target', 'muscle_group'): x[f + '_vi'] = t(x.get(f))
    x['secondary_muscles_vi'] = [t(m) for m in sec(x)]
if errs: sys.exit(f'Loi so buoc/rong: {errs[:10]}')
json.dump(d, open(P('assets/data/exercises.json'), 'w', encoding='utf-8'), ensure_ascii=False, indent=2)
cols = ['id','name','name_vi','category','category_vi','body_part','body_part_vi','equipment','equipment_vi','target','target_vi','muscle_group','muscle_group_vi','secondary_muscles','secondary_muscles_vi','steps_en','steps_vi','image','gif_url','media_id','created_at']
with open(P('assets/data/exercises.csv'), 'w', encoding='utf-8-sig', newline='') as f:
    w = csv.writer(f); w.writerow(cols)
    for x in d:
        row = {**x, 'secondary_muscles': '; '.join(sec(x)), 'secondary_muscles_vi': '; '.join(x['secondary_muscles_vi']),
               'steps_en': '\n'.join(x['instruction_steps']['en']), 'steps_vi': '\n'.join(x['instruction_steps']['vi'])}
        w.writerow([row.get(c) if row.get(c) is not None else '' for c in cols])
print('OK', len(d), 'bai')
