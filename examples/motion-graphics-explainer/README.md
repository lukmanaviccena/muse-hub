# Tutorial Audacity dalam tiga gaya

Tiga versi lokal berdurasi 60 detik pada 1920×1080, 30 fps: kaset (Canvas), mikrofon (Remotion) dan piringan hitam (HyperFrames). MP4 lama dan preview tidak didistribusikan. MP4 tersebut hanya referensi visual, bukan hasil QA pipeline baru. Ketiganya memakai AAC mono. Metadata warna Canvas dan Remotion belum memenuhi standar baru.

## Cara mencoba di Muse

1. Tidak perlu lampiran. Keempat prompt memuat [naskah lengkap](naskah.txt) dan mengambil [master.wav](master.wav) yang sama (60 detik, PCM mono 48 kHz). SHA-256: `2db4b5ad24c3da99094931cf99567e62698e7edbd80086dd9f847817806e3d22`.
2. Salin satu prompt: [Canvas](sample-01-canvas/prompt.txt), [Remotion](sample-02-remotion/prompt.txt), [HyperFrames](sample-03-hyperframes/prompt.txt) atau [bandingkan ketiganya](prompt.txt).
3. Tempel ke chat Muse. Untuk pengujian pertama di VM, pilih satu engine dahulu. MP4 dan JPG hanya referensi, tidak perlu diunggah.

Untuk membuat versi baru, gunakan skill `motion_graphics_explainer`. Pilih `canvas`, `remotion`, `hyperframes` atau `compare` untuk ketiganya. Kode yang dipakai `project.sh` ada di [template skill](https://github.com/lukmanaviccena/skills-motion-graphics-explainer/tree/main/template). Gunakan rekaman sendiri untuk produksi baru. Master WAV resmi disertakan di Git. Prompt produksi memakai profil Muse 1280×720, 24 fps.

Bahan pendamping: [storyboard Canvas](storyboard.md), [timing ketiga engine](timing.json), [subtitle](subtitle.srt) dan [timestamp kata](timestamp-kata.json). Awal kata mengikuti rekaman. Akhir kata bersifat provisional. Untuk audio lain, buat timing baru.
