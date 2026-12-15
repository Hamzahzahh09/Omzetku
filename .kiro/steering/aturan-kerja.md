---
inclusion: always
---

# Aturan kerja proyek OmzetKu (berlaku untuk semua tahap)

Konteks: aplikasi Android offline untuk mencatat omzet UMKM dan menghitung
PPh final 0,5%. Sumber kebenaran adalah docs/PRD.md. Jika permintaan saya
bertentangan dengan PRD, tanyakan dulu. Prompt tiap tahap ada di
"PRD dan Prompt Bertahap Aplikasi Rekap Omzet UMKM.md", progres di
docs/PROGRESS.md.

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
