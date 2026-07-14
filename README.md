# dotFile

รวม config ของ **kitty, fastfetch, zsh, starship** ไว้ที่เดียว

ใช้ **symlink ไม่ใช่ copy** — ไฟล์จริงอยู่ใน repo นี้ที่เดียว ส่วน `~/.config/...` เป็นแค่ทางลัด
ชี้กลับมา ผลคือแก้ config ที่ไหนก็คือไฟล์เดียวกัน `git status` เห็นทันที ไม่ต้องคอย sync
ไม่มีไฟล์สองชุดให้ตกหล่น

## เอกสาร

| | |
|---|---|
| [docs/linux.md](docs/linux.md) | ติดตั้ง + ใช้งานบน Linux (Fedora) |
| [docs/macos.md](docs/macos.md) | ติดตั้ง + ใช้งานบน macOS |
| [docs/paths.md](docs/paths.md) | config แต่ละตัวไปอยู่ path ไหนบนแต่ละ OS |

## ติดตั้ง

ย่อ: ลงโปรแกรมที่ต้องใช้ก่อน (`install.sh` สร้างแค่ symlink ไม่ได้ลงโปรแกรมให้) แล้ว

```bash
git clone <repo> ~/exe/cliAi/dotFile
cd ~/exe/cliAi/dotFile
./install.sh
```

`install.sh` รันซ้ำได้ ถ้าเจอ config เดิมในเครื่องจะย้ายไปเก็บที่
`~/.dotfile-backup-<วันเวลา>/` ก่อน ไม่ลบทิ้ง

## link อะไรไปไหน

| โปรแกรมมองหาที่ | ไฟล์จริงอยู่ที่ |
|---|---|
| `~/.config/kitty` | `dotFile/kitty/` |
| `~/.config/fastfetch` | `dotFile/fastfetch/` |
| `~/.config/starship.toml` | `dotFile/starship/starship.toml` |
| `~/.zshrc` | `dotFile/zsh/.zshrc` |

kitty กับ fastfetch link ทั้งโฟลเดอร์ เพราะ config ข้างในอ้างไฟล์ข้างเคียงกันเอง
(`include ./themes/current-theme.conf`, `"source": "~/.config/fastfetch/shore.txt"`)

ดู real path จริงในเครื่อง + เช็คว่า symlink ยังไม่หลุด:

```bash
./status.sh
```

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

## หลายเครื่อง (config ต่างกัน)

ไฟล์ที่ git ตาม = **ของที่เหมือนกันทุกเครื่อง** ส่วนของที่ต่างกัน (เช่น `font_size` ที่จอ Mac
ต้องการใหญ่กว่า) ให้อยู่ในไฟล์ที่ **git ไม่ตาม** — ไฟล์หลักจะได้ไม่ถูกแก้ไปมา **ไม่มีวัน conflict**

**kitty** — สร้าง `kitty/local/<อะไรก็ได้>.conf` เขียนเฉพาะค่าที่ต้องการทับ:

```conf
font_size 14.0
```

`kitty.conf` มี `globinclude local/*.conf` ท้ายไฟล์อยู่แล้ว เครื่องที่ไม่มีโฟลเดอร์นี้ก็ไม่ error

**zsh** — สร้าง `~/.zshrc.local` (อยู่นอก repo) ใส่ของเฉพาะเครื่อง เช่น PATH ของ brew,
env ที่ทำงาน, API key ที่ไม่ควรขึ้น GitHub

**วินัย:** ก่อนลุกจากเครื่อง `git push` พอไปถึงอีกเครื่อง `git pull --rebase` ก่อนเริ่มแก้
