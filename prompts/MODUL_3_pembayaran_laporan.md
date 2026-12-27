# Prompt Modul 3: Pembayaran DP, pelunasan, dan laporan penjualan

(Tempel setelah `00_KONTEKS_BERSAMA.md`, dan lampirkan screenshot desain Figma halaman detail pesanan/pembayaran dan laporan.)

## Tugas
Sesuaikan tampilan modul saya dengan desain Figma yang saya lampirkan, tanpa merusak fungsi yang sudah ada.

## File milik saya
- `lib/screens/pembayaran/order_detail_screen.dart`: rincian pesanan + bayar DP/pelunasan + riwayat
- `lib/screens/pembayaran/report_screen.dart`: laporan penjualan
- `lib/providers/payment_provider.dart`, `lib/providers/report_provider.dart`
- (baca saja) `lib/logic/payment_rules.dart`, `lib/logic/report.dart`, `lib/logic/pricing.dart`

## Fitur yang harus tetap berfungsi
1. Detail pesanan: rincian produk, diskon, total, DP, sudah dibayar, sisa, status.
2. Tombol bayar: DP dulu (jumlah = DP), setelah itu pelunasan (jumlah = sisa). Ada dialog konfirmasi.
3. Status: Menunggu DP -> DP dibayar -> Lunas.
4. Riwayat pembayaran (jenis, jumlah, waktu).
5. Hapus pesanan dengan konfirmasi.
6. Laporan: pilih rentang tanggal ambil; jumlah pesanan, total penjualan, sudah diterima, belum dibayar; rekap per produk.

Contoh uji: total Rp105.000, DP Rp53.000 -> bayar DP Rp53.000 (status DP dibayar) -> bayar pelunasan Rp52.000 (status Lunas).

## Ide pengembangan (opsional)
- Pilihan metode pembayaran (tunai / transfer) di dialog bayar. Jika menambah kolom database, minta tim menyetujui perubahan `models/payment.dart` dan `services/database_service.dart` (perlu versi database baru).
- Filter laporan hanya pesanan lunas.

## Yang TIDAK boleh diubah
Rumus DP (50%, dibulatkan ke atas ke kelipatan Rp1.000) dan diskon.

## Selesai jika
- Tampilan mirip desain Figma.
- Uji manual sesuai contoh di atas; laporan menunjukkan angka yang cocok.
- `flutter analyze` dan `flutter test` bersih.

## Commit
```
git checkout -b modul-3-pembayaran
git add lib/screens/pembayaran lib/providers/payment_provider.dart lib/providers/report_provider.dart
git commit -m "feat(pembayaran): sesuaikan tampilan pembayaran dan laporan dengan desain"
```
