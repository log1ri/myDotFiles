# CLAUDE.md

dotfiles repo — kitty, fastfetch, zsh, starship รวมไว้ที่เดียว แล้ว symlink กลับไปที่ `~`

## โมเดล: symlink ระดับโฟลเดอร์ (สำคัญ)

ไฟล์จริงอยู่ใน repo นี้ ตำแหน่งใน `~` เป็น symlink ชี้กลับมา สร้างโดย `install.sh`:

| ใน `~` | ชี้มาที่ |
|---|---|
| `~/.config/kitty` | `kitty/` (ทั้งโฟลเดอร์) |
| `~/.config/fastfetch` | `fastfetch/` (ทั้งโฟลเดอร์) |
| `~/.config/starship.toml` | `starship/starship.toml` |
| `~/.zshrc` | `zsh/.zshrc` |

**kitty กับ fastfetch ต้อง link ที่ระดับโฟลเดอร์ ห้ามเปลี่ยนเป็น link ทีละไฟล์** เหตุผล:

1. config อ้างไฟล์ข้างเคียงแบบ relative — `include ./themes/current-theme.conf`,
   `"source": "~/.config/fastfetch/shore.txt"` — link ระดับโฟลเดอร์ทำให้ path พวกนี้ resolve ได้เอง
2. เครื่องมือที่**เขียนไฟล์ใหม่ทับ** (เช่น `kitten themes`) จะลบ symlink ระดับไฟล์ทิ้งแล้วสร้างไฟล์จริงแทน
   → repo หลุดจากระบบเงียบๆ แต่ถ้า link ที่ระดับโฟลเดอร์ เขียนไฟล์ยังไงก็ตกลงมาใน repo เสมอ

ข้อ 2 นี่แหละเป็นเหตุผลว่าทำไมถึงไม่ใช้ GNU Stow (มัน "unfold" เป็น link ทีละไฟล์เมื่อปลายทาง
มีไฟล์จริงโผล่มา) และไม่ใช้ chezmoi (โมเดล copy ไม่ใช่ symlink → กลับไปมีปัญหา drift)

## kitty theme

theme เก็บใน `kitty/themes/` ตัวที่ใช้อยู่คือ `themes/current-theme.conf` ซึ่ง `kitty.conf` include ไว้

**ห้ามแนะนำ `kitten themes` (โหมด interactive) ให้ผู้ใช้** — มันเขียน `current-theme.conf` ลงที่
root ของ config dir (นอก `themes/`) แล้วแก้บรรทัด `include` ทิ้ง → layout พัง

ใช้ `./kitty-theme.sh "ชื่อ theme"` แทน มันดึง theme จากคลังของ kitty ด้วย
`kitten themes --dump-theme` (โหมดนี้พ่นออก stdout ไม่แตะไฟล์) แล้ว copy ทับ `current-theme.conf`

`kitty.conf` **ไม่มี** `BEGIN/END_KITTY_THEME` marker แล้ว — ตั้งใจถอดออก เพราะไม่มีเครื่องมือไหน
เป็นเจ้าของโซนนั้น อย่าเติมกลับ

## ของเฉพาะเครื่อง (multi-machine)

ไฟล์ที่ track ต้องเป็นของที่**เหมือนกันทุกเครื่อง** เท่านั้น ค่าที่ต่างกันต่อเครื่องห้ามเขียนลง
ไฟล์ที่ track เด็ดขาด (จะ conflict ทุกครั้งที่ pull) — ให้ใช้ช่องเสียบที่มีอยู่แล้ว:

- **kitty**: `kitty/local/*.conf` — `kitty.conf` มี `globinclude local/*.conf` ท้ายไฟล์
  (ไม่มีโฟลเดอร์ก็ไม่ error) `local/` อยู่ใน `.gitignore`
- **zsh**: `~/.zshrc.local` — `.zshrc` source ให้ท้ายไฟล์ถ้ามี อยู่นอก repo

starship กับ fastfetch ไม่มีกลไก include — ถ้าต้องแยกต่อเครื่องจริงๆ ต้องหาทางใหม่

## ข้อจำกัดที่ต้องรักษา

- **ห้าม hardcode `/home/<user>`** — ใช้ `$HOME` เสมอ (`.zshrc` เคยมี bug นี้)
- **สคริปต์ต้องรันได้ทั้ง GNU และ BSD/macOS** — ไม่มี `md5sum` (ใช้ `cmp`), `mktemp` ต้องใส่ template,
  ไม่ใช้ `stat -c`, ไม่ใช้ `sed -i` แบบ GNU
- **`.zshrc` ใช้ร่วมกันทั้ง Linux/macOS** — ส่วนที่เฉพาะ OS ต้องครอบ `if [[ $OSTYPE == linux* ]]`
  (เช่น eza: GitHub release ของมันมีแต่ binary Linux/Windows ไม่มี macOS ต้อง `brew install eza` เอา)
- **ไม่มี secret ใน repo** ตรวจแล้ว ถ้าจะเพิ่ม config ตัวใหม่ ต้อง grep หา key/token ก่อน

## เพิ่ม config ตัวใหม่

1. `mv ~/.config/<tool> <tool>` (ย้ายของจริง ไม่ copy)
2. เติม `"<tool>:.config/<tool>"` ในอาร์เรย์ `LINKS` ของ `install.sh`
3. `./install.sh`

## verify หลังแก้

```bash
./install.sh                          # ต้องขึ้น "ok" ทุกบรรทัด รันซ้ำได้ ไม่สร้าง backup เปล่า
fastfetch                             # ต้องขึ้น ASCII art จาก shore.txt
zsh -i -c 'echo ok'                   # ไม่มี error ("can't change option: zle" ปกติในที่ที่ไม่มี tty)
kitty +runpy 'from kitty.config import load_config; c=load_config("'"$HOME"'/.config/kitty/kitty.conf"); print(c["font_family"], c["color0"])'
./kitty-theme.sh                      # list theme ได้ ตัวที่ใช้อยู่มี *
```

พิสูจน์ว่า symlink ยังทำงาน: แก้ `~/.config/kitty/kitty.conf` แล้ว `git status` ใน repo นี้ต้องเห็นทันที

## หมายเหตุ

- `kitty/doc.conf` (dump เอกสาร) กับ `*.bak` อยู่ใน `.gitignore` — ยังอยู่บนดิสก์ แค่ไม่เข้า git
- kitty หา config ตามลำดับ `$XDG_CONFIG_HOME/kitty/` → `~/.config/kitty/` → (macOS)
  `~/Library/Preferences/kitty/` → เจออันแรกใช้อันนั้น ดังนั้น symlink ที่ `~/.config/kitty`
  ชนะบน macOS ด้วย
- `kitty.conf` มี typo ค้างอยู่: `cursor_blink_1 interval` — kitty ไม่รู้จัก key นี้แล้ว ignore ทิ้ง
  (น่าจะตั้งใจเขียน `cursor_blink_interval`) ยังไม่ได้แก้ รอเจ้าของตัดสินใจ
