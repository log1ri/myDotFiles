# dotFile

รวม dotfiles ไว้ที่เดียว ใช้ **symlink** ไม่ใช่ copy — ไฟล์จริงอยู่ใน repo นี้ที่เดียว
ส่วน `~/.config/...` เป็นแค่ทางลัดชี้กลับมา แก้ config ที่ไหนก็คือไฟล์เดียวกัน
`git status` เห็นทันที ไม่ต้องคอย sync

## มีอะไรบ้าง

| ในเครื่อง | ชี้มาที่ |
|---|---|
| `~/.config/kitty` | `kitty/` |
| `~/.config/fastfetch` | `fastfetch/` |
| `~/.config/starship.toml` | `starship/starship.toml` |
| `~/.zshrc` | `zsh/.zshrc` |

kitty กับ fastfetch link ทั้งโฟลเดอร์ เพราะ config ข้างในอ้างไฟล์ข้างเคียงกันเอง
(`include current-theme.conf`, `"source": "~/.config/fastfetch/shore.txt"`)

## ใช้บนเครื่องใหม่

```bash
git clone <repo> ~/exe/cliAi/dotFile
cd ~/exe/cliAi/dotFile
./install.sh
```

`install.sh` รันซ้ำได้ ถ้าเจอ config เดิมอยู่ในเครื่อง จะย้ายไปเก็บที่
`~/.dotfile-backup-<วันเวลา>/` ก่อน ไม่ลบทิ้ง

ต้องมีติดเครื่องด้วย: `kitty`, `fastfetch`, `starship`, `zsh` + `zinit`
(zinit ติดตั้งตัวเองอัตโนมัติตอนเปิด zsh ครั้งแรก) และฟอนต์ `JetBrainsMono Nerd Font`

## แก้ config

แก้ตรงไหนก็ได้ — `~/.config/kitty/kitty.conf` กับ `dotFile/kitty/kitty.conf` คือไฟล์เดียวกัน

```bash
cd ~/exe/cliAi/dotFile
git status          # เห็นว่าแก้อะไรไป
git add -A && git commit -m "kitty: ..."
```

## เปลี่ยน theme ของ kitty

theme ทั้งหมดเก็บใน `kitty/themes/` ตัวที่ใช้อยู่คือ `themes/current-theme.conf`
ซึ่ง `kitty.conf` include ไว้ เปลี่ยน theme = ทับไฟล์นั้น

```bash
cp kitty/themes/Duckbones.conf kitty/themes/current-theme.conf
# แล้วกด ctrl+shift+F5 ใน kitty เพื่อ reload
```

ไม่ชอบก็ `git checkout -- kitty/` กลับ theme เดิม

**อย่าใช้ `kitten themes`** — มันจะเขียน `current-theme.conf` ลง `kitty/` (นอก `themes/`)
แล้วแก้บรรทัด `include` ทิ้ง ทำให้ layout นี้พัง ถ้าอยากได้ theme ใหม่ให้โหลด `.conf`
มาวางใน `themes/` เอง

## เพิ่ม config ตัวใหม่

สมมติจะเพิ่ม `btop`:

```bash
mv ~/.config/btop ~/exe/cliAi/dotFile/btop     # ย้ายของจริงเข้ามา
```

แล้วเติมบรรทัดนี้ในอาร์เรย์ `LINKS` ของ `install.sh`:

```bash
"btop:.config/btop"
```

จากนั้นรัน `./install.sh` — มันจะสร้าง symlink ให้เอง

## เอาออก (ถ้าไม่อยากใช้แล้ว)

ลบ symlink แล้วย้ายไฟล์กลับที่เดิม ลบ symlink ไม่ทำให้ไฟล์จริงหาย

```bash
rm ~/.config/kitty
mv ~/exe/cliAi/dotFile/kitty ~/.config/kitty
```
