import os, re

res_paths = set()
for root, dirs, files in os.walk('src'):
    for f in files:
        if f.endswith('.tscn') or f.endswith('.gd'):
            p = os.path.join(root, f)
            with open(p, 'r', encoding='utf-8', errors='ignore') as fl:
                text = fl.read()
                matches = re.findall(r'res://([^\s\'\"\)]+)', text)
                for m in matches:
                    res_paths.add(m)

print(f"Checking {len(res_paths)} referenced paths:")
missing = []
for r in sorted(res_paths):
    full_p = os.path.join('.', r.replace('/', os.sep))
    exists = os.path.exists(full_p)
    status = 'OK' if exists else 'MISSING'
    if not exists:
        missing.append(r)
    print(f"  [{status}] {r}")

if missing:
    print(f"ERROR: {len(missing)} missing files found!")
else:
    print("SUCCESS: All referenced resources exist perfectly!")
