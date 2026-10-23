#!/bin/bash
# Proves the class's default styling still renders exactly as it did before the `compact`
# option existed. compact is meant to be purely additive: every original length lives on in
# the \else branch, and passing nothing must produce the original page to the pixel.
#
#   ./stylecheck.sh
#
# It compiles the committed resume.tex twice, once against the committed class and once
# against the working-tree class with no options, and diffs the rendered pages. A single
# changed pixel means a compact value has leaked into the default and the check fails.
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
mkdir -p "$WORK/was" "$WORK/now"

# "was" is the last committed state of both files; "now" is that same document against the
# class as it stands, so the document is held fixed and only the stylesheet varies
git -C "$HERE" show HEAD:projects/resume/resume.tex          > "$WORK/was/resume.tex"
git -C "$HERE" show HEAD:projects/resume/resume-openfont.cls > "$WORK/was/resume-openfont.cls"
cp "$WORK/was/resume.tex" "$WORK/now/resume.tex"
cp "$HERE/projects/resume/resume-openfont.cls" "$WORK/now/resume-openfont.cls"

for d in was now; do
    docker run --rm -v "$WORK/$d:/src" latex-compiler-latex sh -c \
        'mkdir -p /b && cp /src/* /b/ && cd /b && xelatex -interaction=nonstopmode resume.tex >/dev/null 2>&1
         [ -f /b/resume.pdf ] && cat /b/resume.pdf > /src/resume.pdf' || true
    [ -f "$WORK/$d/resume.pdf" ] || { echo "stylecheck: $d failed to compile"; exit 1; }
    pdftoppm -r 150 -png "$WORK/$d/resume.pdf" "$WORK/$d/page"
done

python3 - "$WORK" <<'PY'
import sys, glob
from PIL import Image, ImageChops
d = sys.argv[1]
was, now = sorted(glob.glob(f"{d}/was/page*.png")), sorted(glob.glob(f"{d}/now/page*.png"))
if len(was) != len(now):
    sys.exit(f"stylecheck: page count changed, {len(was)} -> {len(now)}")
bad = 0
for a, b in zip(was, now):
    ia, ib = Image.open(a).convert("L"), Image.open(b).convert("L")
    if ia.size != ib.size:
        sys.exit(f"stylecheck: page size changed, {ia.size} -> {ib.size}")
    n = sum(1 for p in ImageChops.difference(ia, ib).tobytes() if p > 8)
    if n:
        print(f"  {a.split('/')[-1]}: {n} pixels differ")
    bad += n
if bad:
    sys.exit("stylecheck: the default styling changed; a compact value is leaking into \\else")
print(f"  {len(was)} page(s), 0 pixels differ - default styling preserved")
PY
