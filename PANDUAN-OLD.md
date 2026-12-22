# PANDUAN SETUP LINGKUNGAN PRODUKSI VIDEO AI

## Cara memakai file ini

Upload file ini ke asisten AI kamu, lalu perintahkan:

> **"Jalankan semua langkah di file ini dari awal sampai selesai, sampai lingkungan saya siap produksi video. Kerjakan tahap demi tahap, verifikasi setiap tahap, dan laporkan hasilnya. Jangan berhenti di tengah kecuali ada langkah yang butuh keputusan saya."**

File ini berisi instruksi lengkap untuk AI: menyiapkan semua tools produksi video versi terbaru, skill-skill pendukungnya, font, dan perpustakaan sound effect — persis seperti setup yang sudah terbukti jalan. Kamu tidak perlu menjelaskan apa-apa lagi.

---

## Untuk AI yang membaca file ini — aturan main

1. **Kamu yang mengerjakan, bukan menyuruh user.** Jalankan sendiri semua perintah lewat terminal yang kamu punya.
2. **Jelaskan dulu secara singkat** sistem yang kamu temukan (OS, CPU, RAM, disk, tools yang sudah ada) sebelum mulai install.
3. **Install HANYA yang ada di daftar ini.** Jangan menambah runtime/tool lain (misalnya Deno, Go, Rust, pnpm, Yarn) kecuali user memintanya secara eksplisit.
4. **Semua tools persisten disimpan di `~/tools`** (di dalam home directory user), JANGAN menimpa binary sistem. Binary sistem bawaan OS sering berada di lokasi read-only dan akan hilang/tertulis ulang saat sistem diperbarui.
5. **Python wajib pakai virtual environment (venv).** Python sistem di Ubuntu dikelola OS (`externally-managed`) — jangan pernah `pip install` ke sistem.
6. **Selalu ambil versi TERBARU** dari sumber resmi pada saat kamu menjalankan panduan ini. Nomor versi yang tertulis di bawah hanyalah contoh hasil per 9 Desember 2026.
7. **Verifikasi setiap tahap** (jalankan perintah `--version` / tes fungsi) sebelum lanjut ke tahap berikutnya. Laporkan progres ke user di setiap tahap besar.
8. **Jangan menghapus file milik user** dalam proses apa pun. Kalau ada unduhan gagal/putus, ulangi dengan sabar — lihat Tahap 6 untuk teknik unduh file besar yang anti-putus.
9. Lingkungan target: Linux (Ubuntu) x86_64, tanpa GPU — semua proses jalan di CPU.

---

## TAHAP 0 — Cek sistem

Jalankan dan laporkan ke user:

```bash
cat /etc/os-release | head -3
uname -m && nproc && free -h | head -2 && df -h ~ | tail -1
python3 --version; node --version 2>/dev/null; ffmpeg -version 2>/dev/null | head -1
```

Catat: versi Python & Node bawaan sistem, ada/tidaknya FFmpeg, dan sisa ruang disk (dibutuhkan ±10 GB untuk semua tools + model AI).

---

## TAHAP 1 — Fondasi: Node.js, npm, dan Python venv versi terbaru

Sistem bawaan tidak bisa ditimpa, jadi bangun toolchain sendiri di `~/tools`.

**1a. Node.js LTS terbaru + npm terbaru:**

```bash
mkdir -p ~/tools/dl && cd ~/tools/dl
# ambil versi LTS terbaru dari situs resmi nodejs.org
NODE_VER=$(curl -s https://nodejs.org/dist/index.json | python3 -c "import json,sys; print([r['version'] for r in json.load(sys.stdin) if r['lts']][0])")
curl -fsSL -o node.tar.xz "https://nodejs.org/dist/${NODE_VER}/node-${NODE_VER}-linux-x64.tar.xz"
mkdir -p ~/tools/node-dist && tar -xJf node.tar.xz -C ~/tools/node-dist --strip-components=1
ln -sfn ~/tools/node-dist ~/tools/node
export PATH="$HOME/tools/node/bin:$PATH"
node --version
# update npm ke versi paling terbaru
npm install -g --prefix ~/tools/node-dist npm@latest
npm --version
```

Hasil contoh (9 Des 2026): Node v26.15.0 LTS, npm 12.2.3.

**1b. Python venv + pip terbaru:**

```bash
python3 -m venv ~/tools/venv
~/tools/venv/bin/pip install --upgrade pip
~/tools/venv/bin/pip --version
```

Hasil contoh: pip 26.3. Semua install Python berikutnya WAJIB lewat `~/tools/venv/bin/pip`.

---

## TAHAP 2 — FFmpeg versi terbaru

FFmpeg bawaan apt biasanya tertinggal jauh. Pakai build statis GPL terbaru dari **BtbN FFmpeg-Builds** (build master harian — lebih baru dari rilis stabil terakhir, dan sudah termasuk libx264, libx265, libass, freetype):

```bash
mkdir -p ~/tools/dl && cd ~/tools/dl
curl -fsSL -o ffmpeg.tar.xz https://github.com/BtbN/FFmpeg-Builds/releases/download/latest/ffmpeg-master-latest-linux64-gpl.tar.xz
tar -xJf ffmpeg.tar.xz
mv ffmpeg-master-latest-linux64-gpl ~/tools/ffmpeg-dist
ln -sfn ~/tools/ffmpeg-dist ~/tools/ffmpeg
~/tools/ffmpeg/bin/ffmpeg -version | head -1
```

Abaikan peringatan `Cannot change ownership` saat ekstrak — itu tidak berpengaruh. Verifikasi: versi harus berupa build master bertanggal hari ini (format `N-xxxxx-gxxxx-YYYYMMDD`). Jangan menghapus FFmpeg sistem; yang baru ini hidup berdampingan di `~/tools/ffmpeg`.

---

## TAHAP 3 — Skill FFmpeg (ffmpeg-skill)

Skill ini memberi AI 41 tools edit video/audio lokal (cut, join, reframe, caption, loudness, export platform, dll) yang berjalan di atas FFmpeg + Python (stdlib saja, tanpa API key).

```bash
git clone --depth 1 https://github.com/kajisho5/ffmpeg-skill ~/workspace/custom-skills/ffmpeg-skill
cd ~/workspace/custom-skills/ffmpeg-skill
# pangkas folder non-fungsional agar ramping (dari ±120 MB jadi ±5 MB)
rm -rf .git demos site docs tests assets evals brand .github benchmarks fuzz .claude .clusterfuzzlite changelog.d CHANGELOG.md README.ja.md
# audit cepat: pastikan tidak ada pola berbahaya di script
grep -rn -E "curl |wget |os\.system|eval\(|shell=True" scripts/ | grep -v "rmtree\|#" | head
# tes fungsi (doctor) — FFmpeg baru harus ada di PATH
export PATH="$HOME/tools/ffmpeg/bin:$PATH"
python3 scripts/_contract.py doctor
```

Target hasil doctor: `0 required missing` (contoh: 94 capabilities). Dua yang boleh hilang di tahap ini: `external:whisper` dan `external:parakeet` — whisper akan terpasang di Tahap 6. Syarat skill: FFmpeg 6.1+ dan Python 3.10+ (sudah terpenuhi).

> Kalau folder custom skill di sistem AI kamu berbeda, sesuaikan tujuannya — intinya folder `ffmpeg-skill` (berisi `SKILL.md`, `scripts/`, `references/`, `templates/`) harus berada di lokasi skill yang dibaca AI kamu.

---

## TAHAP 4 — yt-dlp versi terbaru (standalone binary)

Untuk mengunduh video/audio referensi. Pakai binary standalone resmi (sudah termasuk Python di dalamnya) dan **verifikasi checksum SHA256**:

```bash
YT_VER=$(curl -s https://api.github.com/repos/yt-dlp/yt-dlp/releases/latest | python3 -c "import json,sys; print(json.load(sys.stdin)['tag_name'])")
mkdir -p ~/tools/bin && cd /tmp
curl -fsSL -o yt-dlp_linux "https://github.com/yt-dlp/yt-dlp/releases/download/${YT_VER}/yt-dlp_linux"
curl -fsSL -o SHA2-256SUMS "https://github.com/yt-dlp/yt-dlp/releases/download/${YT_VER}/SHA2-256SUMS"
grep "yt-dlp_linux$" SHA2-256SUMS | sha256sum -c -        # harus keluar: OK
mv yt-dlp_linux ~/tools/bin/yt-dlp && chmod +x ~/tools/bin/yt-dlp
~/tools/bin/yt-dlp --version
```

Hasil contoh: 2026.12.06. Update di masa depan cukup dengan `yt-dlp -U`.

---

## TAHAP 5 — Remotion global + skill resminya

Remotion adalah framework video berbasis React — video dibuat sebagai kode, lalu dirender jadi MP4.

**5a. Install CLI secara global** (di toolchain persisten, supaya perintah `remotion` bisa dipakai dari folder mana pun):

```bash
export PATH="$HOME/tools/node/bin:$PATH"
npm install -g --prefix ~/tools/node-dist @remotion/cli@latest
remotion --version        # contoh: @remotion/cli 4.0.549
```

Catatan npm versi baru: untuk install di dalam project, flag `--allow-scripts` tidak berlaku — daftarkan paket yang boleh menjalankan script (mis. `esbuild`) lewat field `"allowScripts"` di `package.json` project.

**5b. Install skill resmi Remotion** (dari repo `remotion-dev/skills`):

```bash
mkdir -p /tmp/remotion-skills-test && cd /tmp/remotion-skills-test
remotion skills add
# perintah itu memasang 14 skill ke folder ./agent/skills — salin ke folder custom skill AI kamu:
cp -r agent/skills/remotion-* ~/workspace/custom-skills/
ls ~/workspace/custom-skills/
```

14 skill-nya: remotion-best-practices, remotion-captions, remotion-create, remotion-docs, remotion-elements, remotion-interactivity, remotion-license, remotion-maps, remotion-markup, remotion-multimedia, remotion-render, remotion-saas, remotion-studio, remotion-upgrade.

**5c. Download browser render-nya sekarang** (Chrome Headless Shell ±100 MB), supaya render pertama nanti tidak terpotong unduhan:

```bash
remotion browser ensure
```

---

## TAHAP 6 — OpenAI Whisper + model turbo

Whisper untuk transkrip audio otomatis (dasar pembuatan caption & sinkronisasi scene). Install dari repo GitHub resmi, pakai PyTorch versi CPU (mesin tanpa GPU — JANGAN biarkan pip mengunduh dependensi CUDA/NVIDIA yang berukuran ber-GB):

```bash
V=~/tools/venv/bin
$V/pip install --upgrade torch --index-url https://download.pytorch.org/whl/cpu
$V/pip install --upgrade "git+https://github.com/openai/whisper.git"
$V/whisper --help | head -3
$V/python -c "import whisper; print(whisper.load_model('turbo', device='cpu'))"   # sekaligus mengunduh model
ls -lh ~/.cache/whisper/    # harus ada large-v3-turbo.pt ±1,6 GB
```

Hasil contoh: openai-whisper 20250625, torch 2.15.0+cpu, triton 3.9.0. Model `turbo` = large-v3-turbo (±807 juta parameter): akurasi nyaris setara model terbesar, jauh lebih cepat — pilihan maksimal untuk CPU.

**⚠️ Teknik unduh anti-putus (PENTING, sudah terbukti):** koneksi ke server PyPI/OpenAI kadang memutus transfer tunggal berukuran besar (gejala: unduhan wheel `triton` ±286 MB selalu putus di titik yang sama, dan resume pip tidak menambah byte). Kalau itu terjadi, unduh file-nya secara manual per potongan HTTP Range lalu gabungkan:

```bash
# contoh pola: pecah file besar jadi potongan ±32 MiB
URL="<url file besar>"; TOTAL=<ukuran total byte>; CHUNK=33554432; i=0; START=0
while [ $START -lt $TOTAL ]; do
  END=$((START+CHUNK-1)); [ $END -ge $TOTAL ] && END=$((TOTAL-1))
  curl -s --retry 5 --retry-all-errors -r ${START}-${END} -o part_$(printf %02d $i) "$URL"
  START=$((END+1)); i=$((i+1))
done
cat part_* > file-utuh
```

- Untuk wheel `.whl`: verifikasi dengan `python3 -m zipfile -t file.whl`, lalu install dari file lokal: `pip install ./file.whl`.
- Untuk model Whisper: file resmi `large-v3-turbo.pt` berukuran **1.617.941.637 byte**, dari `https://openaipublic.azureedge.net/main/whisper/models/aff26ae408abcba5fbf8813c21e62b0941638c5f6eebfb145be0c9839262a19a/large-v3-turbo.pt`, SHA256 resmi: `aff26ae408abcba5fbf8813c21e62b0941638c5f6eebfb145be0c9839262a19a`. Setelah digabung, cek `sha256sum` — harus cocok — lalu pindahkan ke `~/.cache/whisper/large-v3-turbo.pt` dan tes `load_model('turbo')`.
- Hapus folder potongan-potongan unduhan setelah file utuh terverifikasi.

---

## TAHAP 7 — Font untuk teks video

Font bawaan sistem (DejaVu, Noto) kaku untuk video. Install 10 family Google Fonts (lisensi OFL, bebas komersial) yang cocok untuk konten video & media sosial:

```bash
mkdir -p ~/.local/share/fonts/google-fonts
# unduh TTF tiap family dari Google Fonts API (User-Agent sederhana agar dapat format .ttf)
# families: Poppins, Montserrat, Baloo 2, Fredoka, Bangers, Luckiest Guy, Rubik, Nunito, Quicksand, Anton
# cara: untuk tiap family, ambil CSS dari https://fonts.googleapis.com/css2?family=<Family>:wght@<bobot>
# lalu unduh semua URL .ttf di dalamnya ke folder di atas.
fc-cache -f ~/.local/share/fonts
fc-list | grep -iE "poppins|baloo|fredoka" | head    # verifikasi terdaftar
```

Bobot yang disarankan: Poppins 400/600/700/800 · Montserrat 400/600/700/800/900 · Baloo 2 500/600/700/800 · Fredoka 400/500/600/700 · Rubik 400/600/700/800 · Nunito 400/700/800/900 · Quicksand 500/600/700 · Bangers, Luckiest Guy, Anton masing-masing 400. Total ±31 file, ±5 MB. Font sistem ini otomatis terbaca oleh Remotion (Chrome headless) dan FFmpeg (drawtext/subtitle).

---

## TAHAP 8 — Perpustakaan sound effect

Simpan semua di `~/workspace/sound-effects/`.

**8a. Paket asli Kenney (CC0 — bebas pakai termasuk komersial).** Situs kenney.nl memblokir unduhan otomatis, jadi ambil dari mirror resmi OpenGameArt:

```bash
mkdir -p ~/workspace/sound-effects/unduhan && cd ~/workspace/sound-effects/unduhan
UA="Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0 Safari/537.36"
curl -sL -A "$UA" -o ui.zip       "https://opengameart.org/sites/default/files/UI%20Sound%20Library.zip"
curl -sL -A "$UA" -o rpg.zip      "https://opengameart.org/sites/default/files/rpg_sound_pack.zip"
curl -sL -A "$UA" -o iface.zip    "https://opengameart.org/sites/default/files/kenney_interfaceSounds.zip"
curl -sL -A "$UA" -o scifi.zip    "https://opengameart.org/sites/default/files/sci-fi_sounds.zip"
for z in *.zip; do mkdir -p "${z%.zip}"; unzip -q -o "$z" -d "${z%.zip}" && rm "$z"; done
find . -type f \( -iname '*.ogg' -o -iname '*.mp3' -o -iname '*.wav' \) | wc -l   # ±680 file
```

**8b. Dua belas efek dasar hasil sintesis FFmpeg** (untuk kebutuhan yang paling sering dipakai: ding jawaban benar, buzz salah, beep countdown, fanfare, pop, klik, boing, whoosh, sweep naik/turun, sparkle). Buat dengan FFmpeg baru (`export PATH="$HOME/tools/ffmpeg/bin:$PATH"`, jalankan di folder `~/workspace/sound-effects/`):

```bash
ffmpeg -y -v error -f lavfi -i "sine=frequency=900:duration=0.12" -af "aeval=val(0)*exp(-40*t),afade=t=out:st=0.05:d=0.07,volume=2" pop.wav
ffmpeg -y -v error -f lavfi -i "sine=frequency=1000:duration=0.15" -af "afade=t=in:st=0:d=0.01,afade=t=out:st=0.1:d=0.05" beep-countdown.wav
ffmpeg -y -v error -f lavfi -i "sine=frequency=1500:duration=0.4" -af "afade=t=in:st=0:d=0.01,afade=t=out:st=0.3:d=0.1" beep-final.wav
ffmpeg -y -v error -f lavfi -i "anoisesrc=duration=0.05:color=white" -af "highpass=f=2000,aeval=val(0)*exp(-80*t),volume=1.5" klik.wav
ffmpeg -y -v error -f lavfi -i "anoisesrc=duration=0.7:color=white" -af "bandpass=f=900:width_type=h:w=700,afade=t=in:st=0:d=0.3,afade=t=out:st=0.35:d=0.35,volume=1.4" whoosh.wav
ffmpeg -y -v error -f lavfi -i "aevalsrc=0.5*sin(2*PI*140*t)+0.25*sin(2*PI*280*t)+0.15*sin(2*PI*420*t):duration=0.45" -af "tremolo=f=25:d=0.4,afade=t=out:st=0.35:d=0.1" buzz-salah.wav
ffmpeg -y -v error -f lavfi -i "aevalsrc=sin(2*PI*(300*t+1100*t*t)):duration=0.5" -af "afade=t=in:st=0:d=0.08,afade=t=out:st=0.35:d=0.15,volume=1.1" sweep-naik.wav
ffmpeg -y -v error -f lavfi -i "aevalsrc=sin(2*PI*(1400*t-1100*t*t)):duration=0.5" -af "afade=t=in:st=0:d=0.08,afade=t=out:st=0.35:d=0.15,volume=1.1" sweep-turun.wav
ffmpeg -y -v error -f lavfi -i "aevalsrc=sin(2*PI*380*t+7*sin(2*PI*3.2*t)*exp(-4*t)):duration=0.4" -af "afade=t=out:st=0.3:d=0.1,volume=1.4" boing.wav
```

Tiga sisanya (dua nada & arpeggio) memakai `filter_complex` dengan beberapa sumber `sine` yang di-`adelay` lalu `amix`: `ding-benar.wav` (1047 Hz lalu 1568 Hz), `sparkle-magic.wav` (1568/2093/2637 Hz berurutan cepat), `fanfare-sukses.wav` (523/659/784/1047 Hz arpeggio naik). Polanya sama dengan perintah di atas — susun, beri fade-out, dan verifikasi durasinya dengan `ffprobe`.

---

## TAHAP 9 — Verifikasi akhir (wajib semua hijau)

Jalankan seluruh daftar cek ini dan laporkan tabelnya ke user:

```bash
export PATH="$HOME/tools/node/bin:$HOME/tools/ffmpeg/bin:$HOME/tools/bin:$PATH"
node --version && npm --version
remotion --version
ffmpeg -version | head -1
yt-dlp --version
~/tools/venv/bin/pip --version
~/tools/venv/bin/whisper --help | head -1
ls -lh ~/.cache/whisper/large-v3-turbo.pt
python3 ~/workspace/custom-skills/ffmpeg-skill/scripts/_contract.py doctor | tail -4
ls ~/workspace/custom-skills/                       # ffmpeg-skill + 14 skill remotion-*
fc-list | grep -ci poppins                          # font terbaca
find ~/workspace/sound-effects -type f \( -iname '*.wav' -o -iname '*.ogg' -o -iname '*.mp3' \) | wc -l   # ±692
df -h ~ | tail -1
```

Lalu **tes fungsi mini** sebagai bukti akhir:
1. Transkrip satu file audio pendek dengan Whisper turbo — harus keluar teks.
2. Buat project Remotion contoh satu composition sederhana (format bebas — vertikal atau horizontal sama saja), render satu gambar diam (`remotion still`) dan 3 detik video — harus berhasil tanpa mengunduh apa pun lagi.
3. Probe hasil render dengan `ffprobe` — resolusi dan frame rate sesuai composition, codec H.264 + AAC.

Kalau semua lolos: nyatakan **"Siap produksi"** ke user. Setup selesai di sini — panduan ini memang hanya mencakup instalasi tools; cara memproduksi videonya (format, alur, standar kualitas) adalah keputusan user di luar panduan ini.

---

*Panduan ini disusun dari proses setup nyata yang berhasil dijalankan end-to-end pada 9 Desember 2026 (Ubuntu 24.04, 4 vCPU, RAM 8 GB, tanpa GPU), termasuk pembuatan satu video utuh dengan seluruh tools di atas.*
