#!/usr/bin/env bash
#
# เปลี่ยน theme ของ kitty
#
#   ./kitty-theme.sh                 ดู theme ที่มีในเครื่อง
#   ./kitty-theme.sh "Tokyo Night"   เปลี่ยนไปใช้ theme นั้น
#                                    (ถ้ายังไม่มี จะดึงจากคลังของ kitty ให้เอง)
#   kitten themes                    เปิดคลังของ kitty ดูตัวอย่างสี — กด Esc ออก อย่ากด Enter
#
set -euo pipefail

THEMES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/kitty/themes"
CURRENT="$THEMES_DIR/current-theme.conf"

list_themes() {
  local active=""
  [[ -f $CURRENT ]] && active="$(md5sum < "$CURRENT")"

  echo "theme ที่มีใน $THEMES_DIR:"
  for f in "$THEMES_DIR"/*.conf; do
    local name="$(basename "$f" .conf)"
    [[ $name == current-theme ]] && continue
    if [[ -n $active && "$(md5sum < "$f")" == "$active" ]]; then
      echo "  * $name   (ใช้อยู่)"
    else
      echo "    $name"
    fi
  done
  echo
  echo "เปลี่ยน:  $0 \"ชื่อ theme\""
  echo "หาใหม่:  kitten themes    (ดูอย่างเดียว กด Esc ออก)"
}

if [[ $# -eq 0 ]]; then
  list_themes
  exit 0
fi

name="$1"
file="$THEMES_DIR/$name.conf"

# ยังไม่มีในเครื่อง -> ดึงจากคลังของ kitty มาเก็บไว้
if [[ ! -f $file ]]; then
  echo "ยังไม่มี '$name' ในเครื่อง — ดึงจากคลังของ kitty..."
  tmp="$(mktemp)"
  if kitten themes --dump-theme "$name" > "$tmp" 2>/dev/null && [[ -s $tmp ]]; then
    mv "$tmp" "$file"
    echo "เก็บไว้ที่ themes/$name.conf แล้ว"
  else
    rm -f "$tmp"
    echo "หา theme ชื่อ '$name' ไม่เจอ (ชื่อต้องตรงเป๊ะ ลอง \`kitten themes\` ดูชื่อ)" >&2
    exit 1
  fi
fi

cp "$file" "$CURRENT"
echo "เปลี่ยนเป็น '$name' แล้ว"

# reload kitty ที่เปิดอยู่ (ต้องรันจากใน kitty; ถ้าไม่ได้ก็กด ctrl+shift+F5 เอง)
if kitty @ set-colors --all --configured "$CURRENT" 2>/dev/null; then
  echo "reload kitty ให้แล้ว"
else
  echo "กด ctrl+shift+F5 ใน kitty เพื่อ reload"
fi

echo
echo "ชอบ:    git add -A && git commit -m \"kitty: $name\""
echo "ไม่ชอบ: git checkout -- kitty/"
