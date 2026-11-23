"""Gop cac manh i18n (tools/i18n/*.json) vao lib/l10n/app_en.arb + app_vi.arb roi chay `flutter gen-l10n`.

Dinh dang manh: {"khoaCamelCase": {"en": "...", "vi": "...", "placeholders": {"n": "int"}}}
  - placeholders (tuy chon): ten -> kieu ("String" | "int" | "num"); dung {ten} trong chuoi.
Khoa da co voi noi dung khac nhau -> bao loi (khong ghi de). Chay lai nhieu lan an toan.
Chay: python -I tools/merge_arb.py [--no-gen]
"""
import glob, json, os, subprocess, sys

root = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
P = lambda *a: os.path.join(root, *a)
load = lambda f: json.load(open(f, encoding='utf-8'))
en, vi = load(P('lib/l10n/app_en.arb')), load(P('lib/l10n/app_vi.arb'))
errs, added = [], 0
for f in sorted(glob.glob(P('tools/i18n/*.json'))):
    for key, v in load(f).items():
        if not v.get('en') or not v.get('vi'):
            errs.append(f'{os.path.basename(f)}: {key} thieu en/vi'); continue
        if key in en and (en[key] != v['en'] or vi.get(key) != v['vi']):
            errs.append(f'{os.path.basename(f)}: {key} da ton tai voi noi dung khac'); continue
        if key not in en:
            added += 1
            en[key], vi[key] = v['en'], v['vi']
            if v.get('placeholders'):
                en['@' + key] = {'placeholders': {n: {'type': t} for n, t in v['placeholders'].items()}}
if errs:
    print('LOI:'); [print(' ', e) for e in errs]; sys.exit(1)
for name, d in (('app_en.arb', en), ('app_vi.arb', vi)):
    tmp = P('lib/l10n', name + '.tmp')
    json.dump(d, open(tmp, 'w', encoding='utf-8'), ensure_ascii=False, indent=2)
    os.replace(tmp, P('lib/l10n', name))
print(f'them {added} khoa; tong {len([k for k in en if not k.startswith("@")])} khoa')
if '--no-gen' not in sys.argv:
    r = subprocess.run('flutter gen-l10n', cwd=root, shell=True)
    sys.exit(r.returncode)
