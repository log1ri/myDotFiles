#!/usr/bin/env bash
#
# สร้าง symlink จาก ~ กลับมาที่ dotfiles ใน repo นี้
# รันซ้ำได้เรื่อยๆ ของเดิมที่ไม่ใช่ symlink จะถูกย้ายไป backup ไม่ลบทิ้ง
#
#   ./install.sh
#
set -euo pipefail

DOTFILE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.dotfile-backup-$(date +%Y%m%d-%H%M%S)"

# "ที่อยู่ใน repo : ที่อยู่ใต้ $HOME"
LINKS=(
  "kitty:.config/kitty"
  "fastfetch:.config/fastfetch"
  "starship/starship.toml:.config/starship.toml"
  "zsh/.zshrc:.zshrc"
)

link() {
  local src="$DOTFILE_DIR/$1" dst="$HOME/$2"

  if [[ ! -e $src ]]; then
    echo "  skip    $2  (ไม่มี $1 ใน repo)"
    return
  fi

  if [[ -L $dst && $(readlink "$dst") == "$src" ]]; then
    echo "  ok      $2"
    return
  fi

  # มีของจริงขวางอยู่ -> ย้ายไป backup ก่อน ไม่ลบ
  if [[ -e $dst && ! -L $dst ]]; then
    mkdir -p "$BACKUP_DIR/$(dirname "$2")"
    mv "$dst" "$BACKUP_DIR/$2"
    echo "  backup  $2  ->  $BACKUP_DIR/$2"
  fi

  mkdir -p "$(dirname "$dst")"
  ln -sfn "$src" "$dst"
  echo "  link    $2  ->  $src"
}

echo "dotfiles: $DOTFILE_DIR"
echo
for entry in "${LINKS[@]}"; do
  link "${entry%%:*}" "${entry#*:}"
done
echo
echo "เสร็จแล้ว — เปิด terminal ใหม่เพื่อโหลด zsh/starship ใหม่"
[[ -d $BACKUP_DIR ]] && echo "ของเดิมถูกเก็บไว้ที่ $BACKUP_DIR"
exit 0
