# muse-love

Repo privat. Unggah `PANDUAN.md` untuk setup CORE. Untuk menambahkan 65 skill custom, lampirkan juga `install-skills.sh` dalam pesan yang sama.

> Ikuti PANDUAN.md sampai laporan akhir. Gunakan kembali komponen yang lulus. Jalankan tahap 6b hanya jika installer dilampirkan. Laporkan hasil tes, fitur yang dilewati dan kendala.

CORE memakai Whisper Tiny dan menjalankan satu render per giliran. Paket analisis media, model lebih besar, Drive, engine Earshot dan benchmark HD tidak dijalankan secara default.

- `PANDUAN.md` — panduan aktif: setup produksi video AI lokal di Muse (preflight, workspace, Node, FFmpeg, browser per engine, Whisper, skill dan adapter, font/aset, tes akhir, benchmark, kriteria siap).
- `install-skills.sh` — pasang semua skill custom dari repo `skills-*` ke `~/workspace/custom-skills/` sekali jalan (`--check` untuk verifikasi). Dipanggil dari tahap 6b `PANDUAN.md`.
- `PANDUAN-OLD.md` — versi sebelumnya, disimpan sebagai pembanding.

Skill produksi dan adapter dibaca Muse lewat `muse.skill_search` dari `~/workspace/custom-skills/`. Jangan menjalankan blok Markdown mentah; ikuti urutan tahap dan simpan status di `state/manifest.json`.
