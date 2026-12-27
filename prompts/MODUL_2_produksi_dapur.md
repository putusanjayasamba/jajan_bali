# Prompt Modul 2: Kapasitas produksi harian dan daftar produksi untuk dapur

(Tempel setelah `00_KONTEKS_BERSAMA.md`, dan lampirkan screenshot desain Figma halaman produksi/dapur.)

## Tugas
Sesuaikan tampilan modul saya dengan desain Figma yang saya lampirkan, tanpa merusak fungsi yang sudah ada.

## File milik saya
- `lib/screens/produksi/production_screen.dart`
- `lib/providers/production_provider.dart`
- (baca saja) `lib/logic/capacity.dart`, `lib/logic/cutoff.dart`, `lib/services/order_service.dart`

## Fitur yang harus tetap berfungsi
1. Pilih tanggal ambil (panah hari sebelum/sesudah dan date picker).
2. Kartu kapasitas: terpakai / 200 pcs, bar progres, sisa kapasitas.
3. Status pemesanan tanggal itu: dibuka sampai H-1 15.00 atau sudah ditutup.
4. Daftar produksi: total pcs per produk untuk tanggal terpilih (untuk dapur).
5. Daftar pesanan pada tanggal itu (nama pelanggan dan rincian produk).
6. Tampilan memuat dan error lewat `StatusBody`; keadaan kosong: "Belum ada pesanan untuk tanggal ini."

## Ide pengembangan (opsional, jika ada waktu)
- Warna bar kapasitas berubah saat hampir penuh (mis. di atas 80%).
- Tombol "bagikan daftar produksi" sebagai teks.
- Tambahan unit test di `test/` untuk fungsi baru yang Anda tulis di `logic/` (koordinasi dengan tim).

## Yang TIDAK boleh diubah
Aturan kapasitas 200 pcs dan batas H-1 15.00 (ada di `lib/logic/rules.dart`).

## Selesai jika
- Tampilan mirip desain Figma.
- Uji manual: buat pesanan 30 pcs untuk besok -> terpakai 30/200, sisa 170; daftar produksi menampilkan produk dan 30 pcs.
- `flutter analyze` dan `flutter test` bersih.

## Commit
```
git checkout -b modul-2-produksi
git add lib/screens/produksi lib/providers/production_provider.dart
git commit -m "feat(produksi): sesuaikan tampilan kapasitas dan daftar produksi dengan desain"
```
