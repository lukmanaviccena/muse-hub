# Muse Love

Siapkan Muse sekali untuk membuat video dan menganalisis konten YouTube. Runtime, browser, model dan font dipakai lagi dari workspace. Setiap produksi punya folder terpisah. Tidak perlu GPU fisik.

## Mulai di chat Muse

**Setup lengkap**

[Prompt instalasi baru](setup-fresh.txt) untuk menyiapkan 44 skill dan memeriksa 50 preset. Pengujian produksi dilakukan terpisah. Versi singkat:

> Siapkan Muse Love dari https://github.com/lukmanaviccena/muse-love. Untuk instalasi baru, clone main via HTTPS dengan --depth 1 --filter=blob:none --sparse ke ~/workspace/production-video/sources/muse-love. Jangan menimpa folder lama. Baca PANDUAN.md dari commit yang sama dengan installer, laporkan preflight, lalu jalankan setup lengkap sampai tes akhir. Jangan unggah file saya.

**CORE saja**

> Ikuti setup Muse Love, tetapi lewati tahap 6b. Simpan profil CORE saja di manifest.

**Lanjutkan**

> Baca manifest terakhir. Gunakan rilis yang tercatat. Periksa komponen yang sudah lulus, lanjutkan yang tertunda tanpa instalasi ulang.

**Perbarui skill**

> Bandingkan instalasi saya dengan rilis main Muse Love di folder baru. Tampilkan rencana upgrade dan konflik. Tunggu izin sebelum memindahkan folder. Jangan mengubah CORE, project atau ekspor.

[Ikuti panduan teknis](PANDUAN.md) untuk setup, migrasi dan diagnosis. Installer hanya mengelola skill tambahan. Tidak perlu token GitHub, lampiran atau muse-file-manager untuk setup publik. Checkout ringan hanya mengambil file root jika server mendukung filter. Ambil contoh terpilih dengan `git sparse-checkout add examples/kuis-anak` atau buka langsung di GitHub.

## Kemampuan dan target verifikasi

Target **44 skill** (27 CORE dan 17 custom dari tujuh repo) setelah setup lengkap. Hitung hasil pencarian Muse, bukan hanya jumlah folder. Kelulusan instalasi tidak menjamin render berhasil di VM.

| Grup | Jumlah | Fungsi |
|---|---:|---|
| CORE | 27 | Produksi, render, transkripsi dan panduan alat |
| kuis_anak | 1 | Kuis vertikal 1080×1920, 30 fps |
| motion_graphics_explainer | 1 | Canvas, Remotion, HyperFrames, vertikal atau perbandingan |
| motion_reels_studio | 1 | Reels 2D dengan caption per kata, Python CPU tanpa browser |
| threejs_story_short | 1 | Cerita 3D per shot, SwiftShader |
| vscode_lyric_studio | 1 | Tipografi lirik dari audio dan teks pengguna |
| remotion_video | 1 | [50 preset kreatif](https://github.com/lukmanaviccena/skills-remotion-video/blob/a6e6a9be2644ffd2e2b0a512cf8f0f4fd590c112/custom-skills/remotion_video/catalog.md) dalam lima kategori, bukan 50 renderer |
| YouTube | 11 | Analisis data lokal, naskah, strategi dan metadata |

**Nama CORE**

- video_production, ffmpeg_skill, openai_whisper, earshot (adapter, CLI opsional).
- remotion_best_practices, remotion_captions, remotion_create, remotion_docs, remotion_elements, remotion_interactivity, remotion_license, remotion_maps, remotion_markup, remotion_multimedia, remotion_render, remotion_saas, remotion_studio, remotion_upgrade.
- hyperframes, hyperframes_cli, hyperframes_registry, media_use, reverse_any_video, style_sampling, remotion_to_hyperframes, figma, slideshow.

**Nama YouTube**

yt_audit, yt_chapters, yt_comment, yt_edit, yt_package, yt_plan, yt_retention, yt_script, yt_seo, yt_shorts, yt_viral.

## Produksi dan contoh

Mulai dari [bahan dan prompt](examples/README.md). Buka [inventaris dan checksum](examples/SHA256SUMS) untuk memeriksa berkas rilis. Profil umum 1280×720 atau 720×1280 pada 24 fps, maksimal 30 fps. Gunakan satu worker. Tutup Whisper sebelum render. Jalankan satu job berat per giliran. Mulai render tanpa ambang RAM, swap, CPU atau disk. Metrik VM opsional. Project di `~/workspace/production-video/projects/<slug>/`, hasil di `~/workspace/your_files/<slug>/`.

## Installer tahap 6b

Jalankan dari folder rilis yang diperiksa, dengan Bash, Git, Python 3.10+ dan PyYAML dari CORE. Pilih satu tindakan sesuai kebutuhan.

| Perintah | Hasil |
|---|---|
| `bash install-skills.sh` | Pasang yang hilang. Tolak konflik dan migrasi implisit. |
| `bash install-skills.sh --check` | Verifikasi offline terhadap cache. Harapkan OK: 17 skill terpasang dan valid. |
| `bash install-skills.sh --plan-upgrade` | Isi cache bila perlu, tampilkan tambahan, pembaruan, arsip dan konflik. |
| `bash install-skills.sh --upgrade` | Setelah rencana disetujui, simpan backup lalu aktifkan revisi baru. |
| `bash install-skills.sh --rollback` | Pulihkan upgrade terakhir atau transaksi terputus. Tidak menghapus perubahan lokal. |

Tambahkan `--json` untuk laporan mesin. Jalankan --check lalu cari semua nama lewat muse.skill_search. Untuk uji integrasi terpisah, `bash test-install.sh` mengunduh revisi lama dan baru ke folder sementara. Tidak memerlukan VM Muse.

- Cache berdasarkan SHA di `$P/sources`. Tujuan default `~/workspace/custom-skills`. Manifest, jurnal dan backup di sebelahnya, dalam `.custom-skills-muse`. Pertahankan sampai rollback tidak diperlukan lagi.
- Override: SKILLS_SOURCES untuk cache, SKILLS_DEST untuk tujuan, SKILLS_BASE_URL untuk mirror HTTPS tepercaya atau file://. Gunakan nilai yang sama saat memeriksa atau memulihkan instalasi.
- Tanpa Git di mesin tujuan: siapkan ekspor bersih git archive dari tujuh SHA di installer, masing-masing dalam SKILLS_SOURCES/<nama-repo>. Gunakan --local pada instalasi dan --local --check untuk verifikasi. Checksum harus sama, tanpa .git atau file tambahan.
- Konflik: hentikan produksi, simpan salinan kerja dan bandingkan file. Jangan paksa reset. Jika jurnal terputus, periksa lalu gunakan --rollback. Jika discovery belum lengkap, periksa nama, metadata dan sesi Muse.

## Hak penggunaan

Ikuti lisensi setiap sumber. Pertahankan NOTICE, OFL, LICENSE dan [WAJIBBACA Remotion](https://github.com/lukmanaviccena/skills-remotion-video/blob/a6e6a9be2644ffd2e2b0a512cf8f0f4fd590c112/WAJIBBACA.md) tanpa perubahan. Paket preset pihak lain tidak untuk dijual ulang. Inventaris ASET.md bukan bukti izin. Hak distribusi audio bawaan Kuis dan Motion belum terverifikasi. Gunakan hanya bahan yang izinnya jelas. [Master tutorial Audacity](examples/motion-graphics-explainer/master.wav) disertakan dengan izin pemilik. Rekaman pribadi lain, lirik dan video tidak disertakan.
