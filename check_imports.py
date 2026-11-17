import re, glob

for fp in glob.glob('lib/features/**/*.dart', recursive=True):
    with open(fp, encoding='utf-8') as f:
        content = f.read()
    # Find imports with ../../core/ which is wrong (should be ../../../core/)
    bad = re.findall(r"import '\.\.\/\.\.\/core\/[^']*'", content)
    if bad:
        print(fp, bad[:3])
print('--- done ---')
