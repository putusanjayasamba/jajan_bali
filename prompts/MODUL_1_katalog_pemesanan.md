# Prompt Modul 1: Katalog produk dan pemesanan oleh pelanggan

(Tempel setelah `00_KONTEKS_BERSAMA.md`, dan lampirkan screenshot desain Figma halaman katalog dan form pesanan.)

## Tugas
Sesuaikan tampilan modul saya dengan desain Figma yang saya lampirkan, tanpa merusak fungsi yang sudah ada.

## File milik saya
- `lib/screens/katalog/catalog_screen.dart`: daftar produk, tombol pesan
- `lib/screens/katalog/product_form_screen.dart`: tambah / ubah produk
- `lib/screens/katalog/order_form_screen.dart`: form pesanan pelanggan
- `lib/screens/katalog/order_list_screen.dart`: daftar pesanan
- `lib/providers/product_provider.dart`, `lib/providers/order_provider.dart`
- Warna/tema: `lib/utils/app_theme.dart` (koordinasi dengan tim sebelum mengubah)

## Fitur yang harus tetap berfungsi
1. Katalog: lihat, tambah, ubah, hapus produk (validasi: nama min. 3 karakter, harga > 0). Produk nonaktif tidak bisa dipesan.
2. Form pesanan: nama, nomor telepon (min. 9 digit), tanggal ambil, jumlah per produk.
3. Tanggal ambil hanya bisa dipilih mulai tanggal paling awal yang masih dibuka (`OrderCutoff.earliestOpenDate`).
4. Form menampilkan sisa kapasitas tanggal terpilih, ringkasan harga, diskon 10% per produk (>= 50 pcs), total, dan DP.
5. Pesanan yang melebihi sisa kapasitas atau melewati batas H-1 15.00 ditolak dengan pesan yang jelas (validasi sebenarnya di `OrderValidator`, dipanggil lewat `OrderProvider.placeOrder`).
6. Daftar pesanan menampilkan status pembayaran dan membuka detail pesanan (Modul 3).

## Yang boleh diubah
Tata letak, warna, ikon, gambar produk (opsional), urutan elemen, teks label, animasi.

## Yang TIDAK boleh diubah
Rumus harga/diskon/DP/kapasitas (pakai `Pricing`, `Capacity`, `OrderCutoff`, `OrderValidator`).

## Selesai jika
- Tampilan mirip desain Figma.
- Uji manual: pesan 30 pcs Rp3.500 -> total Rp105.000, DP Rp53.000; 60 pcs -> Rp189.000 / Rp95.000.
- `flutter analyze` dan `flutter test` bersih.

## Commit
```
git checkout -b modul-1-katalog
git add lib/screens/katalog lib/providers/product_provider.dart lib/providers/order_provider.dart
git commit -m "feat(katalog): sesuaikan tampilan katalog dan form pesanan dengan desain"
```
