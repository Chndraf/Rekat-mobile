# REKAT v1.8 untuk Android

Prototipe Flutter untuk menguji tampilan dan interaksi di satu perangkat. Kode layar mengikuti nama folder HTML tanpa garis bawah, misalnya s_02_beranda_siswa menjadi s02. Daftar 77 kode ada di test/screens.txt.

## Mencoba akun

Ketuk **Akun uji** pada halaman masuk, lalu pilih nama untuk mengisi email dan kata sandi. Semua akun contoh menggunakan `Rekat123!`.

| Akses | Email |
|---|---|
| Raka Pratama, siswa | putra@rekat.test |
| Ara Putri, siswa | putri@rekat.test |
| Bu Debby, Guru BK | guru@rekat.test |
| Ibu Ratna, Dinas | dinas@rekat.test |
| Ibu Tia, wali Ara | wali@rekat.test |

Pilih Profil lalu Keluar untuk berganti akun tanpa menutup aplikasi. Gunakan data rekaan. Semua perubahan data latihan hilang saat proses aplikasi dimulai ulang. Hanya progres panduan dan pengenalan yang disimpan di perangkat. Ikon tanda tanya atau maskot di kanan atas membuka kembali panduan di layar aktif.

## Tur fitur bersama Reka

Build ini mereset progres tur serta pengenalan untuk putra, putri, guru, dinas, dan wali satu kali saat pertama dijalankan. Data preferensi lainnya dipertahankan. Reset tidak diulang setiap membuka aplikasi.

Setelah siswa masuk atau mendaftar, tiga halaman pengenalan dimulai dari “Mulai dari ceritamu”. Layar izin lokasi tampil sesudah “Belajar lewat video”, sebelum beranda. Jika pengenalan dilewati, siswa tetap melewati layar izin lokasi. Tombol Langsung cerita juga melewati layar izin lokasi sebelum membuka Ruang Cerita. Tombol Izinkan lokasi membuka dialog izin Android. Pilihan perkiraan, presisi, penolakan, dan Pengaturan ditangani. Kode ini memeriksa izin tanpa membaca koordinat. Kontak wali wajib dan nomor divalidasi saat mendaftar serta menyimpan profil.

Tur otomatis hanya muncul saat pertama kali membuka halaman utama yang ada di navbar setiap peran. Penjelasan navbar hanya disertakan pada tur beranda. Login dan registrasi tidak memiliki walkthrough maupun tombol Panduan. Di halaman lain, tur tersedia ketika pengguna mengetuk ikon bantuan atau maskot Panduan.

Reka menyorot satu fitur dan memburamkan bagian lain. Gunakan **Lanjut** atau panah kembali untuk berpindah. **Lewati** dan **Selesai** menutup tur serta mengembalikan posisi gulir. Tombol kembali Android juga menutup tur. Ketukan pada fitur yang disorot tidak menjalankan tindakan selama tur berlangsung.

Status selesai atau dilewati disimpan per akun dan layar. Layar sebelum login berbagi status tamu. Tur versi baru memiliki kunci penyimpanan sendiri sehingga akun uji lama bisa langsung mencobanya. Pengenalan tiga halaman siswa tetap tersedia dari Profil.

## Skenario uji

1. Masuk sebagai Ara, kirim pesan melalui Ruang Cerita. Masuk sebagai Bu Debby, pilih Konsultasi lalu Ara untuk membalas. Raka memiliki percakapan terpisah.
2. Tulis cerita di Komunitas. Masuk sebagai Dinas, periksa antrean, samarkan identitas dan setujui cerita. Buka Komunitas sebagai Raka.
3. Buat laporan ke Dinas sebagai Guru BK. Jawab melalui Laporan masuk sebagai Dinas. Percakapan Koordinasi disimpan terpisah.
4. Uji SOS sebagai siswa. Guru BK dapat memperbarui status. Periksa riwayat di profil siswa. Dinas hanya melihat pemberitahuan terbatas.
5. Kirim laporan keluarga dari Guru BK lalu masuk sebagai wali Ara untuk membaca hasilnya.

## Struktur

Perpindahan tab utama mempertahankan navbar pada tempatnya. Isi tab memakai fade 260 ms, sedangkan indikator, ukuran ikon aktif, dan label navbar beranimasi bersama. Halaman detail menggunakan fade dan pergeseran horizontal pendek yang sama saat dibuka dan ditutup. Pengaturan aksesibilitas untuk mengurangi animasi dihormati. Implementasi transisi terpusat di lib/motion.dart.

- lib/main.dart mengatur tema dan rute. lib/shell.dart memuat navigasi.
- lib/tour.dart memuat sorotan, pengguliran, dan kontrol tur. Tandai widget dengan `.explain(judul, penjelasan)` untuk menambahkan langkah. Judul berulang dalam satu layar hanya ditampilkan sekali. Gunakan `last: true` untuk memindahkan langkah ke akhir tur.
- lib/design.dart menyatukan warna, tipografi, ornamen, dan komponen dari HTML.
- lib/homes.dart memuat beranda setiap peran.
- lib/demo.dart memuat akun dan data latihan dalam memori.
- lib/account.dart memuat autentikasi lokal dan profil.
- lib/student.dart memuat beranda, komunitas, dan simulasi SOS.
- lib/staff.dart memuat percakapan, laporan, moderasi, dan panduan keluarga.
- lib/education.dart memuat presentasi 16 detik, editor, dan kuis.

## Menjalankan

```sh
flutter pub get
flutter analyze
flutter test
flutter devices
flutter run
```

## Batas pengujian

Tata letak disesuaikan dengan komponen Flutter. Materi memakai slide animasi dengan maskot dan satu soal per materi buatan Guru BK atau Dinas. Dua video contoh siswa memiliki dua soal. Pemilihan bukti menggunakan contoh. Pengaturan lokasi tidak membaca GPS. Belum ada autentikasi server, penyimpanan data kasus, notifikasi push, unggahan media, atau layanan darurat. SOS tidak mengirim bantuan. Jangan memakai data siswa nyata.
