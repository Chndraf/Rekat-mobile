# REKAT Mobile

**Ruang Edukasi, Kolaborasi, dan Aksi Terpadu Anti Perundungan**

REKAT adalah prototipe Flutter untuk Android yang mempertemukan siswa, Guru BK, Dinas, dan orang tua dalam alur pendampingan sekolah. Proyek ini mengadaptasi 77 layar prototipe HTML REKAT v1.8 dan menambahkan layar izin lokasi untuk siswa.

| Beranda siswa | Izin lokasi |
| :---: | :---: |
| <img src="docs/walkthrough/tour-s02-0.png" alt="Reka menyorot kartu Ruang Cerita pada beranda siswa" width="240"> | <img src="docs/walkthrough/izin-lokasi.png" alt="Halaman izin lokasi dengan maskot Reka dan pilihan Nanti saja" width="240"> |

[Lihat seluruh pratinjau walkthrough](docs/walkthrough) · [Buka perbandingan HTML dan Flutter](Perbandingan%20REKAT.html)

## Menjalankan proyek

Siapkan Flutter dengan Dart yang memenuhi batas di [pubspec.yaml](pubspec.yaml), Android SDK, dan JDK 17. Untuk perangkat fisik, aktifkan USB debugging dan setujui permintaan otorisasi yang muncul di perangkat.

```sh
git clone https://github.com/Chndraf/Rekat-mobile.git
cd Rekat-mobile
flutter doctor -v
flutter pub get
flutter devices
flutter run -d <device-id>
```

Ganti `<device-id>` dengan ID Android yang ditampilkan oleh `flutter devices`. Emulator Android juga dapat digunakan. Repo ini privat, jadi akun GitHub yang dipakai untuk clone perlu akses ke repo.

## Akun dan alur yang bisa dicoba

Di halaman masuk, ketuk **Pilih akun** untuk mengisi kredensial otomatis. Kata sandi semua akun contoh adalah `Rekat123!`.

| Peran | Akun | Fitur yang dapat ditinjau |
| --- | --- | --- |
| Siswa putra · Raka Pratama | `putra@rekat.test` | Ruang Cerita, Komunitas, Edukasi, SOS, dan Profil |
| Siswa putri · Ara Putri | `putri@rekat.test` | Alur siswa dan percakapan yang sudah memiliki pesan contoh |
| Guru BK · Bu Debby | `guru@rekat.test` | Konsultasi, catatan internal, SOS, koordinasi, dan laporan |
| Dinas · Ibu Ratna | `dinas@rekat.test` | Laporan Guru BK, moderasi komunitas, koordinasi, dan edukasi |
| Orang tua · Ibu Tia | `wali@rekat.test` | Rumah REKAT, materi keluarga, dan laporan perkembangan Ara |

Untuk melihat hasil lintas peran, pilih **Profil → Keluar** lalu masuk sebagai akun lain tanpa menutup proses aplikasi.

1. **Ruang Cerita.** Kirim pesan sebagai Ara. Masuk sebagai Bu Debby, buka Konsultasi, pilih Ara, lalu balas. Akun Raka memiliki percakapan terpisah.
2. **Moderasi.** Tulis cerita sebagai siswa. Masuk sebagai Dinas, tinjau cerita, samarkan identitas bila perlu, lalu setujui. Periksa hasilnya dari Komunitas siswa.
3. **Laporan.** Buat laporan ke Dinas sebagai Guru BK, lalu jawab dari akun Dinas. Laporan orang tua memiliki alur terpisah dan muncul di akun wali yang terkait.
4. **SOS.** Buat permintaan contoh sebagai siswa, perbarui status dari akun Guru BK, lalu lihat perubahannya di Riwayat SOS siswa. Pemberitahuan Dinas menampilkan informasi terbatas.
5. **Edukasi.** Buka materi sebagai siswa atau orang tua dan kerjakan kuis. Guru BK dan Dinas dapat membuat serta menerbitkan materi untuk audiens pilihan.

## Onboarding, izin lokasi, dan navigasi

Setelah login atau registrasi siswa, urutannya adalah **Mulai dari ceritamu → Siapa yang membaca? → Belajar lewat video → Izin lokasi → Beranda**. Jika siswa melewati pengenalan, layar izin lokasi tetap tampil. Tombol **Langsung cerita** membuka Ruang Cerita setelah langkah izin lokasi.

- **Izin lokasi.** Tombol **Izinkan lokasi** membuka dialog Android. Siswa bisa memilih izin perkiraan atau presisi, melanjutkan dengan **Nanti saja**, atau membuka Pengaturan jika izin diblokir.
- **Kontak wali.** Nama dan nomor wali wajib diisi saat pendaftaran dan edit profil siswa. Gunakan nomor dengan awalan `08` atau `+62` untuk menguji validasi.
- **Walkthrough.** Tur otomatis tampil saat pertama membuka tab utama setiap peran. Penjelasan navbar hanya tersedia pada tur beranda. Di halaman lain, buka tur secara manual lewat **Panduan**. Halaman login dan registrasi tidak memiliki walkthrough.
- **Transisi.** Navbar tetap terpasang saat berpindah tab. Konten menggunakan fade, sementara ikon dan indikator aktif beranimasi. Halaman detail menggunakan fade dan pergeseran pendek.

Progres tur disimpan per akun dan layar menggunakan `shared_preferences`. Build ini menjalankan reset progres akun contoh satu kali sesudah pembaruan. Tur bisa diulang dari ikon bantuan atau maskot di kanan atas.

## Peta kode

| File atau folder | Tanggung jawab |
| --- | --- |
| [lib/main.dart](lib/main.dart), [lib/shell.dart](lib/shell.dart) | Inisialisasi, tema, pemilihan layar, dan navigasi per peran |
| [lib/design.dart](lib/design.dart), [assets/](assets/) | Warna, tipografi, komponen bersama, font, dan ilustrasi |
| [lib/homes.dart](lib/homes.dart), [lib/student.dart](lib/student.dart) | Beranda per peran, Ruang Cerita siswa, Komunitas, dan SOS |
| [lib/account.dart](lib/account.dart), [lib/demo.dart](lib/demo.dart) | Akun lokal, registrasi, profil, dan data contoh |
| [lib/staff.dart](lib/staff.dart), [lib/education.dart](lib/education.dart) | Alur Guru BK, Dinas, dan orang tua, serta pengelolaan materi dan kuis |
| [lib/location.dart](lib/location.dart), [MainActivity.kt](android/app/src/main/kotlin/id/rekat/rekat/MainActivity.kt) | Layar izin lokasi dan komunikasi ke sistem Android |
| [lib/tour.dart](lib/tour.dart), [lib/motion.dart](lib/motion.dart) | Sorotan walkthrough dan animasi perpindahan halaman |
| [test/](test/) | Tes layar, alur lintas peran, navigasi, izin lokasi, dan validasi wali |

ID layar mengikuti kode folder prototipe HTML, misalnya `s_02_beranda_siswa` menjadi `s02`. Lihat [daftar layar](test/screens.txt) untuk rujukan. Untuk menambah langkah walkthrough, tandai widget dengan `.explain(judul, penjelasan)`. Gunakan `last: true` jika langkahnya perlu tampil di bagian akhir tur.

## Tes dan build

```sh
flutter analyze
flutter test
flutter build apk --release
```

APK release dihasilkan di `build/app/outputs/flutter-apk/app-release.apk`. Untuk menjalankan pengujian yang mengekspor pratinjau layar ke `build/preview/`, gunakan `flutter test test/preview.dart`.

Konfigurasi release saat ini masih menggunakan kunci debug untuk distribusi internal. Siapkan konfigurasi signing produksi sebelum menerbitkan aplikasi.

## Lingkup prototipe

Data akun, percakapan, cerita, dan laporan berjalan dalam memori pada satu perangkat. Perubahan data contoh hilang saat proses aplikasi ditutup. Izin lokasi menggunakan dialog Android, sementara prototipe belum membaca koordinat. Materi video contoh berupa animasi lokal dan alur bukti menggunakan aset contoh.

Autentikasi server, penyimpanan data lintas perangkat, unggahan media, notifikasi push, serta pengiriman SOS nyata belum terintegrasi. Gunakan data rekaan selama pengujian.
