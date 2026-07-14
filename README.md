# dotFile

รวม config ของ **kitty, fastfetch, zsh, starship** ไว้ที่เดียว

ใช้ **symlink ไม่ใช่ copy** — ไฟล์จริงอยู่ใน repo นี้ที่เดียว ส่วน `~/.config/...` เป็นแค่ทางลัด
ชี้กลับมา ผลคือแก้ config ที่ไหนก็คือไฟล์เดียวกัน `git status` เห็นทันที ไม่ต้องคอย sync
ไม่มีไฟล์สองชุดให้ตกหล่น

## ติดตั้ง

| ระบบ | คู่มือ |
|---|---|
| Linux (Fedora) | [docs/linux.md](docs/linux.md) |
| macOS | [docs/macos.md](docs/macos.md) |

ย่อ: ลงโปรแกรมที่ต้องใช้ก่อน (`install.sh` สร้างแค่ symlink ไม่ได้ลงโปรแกรมให้) แล้ว

```bash
git clone <repo> ~/exe/cliAi/dotFile
cd ~/exe/cliAi/dotFile
./install.sh
```

`install.sh` รันซ้ำได้ ถ้าเจอ config เดิมในเครื่องจะย้ายไปเก็บที่
`~/.dotfile-backup-<วันเวลา>/` ก่อน ไม่ลบทิ้ง

## link อะไรไปไหน

| ในเครื่อง | ชี้มาที่ |
|---|---|
| `~/.config/kitty` | `kitty/` |
| `~/.config/fastfetch` | `fastfetch/` |
| `~/.config/starship.toml` | `starship/starship.toml` |
| `~/.zshrc` | `zsh/.zshrc` |

kitty กับ fastfetch link ทั้งโฟลเดอร์ เพราะ config ข้างในอ้างไฟล์ข้างเคียงกันเอง
(`include ./themes/current-theme.conf`, `"source": "~/.config/fastfetch/shore.txt"`)

## ใช้งาน

```bash
cd ~/exe/cliAi/dotFile
git status                        # แก้ config อะไรไปบ้าง
git add -A && git commit -m "..."  # เก็บไว้
git checkout -- kitty/            # ไม่ชอบ ก็ย้อนกลับ

./kitty-theme.sh                  # ดู theme ที่มี (* = ใช้อยู่)
./kitty-theme.sh Duckbones        # สลับ theme
```

⚠️ **อย่ากด Enter ใน `kitten themes`** — มันจะรื้อ layout `themes/` ทิ้ง ใช้ `./kitty-theme.sh` แทน
(รายละเอียดใน [docs/linux.md](docs/linux.md#4-เปลี่ยน-theme-ของ-kitty))
