#!/usr/bin/env bash
# Chụp toàn bộ ảnh màn hình đúng pixel cho Google Play & App Store (VI + EN).
# Cách chạy (từ thư mục gốc project):
#   GODOT=/Applications/Godot.app/Contents/MacOS/Godot tools/make_store_screenshots.sh
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-/Applications/Godot.app/Contents/MacOS/Godot}"
RUN=()
if [ -z "${DISPLAY:-}" ] && command -v xvfb-run >/dev/null 2>&1; then
  RUN=(xvfb-run -a -s "-screen 0 1280x960x24")
fi
SETS=(
  "play:1080x1920"        # Google Play điện thoại (9:16)
  "iphone_6.3:1206x2622"  # App Store iPhone 6.3" (Dynamic Island - BẮT BUỘC)
  "iphone_6.9:1290x2796"  # App Store iPhone 6.9" (tùy chọn)
)
ONLY="${ONLY:-}"
for s in "${SETS[@]}"; do
  [ -n "$ONLY" ] && [ "${s%%:*}" != "$ONLY" ] && continue
  dir="${s%%:*}"; res="${s##*:}"
  for lang in vi en; do
    echo "== $dir $res $lang"
    ${RUN[@]+"${RUN[@]}"} "$GODOT" --path . --rendering-driver opengl3 --resolution 390x844 \
      res://tools/store_screenshots.tscn -- "store/screenshots/$dir/$lang" "$lang" "$res"
  done
done
