# muse-love

Repo privat. Unggah `PANDUAN.md` dan `install-skills.sh` ke Muse dalam satu pesan, lalu beri perintah:

> Ikuti PANDUAN.md dari lampiran. Jalankan semua tahap sampai tahap 8, termasuk pemasangan 65 skill dengan install-skills.sh di tahap 6b. Laporkan hasil verifikasi dan tahap yang tertunda.

- `PANDUAN.md` — panduan aktif: setup produksi video AI lokal di Muse (preflight, workspace, Node, FFmpeg, browser per engine, Whisper, skill dan adapter, font/aset, tes akhir, benchmark, kriteria siap).
- `install-skills.sh` — pasang semua skill custom dari repo `skills-*` ke `~/workspace/custom-skills/` sekali jalan (`--check` untuk verifikasi). Dipanggil dari tahap 6b `PANDUAN.md`.
- `PANDUAN-OLD.md` — versi sebelumnya, disimpan sebagai pembanding.

Skill produksi dan adapter dibaca Muse lewat `muse.skill_search` dari `~/workspace/custom-skills/`. Jangan menjalankan blok Markdown mentah; ikuti urutan tahap dan simpan status di `state/manifest.json`.
