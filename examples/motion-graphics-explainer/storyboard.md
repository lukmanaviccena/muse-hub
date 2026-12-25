# Storyboard: Cara Mengurangi Desis Rekaman di Audacity

Waktu mengikuti timing template contoh Audacity dan brief UJI 01. Timing ini sudah dicocokkan dengan master final SHA-256 `2db4b5ad24c3da99094931cf99567e62698e7edbd80086dd9f847817806e3d22` melalui transkripsi Faster Whisper Tiny lokal dan analisis level demo. Jangkar Ctrl+A, 12 dB, Preview, OK, dan cuplikan konsisten dalam toleransi timestamp Whisper.

| Waktu | Adegan | Visual dan gerak kursor | Teks layar | Audio |
|---|---|---|---|---|
| 00,00–05,51 | Masalah | Kaset berputar, waveform ucapan, sorotan oranye pada jeda yang masih berdesis, kursor berhenti di jeda. Tidak mulai dengan paragraf judul. | Rekaman berdesis?; desis di jeda | Narasi masalah |
| 05,51–12,47 | Solusi | Gulungan berhenti; fokus beralih ke Audacity sambil mempertahankan waveform/kaset yang sama. | Kurangi desis; Cukup pakai Audacity | Narasi solusi |
| 12,47–15,69 | Impor | Berkas `Rekaman.wav` bergerak masuk; track, waveform, dan penggaris waktu muncul setelah berkas masuk. | Masukkan rekaman; Simulasi antarmuka | Narasi impor |
| 15,69–20,82 | Cari contoh desis | Jeda tanpa ucapan disorot; kursor bergerak ke jeda dan mulai menarik seleksi pada akhir adegan. | Cari jeda tanpa ucapan; Desis saja | Narasi pencarian jeda |
| 20,82–26,98 | Seleksi dan menu | Seleksi kecil selesai, tetap terlihat sebagai strip waveform saat menu dibuka; sorotan berurutan Effect → Noise Removal and Repair → Noise Reduction; kursor tiba sebelum tiap klik. | Buka Noise Reduction; Area desis tetap terpilih | Narasi seleksi/menu |
| 26,98–32,93 | Profil | Dialog Noise Reduction langkah 1; kursor ke Get Noise Profile; setelah klik label berubah menjadi profil tersimpan. Track tidak digambar sudah bersih. | Ambil profil desis; Get Noise Profile | Narasi profil |
| 32,93–36,18 | Seluruh rekaman | Tombol Ctrl+A muncul; seleksi kecil meluas menjadi seluruh track tepat saat “A” diucapkan pada timing contoh. | Pilih seluruh rekaman; Ctrl A | Narasi Ctrl+A |
| 36,18–44,33 | Terapkan efek | Dialog dibuka lagi; slider bergerak ke 12 dB sebagai nilai contoh; kursor klik Preview lebih dulu, lalu OK; angka tetap terbaca sampai dialog selesai. | Coba dulu, baru terapkan; 12 dB; nilai contoh; Preview; OK | Narasi penerapan |
| 44,33–52,63 | Tes dengar | Label Sebelum lalu Sesudah; playhead bergerak pada waveform dengan skala sama; subtitle ucapan hilang selama cuplikan demo. | Dengarkan bedanya; Sebelum; Sesudah; skala sama; Simulasi antarmuka | Narasi pengantar + cuplikan sebelum/sesudah dari master |
| 52,63–60,00 | Penutup | Indikator bergerak terlalu jauh melewati nilai contoh, lalu kembali; gulungan berhenti; pengingat ditahan sampai akhir tanpa ajakan tambahan. | Jangan berlebihan; Dengarkan dulu sebelum klik OK | Narasi penutup |

## Catatan sinkronisasi contoh

- Demo sebelum: mulai 48,1794375 detik, durasi 1,22 detik.
- Demo sesudah: mulai 51,3603125 detik, durasi 1,22 detik.
- Ctrl+A: kata “A” pada 34,175 detik.
- Angka 12: 39,250 detik; “dB” pada 39,628 detik.
- Preview: 40,474 detik. OK: 43,857 detik.
- Batas segmen cache 30 detik berada di frame 720; frame 719 adalah 29,9583 detik dan frame 720 adalah 30,0000 detik. Tidak ada transisi adegan pada batas ini dalam kode.
