# Contoh untuk Muse

Buka prompt, siapkan bahan di baris yang sama, lalu tempel prompt ke chat Muse. Gunakan hanya bahan milik sendiri atau berizin. Jangan melampirkan token atau cache runtime.

| Contoh | Yang perlu disiapkan |
|---|---|
| [Kuis 12 + 8](kuis-anak/prompt.txt) | Rekaman [naskah](kuis-anak/naskah.txt). Maskot lokal boleh dibuat dari SVG. |
| [Tutorial Audacity](motion-graphics-explainer/README.md) | Tanpa lampiran. [Master 60 detik](motion-graphics-explainer/master.wav) sudah memuat demo sebelum dan sesudah. Pilih satu engine dahulu. |
| [Kaizen](motion-reels-studio/prompt.txt) | Rekaman [naskah](motion-reels-studio/naskah.txt) atau demo senyap. Gunakan [timeline contoh](motion-reels-studio/kaizen.json) untuk demo senyap. |
| [Semua Berhenti](threejs-story-short/prompt.txt) | Rekaman [cerita](threejs-story-short/naskah.txt) untuk enam shot. [Source dan timeline](threejs-story-short/README.md). |
| [Dokumenter 4 menit](dokumenter-resume/prompt.txt) | [Brief dan storyboard](dokumenter-resume/contoh2.txt) serta master berizin 240 detik. Interupsi hanya untuk job uji terisolasi yang disetujui. |
| [Editor lirik](vscode-lyric-studio/prompt.txt) | Audio dan lirik berizin. Sesuaikan judul, nama file dan bagian vokal bila memakai lagu lain. |
| [Uji daya apung](remotion-video/prompt.txt) | [Props](remotion-video/props.json) dan [naskah](remotion-video/naskah.txt) diambil otomatis. Lampirkan rekaman atau setujui opsi A (narasi bawaan Muse) untuk project ini. |
| [Audit kanal](youtube-agent/prompt.txt) | Enam file simulasi di [folder YouTube](youtube-agent/). Tidak perlu akun. |

## Memeriksa bahan

Untuk checkout sparse, buka folder contoh di GitHub atau jalankan `git sparse-checkout add examples` di salinan khusus bahan. Dari root checkout lengkap, jalankan `(cd examples && sha256sum -c SHA256SUMS)`. Gunakan berkas dari revisi yang sama. Installer skill tidak menyalin contoh ke CORE.

Master Audacity sudah ada di Git. Rekaman kuis, Bian, narasi telur, master dokumenter, suara Muse, lagu dan lirik pribadi tidak dilisensikan untuk distribusi publik dalam paket ini. Siapkan rekaman sendiri jika diperlukan. Jangan menyamakan audio hasil ekstraksi MP4 dengan master asli. Jangan menggunakan timing rekaman lain tanpa penyelarasan ulang.

Contoh adalah brief pengujian. Jangan anggap produksi lulus hanya karena prompt tersedia. Laporkan bila file, izin atau kemampuan VM belum mencukupi.
