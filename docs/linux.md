# ใช้งานบน Linux

เขียนจากเครื่องจริง: **Fedora 44** ถ้าใช้ distro อื่นก็เปลี่ยนแค่คำสั่งลง package

## 1. ลงโปรแกรมที่ต้องใช้

`install.sh` แค่สร้าง symlink — **ไม่ได้ลงโปรแกรมให้** ต้องลงเองก่อน

```bash
sudo dnf install kitty fastfetch zsh fzf zoxide
```

**starship** ไม่มีใน repo ของ Fedora ลงจากสคริปต์ทางการ (จะไปอยู่ที่ `/usr/local/bin/starship`):

```bash
curl -sS https://starship.rs/install.sh | sh
```

**eza** ไม่ต้องลง — `.zshrc` ให้ zinit โหลด binary จาก GitHub release ให้อัตโนมัติตอนเปิด zsh ครั้งแรก
(ถ้าอยากใช้ตัวจาก dnf แทนก็ `sudo dnf install eza` แล้วลบบล็อก zinit eza ใน `.zshrc` ออก)

**ฟอนต์** — ต้องมี Nerd Font ไม่งั้นไอคอนใน starship/eza/fastfetch จะเป็นสี่เหลี่ยม:

```bash
mkdir -p ~/.local/share/fonts
cd ~/.local/share/fonts
curl -fLO https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip
unzip -o JetBrainsMono.zip && rm JetBrainsMono.zip
fc-cache -f
```

**ตั้ง zsh เป็น shell หลัก** (ถ้ายัง):

```bash
chsh -s "$(which zsh)"
```

## 2. ติดตั้ง dotfiles

```bash
git clone <repo> ~/exe/cliAi/dotFile
cd ~/exe/cliAi/dotFile
./install.sh
```

สคริปต์จะสร้าง symlink 4 จุด ถ้าเจอ config เดิมอยู่แล้ว **จะย้ายไปเก็บที่
`~/.dotfile-backup-<วันเวลา>/` ไม่ลบทิ้ง** รันซ้ำได้ไม่พัง

เปิด terminal ใหม่ — zinit จะติดตั้งตัวเองและโหลด plugin รอบแรกจะช้าหน่อย

## 3. ใช้งานประจำวัน

แก้ config ที่ไหนก็ได้ — `~/.config/kitty/kitty.conf` กับ `~/exe/cliAi/dotFile/kitty/kitty.conf`
**คือไฟล์เดียวกัน** ไม่ต้อง copy ไม่ต้อง sync

```bash
cd ~/exe/cliAi/dotFile
git status                      # แก้อะไรไปบ้าง
git diff                        # เปลี่ยนบรรทัดไหน
git add -A && git commit -m "kitty: เพิ่ม opacity"
```

แก้มั่วจนพัง:

```bash
git checkout -- kitty/          # กลับไปเวอร์ชันที่ commit ไว้ล่าสุด
```

## 4. เปลี่ยน theme ของ kitty

```bash
./kitty-theme.sh                  # ดูว่ามีอะไรบ้าง (* = ใช้อยู่)
./kitty-theme.sh Duckbones        # สลับ
./kitty-theme.sh "Tokyo Night"    # ยังไม่มี -> ดึงจากคลัง kitty มาเก็บใน themes/ ให้เอง
```

รันจากในหน้าต่าง kitty มันจะ reload ให้เอง ไม่งั้นกด `ctrl+shift+F5`

อยากดูตัวอย่างสีก่อน รัน `kitten themes` แล้ว **กด `Esc` ออก — อย่ากด Enter**
(ถ้ากด Enter มันจะเขียน `current-theme.conf` ลงนอกโฟลเดอร์ `themes/` แล้วรื้อบรรทัด `include` ทิ้ง)
จำแค่ชื่อ theme แล้วเอามาใส่ `./kitty-theme.sh`

## 5. เพิ่ม config ตัวใหม่

สมมติจะเพิ่ม `btop`:

```bash
mv ~/.config/btop ~/exe/cliAi/dotFile/btop
```

เติมบรรทัดนี้ในอาร์เรย์ `LINKS` ของ `install.sh`:

```bash
"btop:.config/btop"
```

แล้ว `./install.sh`

## 6. เอาออก

symlink ไม่ใช่ไฟล์จริง ลบทิ้งไฟล์ไม่หาย:

```bash
rm ~/.config/kitty
mv ~/exe/cliAi/dotFile/kitty ~/.config/kitty
```

## config ไปอยู่ที่ไหน

ดู [docs/paths.md](paths.md) — บอกครบว่าแต่ละตัวโปรแกรมมองหาที่ path ไหน
และไฟล์จริงอยู่ที่ไหนใน repo

## แก้ปัญหา

**ไอคอนเป็นสี่เหลี่ยม** — ฟอนต์ Nerd Font ยังไม่ได้ลง หรือ kitty ยังไม่ได้ reload (`ctrl+shift+F5`)

**`command not found: eza`** — เปิด terminal ใหม่ให้ zinit โหลดเสร็จก่อน ถ้ายังไม่หายลอง
`zinit delete eza-community/eza` แล้วเปิด terminal ใหม่

**เปลี่ยน config แล้วไม่มีผล** — เช็คว่า symlink ยังอยู่:

```bash
./status.sh
```

มันจะบอกว่า symlink ตัวไหนหลุด ถ้าเจอปัญหาให้รัน `./install.sh` ซ่อม (ของเดิมจะถูก backup ไม่ลบ)
