# PRD OmzetKu

Disalin dari "PRD dan Prompt Bertahap Aplikasi Rekap Omzet UMKM.md", bagian "Ringkasan dan tujuan" sampai "Risiko dan hal yang belum pasti". Dokumen ini adalah sumber kebenaran proyek.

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
| Setor | Paling lambat tanggal 15 bulan berikutnya. Tanggal tidak digeser bila jatuh di akhir pekan atau hari libur (keputusan tahap 0) |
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

- Pengguna menandai usahanya sebagai pekerjaan bebas: tampilkan bahwa penghasilan itu tidak masuk skema PPh final UMKM. PPh tetap dihitung, tapi angkanya diberi label "simulasi" dan banner peringatan tampil jelas (keputusan tahap 0).
- Jenis usaha CV, firma, PT biasa: tampilkan bahwa tarif 0,5% hanya berlaku selama masa transisi dan sarankan cek ke KPP.
- Koperasi: tampilkan batas 4 tahun pajak sejak terdaftar.
- Omzet gabungan suami-istri dan PT Perorangan: tampilkan bahwa aplikasi hanya menghitung omzet yang dicatat pengguna.
- Tarif, batas, dan angka di atas disimpan sebagai konstanta di satu file `tax_rules.dart` beserta tanggal berlaku, agar mudah diubah bila aturan berganti.

## Fitur dan kriteria penerimaan

P0 wajib ada di MVP, P1 menyusul setelah P0 stabil. Sebuah fitur selesai bila semua kriterianya terpenuhi dan `flutter analyze` serta `flutter test` lulus.

| ID | Fitur | Prioritas | Kriteria selesai |
| --- | --- | --- | --- |
| F1 | Profil usaha dan onboarding | P0 | Saat pertama dibuka, pengguna mengisi nama usaha, jenis wajib pajak (orang pribadi, PT Perorangan, koperasi, lainnya), dan tanda pekerjaan bebas. Tidak bisa lanjut tanpa jenis wajib pajak. Pilihan "lainnya" dan pekerjaan bebas menampilkan peringatan dari bagian aturan pajak. Semua bisa diubah di Pengaturan. NPWP dan NIK tidak disimpan |
| F2 | Catat transaksi omzet | P0 | Tombol tambah di layar utama membuka form: nominal (keyboard angka bawaan sistem, hanya digit diterima, tampil format Rp saat mengetik), tanggal (default hari ini, maksimal hari ini), catatan opsional. Simpan dengan satu ketukan. Edit dan hapus (dengan konfirmasi) dari daftar. Nominal harus lebih dari 0 dan maksimal Rp999.999.999.999, dengan pesan error yang jelas. Daftar dikelompokkan per bulan dengan total |
| F3 | Rekap omzet dan pajak | P0 | Beranda menampilkan omzet bulan ini, omzet kumulatif tahun berjalan, sisa sampai Rp500 juta (orang pribadi), persentase terhadap Rp4,8 miliar, PPh bulan ini, tanggal jatuh tempo, dan sisa hari. Kartu "Bulan ini" punya satu baris "Perlu disetor" untuk masa bulan lalu yang PPh-nya lebih dari 0 dan belum ditandai setor (di Januari, masa Desember tahun lalu ikut dihitung, jadi perhitungan memakai data tahun berjalan dan tahun sebelumnya). Ada tabel 12 bulan dengan omzet dan PPh per bulan, bisa ganti tahun. Peringatan saat omzet mencapai 90% dan saat melewati Rp4,8 miliar. Semua angka cocok dengan kasus uji |
| F4 | Pengingat | P0 | Notifikasi lokal H-5 dan H-1 sebelum tanggal 15 untuk bulan sebelumnya yang PPh-nya lebih dari Rp0 dan belum ditandai sudah setor. Pengguna bisa menandai "sudah setor" per bulan. Pengingat harian untuk mencatat omzet (opsional, jam bisa diatur). H-5 dan H-1 tetap, tidak bisa diubah. Default: pengingat jatuh tempo aktif, pengingat harian mati, jam harian 20.00. Perencana pengingat memakai data tahun berjalan dan tahun sebelumnya. Meminta izin notifikasi Android 13 ke atas dengan penjelasan. Jadwal dibuat ulang setiap data berubah dan tetap aktif setelah HP restart |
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
|  | value | text. Kunci: reminder\_enabled (default true), daily\_reminder\_enabled (default false), daily\_reminder\_time (default 20:00). Kunci reminder\_days\_before dihapus karena H-5 dan H-1 tetap (keputusan tahap 0) |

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
| Beranda | Omzet bulan ini, kumulatif tahun, sisa sampai Rp500 juta, persentase batas Rp4,8 miliar, PPh bulan ini, jatuh tempo dan sisa hari, baris "Perlu disetor" untuk masa bulan lalu yang belum disetor, banner peringatan | Tombol tambah transaksi, buka Rekap, buka Panduan setor |
| Tambah atau edit transaksi | Nominal lewat keyboard angka sistem (hanya digit, maksimal Rp999.999.999.999), tanggal (maksimal hari ini), catatan | Simpan, batal, hapus (saat edit) |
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
| Database lokal | drift, drift\_dev, build\_runner, path\_provider, path (ikuti dokumentasi drift terbaru untuk setup SQLite di Android; drift\_flutter dan pustaka SQLite pendukungnya boleh ditambahkan bila dokumentasi mengharuskan, keputusan tahap 0) |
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

