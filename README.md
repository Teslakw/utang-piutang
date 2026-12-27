# Catatan Utang Piutang

Aplikasi Android berbasis Flutter untuk mencatat utang dan piutang per kontak, menerima pembayaran sebagian atau lunas, dan memantau catatan yang lewat jatuh tempo.

[![Flutter](https://img.shields.io/badge/Flutter-3.47.5-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.13.4-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Android](https://img.shields.io/badge/Android-7.0%2B-3DDC84?logo=android&logoColor=white)](#download-apk)
[![Rilis](https://img.shields.io/github/v/release/Teslakw/utang-piutang?label=rilis&color=2ea44f)](https://github.com/Teslakw/utang-piutang/releases/latest)

**[Unduh APK rilis 1.1.0](https://github.com/Teslakw/utang-piutang/releases/download/v1.1.0/utang-piutang-1.1.0.apk)** · [Semua rilis](https://github.com/Teslakw/utang-piutang/releases) · [Catatan revisi](docs/REVISI.md)

| | |
|---|---|
| Nama | I Gede Agus Supartana |
| NIM | 2401020105 |
| Kelas | TI PAGI1 |
| Mata kuliah | Pemrograman Mobile (IF23P1903) |
| Dosen | Ida Bagus Kresna Sudiatmika, S.Kom., M.T. |
| Ide aplikasi | Catatan Utang Piutang (lembar soal halaman 27) |
| Package | `id.agus.utang_piutang` |

## Tentang aplikasi

Catatan Utang Piutang membantu pengguna mencatat utang dan piutang dengan teman atau pelanggan. Setiap catatan terhubung ke satu kontak dan menyimpan jumlah, tanggal, jatuh tempo, serta keterangan. Pembayaran bisa diterima sebagian atau penuh, lalu saldo tiap kontak dihitung otomatis. Catatan yang sudah lewat jatuh tempo dan belum lunas muncul di daftar pengingat.

Data disimpan di perangkat, jadi tetap ada setelah aplikasi ditutup dan dibuka lagi.

## Tampilan

Screenshot diambil dari APK release 1.1.0 yang berjalan di emulator Android 15.

| Beranda | Laporan |
|---|---|
| ![Beranda](docs/screenshots/01-beranda.png) | ![Laporan](docs/screenshots/02-laporan.png) |

| Detail kontak | Catat transaksi |
|---|---|
| ![Detail kontak](docs/screenshots/03-detail-kontak.png) | ![Catat transaksi](docs/screenshots/04-catat-transaksi.png) |

## Download APK

APK release terbaru tersedia di halaman [Releases](https://github.com/Teslakw/utang-piutang/releases/latest).

| | |
|---|---|
| Versi | 1.1.0 (build 6) |
| Nama berkas | `utang-piutang-1.1.0.apk` |
| Ukuran | 53,99 MB |
| Minimum Android | 7.0 (API 24) |
| Target SDK | 36 |
| Package | `id.agus.utang_piutang` |
| SHA-256 | `0699C0819A82AD2818C7F5409A74F93EFEB857AD2C2722F63BD192866398722D` |

Unduh langsung: [utang-piutang-1.1.0.apk](https://github.com/Teslakw/utang-piutang/releases/download/v1.1.0/utang-piutang-1.1.0.apk)

Pasang lewat ADB:

```bash
adb install -r utang-piutang-1.1.0.apk
```

## Fitur

### Fitur wajib (lembar soal halaman 27)

1. **Data kontak**: tambah, lihat, cari, ubah, hapus, dan tandai kontak favorit.
2. **Catat utang atau piutang**: tipe catatan, kontak, jumlah, tanggal, jatuh tempo, dan keterangan. Catatan bisa diubah dan dihapus.
3. **Pembayaran sebagian atau lunas**: tombol `Tagih` untuk menerima piutang dan `Bayar` untuk membayar utang. Pembayaran dibagi otomatis ke catatan paling lama.
4. **Saldo bersih per kontak**: total sisa piutang dikurangi total sisa utang, tampil di daftar kontak dan halaman detail.
5. **Daftar yang lewat jatuh tempo**: kartu `Jatuh tempo` dan panel `Pengingat` di tab Laporan.

### Fitur teknis

- Data tersimpan di perangkat memakai `shared_preferences` dalam bentuk JSON.
- State management memakai `Provider` (`ChangeNotifier`).
- Form punya validasi dan pesan error: nama kontak wajib diisi, nominal harus lebih dari nol, jatuh tempo tidak boleh sebelum tanggal catatan, pembayaran tidak boleh melebihi total sisa.
- Tampilan memuat dan gagal memuat ada di level aplikasi; kondisi kosong muncul di daftar kontak, aktivitas, catatan, dan pengingat.
- Aturan bisnis ditampilkan di tab `Atur` untuk memudahkan tanya jawab.
- Tombol `Reset data contoh` mengembalikan data ke contoh awal.

### Bonus

- **Ingatkan via WhatsApp**: tombol di halaman detail kontak menyusun pesan pengingat berisi nama dan sisa piutang, lalu membuka WhatsApp lewat `url_launcher`.

## Aturan bisnis

1. Saldo bersih per kontak = total sisa piutang dikurangi total sisa utang.
2. Pembayaran dari kontak dipakai untuk catatan piutang paling lama lebih dulu.
3. Pembayaran tidak boleh melebihi total sisa.
4. Catatan berstatus lunas jika sisanya nol.
5. Catatan yang lewat jatuh tempo dan belum lunas berstatus terlambat.

Aturan ditulis sebagai fungsi Dart murni di `lib/logic/utang_piutang.dart`, tanpa widget dan tanpa `DateTime.now()`. Tanggal hari ini dikirim lewat parameter, jadi hasilnya bisa diuji untuk tanggal apa saja.

Nilai yang bisa diubah saat demo ada di bagian atas file yang sama, misalnya `toleransiTerlambatHari` (0 berarti sehari setelah jatuh tempo sudah terlambat). Ubah nilainya, lalu jalankan `flutter test` lagi.

## Kesesuaian dengan lembar soal

| No | Syarat teknis | Pemenuhan |
|---|---|---|
| 1 | Flutter stable terbaru dan Dart 3 | Flutter 3.47.5 stable, Dart 3.13.4 |
| 2 | Minimal 4 layar dan navigasi | Beranda, Kontak, Laporan, Detail Kontak, dan Pengaturan; navigasi lewat bottom navigation dan `Navigator.push` |
| 3 | Model dengan `fromMap` dan `toMap` | `Kontak`, `Catatan`, dan `Pembayaran` di `lib/models/` |
| 4 | Data tersimpan di perangkat | `shared_preferences` lewat `lib/services/penyimpanan_lokal.dart`; data tetap ada setelah aplikasi ditutup |
| 5 | CRUD entitas utama | Tambah, lihat, ubah, hapus kontak dan catatan di `lib/state/app_state.dart` |
| 6 | Validasi dan pesan error | Form kontak, catatan, dan pembayaran di `lib/widgets/sheets.dart`; validasi aturan di `lib/logic/utang_piutang.dart` |
| 7 | State management | `Provider` (`ChangeNotifierProvider` di `lib/main.dart`, `AppState` turunan `ChangeNotifier`) |
| 8 | Logika dipisah dari tampilan | Folder `models`, `logic`, `services`, `state`, `screens`, `widgets` di bawah `lib/` |
| 9 | Aturan bisnis fungsi Dart murni dan minimal 5 unit test, termasuk contoh uji soal | `lib/logic/utang_piutang.dart`; 24 test lulus, 13 di antaranya di `test/logic/utang_piutang_test.dart`, termasuk 3 contoh uji lembar soal |
| 10 | Tampilan kosong, memuat, error | `StateKosong` di `lib/widgets/common.dart`; `_LayarMemuat` dan `_LayarGagal` di `lib/screens/app_shell.dart` |
| 11 | `flutter analyze` tanpa error | `No issues found!` |

## Pengujian

```bash
flutter test      # 24 test lulus
flutter analyze   # No issues found!
```

Tiga contoh uji dari lembar soal ada di `test/logic/utang_piutang_test.dart`:

- Piutang ke Budi Rp300.000 dan Rp200.000, utang ke Budi Rp100.000: saldo bersih +Rp400.000.
- Budi membayar Rp350.000: piutang pertama lunas, piutang kedua sisa Rp150.000.
- Sisa piutang Rp500.000 dibayar Rp600.000: pembayaran ditolak.

Cakupan test lain:

- `test/logic/utang_piutang_test.dart`: status lunas, terlambat, berjalan, toleransi terlambat, pembayaran nol, catatan lunas yang dilewati, `cekJumlahBaru`.
- `test/logic/pengingat_test.dart`: format nomor dan link WhatsApp.
- `test/models/model_map_test.dart`: `toMap` dan `fromMap` untuk kontak dan catatan beserta riwayat pembayaran.
- `test/services/penyimpanan_lokal_test.dart`: simpan, buka ulang, ubah, dan hapus data.
- `test/clickthrough_test.dart`: alur klik utama, navigasi, form, dan validasi.
- `test/ui_smoke_test.dart`: tidak ada overflow di lebar 360 dan 430.

## Menjalankan

Prasyarat: Flutter 3.47.5 stable (Dart 3.13.4), Android SDK, serta emulator atau perangkat Android 7.0 ke atas.

```bash
git clone https://github.com/Teslakw/utang-piutang.git
cd utang-piutang
flutter pub get
flutter run
```

Build APK release:

```bash
flutter build apk --release
```

Hasil build ada di `build/app/outputs/flutter-apk/app-release.apk`.

## Struktur proyek

```text
lib/
  main.dart                 titik masuk, Provider, locale Indonesia
  data/demo_data.dart       data contoh saat pertama kali dibuka
  logic/
    utang_piutang.dart      aturan bisnis murni dan contoh uji soal
    format.dart             format rupiah, tanggal, dan label jatuh tempo
    grafik.dart             seri grafik saldo kontak
    pengingat.dart          nomor, pesan, dan link WhatsApp
  models/
    kontak.dart
    catatan.dart
    aktivitas.dart
  services/
    penyimpanan_lokal.dart  simpan dan muat data dari shared_preferences
    whatsapp_service.dart   membuka WhatsApp lewat url_launcher
  state/app_state.dart      state global dengan ChangeNotifier
  screens/                  beranda, kontak, laporan, detail, pengaturan
  theme/app_theme.dart      warna, tipografi, jarak, radius
  widgets/                  kartu saldo, grafik, baris kontak, bottom nav, panel form
test/
  logic/                    aturan bisnis dan pengingat
  models/                   fromMap dan toMap
  services/                 penyimpanan lokal
  clickthrough_test.dart    alur klik utama
  ui_smoke_test.dart        cek overflow layar
docs/
  REVISI.md                 catatan perubahan versi 1.1.0
  screenshots/              screenshot APK 1.1.0
```

Alur ketergantungan satu arah: `screens` memanggil `state`, `state` memanggil `logic` dan `services`. `widgets` menampilkan data, sedangkan panel form di dalamnya memanggil aksi di `state`.

## Rilis

- **v1.1.0** (27 Desember 2026): rilis untuk pengumpulan UAS. Berisi CRUD kontak dan catatan, penyimpanan lokal, tampilan memuat, gagal, dan kosong, 24 unit test, pengingat WhatsApp, dan APK release.

Halaman rilis: [github.com/Teslakw/utang-piutang/releases](https://github.com/Teslakw/utang-piutang/releases)

## Dokumentasi tambahan

- [Catatan revisi 1.1.0](docs/REVISI.md): apa yang berubah dari versi awal, cara kerja logika utama, dan kemungkinan pertanyaan dosen.

---

Dibuat oleh I Gede Agus Supartana (2401020105) untuk UAS Pemrograman Mobile, TI PAGI1.
