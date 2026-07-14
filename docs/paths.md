# path ของแต่ละ config ไปอยู่ที่ไหน

ไฟล์จริงอยู่ใน repo นี้ที่เดียว ส่วน path ใน `~` เป็น **symlink** ชี้กลับมา สร้างโดย `install.sh`

ดู path จริงในเครื่องที่กำลังใช้อยู่ (พร้อมเช็คว่า symlink ยังไม่หลุด):

```bash
./status.sh
```

## สรุปรวม

| | Linux | macOS | ไฟล์จริงใน repo |
|---|---|---|---|
| **kitty** | `~/.config/kitty/` | `~/.config/kitty/` | `kitty/` |
| **fastfetch** | `~/.config/fastfetch/` | `~/.config/fastfetch/` | `fastfetch/` |
| **starship** | `~/.config/starship.toml` | `~/.config/starship.toml` | `starship/starship.toml` |
| **zsh** | `~/.zshrc` | `~/.zshrc` | `zsh/.zshrc` |

**ทั้ง 4 ตัวใช้ path เดียวกันทั้งสอง OS** — นี่คือเหตุผลที่ `install.sh` ไฟล์เดียวใช้ได้ทั้งสองระบบ
ไม่ต้องแยกโค้ดตาม OS

---

## kitty

หา config ตามลำดับนี้ **เจออันแรกใช้อันนั้น** (จากซอร์สของ kitty):

1. `$XDG_CONFIG_HOME/kitty/kitty.conf`
2. `~/.config/kitty/kitty.conf` ← **เราวาง symlink ไว้ตรงนี้**
3. `~/Library/Preferences/kitty/kitty.conf` ← *macOS เท่านั้น*
4. `$XDG_CONFIG_DIRS/kitty/kitty.conf`

**บน macOS `~/.config/kitty` ชนะ `~/Library/Preferences/kitty`** เพราะอยู่ลำดับก่อน — เราเลย
ไม่ต้องทำอะไรพิเศษสำหรับ Mac

ถ้าตั้ง env `KITTY_CONFIG_DIRECTORY` ไว้ **ตัวนั้นชนะทุกอย่าง** ไม่ค้นหาตามลำดับข้างบนเลย
(ถ้า config ไม่ยอมเปลี่ยน ให้เช็คตัวนี้ก่อน)

ไฟล์ข้างใน — path เหล่านี้เป็น relative จากโฟลเดอร์ config:

| ไฟล์ | หน้าที่ |
|---|---|
| `kitty.conf` | ตัวหลัก |
| `themes/current-theme.conf` | theme ที่ใช้อยู่ (`kitty.conf` include ไว้) |
| `themes/*.conf` | คลัง theme |
| `local/*.conf` | ค่าเฉพาะเครื่อง — **ไม่อยู่ใน git** (ดู [หลายเครื่อง](#หลายเครื่อง)) |

## fastfetch

หา config ตามลำดับ (ถามจาก `fastfetch --list-config-paths` ได้ตลอด):

1. `~/.config/fastfetch/` ← **เราวาง symlink ไว้ตรงนี้**
2. `~/fastfetch/`
3. `/etc/xdg/fastfetch/`
4. `/etc/fastfetch/`

`config.jsonc` อ้าง logo ด้วย path เต็ม `~/.config/fastfetch/shore.txt` — **จึงต้อง symlink ทั้งโฟลเดอร์**
ไม่ใช่ทีละไฟล์ ไม่งั้น path นี้จะหาไฟล์ไม่เจอ

## starship

- default: `~/.config/starship.toml` ← **เราวาง symlink ไว้ตรงนี้** (เหมือนกันทั้ง Linux/macOS
  starship ไม่ใช้ `~/Library` บน Mac)
- ถ้าตั้ง env `STARSHIP_CONFIG` ไว้ ตัวนั้นชนะ

## zsh

- `~/.zshrc` ← **เราวาง symlink ไว้ตรงนี้**
- ถ้าตั้ง env `ZDOTDIR` ไว้ zsh จะไปอ่าน `$ZDOTDIR/.zshrc` แทน
- macOS ใช้ zsh เป็น shell หลักอยู่แล้ว (ตั้งแต่ Catalina) ส่วน Fedora ต้อง `chsh -s "$(which zsh)"` เอง

---

## หลายเครื่อง

ค่าที่ต้องต่างกันในแต่ละเครื่อง **ห้ามเขียนลงไฟล์ที่ git ตาม** (จะ conflict ทุกครั้งที่ pull)
ให้ใส่ในไฟล์พวกนี้แทน — git มองไม่เห็นมัน:

| ไฟล์ | อยู่ที่ | ใช้ทำอะไร |
|---|---|---|
| `kitty/local/*.conf` | ในโฟลเดอร์ repo (แต่ `.gitignore` ไว้) | ทับค่า kitty เช่น `font_size 14.0` บนจอ Mac |
| `~/.zshrc.local` | นอก repo | PATH ของ brew, env ที่ทำงาน, API key |

kitty โหลด `local/*.conf` ด้วย `globinclude` ท้าย `kitty.conf` — **ไม่มีโฟลเดอร์นี้ก็ไม่ error**
ส่วน `.zshrc` จะ `source ~/.zshrc.local` ให้ถ้ามี

---

## path อื่นที่เกี่ยวข้อง (ไม่ได้อยู่ใน repo)

| | Linux | macOS |
|---|---|---|
| zinit + zsh plugins | `~/.local/share/zinit/` | เหมือนกัน |
| ฟอนต์ | `~/.local/share/fonts/` | `~/Library/Fonts/` (brew จัดการให้) |
| cache ของ kitty | `~/.cache/kitty/` | `~/Library/Caches/kitty/` |
| backup จาก `install.sh` | `~/.dotfile-backup-<วันเวลา>/` | เหมือนกัน |
| history ของ zsh | `~/.zsh_history` | เหมือนกัน (ไม่เข้า repo — เป็นของส่วนตัว) |

`install.sh` **ไม่แตะ path ในตารางนี้เลย** ยกเว้นสร้าง backup dir ตอนเจอ config เดิมขวางอยู่
