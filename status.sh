#!/usr/bin/env bash
#
# ดูว่า dotfile แต่ละตัว "ตำแหน่งที่โปรแกรมมองหา" ชี้ไปที่ไฟล์จริงอันไหน
# และ symlink ยังสมบูรณ์อยู่ไหม
#
#   ./status.sh
#
set -uo pipefail

DOTFILE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

LINKS=(
  "kitty:.config/kitty"
  "fastfetch:.config/fastfetch"
  "starship/starship.toml:.config/starship.toml"
  "zsh/.zshrc:.zshrc"
)

# หมายเหตุ: printf นับความกว้างเป็นไบต์ ภาษาไทยเลยจัดคอลัมน์ไม่ตรง — เว้นวรรคหัวตารางเอง
printf '%s\n' "โปรแกรมมองหาที่             ไฟล์จริง"
printf '%s\n' "──────────────────────────────────────────────────────────────────────"

bad=0
for entry in "${LINKS[@]}"; do
  src="$DOTFILE_DIR/${entry%%:*}"
  dst="$HOME/${entry#*:}"
  shown="~/${entry#*:}"

  if [[ ! -e $dst && ! -L $dst ]]; then
    printf '%-26s  ✗ ไม่มีอะไรอยู่ตรงนี้เลย — รัน ./install.sh\n' "$shown"; bad=1
  elif [[ ! -L $dst ]]; then
    printf '%-26s  ✗ เป็นไฟล์จริง ไม่ใช่ symlink (มีอะไรมาเขียนทับ) — รัน ./install.sh\n' "$shown"; bad=1
  elif [[ "$(readlink "$dst")" != "$src" ]]; then
    printf '%-26s  ✗ ชี้ผิดที่: %s\n' "$shown" "$(readlink "$dst")"; bad=1
  elif [[ ! -e $src ]]; then
    printf '%-26s  ✗ ชี้ไปที่ที่ไม่มีไฟล์ (dangling): %s\n' "$shown" "$src"; bad=1
  else
    printf '%-26s  %s\n' "$shown" "$src"
  fi
done

echo
if [[ $bad -eq 0 ]]; then
  echo "✅ symlink ครบทุกจุด"
else
  echo "⚠️  มีจุดที่ผิด — รัน ./install.sh เพื่อซ่อม (ของเดิมจะถูก backup ไม่ลบ)"
fi

# config เฉพาะเครื่อง (ไม่อยู่ใน git)
echo
echo "config เฉพาะเครื่องนี้ (git ไม่ตาม):"
if compgen -G "$DOTFILE_DIR/kitty/local/*.conf" > /dev/null; then
  for f in "$DOTFILE_DIR"/kitty/local/*.conf; do echo "  $f"; done
else
  echo "  (ไม่มี kitty/local/*.conf)"
fi
[[ -f "$HOME/.zshrc.local" ]] && echo "  $HOME/.zshrc.local" || echo "  (ไม่มี ~/.zshrc.local)"

# git
echo
if git -C "$DOTFILE_DIR" rev-parse --git-dir > /dev/null 2>&1; then
  changed="$(git -C "$DOTFILE_DIR" status --short | wc -l | tr -d ' ')"
  echo "git: $(git -C "$DOTFILE_DIR" rev-list --count HEAD) commit | แก้ค้างอยู่ $changed ไฟล์"
fi

exit $bad
