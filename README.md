# muse-love

Runbook produksi video untuk Muse.

- `PANDUAN.md` — panduan aktif: setup produksi video AI lokal di Muse (preflight, workspace, Node, FFmpeg, browser per engine, Whisper, skill dan adapter, font/aset, tes akhir, benchmark, kriteria siap).
- `install-skills.sh` — pasang semua skill custom dari repo `skills-*` ke `~/workspace/custom-skills/` sekali jalan (`--check` untuk verifikasi). Dipanggil dari tahap 6b `PANDUAN.md`.
- `PANDUAN-OLD.md` — versi sebelumnya, disimpan sebagai pembanding.

Skill produksi dan adapter dibaca Muse lewat `muse.skill_search` dari `~/workspace/custom-skills/`. Jangan menjalankan blok Markdown mentah; ikuti urutan tahap dan simpan status di `state/manifest.json`.
