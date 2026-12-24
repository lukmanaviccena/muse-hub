# muse-love

Setup produksi video di Muse. Semua repo dapat dibaca lewat HTTPS tanpa login, token atau unggahan manual.

## Satu perintah di chat Muse

> Jalankan setup lengkap dari https://github.com/lukmanaviccena/muse-love. Clone `main` lewat HTTPS ke `~/workspace/production-video/sources/muse-love` jika belum ada. Baca `PANDUAN.md` pada commit tersebut, audit skrip, lalu ikuti panduan sampai laporan akhir termasuk tahap 6b dan 8a. Gunakan kembali komponen yang lulus. Verifikasi 65 skill dan discovery Muse. Laporkan kendala tanpa mengubah file pengguna.

- **Lengkap (default):** CORE dengan 27 skill utama dan adapter, ditambah 65 skill dari enam repo. Target 92 skill, bukan 92 engine.
- **CORE saja:** tambahkan “CORE saja, lewati tahap 6b” pada perintah tadi.
- **Lanjutkan:** “Baca manifest terakhir dan lanjutkan setup dengan profil yang sama. Uji ulang yang gagal atau tertunda tanpa instalasi ulang komponen yang lulus.”

`PANDUAN.md` adalah instruksi untuk agen Muse. `install-skills.sh` hanya memasang 65 skill, bukan runtime, model atau browser. `muse-file-manager` merupakan aplikasi Space terpisah. `PANDUAN-OLD.md` hanya arsip.

## Verifikasi tahap 6b

Setelah tahap 3, installer menggunakan Git, Bash dan Python dengan PyYAML. Revisi enam repo dikunci di `install-skills.sh`. Simpan sumber lokal untuk pemeriksaan offline. Jika ada konflik versi, periksa perbedaannya sebelum memindahkan berkas. Jangan reset atau hapus folder lama.

```bash
set -euo pipefail
source "$HOME/workspace/production-video/config/production.env"
bash "$P/sources/muse-love/install-skills.sh" --check
```

Hasil yang diharapkan: `OK: 65 skill terpasang dan valid`. Periksa juga 65 nama lewat `muse.skill_search`. Tes render dan penggunaan tiap skill berbeda dari tes instalasi.
