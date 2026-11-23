import json, collections, os
root = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
d = json.load(open(os.path.join(root, 'assets/data/exercises.json'), encoding='utf-8'))
terms = collections.OrderedDict()
for f in ('category', 'body_part', 'equipment', 'target', 'muscle_group'):
    for x in d:
        if x.get(f): terms[x[f]] = None
for x in d:
    sm = x.get('secondary_muscles') or []
    if isinstance(sm, str): sm = json.loads(sm.replace("'", '"'))
    for m in sm: terms[m] = None
json.dump(sorted(terms), open(os.path.join(root, 'tools/vi_terms_en.json'), 'w', encoding='utf-8'), ensure_ascii=False, indent=0)
items = [{'id': x['id'], 'name': x['name'], 'steps': x['instruction_steps']['en']} for x in d]
n = 12; size = -(-len(items) // n)
for i in range(n):
    json.dump(items[i*size:(i+1)*size], open(os.path.join(root, f'tools/vi_in/chunk_{i+1:02d}.json'), 'w', encoding='utf-8'), ensure_ascii=False)
print('terms', len(terms), 'items', len(items), 'chunk size', size, 'chars', sum(len(s) for it in items for s in it['steps']))
print('steps count dist', collections.Counter(len(i['steps']) for i in items).most_common(4))
