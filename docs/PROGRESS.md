# Progres OmzetKu

Sumber kebenaran: docs/PRD.md. Prompt tiap tahap: "PRD dan Prompt Bertahap Aplikasi Rekap Omzet UMKM.md".

| Tahap | Isi | Status |
| --- | --- | --- |
| 0 | Pemahaman PRD dan pertanyaan | selesai |
| 1 | Kerangka proyek Flutter Android, tema, navigasi kosong | kode selesai, uji di emulator atau HP tertunda |
| 2 | Kalkulator pajak murni Dart dengan tes | selesai |
| 3 | Database drift dan repositori | selesai |
| 4 | Onboarding dan profil usaha (F1) | belum |
| 5 | Catat, edit, hapus, daftar transaksi (F2) | belum |
| 6 | Beranda, rekap tahunan, tandai sudah setor (F3) | belum |
| 7 | Pengingat jatuh tempo dan harian (F4) | belum |
| 8 | Panduan setor lewat Coretax (F5) | belum |
| 9 | Ekspor PDF dan Excel, backup dan restore (F6) | belum |
| 10 | Finalisasi dan build rilis | belum |

## Persiapan yang sudah dilakukan

- `git init` di folder proyek (belum ada commit).
- docs/PRD.md disalin dari dokumen sumber, bagian "Ringkasan dan tujuan" sampai "Risiko dan hal yang belum pasti".
- Aturan kerja disimpan sebagai steering Kiro di .kiro/steering/aturan-kerja.md (selalu dimuat).

## Lingkungan (dicek 15 Des 2026)

- Flutter 3.41.2 stable, Dart 3.11.0, di C:\src\flutter. Ada versi Flutter yang lebih baru.
- Android SDK 36 di %LOCALAPPDATA%\Android\sdk, JDK dari Android Studio (jbr).
- Emulator belum bisa dipakai. Folder AVD untuk Medium_Phone_API_36.0, Pixel_8, dan Pixel_9a tidak ada di %USERPROFILE%\.android\avd (hanya file .ini). Pixel_8 gagal start dengan "CPU Architecture 'arm' is not supported". System image yang terpasang hanya android-36 google_apis_playstore x86_64.
- `flutter doctor`: Android cmdline-tools belum terpasang dan status lisensi belum diketahui. `flutter build apk --debug` tetap berhasil.

## Keputusan tahap 0

1. Kartu "Bulan ini" di Beranda tetap seperti PRD, ditambah baris "Perlu disetor" untuk masa bulan lalu yang PPh-nya lebih dari 0 dan belum ditandai setor. Di Januari, masa Desember tahun lalu ikut dihitung, jadi perhitungan Beranda dan reminder_planner memakai data tahun berjalan dan tahun sebelumnya.
2. Pekerjaan bebas: PPh tetap dihitung, angkanya diberi label "simulasi", dan banner peringatan tampil jelas.
3. Mengubah jenis wajib pajak mengubah hitungan semua tahun. Diterima untuk MVP.
4. Status "sudah setor" mengikuti PRD, tanpa kolom amount_paid.
5. Jatuh tempo tetap tanggal 15, tidak digeser bila jatuh di akhir pekan atau hari libur.
6. Koperasi: tahun terdaftar opsional, peringatan statis.
7. Nominal memakai keyboard angka bawaan sistem, format rupiah saat mengetik, hanya digit diterima.
8. Tanggal transaksi maksimal hari ini. Nominal maksimal Rp999.999.999.999. Keduanya dengan pesan error yang jelas.
9. Pengingat H-5 dan H-1 tetap. Kunci reminder_days_before dihapus. Default: pengingat jatuh tempo aktif, harian mati, jam harian 20.00.
10. drift_flutter dan pustaka SQLite pendukungnya boleh ditambahkan bila dokumentasi drift mengharuskan. Paketnya disebut di laporan tahap 3.
11. Commit dilakukan pemilik proyek. AI hanya mengusulkan pesan commit.
12. Tetap di Flutter 3.41.2, tidak di-upgrade.
13. Izin dan konfigurasi tambahan flutter_local_notifications (desugaring, receiver boot) ditambahkan di tahap 7. Manifest rilis hasil gabungan diperiksa di tahap 9 dan 10.

docs/PRD.md sudah disesuaikan untuk poin 1, 2, 5, 7, 8, 9, dan 10.

## Tahap 1: kerangka proyek

Selesai:
- `flutter create --platforms=android --org id.omzetku --project-name omzetku .`
- Paket: flutter_riverpod 3.3.2, go_router 17.5.0, intl 0.20.3 (versi terbaru yang kompatibel dengan Flutter 3.41.2 menurut `flutter pub add`).
- Struktur lib/ dan test/ sesuai PRD. File Dart yang belum dipakai berisi satu baris TODO, folder kosong diberi .gitkeep.
- app/theme.dart: Material 3 terang dan gelap, mengikuti mode sistem.
- app/router.dart: go_router `StatefulShellRoute.indexedStack` dengan `NavigationBar` tiga tab (Beranda /dashboard, Transaksi /transactions, Pengaturan /settings). Router disediakan lewat `appRouterProvider`.
- core/formatters.dart: `formatRupiah(int)` dan `formatDate(DateTime)`, locale id_ID. `main()` menjalankan `initializeDateFormatting` dan mengatur `Intl.defaultLocale`.
- Manifest main tanpa INTERNET. Izin itu hanya ada di manifest debug dan profile.
- flutter_lints aktif lewat analysis_options.yaml (bawaan flutter create).
- test/widget_test.dart bawaan dihapus, diganti test/app/app_test.dart dan test/core/formatters_test.dart.

Hasil pemeriksaan:
- `dart format .`: 17 file, 1 diubah.
- `flutter analyze`: No issues found.
- `flutter test`: 9 tes lulus (7 formatter, 2 navigasi tiga tab).
- `flutter build apk --debug`: berhasil, build\app\outputs\flutter-apk\app-debug.apk.
- Belum dijalankan di emulator atau HP karena emulator rusak dan tidak ada HP tersambung.

Keputusan:
- `formatRupiah` memakai pola angka `#,##0` id_ID lalu menambah awalan "Rp" sendiri, supaya hasilnya tidak bergantung pada pola mata uang bawaan intl. Nominal negatif ditulis "-Rp1.500".
- `MaterialApp` belum diberi `locale` dan `localizationsDelegates`. Widget Material berbahasa Indonesia (misalnya date picker di tahap 5) butuh paket SDK flutter_localizations. Akan ditanyakan di tahap 5.
- Warna dasar tema hijau (#2E7D32).

## Tahap 2: kalkulator pajak

Selesai:
- lib/domain/tax_rules.dart: tarif 5/1000, batas omzet 4.800.000.000, omzet tidak kena pajak orang pribadi 500.000.000, jatuh tempo tanggal 15, tanggal berlaku 2026-04-22. Sesuai kalimat PRD bahwa "tarif, batas, dan angka di atas" ada di satu file, file ini juga memuat batas koperasi 4 tahun pajak serta KAP 411128 dan KJS 420 untuk tahap 4 dan 8.
- lib/domain/models/taxpayer_type.dart: enum TaxpayerType (individual, soleProprietorCompany, cooperative, other).
- lib/domain/models/monthly_tax_result.dart: MonthlyTaxResult (year, month, grossRevenue, cumulativeRevenue, taxableBase, taxDue, dueDate) dengan kesetaraan nilai.
- lib/domain/tax_calculator.dart:
  - `TaxCalculator.calculateYear(taxpayerType, year, monthlyRevenue)` menghasilkan 12 MonthlyTaxResult. `monthlyRevenue` berupa Map bulan (1 sampai 12) ke omzet; bulan tanpa entri dianggap 0, sehingga hasil `monthlyTotals` dari SQL GROUP BY di tahap 3 bisa langsung dipakai.
  - `roundTax(base)` = base * 5 ~/ 1000, satu-satunya tempat aturan pembulatan.
  - `dueDateFor(year, month)` = tanggal 15 bulan berikutnya, Desember ke 15 Januari tahun berikutnya.
  - Fungsi bantu: `thresholdUsagePercent`, `hasExceededThreshold`, `remainingTaxFreeRevenue`.
- test/domain/tax_calculator_test.dart: 24 tes.

Hasil pemeriksaan:
- `dart format .`: 20 file, 1 diubah.
- `flutter analyze`: No issues found.
- `flutter test`: 33 tes lulus (24 domain baru, 9 dari tahap 1).
- Grep `^(import|export|part)` di lib/domain: hanya import relatif antar-file domain, tanpa `package:`, Flutter, atau drift.

Keputusan:
- Orang pribadi memakai rumus kumulatif PRD. PT Perorangan, koperasi, dan lainnya: dasar = omzet bulan itu.
- Tanda pekerjaan bebas tidak memengaruhi kalkulator. Label "simulasi" diurus di UI (keputusan tahap 0 nomor 2).
- "Melewati batas" berarti kumulatif lebih dari Rp4,8 miliar. Tepat Rp4,8 miliar belum dianggap lewat.
- `thresholdUsagePercent` mengembalikan double karena berupa persentase untuk tampilan, bukan nominal uang.
- `remainingTaxFreeRevenue` mengembalikan null untuk jenis selain orang pribadi.
- Bulan di luar 1 sampai 12 memicu RangeError, omzet negatif memicu ArgumentError.
- Kasus "transaksi di hari terakhir bulan" dari strategi pengujian PRD diuji di tahap 3, karena pengelompokan tanggal ke bulan terjadi di query SQL, bukan di domain.
- Perhitungan dua tahun (tahun berjalan dan sebelumnya, keputusan tahap 0 nomor 1) cukup dengan memanggil `calculateYear` dua kali di provider tahap 6.

## Tahap 3: database dan repositori

Selesai:
- Paket (sesuai https://drift.simonbinder.eu/setup/, varian Flutter): drift 2.34.4, drift_flutter 0.3.1, path_provider 2.1.6, dev: drift_dev 2.34.0, build_runner 2.15.1. drift_flutter menarik sqlite3 3.5.2 sebagai dependency transitif (keputusan tahap 0 nomor 10).
- lib/data/database/tables.dart: business_profile, transactions, tax_payments, app_settings dengan nama kolom snake_case sesuai PRD.
  - CHECK amount > 0, CHECK tax_month 1 sampai 12, UNIQUE (tax_year, tax_month), indeks transactions_date pada transactions.date.
  - business_profile: CHECK id = 1 dan CHECK taxpayer_type hanya individual, sole_proprietor_company, cooperative, other.
- lib/data/database/app_database.dart: schemaVersion = 1. Membuka database `omzetku` di folder application support lewat `driftDatabase` dari drift_flutter, persis contoh dokumentasi.
- lib/data/database/sql_formats.dart: tanggal `yyyy-MM-dd`, timestamp ISO 8601 UTC.
- Model domain baru: BusinessProfile, RevenueTransaction (batas nominal Rp1 sampai Rp999.999.999.999), TaxPayment, AppSettings dan ReminderTime.
- Interface di lib/domain/repositories, implementasi drift di lib/data/repositories:
  - TransactionRepository: add, update, delete, getById, watchByMonth, monthlyTotals. Total per bulan memakai `SELECT CAST(substr(date, 6, 2) AS INTEGER), SUM(amount) ... GROUP BY`.
  - ProfileRepository: get, save.
  - TaxPaymentRepository: markPaid (upsert pada pasangan unik), unmark, getForYear.
  - SettingsRepository: get dan setter bertipe per kunci (bool, bool, ReminderTime). Nilai yang hilang atau rusak kembali ke default.
- lib/data/providers.dart: appDatabaseProvider (menutup database saat dispose) dan provider untuk keempat repositori, dengan tipe interface domain agar mudah di-override di tes.
- Tes di test/data dengan `NativeDatabase.memory()` dan `closeStreamsSynchronously: true` (https://drift.simonbinder.eu/testing/): 51 tes.

Hasil pemeriksaan:
- `dart run build_runner build`: sukses.
- `dart format lib test`: 45 file.
- `flutter analyze`: No issues found.
- `flutter test`: 84 tes lulus (51 data baru, 24 domain, 9 tahap 1).
- lib/domain: 0 import `package:`.
- `flutter build apk --debug`: berhasil. APK berisi libsqlite3.so untuk arm64-v8a, armeabi-v7a, dan x86_64.

Keputusan:
- Selain method di prompt, repositori punya varian stream (`watchMonthlyTotals`, `ProfileRepository.watch`, `TaxPaymentRepository.watchForYear`, `SettingsRepository.watch`) karena tahap 4 sampai 7 butuh tampilan yang memperbarui otomatis.
- Paket `path` tidak dipasang. Setup drift_flutter di dokumentasi tidak membutuhkannya. Bisa dipasang bila nanti diperlukan.
- Validasi nominal ada di repositori (ArgumentError) dan di SQLite (CHECK). Validasi tanggal maksimal hari ini ada di form tahap 5, bukan di repositori, supaya restore backup tidak bergantung pada jam perangkat.
- Catatan kosong atau berisi spasi disimpan sebagai NULL. Nama usaha di-trim. Tahun terdaftar koperasi hanya disimpan untuk jenis koperasi.
- created_at dan updated_at disimpan sebagai ISO 8601 UTC.
- Peringatan lint `recursive_getters` di tables.dart dimatikan untuk file itu saja, karena sintaks `check()` drift memang merujuk kolomnya sendiri.
- Tes "migrasi" untuk schemaVersion 1 berupa verifikasi skema awal (user_version, tabel, kolom, indeks, constraint). Alat `drift_dev make-migrations` sebaiknya disiapkan sebelum perubahan skema pertama.
- Paket sqlite3 3.x mengunduh binary SQLite dari GitHub saat build dan tes pertama. Build butuh internet, aplikasinya tidak. Percobaan pertama sempat gagal karena koneksi ke github.com timeout, lalu berhasil saat diulang.

## Tertunda

- Uji tahap 1 di perangkat: buat ulang AVD di Android Studio (Device Manager, pakai image android-36 x86_64) atau sambungkan HP dengan USB debugging, lalu `flutter run`. Pastikan tiga tab tampil.
- Pasang Android cmdline-tools lalu jalankan `flutter doctor --android-licenses`. Belum menghambat build debug, tapi tetap perlu dibereskan.
- cupertino_icons ada di pubspec dari flutter create dan tidak dipakai. Bisa dihapus bila disetujui.
- Izin menambah flutter_localizations (paket SDK) untuk widget Material berbahasa Indonesia di tahap 5.
- Siapkan `drift_dev make-migrations` (build.yaml dan skema awal di drift_schemas/) sebelum skema database diubah pertama kali.
- Uji database di perangkat nyata belum dilakukan. Baru tes in-memory di Windows dan build APK.
