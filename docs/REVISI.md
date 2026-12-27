# Catatan Revisi 1.1.0

Rilis 1.1.0, 27 Desember 2026.

Dokumen ini menjelaskan semua yang diubah dari versi awal aplikasi Catatan Utang Piutang, alasannya, dan cara kerja logika utamanya. Kode, struktur folder, nama, dan tampilan asli tetap dipakai. Yang ditambah hanya bagian yang belum ada atau belum sesuai lembar soal.

## Ringkasan: apa yang kurang sebelumnya

| Syarat | Sebelum | Sekarang |
|---|---|---|
| T4 Data tersimpan di perangkat | Belum ada, data hilang saat aplikasi ditutup | Disimpan dengan `shared_preferences` |
| T5 CRUD | Hanya tambah dan lihat | Tambah, lihat, ubah, hapus untuk kontak dan catatan |
| T10 Tampilan error | Ada, tapi tidak pernah muncul (hanya jeda buatan) | Muncul kalau pembacaan data gagal |
| T9 Unit test | 1 dari 11 test gagal (tergantung tanggal hari ini) | 24 test, semua lulus |
| Bonus WhatsApp | Belum ada | Ada tombol "Ingatkan via WhatsApp" |

Yang sudah benar dari awal dan tidak diubah: Provider (`ChangeNotifierProvider` di `main.dart`), 4+ layar dengan Navigator, model dengan `toMap`/`fromMap`, aturan bisnis sebagai fungsi Dart murni di `lib/logic/`, validasi form, tampilan kosong dan memuat.

## File yang diubah dan ditambah

### `pubspec.yaml`
Tambah dua paket:
- `shared_preferences`: menyimpan data di perangkat (syarat T4).
- `url_launcher`: membuka WhatsApp (bonus).

Setelah menerima file ini, jalankan `flutter pub get`.

### `lib/models/catatan.dart`
- `toMap()` sekarang ikut menyimpan daftar `pembayaran`, dan `fromMap()` membacanya lagi. Tanpa ini, setelah aplikasi dibuka ulang semua pembayaran hilang dan sisa utang kembali penuh.
- `copyWith()` sekarang bisa mengganti `jumlah`, `tanggal`, `jatuhTempo`, dan `keterangan`. Ini dipakai saat mengubah catatan. Parameter `hapusJatuhTempo: true` dipakai kalau jatuh tempo sengaja dikosongkan.

### `lib/logic/utang_piutang.dart` (aturan bisnis, Dart murni)
- Konstanta baru `toleransiTerlambatHari = 0` di bagian atas. Ini angka yang gampang diubah saat demo.
- `tentukanStatus()` sekarang memakai konstanta itu.
- Fungsi baru `terapkanAlokasi()`: menempelkan hasil alokasi pembayaran ke catatan. Sebelumnya kode ini ada di `AppState`. Dipindah ke sini supaya bisa diuji tanpa Flutter, dan dipakai di contoh uji 2.
- Fungsi baru `cekJumlahBaru()`: saat mengubah catatan, nominal baru tidak boleh lebih kecil dari yang sudah dibayar. Kalau boleh, sisa bisa jadi minus.

### `lib/logic/pengingat.dart` (baru, Dart murni)
Untuk bonus WhatsApp:
- `nomorWhatsApp()` mengubah `0812 3456 7890` jadi `6281234567890`.
- `pesanPengingat()` menyusun teks pesan.
- `linkWhatsApp()` membuat link `https://wa.me/62...?text=...`.

### `lib/services/penyimpanan_lokal.dart` (baru)
Class `PenyimpananLokal` dengan dua method:
- `simpan()`: daftar kontak dan catatan diubah ke Map lewat `toMap()`, lalu ke teks JSON, lalu disimpan di `shared_preferences` dengan kunci `kontak` dan `catatan`.
- `muat()`: kebalikannya. Teks JSON dibaca, lalu diubah ke objek lewat `fromMap()`. Kalau belum pernah ada data, hasilnya `null`.

### `lib/services/whatsapp_service.dart` (baru)
`kirimPengingatWhatsApp()` membuat link dari `logic/pengingat.dart`, lalu membukanya dengan `launchUrl` dari `url_launcher`. Kalau gagal, fungsi ini mengembalikan pesan error untuk ditampilkan di SnackBar.

### `lib/state/app_state.dart`
- Constructor menerima `penyimpanan` (boleh null, supaya test logika tetap bisa jalan tanpa penyimpanan).
- `muatAwal()` sekarang benar-benar membaca dari perangkat. Kalau belum ada data, data contoh disimpan sebagai data awal. Kalau terjadi error, status jadi `gagal` dan layar "Data gagal dimuat" muncul.
- `_siapkanIdDanFavorit()`: menghitung id berikutnya dan daftar favorit. Sebelumnya kode yang sama ditulis dua kali (di constructor dan di `resetData`). Sekarang cukup satu.
- `_berubah()`: dipanggil setiap data berubah. Isinya `notifyListeners()` (supaya tampilan menggambar ulang) lalu `_simpanKePerangkat()`.
- Method baru untuk CRUD: `ubahKontak`, `hapusKontak` (catatan milik kontak itu ikut terhapus), `catatanById`, `ubahCatatan`, `hapusCatatan`.
- `catatPembayaran()` sekarang memakai `terapkanAlokasi()` dari logic.

### `lib/main.dart`
`AppState.demo()` sekarang dibuat dengan `penyimpanan: PenyimpananLokal()`.

### `lib/screens/app_shell.dart`
Teks layar memuat diganti dari "Menyiapkan data contoh" jadi "Memuat data dari perangkat".

### `lib/screens/detail_kontak_page.dart`
- Tombol pensil di samping bintang untuk membuka form ubah kontak. Kalau kontak dihapus, halaman detail ikut ditutup.
- Ketuk satu catatan untuk membuka form ubah catatan.
- Tombol "Ingatkan via WhatsApp" muncul kalau kontak punya nomor telepon dan masih ada sisa piutang.

### `lib/widgets/sheets.dart`
- Fungsi baru `konfirmasiHapus()`: dialog "Hapus?" sebelum data dihapus.
- `FormCatatanSheet` sekarang punya mode ubah (parameter `catatanAwal`). Di mode ubah, tipe dan kontak dikunci, dan ada tombol "Hapus catatan".
- `TambahKontakSheet` sekarang punya mode ubah (parameter `kontak`), dengan tombol "Hapus kontak".

### `android/app/src/main/AndroidManifest.xml`
Tambah `<queries>` untuk link `https`, sesuai dokumentasi `url_launcher` untuk Android 11 ke atas.

### Test
- `test/logic/utang_piutang_test.dart`: tiga test pertama diberi nama "contoh uji 1, 2, 3" sesuai lembar soal. Contoh uji 2 sekarang juga mengecek piutang pertama berstatus lunas dan piutang kedua sisa Rp150.000. Ditambah test untuk catatan lunas yang dilewati, pembayaran nol, status lunas, toleransi terlambat, dan `cekJumlahBaru`.
- `test/logic/pengingat_test.dart` (baru): format nomor dan link WhatsApp.
- `test/models/model_map_test.dart` (baru): `toMap`/`fromMap` untuk Kontak dan Catatan.
- `test/services/penyimpanan_lokal_test.dart` (baru): data tetap ada setelah aplikasi "dibuka ulang", plus CRUD.
- `test/clickthrough_test.dart`: memakai penyimpanan palsu (`SharedPreferences.setMockInitialValues`). Test yang dulu gagal sudah diperbaiki: ia mengharapkan "Budi Santoso" muncul tepat satu kali, padahal jumlahnya tergantung tanggal hari ini. Ditambah satu widget test untuk membuka form ubah kontak dan ubah catatan.
- `test/ui_smoke_test.dart`: memakai penyimpanan palsu.

### `README.md`
Ditambah fitur baru, struktur folder `services/`, daftar test, dan bagian rilis.

## Cara kerja logika utama

### 1. Saldo bersih per kontak (`hitungSaldoBersih`)
1. Ambil semua catatan milik kontak itu.
2. `totalSisa(catatan, piutang)`: jumlahkan `sisa` semua catatan piutang yang belum lunas.
3. `totalSisa(catatan, utang)`: sama, untuk utang.
4. Saldo bersih = total sisa piutang dikurangi total sisa utang.

`sisa` dihitung di model: `sisa = jumlah - terbayar`, dan `terbayar` = jumlah semua pembayaran di catatan itu.

Contoh uji 1: piutang 300.000 + 200.000 = 500.000, utang 100.000, jadi saldo = 500.000 - 100.000 = +400.000.

### 2. Alokasi pembayaran, yang paling lama dulu (`alokasikanPembayaran`)
1. Kalau jumlah bayar 0 atau kurang, tolak.
2. Ambil catatan yang masih punya sisa, lalu urutkan berdasarkan `tanggal` dari yang paling lama.
3. Jumlahkan semua sisanya. Kalau jumlah bayar lebih besar dari total sisa, tolak dengan pesan "Pembayaran melebihi sisa ...".
4. Bagikan uangnya satu per satu mulai dari catatan paling lama. Setiap catatan dibayar sebesar sisanya, atau sebesar uang yang tersisa kalau uangnya kurang.
5. Hasilnya daftar `Alokasi` (catatan mana dapat berapa). `terapkanAlokasi()` lalu menambahkan `Pembayaran` ke catatan-catatan itu.

Contoh uji 2: piutang 20 Nov Rp300.000 dan 1 Des Rp200.000, Budi membayar Rp350.000.
- Catatan 20 Nov paling lama, jadi dapat 300.000. Sisanya 0, status lunas. Uang tersisa 50.000.
- Catatan 1 Des dapat 50.000, jadi sisanya 150.000.

Contoh uji 3: total sisa 500.000, dibayar 600.000. Karena 600.000 > 500.000, pembayaran ditolak dan tidak ada catatan yang berubah.

Aturan yang sama dipakai untuk membayar utang (tombol "Bayar"): utang paling lama dibayar lebih dulu.

### 3. Status catatan (`tentukanStatus`)
Urutan pengecekannya:
1. Kalau `sisa` 0, statusnya **lunas**. Ini dicek pertama, jadi catatan lunas tidak mungkin terlambat.
2. Kalau ada jatuh tempo dan hari ini sudah lewat dari (jatuh tempo + `toleransiTerlambatHari`), statusnya **terlambat**.
3. Selain itu, statusnya **berjalan**.

Jam diabaikan (`tanpaJam`), jadi jatuh tempo hari ini masih "berjalan". Hari ini dikirim sebagai parameter, bukan memanggil `DateTime.now()` di dalam fungsi, supaya bisa diuji dengan tanggal tetap.

### 4. Penyimpanan
Setiap perubahan memanggil `_berubah()`, yang menyimpan seluruh daftar kontak dan catatan ke `shared_preferences` sebagai JSON. Saat aplikasi dibuka, `muatAwal()` membaca JSON itu dan mengubahnya kembali jadi objek lewat `fromMap()`.

## Cara mengubah aturan saat demo

Contoh: dosen minta "catatan baru dianggap terlambat 3 hari setelah jatuh tempo".
1. Buka `lib/logic/utang_piutang.dart`.
2. Ubah `const int toleransiTerlambatHari = 0;` jadi `3`.
3. Jalankan `flutter test`. Test "terlambat dihitung dari toleransiTerlambatHari" tetap lulus karena test itu membaca konstanta yang sama. Test status lama (jatuh tempo 5 Des, hari ini 6 Des) akan gagal karena sekarang belum terlambat. Itu wajar, tinggal jelaskan ke dosen bahwa aturannya memang berubah, lalu sesuaikan tanggal di test itu.

Contoh lain: "pembayaran untuk catatan paling baru dulu". Di `alokasikanPembayaran`, ganti `a.tanggal.compareTo(b.tanggal)` jadi `b.tanggal.compareTo(a.tanggal)`, lalu jalankan `flutter test`. Contoh uji 2 akan gagal karena urutannya terbalik. Ini bukti test-nya benar-benar mengecek aturan.

Perintah:
```bash
flutter test
flutter test test/logic/utang_piutang_test.dart   # hanya test aturan bisnis
flutter analyze
```

## Kemungkinan pertanyaan dosen

**Di mana aturan bisnisnya?**
Di `lib/logic/utang_piutang.dart`. Isinya fungsi Dart biasa tanpa import Flutter, jadi bisa diuji langsung.

**Kenapa hari ini dikirim sebagai parameter, tidak pakai `DateTime.now()`?**
Supaya test hasilnya selalu sama, berapa pun tanggal test dijalankan.

**State management-nya apa?**
Provider. `AppState` extends `ChangeNotifier` dan dipasang dengan `ChangeNotifierProvider` di `main.dart`. Layar membaca data lewat `context.watch<AppState>()` dan memanggil method lewat `context.read<AppState>()`.

**Data disimpan di mana?**
Di `shared_preferences`, sebagai teks JSON. Kodenya ada di `lib/services/penyimpanan_lokal.dart`. Pilihan ini cocok karena datanya kecil, cuma catatan pribadi.

**Bagaimana pembayaran dibagi?**
Catatan yang belum lunas diurutkan dari tanggal paling lama, lalu uang dibagikan satu per satu sampai habis. Lihat contoh uji 2 di atas.

**Bagaimana kalau bayar lebih dari sisa?**
Ditolak di `alokasikanPembayaran`, sebelum data apa pun berubah. Pesannya muncul di form.

**Kapan catatan jadi lunas dan terlambat?**
Lunas jika sisa 0. Terlambat jika lewat jatuh tempo dan belum lunas. Lunas dicek lebih dulu.

**Kalau nominal catatan diubah jadi lebih kecil dari yang sudah dibayar?**
Ditolak oleh `cekJumlahBaru`, supaya sisa tidak minus.

**Kalau kontak dihapus, catatannya bagaimana?**
Ikut terhapus (`hapusKontak`), supaya tidak ada catatan tanpa pemilik.

**Tampilan memuat, kosong, dan error di mana?**
Memuat dan error ada di `lib/screens/app_shell.dart` (`_LayarMemuat`, `_LayarGagal`), berdasarkan `AppState.status`. Tampilan kosong pakai widget `StateKosong` di daftar kontak, aktivitas, dan catatan.

**Kenapa `toMap` catatan menyimpan pembayaran?**
Karena sisa dihitung dari pembayaran. Kalau pembayaran tidak disimpan, setelah aplikasi dibuka ulang semua catatan kembali belum dibayar.

**Bagaimana WhatsApp dibuka?**
Nomor diubah ke format 62, pesan disusun, lalu link `wa.me` dibuka dengan `url_launcher` (`lib/services/whatsapp_service.dart`).

## Status pengumpulan

- `flutter analyze` bersih dan `flutter test` lulus 24 test.
- Sudah dicoba di emulator: tambah, ubah, hapus, bayar, tutup aplikasi, lalu buka lagi. Data tetap ada.
- Screenshot 1.1.0 sudah diambil ulang di `docs/screenshots/`.
- APK release 1.1.0 tersedia di halaman Releases repositori.
- Repositori publik: https://github.com/Teslakw/utang-piutang
- Video demo 3 sampai 5 menit disiapkan terpisah dari repositori.
