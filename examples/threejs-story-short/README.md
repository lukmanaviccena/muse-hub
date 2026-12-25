# Semua Berhenti

[Naskah](naskah.txt) · [Storyboard](storyboard.md) · [Prompt](prompt.txt) · [Enam shot JS](shots/) · [Timeline](timeline.json) · [Kata](words.json) · [Caption](captions.ass)

Contoh dari produksi 720×1280, 24 fps, 967 frame. Rekaman acuan 40,28 detik tidak disertakan. Waktu beberapa kata hasil pemisahan token merupakan estimasi. Untuk suara lain, verifikasi ucapan, buat timing baru dan sesuaikan gerakan dengan kata jangkar. Jangan mengganti folder `shots/` bawaan skill.

Salin enam JS ke `examples/` pada project baru yang dibuat sesuai SKILL.md. Tinjau kode dahulu. Dari root project dengan environment CORE aktif:

```bash
set -euo pipefail
for id in s01 s02 s03 s04 s05 s06; do
  node --check "examples/$id.js"
  "$P/python-venv/bin/python" scripts/merge.py "examples/$id.js" "work/$id.html"
done
bash scripts/render.sh continuity work/cuts.json work/s01.html work/s02.html work/s03.html work/s04.html work/s05.html work/s06.html
```

Contoh memakai kit standar, bukan varian papan toko berbahasa Indonesia. Node anak, polisi, kereta dan mobil terdaftar untuk pemeriksaan posisi. Mobil tersembunyi di shot pertama sudah diposisikan di titik masuk shot kedua. `continuity` membandingkan batas ideal adegan, bukan pose setiap anggota badan. Periksa frame sebelum dan sesudah cut di MP4, termasuk langkah anak, tangan polisi dan ruang caption. Gunakan revisi baru jika mengubah JS atau timing.
