# Product Requirements Document (PRD) - Schedulab

## 1. Ringkasan Produk

Schedulab adalah aplikasi Android berbasis Flutter yang membantu mahasiswa mengelola jadwal kuliah secara sederhana, cepat, dan rapi. Aplikasi ini menyimpan seluruh data secara lokal menggunakan file JSON, tanpa Firebase dan tanpa SQLite. Schedulab dirancang untuk kebutuhan tugas/proyek aplikasi mobile dengan arsitektur yang mudah dipahami oleh pemula, namun tetap memiliki tampilan modern berbasis Material 3.

## 2. Latar Belakang

Mahasiswa sering memiliki jadwal kuliah yang berubah-ubah, tersebar di catatan berbeda, atau sulit dipantau menjelang perkuliahan. Schedulab dibuat untuk menyediakan satu tempat yang mudah digunakan untuk melihat jadwal hari ini, mengelola seluruh jadwal mingguan, menyimpan profil mahasiswa, mengatur tema, dan menerima pengingat sebelum kelas dimulai.

## 3. Tujuan Produk

- Membantu mahasiswa mencatat dan melihat jadwal kuliah harian maupun mingguan.
- Memberikan pengingat otomatis 30 menit sebelum mata kuliah berlangsung.
- Menyediakan pengalaman pengguna yang bersih, minimalis, dan nyaman dilihat.
- Menyimpan data secara lokal menggunakan file JSON agar aplikasi tetap sederhana.
- Mendukung personalisasi melalui profil pengguna, foto profil, dan pilihan tema pastel.

## 4. Target Pengguna

Target utama aplikasi ini adalah mahasiswa aktif yang membutuhkan aplikasi jadwal kuliah pribadi. Pengguna diasumsikan menggunakan perangkat Android dan membutuhkan aplikasi yang ringan, mudah digunakan, serta tidak memerlukan akun online.

## 5. Platform dan Teknologi

- Platform: Android
- Framework: Flutter
- Bahasa: Dart
- State management: Provider
- Penyimpanan: Local JSON files
- Notifikasi: flutter_local_notifications
- Pemilihan foto profil: image_picker
- Desain: Material 3

## 6. Batasan Sistem

- Aplikasi tidak menggunakan Firebase.
- Aplikasi tidak menggunakan SQLite.
- Aplikasi tidak membutuhkan login.
- Data hanya tersimpan pada perangkat pengguna.
- Aplikasi difokuskan untuk Android.

## 7. Struktur Navigasi

Aplikasi menggunakan BottomNavigationBar dengan tiga tab utama:

1. Home
2. Jadwal
3. Pengaturan

Selain tiga tab utama, aplikasi memiliki halaman/form tambahan:

- Add/Edit Schedule Screen
- Notification History Screen

## 8. Fitur Utama

### 8.1 Home

Home adalah halaman utama yang menampilkan sapaan, jadwal hari ini, tombol tambah jadwal, dan akses ke riwayat notifikasi.

Kebutuhan fitur:

- Menampilkan sapaan berdasarkan waktu Indonesia:
  - Selamat Pagi
  - Selamat Siang
  - Selamat Sore
  - Selamat Malam
- Sapaan ditampilkan dalam card berwarna sesuai tema aktif.
- Menampilkan jadwal hari ini berdasarkan hari perangkat.
- Menampilkan kartu jadwal berisi:
  - Nama mata kuliah
  - Jam
  - Nama dosen
  - Ruangan
- Menyediakan tombol “Tambahkan Jadwal”.
- Menyediakan ikon lonceng untuk membuka riwayat notifikasi.
- Kartu jadwal menyediakan menu titik tiga untuk edit dan hapus.

### 8.2 Jadwal

Halaman Jadwal digunakan untuk melihat semua jadwal berdasarkan hari dan melakukan pencarian.

Kebutuhan fitur:

- Menampilkan search bar di bagian atas.
- Pencarian dapat memfilter berdasarkan:
  - Mata kuliah
  - Hari
  - Jam
  - Nama dosen
  - Ruangan
- Jika kolom pencarian kosong, jadwal ditampilkan berdasarkan hari yang dipilih.
- Jika kolom pencarian terisi, aplikasi mencari seluruh jadwal lintas hari.
- Menyediakan pilihan hari Senin sampai Minggu dalam bentuk card/chip horizontal.
- Menyediakan tombol “Tambahkan Jadwal”.
- Setiap jadwal ditampilkan dalam card modern.
- Setiap card memiliki menu titik tiga berisi:
  - Edit
  - Hapus

### 8.3 Add/Edit Schedule

Halaman ini digunakan untuk menambah atau mengubah jadwal kuliah.

Field form:

- Mata Kuliah
- Hari
- Jam Mulai
- Jam Selesai
- Nama Dosen
- Ruangan

Kebutuhan fitur:

- Field hari menggunakan dropdown.
- Field jam menggunakan time picker, sehingga pengguna tidak perlu mengetik manual.
- Jam selesai harus lebih besar dari jam mulai.
- Tombol Save menyimpan jadwal ke JSON.
- Tombol Cancel membatalkan input dan kembali ke halaman sebelumnya.
- Setelah jadwal disimpan, Home dan Jadwal otomatis diperbarui.
- Sistem menjadwalkan notifikasi 30 menit sebelum jam mulai mata kuliah.

### 8.4 Pengaturan

Halaman Pengaturan digunakan untuk mengelola profil, notifikasi, tema, data jadwal, dan informasi aplikasi.

Bagian Profile:

- Menampilkan card profil ringkas.
- Card profil berisi:
  - Foto profil
  - Nama
  - NIM
  - Jurusan
  - Semester
- Card profil dapat diklik untuk membuka editor profile.
- Pengguna dapat mengganti foto profil dari galeri.
- Data profil tersimpan ke `profile.json`.

Bagian Notifikasi:

- Pengguna dapat mengaktifkan atau menonaktifkan pengingat jadwal.
- Jika aktif, notifikasi dijadwalkan 30 menit sebelum kelas.
- Jika nonaktif, notifikasi dibatalkan.

Bagian Tema:

- Pengguna dapat memilih tema pastel:
  - Soft Blue
  - Soft Purple
  - Soft Green
  - Peach
  - Cream
  - Soft Pink
- Tema berubah secara dinamis.
- Tema tersimpan ke `theme.json`.

Bagian Data Jadwal:

- Menyediakan tombol “Hapus Semua Jadwal”.
- Tombol mengikuti warna tema aplikasi.
- Fungsi menghapus seluruh jadwal dari `schedules.json`.

Bagian Tentang Aplikasi:

- Menampilkan nama aplikasi.
- Menampilkan deskripsi singkat aplikasi.
- Menampilkan versi aplikasi.
- Menampilkan nama pembuat: Nisa Aulia Ramadhani.

### 8.5 Riwayat Notifikasi

Halaman ini menampilkan riwayat pengingat jadwal yang dibuat oleh aplikasi.

Kebutuhan fitur:

- Menampilkan daftar riwayat notifikasi.
- Riwayat berisi:
  - Judul notifikasi
  - Isi notifikasi
  - Waktu reminder dalam format WIB
- Menyediakan tombol hapus riwayat di kanan atas.
- Riwayat disimpan ke `notifications.json`.

## 9. Penyimpanan Data

Schedulab menggunakan penyimpanan lokal berbasis JSON.

File yang digunakan:

- `schedules.json`
- `profile.json`
- `notifications.json`
- `theme.json`

### 9.1 schedules.json

Menyimpan daftar jadwal kuliah.

Contoh struktur:

```json
[
  {
    "id": "123456789",
    "courseName": "Pemrograman Mobile",
    "day": "Senin",
    "time": "08:00 - 10:00",
    "lecturer": "Dr. Budi",
    "room": "Lab 1"
  }
]
```

### 9.2 profile.json

Menyimpan data profil mahasiswa.

Contoh struktur:

```json
{
  "name": "Nisa Aulia Ramadhani",
  "nim": "2200101010",
  "major": "Teknik Informatika",
  "semester": "4",
  "photoPath": "/storage/emulated/0/Pictures/profile.jpg"
}
```

### 9.3 notifications.json

Menyimpan riwayat notifikasi jadwal.

Contoh struktur:

```json
[
  {
    "id": "123456789",
    "title": "Jadwal Kuliah Sebentar Lagi",
    "body": "Pemrograman Mobile dimulai pukul 08:00 WIB (Senin)",
    "createdAt": "2026-05-11T07:30:00.000"
  }
]
```

### 9.4 theme.json

Menyimpan tema dan status notifikasi.

Contoh struktur:

```json
{
  "themeKey": "softPurple",
  "notificationsEnabled": true
}
```

## 10. Sistem Notifikasi

Sistem notifikasi menggunakan `flutter_local_notifications` dan timezone `Asia/Jakarta`.

Aturan notifikasi:

- Notifikasi dibuat saat jadwal disimpan.
- Notifikasi muncul 30 menit sebelum jam mulai mata kuliah.
- Notifikasi menggunakan ikon Schedulab.
- Notifikasi berjalan berulang mingguan berdasarkan hari dan jam jadwal.
- Jika jadwal diedit, notifikasi lama dibatalkan lalu dibuat ulang.
- Jika jadwal dihapus, notifikasi jadwal tersebut dibatalkan.

Contoh:

- Jadwal: Senin, 08:00 - 10:00
- Notifikasi muncul: Senin, 07:30 WIB

Judul notifikasi:

```text
Jadwal Kuliah Sebentar Lagi
```

Isi notifikasi:

```text
Pemrograman Mobile dimulai pukul 08:00 WIB
```

## 11. Desain UI/UX

Prinsip desain:

- Minimalis
- Modern
- Material 3
- Soft pastel
- Rounded card
- Clean spacing
- Mudah digunakan oleh mahasiswa

Komponen visual:

- Card sapaan berwarna tema.
- Card jadwal dengan ikon dan chip informasi.
- Card pengaturan berwarna tema transparan.
- Tombol utama mengikuti warna tema.
- Avatar profil dapat diganti dengan foto pengguna.

## 12. Arsitektur Aplikasi

Struktur folder:

```text
lib/
├── models/
├── screens/
├── widgets/
├── providers/
├── services/
├── utils/
├── data/
└── main.dart
```

Penjelasan:

- `models`: struktur data aplikasi.
- `screens`: halaman aplikasi.
- `widgets`: komponen UI reusable.
- `providers`: state management menggunakan Provider.
- `services`: layanan JSON storage dan notifikasi.
- `utils`: helper tema dan sapaan.
- `data`: konstanta aplikasi.

## 13. Kebutuhan Fungsional

| Kode | Kebutuhan | Prioritas |
|---|---|---|
| F-01 | Pengguna dapat menambah jadwal | Tinggi |
| F-02 | Pengguna dapat mengedit jadwal | Tinggi |
| F-03 | Pengguna dapat menghapus satu jadwal | Tinggi |
| F-04 | Pengguna dapat menghapus semua jadwal | Tinggi |
| F-05 | Pengguna dapat mencari jadwal | Tinggi |
| F-06 | Pengguna dapat melihat jadwal hari ini | Tinggi |
| F-07 | Aplikasi memberi notifikasi 30 menit sebelum kelas | Tinggi |
| F-08 | Pengguna dapat mengubah profil | Sedang |
| F-09 | Pengguna dapat mengganti foto profil | Sedang |
| F-10 | Pengguna dapat mengubah tema | Sedang |
| F-11 | Pengguna dapat melihat riwayat notifikasi | Sedang |
| F-12 | Pengguna dapat menghapus riwayat notifikasi | Sedang |

## 14. Kebutuhan Non-Fungsional

- Aplikasi harus berjalan tanpa koneksi internet.
- Aplikasi harus menyimpan data secara lokal.
- Aplikasi harus ringan dan mudah dipahami.
- Aplikasi harus memiliki tampilan responsif di berbagai ukuran layar Android.
- Aplikasi harus menggunakan warna lembut dan tidak mencolok.
- Aplikasi harus menghindari arsitektur yang terlalu kompleks.

## 15. Alur Pengguna

### 15.1 Menambah Jadwal

1. Pengguna membuka tab Jadwal atau Home.
2. Pengguna menekan tombol “Tambahkan Jadwal”.
3. Pengguna mengisi mata kuliah, hari, jam mulai, jam selesai, dosen, dan ruangan.
4. Pengguna menekan Save.
5. Jadwal tersimpan di JSON.
6. Jadwal muncul di Home dan Jadwal.
7. Notifikasi otomatis dijadwalkan.

### 15.2 Mengedit Jadwal

1. Pengguna membuka card jadwal.
2. Pengguna menekan menu titik tiga.
3. Pengguna memilih Edit.
4. Form terbuka dengan data lama.
5. Pengguna mengubah data.
6. Pengguna menekan Save.
7. Jadwal dan notifikasi diperbarui.

### 15.3 Mengubah Profil

1. Pengguna membuka tab Pengaturan.
2. Pengguna menekan card profil.
3. Editor profil terbuka.
4. Pengguna mengubah nama, NIM, jurusan, semester, atau foto.
5. Pengguna menekan Simpan Profile.
6. Data tersimpan di `profile.json`.

### 15.4 Menghapus Riwayat Notifikasi

1. Pengguna membuka Home.
2. Pengguna menekan ikon lonceng.
3. Pengguna menekan tombol hapus di kanan atas.
4. Pengguna mengonfirmasi penghapusan.
5. Riwayat notifikasi dikosongkan.

## 16. Risiko dan Mitigasi

| Risiko | Dampak | Mitigasi |
|---|---|---|
| Izin notifikasi tidak diberikan | Reminder tidak muncul | Aplikasi meminta izin notifikasi saat awal digunakan |
| Izin exact alarm tidak diberikan | Reminder bisa tidak tepat waktu | Aplikasi meminta izin exact alarm |
| Foto profil dipindah/hilang dari galeri | Foto tidak tampil | Aplikasi menampilkan avatar default |
| Format data JSON rusak | Data gagal dibaca | Service JSON memberi fallback list/map kosong |

## 17. Kriteria Keberhasilan

Aplikasi dianggap berhasil jika:

- Pengguna dapat menambah, mengedit, menghapus, dan mencari jadwal.
- Jadwal hari ini tampil sesuai hari perangkat.
- Notifikasi muncul 30 menit sebelum jadwal kuliah.
- Data tetap tersimpan setelah aplikasi ditutup.
- Tema dapat diganti dan tersimpan.
- Profil dan foto profil dapat diperbarui.
- Riwayat notifikasi dapat dilihat dan dihapus.
- Aplikasi berhasil dibuild menjadi APK Android.

## 18. Pengembangan Lanjutan

Fitur yang dapat dikembangkan di versi berikutnya:

- Export jadwal ke PDF.
- Backup dan restore JSON.
- Widget jadwal harian di home screen Android.
- Pengaturan waktu reminder custom.
- Import jadwal dari file CSV.
- Mode gelap.

