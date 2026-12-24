# Tutorial Audacity dalam tiga gaya

Tiga versi lokal berdurasi 60 detik pada 1920×1080, 30 fps: kaset (Canvas), mikrofon (Remotion) dan piringan hitam (HyperFrames). MP4 lama, preview dan master tidak didistribusikan. MP4 tersebut hanya referensi visual, bukan hasil QA pipeline baru. Ketiganya memakai AAC mono. Metadata warna Canvas dan Remotion belum memenuhi standar baru.

## Cara mencoba di Muse

1. Lampirkan `master.wav` lokal. Keempat prompt sudah memuat [naskah lengkap](naskah.txt), jadi tidak perlu mengunggah teks dua kali. Jika hanya punya file dari GitHub, gunakan rekaman sendiri beserta cuplikan sebelum dan sesudah.
2. Salin satu prompt: [Canvas](sample-01-canvas/prompt.txt), [Remotion](sample-02-remotion/prompt.txt), [HyperFrames](sample-03-hyperframes/prompt.txt) atau [bandingkan ketiganya](prompt.txt).
3. Tempel ke chat Muse. Untuk pengujian pertama di VM, pilih satu engine dahulu. MP4 dan JPG hanya referensi, tidak perlu diunggah.

Untuk membuat versi baru, gunakan skill `motion_graphics_explainer`. Pilih `canvas`, `remotion`, `hyperframes` atau `compare` untuk ketiganya. Kode yang dipakai `project.sh` ada di [template skill](https://github.com/lukmanaviccena/skills-motion-graphics-explainer/tree/main/template). Gunakan rekaman sendiri untuk produksi baru. Master WAV lokal tidak disertakan dalam Git.
