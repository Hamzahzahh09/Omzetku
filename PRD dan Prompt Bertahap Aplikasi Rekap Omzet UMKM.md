# PRD dan prompt bertahap: aplikasi rekap omzet dan pajak UMKM

Dec 15, 2026 @Smoke

Spesifikasi produk dan 11 prompt berurutan untuk membangun aplikasi Android "OmzetKu" (nama kerja) dengan Flutter, tanpa backend, memakai kiro-cli dengan model Claude Opus.

## Ringkasan dan tujuan

OmzetKu adalah aplikasi Android offline yang mencatat omzet harian pelaku UMKM, menghitung PPh final 0,5% per bulan, dan mengingatkan jatuh tempo setor tanggal 15. Tujuannya: pemilik usaha tahu berapa pajak yang harus dibayar bulan ini tanpa spreadsheet atau hitungan manual.

Ukuran berhasil MVP:

- Mencatat satu transaksi memakan kurang dari 10 detik dari layar utama.
- Angka PPh bulanan cocok dengan semua kasus uji di bagian aturan pajak.
- Pengguna menerima pengingat sebelum tanggal 15 dan bisa menyalin jumlah setor untuk dipakai di Coretax.
- Semua fitur jalan tanpa internet dan tanpa akun.

Aplikasi ini bukan konsultan pajak. Hasilnya estimasi, dan setor serta lapor tetap dilakukan sendiri lewat Coretax.

## Pengguna dan ruang lingkup

Pengguna utama adalah pemilik usaha mikro dan kecil berstatus orang pribadi (warung, toko online, katering, konveksi) yang memakai tarif PPh final 0,5% dan sekarang mencatat omzet di buku, chat, atau Excel. Pengguna sekunder adalah PT Perorangan dan koperasi yang memakai tarif yang sama.

Masalahnya: administrasi pajak pindah ke Coretax pada 2026, banyak UMKM kesulitan di sistem itu dan di pencatatan keuangan, dan aturan PPh final berubah lewat PP 20/2026. Aplikasi ini menyederhanakan satu hal saja: omzet dicatat, pajak bulanan dihitung, tanggal setor diingatkan.

Masuk MVP:

- Catat omzet, rekap bulanan dan tahunan, hitung PPh final 0,5%
- Pengingat jatuh tempo setor
- Panduan membuat kode billing di Coretax
- Ekspor PDF dan Excel, backup dan restore lewat file
- Satu profil wajib pajak, Android, bahasa Indonesia

Tidak masuk MVP:

- PPN, PPh 21, SPT Tahunan, pembukuan penuh (HPP, stok, kasir)
- Integrasi langsung dengan Coretax atau pembayaran di dalam aplikasi
- Akun, sinkron cloud, backend
- iOS, lebih dari satu wajib pajak per aplikasi

## Aturan pajak yang dipakai

Dasarnya PP 20/2026, berlaku sejak 22 April 2026 dan mengubah PP 55/2022. Semua angka di aplikasi harus diambil dari bagian ini, bukan dari ingatan model. Sumber di bawah adalah artikel, bukan teks peraturan asli, jadi cek ulang ke PP atau KPP sebelum rilis.

| Aturan | Isi |
| --- | --- |
| Tarif | PPh final 0,5% dari peredaran bruto (omzet) |
| Batas omzet | Rp4,8 miliar per tahun pajak. Melewatinya berarti fasilitas tidak bisa dipakai pada tahun pajak berikutnya |
| Yang berhak | Orang pribadi, PT Perorangan (didirikan satu orang), dan koperasi |
| Jangka waktu | Orang pribadi dan PT Perorangan tanpa batas waktu selama syarat terpenuhi. Koperasi maksimal 4 tahun pajak sejak terdaftar |
| Yang tidak lagi berhak | CV, firma, PT biasa, BUMDes. Yang sudah terdaftar sebelum PP 20/2026 masih boleh sampai masa transisinya habis |
| Penghasilan dikecualikan | Jasa pekerjaan bebas, misalnya dokter, pengacara, notaris, akuntan, kreator konten |
| Omzet tidak kena pajak | Rp500 juta pertama per tahun pajak, hanya untuk orang pribadi, dihitung kumulatif sejak Januari |
| Omzet gabungan | Untuk batas Rp4,8 miliar, omzet suami, istri, dan PT Perorangan milik mereka dijumlahkan |
| Setor | Paling lambat tanggal 15 bulan berikutnya |
| Cara setor | Coretax: menu Pembayaran, lalu Layanan Mandiri Kode Billing, KAP 411128, KJS 420 |
| Lapor | Setor sendiri dianggap sudah lapor SPT Masa. Pencatatan omzet tetap perlu karena menjadi dasar SPT Tahunan |

Sumber: [Kontan](https://nasional.kontan.co.id/news/pemerintah-revisi-aturan-pph-final-umkm-05-ini-wajib-pajak-yang-bisa-memanfaatkan), [Metro TV](https://www.metrotvnews.com/read/kpLCQ6yZ-aturan-pph-final-0-5-untuk-umkm-direvisi-ini-perbedaannya), [OnlinePajak](https://www.online-pajak.com/?p=70945), [DDTCNews](https://news.ddtc.co.id/berita/nasional/1811337/pph-final-umkm-05-disetor-per-masa-pajak-kode-billing-lewat-coretax).

### Rumus

Untuk orang pribadi, dengan C\_m = omzet kumulatif Januari sampai bulan m:

```latex
\text{dasar}_m = \max(0,\; C_m - 500{.}000{.}000) - \max(0,\; C_{m-1} - 500{.}000{.}000)
```

```latex
\text{PPh}_m = 0{,}005 \times \text{dasar}_m
```

Untuk PT Perorangan dan koperasi tidak ada pengurang Rp500 juta, jadi dasar bulan m = omzet bulan m. Semua nominal disimpan sebagai bilangan bulat rupiah (bukan desimal), dan PPh dihitung sebagai dasar × 5 ÷ 1000 dengan pembagian bulat. Aturan pembulatan resmi belum diverifikasi, jadi letakkan di satu fungsi yang mudah diganti.

### Kasus uji wajib lulus

| # | Wajib pajak | Omzet | Hasil yang diharapkan |
| --- | --- | --- | --- |
| 1 | Orang pribadi | Rp80 juta per bulan, Januari sampai Desember | Bulan 1 sampai 6: Rp0. Bulan 7: Rp300.000. Bulan 8 sampai 12: Rp400.000 per bulan. Total Rp2.300.000 |
| 2 | Orang pribadi | Rp60 juta per bulan | Bulan 1 sampai 8: Rp0. Bulan 9: Rp200.000. Bulan 10 sampai 12: Rp300.000 per bulan. Total Rp1.100.000 |
| 3 | PT Perorangan | Rp150 juta di Maret | Rp750.000 untuk Maret, tanpa pengurang Rp500 juta |
| 4 | Orang pribadi | Total setahun Rp400 juta | Rp0 di semua bulan |
| 5 | Orang pribadi | Omzet kumulatif tepat Rp500 juta di akhir suatu bulan | Rp0 untuk bulan itu. Rupiah pertama di atasnya, pada bulan berikutnya, kena 0,5% |
| 6 | Orang pribadi | Omzet kumulatif melewati Rp4,8 miliar | Hitungan tetap jalan dan aplikasi menampilkan peringatan. Keputusan hak atas tarif final ada pada pengguna dan KPP |

### Peringatan yang ditampilkan (tanpa dihitung otomatis)

- Pengguna menandai usahanya sebagai pekerjaan bebas: tampilkan bahwa penghasilan itu tidak masuk skema PPh final UMKM.
- Jenis usaha CV, firma, PT biasa: tampilkan bahwa tarif 0,5% hanya berlaku selama masa transisi dan sarankan cek ke KPP.
- Koperasi: tampilkan batas 4 tahun pajak sejak terdaftar.
- Omzet gabungan suami-istri dan PT Perorangan: tampilkan bahwa aplikasi hanya menghitung omzet yang dicatat pengguna.
- Tarif, batas, dan angka di atas disimpan sebagai konstanta di satu file `tax_rules.dart` beserta tanggal berlaku, agar mudah diubah bila aturan berganti.

## Fitur dan kriteria penerimaan

P0 wajib ada di MVP, P1 menyusul setelah P0 stabil. Sebuah fitur selesai bila semua kriterianya terpenuhi dan `flutter analyze` serta `flutter test` lulus.

| ID | Fitur | Prioritas | Kriteria selesai |
| --- | --- | --- | --- |
| F1 | Profil usaha dan onboarding | P0 | Saat pertama dibuka, pengguna mengisi nama usaha, jenis wajib pajak (orang pribadi, PT Perorangan, koperasi, lainnya), dan tanda pekerjaan bebas. Tidak bisa lanjut tanpa jenis wajib pajak. Pilihan "lainnya" dan pekerjaan bebas menampilkan peringatan dari bagian aturan pajak. Semua bisa diubah di Pengaturan. NPWP dan NIK tidak disimpan |
| F2 | Catat transaksi omzet | P0 | Tombol tambah di layar utama membuka form: nominal (papan angka, tampil format Rp), tanggal (default hari ini), catatan opsional. Simpan dengan satu ketukan. Edit dan hapus (dengan konfirmasi) dari daftar. Nominal harus lebih dari 0. Daftar dikelompokkan per bulan dengan total |
| F3 | Rekap omzet dan pajak | P0 | Beranda menampilkan omzet bulan ini, omzet kumulatif tahun berjalan, sisa sampai Rp500 juta (orang pribadi), persentase terhadap Rp4,8 miliar, PPh bulan ini, tanggal jatuh tempo, dan sisa hari. Ada tabel 12 bulan dengan omzet dan PPh per bulan, bisa ganti tahun. Peringatan saat omzet mencapai 90% dan saat melewati Rp4,8 miliar. Semua angka cocok dengan kasus uji |
| F4 | Pengingat | P0 | Notifikasi lokal H-5 dan H-1 sebelum tanggal 15 untuk bulan sebelumnya yang PPh-nya lebih dari Rp0 dan belum ditandai sudah setor. Pengguna bisa menandai "sudah setor" per bulan. Pengingat harian untuk mencatat omzet (opsional, jam bisa diatur). Meminta izin notifikasi Android 13 ke atas dengan penjelasan. Jadwal dibuat ulang setiap data berubah dan tetap aktif setelah HP restart |
| F5 | Panduan setor lewat Coretax | P1 | Layar langkah demi langkah: menu Pembayaran, Layanan Mandiri Kode Billing, KAP 411128, KJS 420, isi jumlah, unduh kode billing. Tombol salin jumlah PPh dan salin kode KAP-KJS. Catatan bahwa masa aktif kode billing perlu dicek di Coretax. Tanpa tautan keluar dan tanpa izin internet |
| F6 | Ekspor dan backup | P1 | Ekspor PDF rekap tahunan. Ekspor Excel dengan sheet rekap bulanan dan sheet transaksi. Backup ke satu file JSON bernomor versi skema, dibagikan lewat menu share Android. Restore dari file dengan validasi versi dan konfirmasi sebelum menimpa data |

## Model data

Database SQLite lokal lewat drift, dimulai di `schemaVersion = 1`. Nama tabel dan kolom memakai bahasa Inggris, teks yang tampil ke pengguna memakai bahasa Indonesia.

| Tabel | Kolom | Keterangan |
| --- | --- | --- |
| business\_profile | id | integer, selalu 1 (hanya satu baris) |
|  | business\_name | text, wajib |
|  | taxpayer\_type | text: individual, sole\_proprietor\_company, cooperative, other |
|  | is\_free\_profession | boolean, default false |
|  | cooperative\_registered\_year | integer, boleh kosong, hanya untuk koperasi |
|  | created\_at, updated\_at | text ISO 8601 |
| transactions | id | integer, kunci utama, naik otomatis |
|  | date | text yyyy-MM-dd, diberi indeks |
|  | amount | integer rupiah, harus lebih dari 0 |
|  | note | text, boleh kosong |
|  | created\_at, updated\_at | text ISO 8601 |
| tax\_payments | id | integer, kunci utama |
|  | tax\_year, tax\_month | integer, unik sebagai pasangan: masa pajak yang sudah ditandai disetor |
|  | paid\_at | text yyyy-MM-dd |
| app\_settings | key | text, kunci utama |
|  | value | text. Kunci: reminder\_enabled, reminder\_days\_before, daily\_reminder\_enabled, daily\_reminder\_time |

Catatan desain:

- Rekap bulanan, kumulatif, dan PPh tidak disimpan. Semuanya dihitung dari tabel transactions setiap kali dibutuhkan, supaya tidak pernah tidak sinkron.
- Uang selalu integer rupiah. Tipe double dilarang untuk nominal.
- Tidak ada kolom NPWP, NIK, atau data pribadi lain.
- Hapus transaksi bersifat permanen setelah konfirmasi. Pemulihan lewat file backup.

## Layar dan alur

Navigasi memakai bilah bawah dengan tiga tab: Beranda, Transaksi, Pengaturan. Onboarding tampil sekali di awal dan hanya bisa diakses ulang lewat Pengaturan.

| Layar | Isi | Aksi utama |
| --- | --- | --- |
| Onboarding | Nama usaha, jenis wajib pajak, tanda pekerjaan bebas, peringatan yang relevan | Simpan dan masuk ke Beranda |
| Beranda | Omzet bulan ini, kumulatif tahun, sisa sampai Rp500 juta, persentase batas Rp4,8 miliar, PPh bulan ini, jatuh tempo dan sisa hari, banner peringatan | Tombol tambah transaksi, buka Rekap, buka Panduan setor |
| Tambah atau edit transaksi | Papan angka nominal, tanggal, catatan | Simpan, batal, hapus (saat edit) |
| Transaksi | Daftar per bulan dikelompokkan per hari, total per bulan, pilih bulan dan tahun | Ketuk untuk edit |
| Rekap tahunan | Tabel 12 bulan: omzet, kumulatif, PPh, status setor. Pilih tahun | Tandai sudah setor, ekspor PDF atau Excel |
| Panduan setor | Langkah membuat kode billing di Coretax, KAP dan KJS, jumlah yang harus disetor | Salin jumlah, salin kode |
| Pengaturan | Profil usaha, pengingat (H-5, H-1, harian), backup dan restore, tentang aplikasi dan peringatan bahwa hasil hanya estimasi | Ubah pengaturan, ekspor backup, restore |

## Arsitektur dan stack

Tiga lapisan dengan arah ketergantungan satu arah: tampilan bergantung pada domain, data bergantung pada domain, domain tidak bergantung pada apa pun. Lapisan domain adalah Dart murni tanpa import Flutter atau drift, sehingga logika pajak bisa diuji cepat dan tidak tercampur dengan UI.

```text
lib/
  main.dart
  app/            app.dart, router.dart, theme.dart
  core/           formatters (rupiah, tanggal), konstanta umum
  domain/
    tax_rules.dart          konstanta aturan pajak + tanggal berlaku
    tax_calculator.dart     hitung PPh per bulan dan kumulatif
    reminder_planner.dart   fungsi murni: data + waktu sekarang -> daftar pengingat
    models/                 TaxpayerType, MonthlyTaxResult, dll.
  data/
    database/               tabel drift, migrasi
    repositories/           transaksi, profil, setoran, pengaturan
  services/
    notification_service.dart
    export_service.dart     PDF dan Excel
    backup_service.dart     JSON backup dan restore
  features/
    onboarding/ dashboard/ transactions/ recap/ payment_guide/ settings/
      (masing-masing: screens, widgets, providers)
test/
  domain/  data/  services/
```

Paket yang dipakai. Pasang dengan `flutter pub add` agar mendapat versi stabil terbaru, jangan menulis nomor versi dari ingatan.

| Fungsi | Paket |
| --- | --- |
| State management | flutter\_riverpod |
| Navigasi | go\_router |
| Database lokal | drift, drift\_dev, build\_runner, path\_provider, path (ikuti dokumentasi drift terbaru untuk setup SQLite di Android) |
| Format rupiah dan tanggal | intl |
| Notifikasi lokal | flutter\_local\_notifications, timezone, flutter\_timezone |
| Ekspor PDF | pdf |
| Ekspor Excel | excel |
| Share dan pilih file | share\_plus, file\_picker |
| Tes | flutter\_test bawaan, drift dengan database in-memory |

Keputusan teknis:

- Proyek dibuat hanya untuk Android (`flutter create --platforms=android`).
- Material 3, mendukung mode terang dan gelap, teks mengikuti ukuran font sistem.
- Zona waktu pengingat mengikuti zona perangkat (WIB, WITA, WIT).
- Tidak ada izin INTERNET di manifest rilis, tidak ada analytics, tidak ada paket jaringan.

## Non-fungsional dan pengujian

- **Offline penuh.** Semua fitur jalan tanpa internet dan tanpa akun.
- **Privasi.** Data hanya ada di perangkat. Backup adalah file milik pengguna. Tidak ada analytics atau pelaporan crash pihak ketiga di MVP.
- **Performa.** Beranda tampil kurang dari 1 detik dengan 10.000 transaksi. Total per bulan dihitung dengan query SQL (SUM dan GROUP BY), bukan loop di Dart.
- **Pengingat.** Pakai penjadwalan tidak tepat (inexact) agar tidak perlu izin alarm tepat. Minta izin notifikasi Android 13 ke atas dengan penjelasan singkat.
- **Tampilan.** Area sentuh minimal 48 dp, kontras cukup, tetap rapi pada ukuran font besar.
- **Format.** Bahasa Indonesia. Rupiah ditulis Rp1.234.567, tanggal seperti 15 Des 2026.

Strategi pengujian:

- **Unit domain:** enam kasus uji pajak di atas, ditambah bulan kosong, pergantian tahun, dan transaksi di hari terakhir bulan. Cakupan lapisan domain mendekati penuh.
- **Data:** repositori diuji dengan database in-memory, termasuk migrasi skema.
- **Widget:** validasi form transaksi dan tampilan Beranda dengan data contoh.
- **Manual sebelum rilis:** pengingat tetap muncul setelah HP restart, izin notifikasi ditolak, backup dan restore ke HP lain, font besar, mode gelap, dan uji di beberapa merek HP.

## Risiko dan hal yang belum pasti

| Risiko | Dampak | Penanganan |
| --- | --- | --- |
| Aturan pajak di dokumen ini berasal dari artikel, bukan teks PP asli | Angka atau kriteria bisa keliru | Verifikasi ke teks PP 20/2026 atau KPP sebelum rilis. Aturan disimpan di satu file konstanta dengan tanggal berlaku |
| Aturan pembulatan PPh belum diverifikasi | Selisih beberapa rupiah | Pembulatan di satu fungsi terpisah, konfirmasi ke KPP atau konsultan pajak |
| Opsi memilih tarif umum, perhitungan omzet gabungan, dan detail masa transisi CV atau PT tidak dimodelkan | Pengguna di luar skenario utama mendapat hitungan yang tidak sesuai | Tampilkan peringatan dan arahkan ke KPP atau konsultan, tanpa menghitung otomatis |
| Masa aktif kode billing sekitar 7 hari hanya dari satu sumber sekunder | Informasi di panduan bisa salah | Tulis "cek di Coretax" dan jangan menyebut angka pasti di layar |
| Penghemat baterai beberapa merek HP mematikan notifikasi terjadwal | Pengingat tidak muncul | Tampilkan panduan mengizinkan aplikasi berjalan di latar belakang, uji di beberapa merek |
| Data hilang bila HP hilang atau rusak | Kehilangan seluruh catatan omzet | Tombol backup mudah ditemukan. Pengingat backup berkala menyusul setelah MVP |
| Kebutuhan pengguna belum divalidasi | Fitur dibuat tapi tidak dipakai | Uji ke 5 sampai 10 pelaku UMKM sebelum menambah fitur di luar daftar ini |
| Hasil dianggap nasihat pajak | Pengguna bergantung pada angka yang salah | Tampilkan keterangan "estimasi, bukan nasihat pajak" di Beranda dan di hasil ekspor |

## Cara memakai dokumen ini dengan kiro-cli

Bagian di atas adalah PRD, bagian di bawah adalah prompt. Kerjakan satu tahap sekali jalan, periksa hasilnya, baru lanjut.

1. Buat folder proyek kosong dan jalankan `git init`.
2. Ekspor dokumen ini ke Markdown (menu ekspor doc), ambil bagian dari "Ringkasan dan tujuan" sampai "Risiko dan hal yang belum pasti", simpan sebagai `docs/PRD.md` di folder proyek.
3. Buka kiro-cli di folder itu dan pilih model Claude Opus.
4. Tempel blok "Aturan kerja untuk AI" di awal sesi. Kalau kiro-cli versimu punya fitur file aturan atau konteks proyek, simpan blok itu di sana. Cek dokumentasi kiro-cli, aku tidak memastikan nama fiturnya.
5. Kirim prompt tahap 0, lalu tahap berikutnya satu per satu. Jangan menggabungkan beberapa tahap dalam satu prompt.
6. Setelah tiap tahap: jalankan `flutter analyze` dan `flutter test` sendiri, jalankan aplikasi di emulator atau HP, lalu commit bila lulus.
7. Bila sesi menjadi panjang atau AI mulai menyimpang, mulai sesi baru: tempel Aturan kerja, lalu minta AI membaca `docs/PRD.md` dan `docs/PROGRESS.md` sebelum melanjutkan.

| Tahap | Hasil | Cara memeriksa |
| --- | --- | --- |
| 0 | AI merangkum PRD dan mengajukan pertanyaan | Ringkasannya cocok dengan PRD, pertanyaan terjawab |
| 1 | Kerangka proyek Flutter Android, tema, navigasi kosong | Aplikasi terbuka dengan tiga tab |
| 2 | Kalkulator pajak murni Dart dengan tes | Enam kasus uji lulus |
| 3 | Database drift dan repositori | Tes repositori lulus |
| 4 | Onboarding dan profil usaha | Profil tersimpan dan bisa diubah |
| 5 | Catat, edit, hapus, daftar transaksi | Alur lengkap jalan di HP |
| 6 | Beranda, rekap tahunan, dan tandai sudah setor | Angka cocok dengan kasus uji |
| 7 | Pengingat jatuh tempo dan pengingat harian | Notifikasi muncul, termasuk setelah restart |
| 8 | Panduan setor lewat Coretax | Tombol salin berfungsi |
| 9 | Ekspor PDF dan Excel, backup dan restore | File terbuka dan restore memulihkan data |
| 10 | Finalisasi dan build rilis | Daftar periksa rilis terpenuhi |

## Aturan kerja untuk AI

Tempel blok ini di awal setiap sesi kiro-cli. Ini berlaku untuk semua tahap.

```text
ATURAN KERJA PROYEK OmzetKu (berlaku untuk semua tahap)

Konteks: aplikasi Android offline untuk mencatat omzet UMKM dan menghitung
PPh final 0,5%. Sumber kebenaran adalah docs/PRD.md. Jika permintaan saya
bertentangan dengan PRD, tanyakan dulu.

1. Kerjakan hanya tahap yang saya minta. Jangan menambah fitur, layar, atau
   dependency di luar PRD tanpa bertanya.
2. Sebelum menulis kode, tulis rencana singkat (file yang akan dibuat atau
   diubah). Untuk perubahan besar, tunggu saya setuju.
3. Uang selalu int rupiah. Dilarang memakai double untuk nominal.
4. Folder lib/domain adalah Dart murni: dilarang import Flutter, drift,
   atau paket platform.
5. Semua angka dan aturan pajak hanya berasal dari bagian "Aturan pajak yang
   dipakai" di docs/PRD.md. Jangan mengarang atau mengingat angka pajak dari
   memori.
6. Identifier dan komentar kode dalam bahasa Inggris. Semua teks yang tampil
   ke pengguna dalam bahasa Indonesia.
7. Tanpa izin INTERNET, tanpa analytics, jangan menyimpan NPWP atau NIK.
8. Pasang paket dengan `flutter pub add` (versi stabil terbaru). Jangan
   menulis nomor versi dari ingatan. Untuk API paket yang tidak kamu yakini,
   baca dokumentasi paketnya dulu.
9. Tulis tes untuk logika yang kamu buat.
10. Setelah selesai, jalankan `dart format .`, `flutter analyze`, dan
    `flutter test`. Laporkan hasil yang sebenarnya. Jangan menyatakan lulus
    bila tidak dijalankan.
11. Akhiri tiap tahap dengan memperbarui docs/PROGRESS.md (yang selesai,
    keputusan yang diambil, yang tertunda) dan usulkan pesan commit.
    Jangan melakukan commit sendiri kecuali saya minta.
12. Jika ada ambiguitas, tanya. Jangan menebak.
```

## Prompt tahap 0 sampai 3

Salin satu blok sekali jalan setelah Aturan kerja ditempel. Ganti `id.omzetku` di tahap 1 bila kamu punya nama organisasi sendiri.

### Tahap 0: pemahaman

```text
TAHAP 0 - PEMAHAMAN (belum ada kode aplikasi)

Baca docs/PRD.md sampai habis. Lalu:
1. Ringkas dengan kata-katamu sendiri apa yang akan dibangun (maksimal 10
   baris), termasuk aturan pajak yang kamu pahami.
2. Daftar semua hal di PRD yang menurutmu ambigu, bertentangan, atau berisiko
   secara teknis.
3. Ajukan pertanyaan yang perlu saya jawab sebelum mulai coding.
4. Jika urutan kerjamu berbeda dari tahap 1 sampai 10, usulkan dan beri alasan.

Satu-satunya file yang boleh dibuat: docs/PROGRESS.md, berisi daftar tahap 0
sampai 10 dengan status "belum". Jangan menulis kode aplikasi.
```

### Tahap 1: kerangka proyek

```text
TAHAP 1 - KERANGKA PROYEK

Tujuan: proyek Flutter Android yang rapi dan bisa dijalankan, dengan struktur
sesuai PRD bagian "Arsitektur dan stack".

Kerjakan:
1. Buat proyek di folder ini:
   flutter create --platforms=android --org id.omzetku --project-name omzetku .
   (folder sudah berisi docs/, itu tidak apa-apa).
2. Pasang hanya paket untuk tahap ini: flutter_riverpod, go_router, intl.
   Paket lain dipasang di tahap yang membutuhkannya.
3. Buat struktur folder lib/ persis seperti PRD. File yang belum dipakai boleh
   berisi komentar TODO satu baris.
4. app/theme.dart: tema Material 3, terang dan gelap.
5. app/router.dart: go_router dengan bilah bawah tiga tab (Beranda,
   Transaksi, Pengaturan). Tiap tab berisi layar kosong dengan judul.
6. core/formatters.dart: formatRupiah(int) menghasilkan "Rp1.234.567" dan
   formatDate(DateTime) menghasilkan "15 Des 2026", locale id_ID (inisialisasi
   data locale intl di main). Tulis tes unit untuk keduanya.
7. Pastikan AndroidManifest.xml utama tidak memuat izin INTERNET (izin itu
   hanya ada di manifest debug dan profile bawaan Flutter).
8. Aktifkan flutter_lints di analysis_options.yaml.

Selesai bila: aplikasi jalan di emulator dengan tiga tab, `flutter analyze`
dan `flutter test` bersih.
```

### Tahap 2: kalkulator pajak

```text
TAHAP 2 - KALKULATOR PAJAK (lib/domain)

Tujuan: logika pajak murni Dart, terbukti benar lewat tes, sebelum ada UI atau
database. Baca dulu bagian "Aturan pajak yang dipakai" di docs/PRD.md. Jangan
memakai angka dari sumber lain.

Kerjakan:
1. domain/tax_rules.dart: konstanta int untuk tarif (pembilang 5, penyebut
   1000), batas omzet 4.800.000.000, omzet tidak kena pajak 500.000.000,
   tanggal jatuh tempo (15), dan tanggal berlaku aturan (2026-04-22). Beri
   komentar bahwa sumbernya PRD bagian aturan pajak.
2. domain/models: enum TaxpayerType (individual, soleProprietorCompany,
   cooperative, other) dan class MonthlyTaxResult (year, month, grossRevenue,
   cumulativeRevenue, taxableBase, taxDue, dueDate).
3. domain/tax_calculator.dart: fungsi murni yang menerima TaxpayerType dan
   omzet per bulan untuk satu tahun pajak, lalu mengembalikan 12
   MonthlyTaxResult.
   - individual: dasar bulan m = max(0, C_m - 500jt) - max(0, C_(m-1) - 500jt),
     dengan C = omzet kumulatif sejak Januari.
   - tipe lain: dasar = omzet bulan itu (tanpa pengurang 500 juta).
   - PPh = dasar * 5 ~/ 1000, dihitung di fungsi terpisah roundTax() supaya
     aturan pembulatan mudah diganti.
   - dueDate = tanggal 15 bulan berikutnya (Desember jatuh ke 15 Januari tahun
     berikutnya).
4. Fungsi bantu: persentase omzet terhadap batas 4,8 miliar, apakah sudah
   melewati batas, dan sisa omzet sampai 500 juta (khusus individual).
5. Tes unit: keenam kasus uji di PRD dengan angka persis, ditambah bulan tanpa
   transaksi, pergantian tahun pada dueDate, dan omzet mendekati 4,8 miliar
   tanpa overflow.

Selesai bila: semua tes lulus dan lib/domain tidak mengimpor Flutter atau
drift (buktikan dengan grep).
```

### Tahap 3: database dan repositori

```text
TAHAP 3 - DATABASE DAN REPOSITORI

Tujuan: penyimpanan lokal sesuai PRD bagian "Model data".

Kerjakan:
1. Pasang drift, drift_dev, build_runner, path_provider, path dengan
   `flutter pub add`. Baca dokumentasi drift terbaru untuk setup SQLite di
   Android dan ikuti persis. Jangan menebak.
2. Buat tabel business_profile, transactions, tax_payments, app_settings
   sesuai PRD (nama kolom snake_case bahasa Inggris). schemaVersion = 1.
   Indeks pada transactions.date. Constraint: amount > 0 dan unik
   (tax_year, tax_month).
3. Interface repositori berupa abstract class di lib/domain/repositories
   (tambahkan folder bila belum ada), implementasi di lib/data/repositories:
   - TransactionRepository: add, update, delete, getById, watchByMonth(year,
     month), monthlyTotals(year) yang menghasilkan total per bulan lewat query
     SQL SUM dan GROUP BY.
   - ProfileRepository: get, save.
   - TaxPaymentRepository: markPaid(year, month, date), unmark, getForYear.
   - SettingsRepository: baca dan tulis per kunci dengan tipe yang jelas.
4. Sediakan provider Riverpod untuk database dan setiap repositori.
5. Tes dengan database in-memory: CRUD transaksi, amount <= 0 ditolak,
   monthlyTotals benar untuk transaksi lintas bulan dan lintas tahun, pasangan
   (tax_year, tax_month) harus unik.

Selesai bila: `dart run build_runner build` sukses, tes lulus, dan
`flutter analyze` bersih.
```

## Prompt tahap 4 sampai 7

Mulai tahap ini hanya setelah tahap sebelumnya lulus tes dan di-commit.

### Tahap 4: onboarding dan profil usaha

```text
TAHAP 4 - ONBOARDING DAN PROFIL USAHA (F1)

Tujuan: pengguna mengisi profil sekali di awal dan bisa mengubahnya di
Pengaturan.

Kerjakan:
1. Layar onboarding di features/onboarding: nama usaha (wajib), jenis wajib
   pajak (Orang pribadi, PT Perorangan, Koperasi, Lainnya seperti CV, firma,
   atau PT biasa), dan saklar "Penghasilan dari pekerjaan bebas (dokter,
   notaris, kreator konten, dan sejenisnya)". Untuk Koperasi tampilkan isian
   tahun terdaftar.
2. Tombol Lanjut nonaktif sampai nama dan jenis wajib pajak terisi.
3. Peringatan langsung tampil di layar sesuai PRD: pekerjaan bebas, Lainnya
   (hanya masa transisi, cek ke KPP), dan Koperasi (batas 4 tahun pajak sejak
   terdaftar). Simpan teks peringatan di satu file
   features/onboarding/tax_warnings.dart agar dipakai ulang di Beranda dan
   Pengaturan. Ambil kalimatnya dari PRD dan jangan menambah klaim baru.
4. Router: belum ada profil berarti ke onboarding, sudah ada berarti ke
   Beranda, tanpa menampilkan onboarding sekilas saat aplikasi dibuka.
5. Pengaturan > Profil usaha memakai form yang sama untuk mengubah profil.
6. Tes widget: tombol Lanjut aktif dan nonaktif, peringatan muncul sesuai
   pilihan. Tes redirect router.

Selesai bila: pertama kali dibuka masuk onboarding, setelah simpan masuk
Beranda, dan menutup lalu membuka ulang aplikasi tidak mengulang onboarding.
```

### Tahap 5: catat dan kelola transaksi

```text
TAHAP 5 - CATAT DAN KELOLA TRANSAKSI (F2)

Tujuan: mencatat omzet dalam kurang dari 10 detik.

Kerjakan:
1. Form tambah dan edit di features/transactions: input nominal dengan papan
   angka, terformat rupiah langsung saat mengetik (Rp1.250.000), disimpan
   sebagai int. Tanggal default hari ini dengan date picker. Catatan opsional
   satu baris. Validasi nominal lebih dari 0. Simpan lalu kembali ke layar
   sebelumnya.
2. Tombol tambah (FAB) di Beranda dan Transaksi membuka form.
3. Layar Transaksi: daftar dikelompokkan per hari, header per bulan dengan
   total omzet bulan itu, pemilih bulan dan tahun, serta tampilan kosong yang
   ramah ("Belum ada transaksi bulan ini").
4. Ketuk item membuka form edit. Di form edit ada tombol Hapus dengan dialog
   konfirmasi.
5. Tampilan memperbarui otomatis setelah simpan, ubah, atau hapus (stream dari
   repositori).
6. Tes widget: validasi nominal, format rupiah saat mengetik, hapus dengan
   konfirmasi. Tes unit untuk parser nominal (membuang titik dan "Rp").

Selesai bila: alur tambah, ubah, hapus jalan di emulator dan data tetap ada
setelah aplikasi ditutup lalu dibuka lagi.
```

### Tahap 6: beranda dan rekap

```text
TAHAP 6 - BERANDA DAN REKAP (F3)

Tujuan: pengguna langsung melihat omzet dan pajak bulan ini.

Kerjakan:
1. Provider yang menggabungkan profil, monthlyTotals(tahun), dan
   TaxCalculator menjadi 12 MonthlyTaxResult untuk tahun terpilih. Tidak ada
   angka pajak yang disimpan di database.
2. Beranda di features/dashboard:
   - Kartu "Bulan ini": omzet, PPh untuk masa bulan ini, jatuh tempo (tanggal
     15 bulan depan) dan sisa hari.
   - Kartu "Tahun berjalan": omzet kumulatif. Untuk orang pribadi, sisa sampai
     Rp500 juta. Indikator persentase terhadap batas Rp4,8 miliar.
   - Banner peringatan: omzet mencapai 90% batas, melewati batas, dan
     peringatan jenis wajib pajak dari tahap 4.
   - Keterangan tetap di bawah: "Estimasi, bukan nasihat pajak."
3. Layar Rekap tahunan di features/recap: tabel 12 bulan (omzet, kumulatif,
   PPh, status setor) dan pemilih tahun. Status setor dari
   TaxPaymentRepository. Tombol "Tandai sudah setor" untuk bulan yang PPh-nya
   lebih dari 0, bisa dibatalkan.
4. Beranda punya jalan masuk ke Rekap tahunan.
5. Tes: provider diuji dengan transaksi contoh yang menghasilkan kasus uji 1,
   2, dan 4 dari PRD. Widget test Beranda untuk tiga kondisi: di bawah Rp500
   juta, di atas Rp500 juta, dan di atas Rp4,8 miliar.

Selesai bila: angka di layar cocok persis dengan kasus uji 1 dan 2 di PRD saat
data dimasukkan lewat aplikasi.
```

### Tahap 7: pengingat

```text
TAHAP 7 - PENGINGAT (F4)

Tujuan: pengguna diingatkan sebelum tanggal 15 dan sebelum lupa mencatat.

Kerjakan:
1. domain/reminder_planner.dart: fungsi murni yang menerima daftar
   MonthlyTaxResult beserta status setor, pengaturan pengingat, dan waktu
   sekarang, lalu mengembalikan daftar pengingat (id stabil, waktu, judul,
   isi). Aturan: untuk setiap bulan dengan pajak lebih dari 0 dan belum
   ditandai setor, jadwalkan H-5 dan H-1 sebelum jatuh tempo pukul 09.00
   waktu setempat, hanya yang masih di masa depan. Tambah pengingat harian
   opsional pada jam yang diatur. Tes unit lengkap: bulan tanpa pajak, sudah
   disetor, sudah lewat, pergantian tahun.
2. services/notification_service.dart: bungkus flutter_local_notifications,
   timezone, dan flutter_timezone. Pakai zona waktu perangkat. Jadwalkan dengan
   mode tidak tepat (inexact) agar tidak butuh izin alarm tepat. Minta izin
   notifikasi di Android 13 ke atas dengan dialog penjelasan sebelum meminta.
   Baca dokumentasi paket terbaru untuk konfigurasi Android (manifest dan
   receiver agar jadwal tetap ada setelah HP restart). Jangan menebak.
3. Setiap kali transaksi, status setor, atau pengaturan berubah, dan setiap
   aplikasi dibuka: batalkan semua pengingat lama, lalu jadwalkan ulang dari
   reminder_planner.
4. Pengaturan > Pengingat: saklar pengingat jatuh tempo, saklar pengingat
   harian, pemilih jam, status izin notifikasi dengan tombol ke pengaturan
   sistem bila ditolak, teks bantuan singkat soal penghemat baterai, dan
   tombol "Kirim pengingat uji" yang hanya tampil di mode debug.
5. Tes: reminder_planner penuh. NotificationService diuji dengan fake, jangan
   memanggil plugin asli di tes.

Selesai bila: di perangkat nyata pengingat uji muncul, jadwal tetap ada setelah
HP restart, dan pengingat sebuah bulan hilang setelah bulan itu ditandai
sudah setor.
```

## Prompt tahap 8 sampai 10

### Tahap 8: panduan setor lewat Coretax

```text
TAHAP 8 - PANDUAN SETOR LEWAT CORETAX (F5)

Tujuan: layar panduan yang membantu pengguna membuat kode billing di Coretax.

Kerjakan:
1. Layar di features/payment_guide berisi langkah bernomor: masuk ke Coretax,
   buka menu Pembayaran, pilih Layanan Mandiri Kode Billing, pilih KAP 411128
   dan KJS 420 (PPh final UMKM setor sendiri), pilih masa dan tahun pajak, isi
   jumlah, unduh kode billing, bayar paling lambat tanggal 15 bulan berikutnya.
   Isi harus sesuai PRD bagian aturan pajak. Tulis bahwa masa aktif kode
   billing perlu dicek di Coretax dan jangan menyebut jumlah hari pasti.
2. Bagian atas layar menampilkan bulan yang sedang dibayar (default: bulan
   terlama yang PPh-nya lebih dari 0 dan belum disetor, bisa diganti), jumlah
   PPh, dan jatuh tempo.
3. Tombol "Salin jumlah" (hanya digit, tanpa titik dan "Rp", agar bisa
   ditempel di kolom Coretax) dan tombol "Salin 411128-420". Beri konfirmasi
   singkat (snackbar).
4. Bila tidak ada bulan yang perlu dibayar, tampilkan "Tidak ada setoran yang
   perlu dibayar" dan langkah umum tetap bisa dibaca.
5. Jalan masuk dari kartu bulan ini di Beranda dan dari Rekap tahunan.
6. Tanpa tautan keluar dan tanpa paket baru. Gunakan Clipboard bawaan Flutter.
7. Tes widget: teks yang disalin hanya berisi digit, dan kondisi tanpa setoran.

Selesai bila: tombol salin berfungsi di emulator dan layar bisa dibuka dari
Beranda dan Rekap.
```

### Tahap 9: ekspor dan backup

```text
TAHAP 9 - EKSPOR DAN BACKUP (F6)

Tujuan: data bisa dibawa keluar dan dipulihkan.

Kerjakan:
1. Pasang pdf, excel, share_plus, file_picker dengan `flutter pub add`. Baca
   dokumentasi terbaru masing-masing, terutama share_plus dan file_picker di
   Android karena API-nya sering berubah. Jangan menebak.
2. services/export_service.dart:
   - PDF rekap tahunan: judul "Rekap omzet dan PPh final {tahun}", nama usaha,
     tabel 12 bulan (omzet, kumulatif, PPh, status setor), total, tanggal
     ekspor, dan keterangan "Estimasi, bukan nasihat pajak".
   - Excel: sheet "Rekap" (12 bulan) dan sheet "Transaksi" (tanggal, nominal,
     catatan) untuk tahun terpilih. Nominal disimpan sebagai angka, bukan
     teks.
   Hasil dibagikan lewat share sheet Android.
3. services/backup_service.dart: backup seluruh data (profil, transaksi,
   setoran, pengaturan) ke satu file JSON dengan field schemaVersion dan
   exportedAt. Restore: pilih file, validasi struktur dan schemaVersion (tolak
   versi yang lebih baru dari aplikasi), tampilkan ringkasan (jumlah transaksi
   dan rentang tanggal), minta konfirmasi bahwa data sekarang akan ditimpa,
   lalu jalankan dalam satu transaksi database sehingga kegagalan di tengah
   tidak mengubah apa pun. Setelah restore, jadwalkan ulang pengingat.
4. Pengaturan > Backup dan restore, serta tombol ekspor di Rekap tahunan.
5. Tes unit: backup lalu restore ke database kosong menghasilkan data
   identik. File rusak atau versi tidak cocok ditolak tanpa mengubah data.
   Isi sheet Excel sesuai data. Untuk PDF cukup verifikasi data yang dikirim
   ke generator, bukan tampilan piksel.

Selesai bila: file PDF dan Excel terbuka di HP, dan restore memulihkan data
yang identik dengan sebelum backup.
```

### Tahap 10: finalisasi dan build rilis

```text
TAHAP 10 - FINALISASI DAN BUILD RILIS

Tujuan: aplikasi siap dipasang di HP pengguna uji.

Kerjakan:
1. Tinjau seluruh kode terhadap PRD. Buat tabel fitur F1 sampai F6 (status dan
   bukti berupa file atau tes) dan daftar penyimpangan dari PRD. Laporkan
   dulu, jangan memperbaiki diam-diam.
2. Audit dan laporkan hasilnya: (a) tidak ada double untuk uang, (b) lib/domain
   tidak mengimpor Flutter atau drift, (c) manifest rilis tanpa izin INTERNET,
   (d) tidak ada print() tersisa, (e) semua teks UI berbahasa Indonesia,
   (f) tidak ada NPWP atau NIK yang disimpan.
3. Nama launcher "OmzetKu", ikon aplikasi, dan splash sederhana. Tanyakan dulu
   sebelum menambah dependency baru.
4. Layar Tentang di Pengaturan: versi aplikasi, keterangan "Estimasi, bukan
   nasihat pajak", tanggal berlaku aturan pajak dari tax_rules.dart, dan saran
   memeriksa aturan terbaru ke DJP atau KPP.
5. Jelaskan langkah membuat keystore dan key.properties untuk penandatanganan
   rilis. Jangan membuat atau meng-commit keystore, jangan menaruh password di
   repositori, dan tambahkan berkasnya ke .gitignore.
6. Jalankan `flutter build apk --release`, laporkan ukuran APK, dan jelaskan
   `flutter build appbundle` untuk Play Store.
7. Tulis README.md singkat: cara menjalankan, menjalankan tes, membangun
   rilis, dan struktur proyek.
8. Tulis docs/RELEASE_CHECKLIST.md untuk uji manual: pengingat setelah HP
   restart, izin notifikasi ditolak, backup lalu restore di HP lain, font
   besar, mode gelap, uji di minimal tiga merek HP, dan kasus uji 1 dan 2
   dimasukkan lewat aplikasi.

Selesai bila: laporan penyimpangan jelas, audit lulus, APK rilis terbentuk, dan
README serta RELEASE_CHECKLIST sudah ada.
```

## Sumber

Halaman yang dibuka dan dipakai untuk bagian aturan pajak (diakses 15 Desember 2026):

- [Pemerintah revisi aturan PPh final UMKM 0,5% (Kontan)](https://nasional.kontan.co.id/news/pemerintah-revisi-aturan-pph-final-umkm-05-ini-wajib-pajak-yang-bisa-memanfaatkan): pasal tarif dan siapa yang berhak.
- [Aturan PPh final 0,5% untuk UMKM direvisi (Metro TV)](https://www.metrotvnews.com/read/kpLCQ6yZ-aturan-pph-final-0-5-untuk-umkm-direvisi-ini-perbedaannya): perubahan, omzet gabungan, jasa pekerjaan bebas.
- [PPh Final UMKM 2026, aturan PP 20/2026 (OnlinePajak)](https://www.online-pajak.com/?p=70945): omzet Rp500 juta, contoh hitung kumulatif, masa transisi. Ditulis penyedia layanan pajak komersial.
- [PPh final UMKM 0,5% disetor per masa pajak, kode billing lewat Coretax (DDTCNews)](https://news.ddtc.co.id/berita/nasional/1811337/pph-final-umkm-05-disetor-per-masa-pajak-kode-billing-lewat-coretax): batas setor tanggal 15, menu Coretax, KAP dan KJS, setor dianggap lapor.

Halaman resmi DJP di pajak.go.id tidak bisa dibuka saat dokumen ini disusun. Karena itu semua angka perlu dicocokkan dengan teks PP 20/2026 atau KPP sebelum rilis.
