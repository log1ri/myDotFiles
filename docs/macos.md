# ใช้งานบน macOS

> **ยังไม่ได้ทดสอบบน Mac จริง** — เอกสารนี้เขียนจากการตรวจ path/คำสั่งว่าพกพาได้
> ถ้าเจอปัญหาตอนใช้จริง ให้แก้แล้ว commit กลับมา

## ทำไมถึงใช้ได้

kitty หา config ตามลำดับนี้: `$XDG_CONFIG_HOME/kitty/` → `~/.config/kitty/` →
`~/Library/Preferences/kitty/` — **เจออันแรกใช้อันนั้น** ดังนั้น symlink ที่ `~/.config/kitty`
ชนะ `~/Library/Preferences` เสมอ ส่วน fastfetch / starship / zsh ใช้ path เดียวกับ Linux อยู่แล้ว
และ macOS ใช้ zsh เป็น shell หลักตั้งแต่แรก

`install.sh` กับ `kitty-theme.sh` ใช้แต่คำสั่ง POSIX ที่ macOS มีครบ

## 1. ลงโปรแกรมที่ต้องใช้

```bash
brew install --cask kitty
brew install fastfetch starship fzf zoxide eza
brew install --cask font-jetbrains-mono-nerd-font
```

**`eza` ต้องลงผ่าน brew บน Mac** — GitHub release ของ eza ปล่อยแต่ binary Linux กับ Windows
ไม่มี macOS เลย `.zshrc` เลยครอบบล็อก zinit ที่โหลด eza ไว้ด้วย `if [[ $OSTYPE == linux* ]]`
ถ้าไม่ `brew install eza` ก็จะไม่มี `eza` และ alias `ls` จะไม่ผูก (fall back ไปใช้ `ls` ปกติ ไม่พัง)

## 2. ติดตั้ง dotfiles

```bash
git clone <repo> ~/exe/cliAi/dotFile
cd ~/exe/cliAi/dotFile
./install.sh
```

สคริปต์จะสร้าง symlink 4 จุด ถ้าเจอ config เดิมอยู่แล้ว **จะย้ายไปเก็บที่
`~/.dotfile-backup-<วันเวลา>/` ไม่ลบทิ้ง** รันซ้ำได้ไม่พัง

เปิด terminal ใหม่ — zinit จะติดตั้งตัวเองรอบแรก

## 3. ใช้งานประจำวัน

เหมือน Linux ทุกอย่าง — [ดู docs/linux.md ตั้งแต่หัวข้อ 3](linux.md#3-ใช้งานประจำวัน)

สรุปสั้น: แก้ config ที่ไหนก็ได้ (มันคือไฟล์เดียวกัน) แล้ว `git status` ในโฟลเดอร์ repo
จะเห็นทันที เปลี่ยน theme ด้วย `./kitty-theme.sh`

## สิ่งที่ต่างจาก Linux

**`super+` = ปุ่ม Command** — keymap ใน `kitty.conf` อย่าง `map super+c copy_to_clipboard`
จะกลายเป็น `Cmd+C` ซึ่งตรงกับที่ Mac ใช้อยู่แล้ว ไม่ต้องแก้

**ภาษาไทยอาจไม่สวย** — `kitty.conf` มี `symbol_map U+0E00-U+0E7F Noto Sans Thai` แต่ macOS
ไม่มีฟอนต์ Noto Sans Thai มาให้ kitty จะ fall back ไปฟอนต์อื่นเงียบๆ ถ้าอยากได้เหมือน Linux:

```bash
brew install --cask font-noto-sans-thai
```

**`hide_window_decorations yes`** ใช้ได้บน macOS แต่หน้าตาจะต่างจาก Linux (ไม่มีปุ่มวงกลม 3 สี)
ถ้าไม่ชอบเปลี่ยนเป็น `hide_window_decorations titlebar-only`

## config ไปอยู่ที่ไหน

ดู [docs/paths.md](paths.md) — บอกครบว่าแต่ละตัวโปรแกรมมองหาที่ path ไหน
และไฟล์จริงอยู่ที่ไหนใน repo

## แก้ปัญหา

**`ls` ไม่มีไอคอน** — ยังไม่ได้ `brew install eza` (ดูหัวข้อ 1)

**ไอคอนเป็นสี่เหลี่ยม** — ฟอนต์ยังไม่ได้ลง หรือ kitty ยังไม่ reload (`ctrl+shift+F5`)

**`operation not permitted` ตอนรัน install.sh** — ถ้าวาง repo ไว้ใน `~/Documents`, `~/Desktop`
หรือ `~/Downloads` macOS จะขอสิทธิ์ก่อน ให้ย้าย repo ไปที่อื่น (เช่น `~/exe/`) หรืออนุญาต
Full Disk Access ให้ Terminal ใน System Settings → Privacy & Security

**เปลี่ยน config แล้วไม่มีผล** — เช็คว่า symlink ยังอยู่:

```bash
./status.sh
```

มันจะบอกว่า symlink ตัวไหนหลุด ถ้าเจอปัญหาให้รัน `./install.sh` ซ่อม (ของเดิมจะถูก backup ไม่ลบ)

**kitty ยังอ่าน config เก่า** — เช็คว่าไม่มี `~/Library/Preferences/kitty/` ค้างอยู่
(ปกติ `~/.config/kitty` ชนะ แต่ถ้าตั้ง `KITTY_CONFIG_DIRECTORY` ไว้ ตัวนั้นชนะทุกอย่าง)
