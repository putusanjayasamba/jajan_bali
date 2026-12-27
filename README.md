# Jajan Bali PO

Aplikasi Flutter untuk usaha kue dan jajan Bali yang menerima **pre-order** sebelum hari produksi.
UAS Pemrograman Mobile (IF23P1903), kelas TI PAGI3. **Kelompok 2 (UMKM)**.

| Nama | NIM |
|------|-----|
| I Made Sukarta | 2401020071 |
| Putu Sanjaya Samba | 2401020087 |
| Ida Bagus Gede Angga Mahardika Pemaron | 2401020083 |

## Fitur (3 modul)

1. **Katalog & pemesanan**: lihat, tambah, ubah, hapus produk; pelanggan memesan dengan memilih tanggal ambil dan jumlah per produk.
2. **Produksi dapur**: kapasitas harian (terpakai / sisa) dan daftar produksi per tanggal ambil.
3. **Pembayaran & laporan**: bayar DP, pelunasan, riwayat pembayaran, laporan penjualan per rentang tanggal.

## Mode pengguna

Satu aplikasi tanpa login, dengan sakelar **Mode Pelanggan / Mode Pemilik** di bar atas:

- **Pemilik** (default): akses penuh — kelola produk (tambah/ubah/hapus), lihat & catat pembayaran, produksi dapur, dan laporan penjualan.
- **Pelanggan**: hanya tab **Katalog** (produk aktif, tanpa tombol kelola) dan **Pesanan** (buat pesanan baru + lihat status & rincian; pembayaran dicatat oleh UMKM).

## Aturan bisnis

Semua angka ada di satu file: `lib/logic/rules.dart`.

- Kapasitas produksi **200 pcs per tanggal ambil**, untuk semua produk digabung.
- Pesanan untuk suatu tanggal **ditutup H-1 pukul 15.00** (tepat 15.00 sudah tutup).
- Pesan **50 pcs atau lebih** untuk satu produk: **diskon 10%** untuk produk itu saja.
- **DP 50%** dari total, dibulatkan ke atas ke kelipatan Rp1.000 (tidak pernah melebihi total).

Contoh uji (semuanya ada di folder `test/`):

| Kasus | Hasil |
|-------|-------|
| 30 pcs × Rp3.500 | total Rp105.000, DP Rp53.000 |
| 60 pcs × Rp3.500 | total Rp189.000, DP Rp95.000 |
| Sisa kapasitas 20 pcs, pesan 30 pcs | ditolak |

## Cara menjalankan

Folder ini belum berisi folder `android/` dan `ios/`. Buat sekali saja:

```bash
cd jajan_bali_po
flutter create . --project-name jajan_bali_po --platforms=android
rm -f test/widget_test.dart      # file contoh bawaan flutter create, hapus
flutter pub get
flutter test                     # jalankan unit test aturan bisnis
flutter analyze                  # harus tanpa error
flutter run                      # jalankan di emulator / HP
flutter build apk --release      # APK ada di build/app/outputs/flutter-apk/
```

> Jika `flutter pub get` mengeluh soal versi paket, jalankan `flutter pub upgrade`.

## Struktur folder

```
lib/
  main.dart               titik masuk + daftar Provider
  models/                 Product, Order, OrderItem, Payment, ProductionRow (fromMap/toMap)
  logic/                  aturan bisnis murni Dart (diuji di test/)
  services/               akses database SQLite (sqflite)
  providers/              state management (Provider)
  screens/
    katalog/              MODUL 1
    produksi/             MODUL 2
    pembayaran/           MODUL 3
  widgets/                komponen dipakai bersama
  utils/                  tema dan format
test/                     unit test (30 kasus)
prompts/                  prompt AI per modul untuk anggota kelompok
```

## Screenshot

| Katalog Jajan Bali | Form Pesanan Baru |
|:---:|:---:|
| <img src="screenshots/01_katalog.jpeg" width="280" alt="Katalog Jajan Bali"> | <img src="screenshots/03_pesanan_baru.jpeg" width="280" alt="Form Pesanan Baru"> |
| **Daftar Pesanan** | **Produksi Dapur** |
| <img src="screenshots/02_pesanan.jpeg" width="280" alt="Daftar Pesanan"> | <img src="screenshots/04_produksi.jpeg" width="280" alt="Produksi Dapur"> |
| **Pilih Tanggal Ambil** | **Laporan Penjualan** |
| <img src="screenshots/05_produksi_tanggal.jpeg" width="280" alt="Pilih Tanggal Ambil"> | <img src="screenshots/06_laporan.jpeg" width="280" alt="Laporan Penjualan"> |
