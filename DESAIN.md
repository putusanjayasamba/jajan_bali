# Catatan Desain (Figma)

Desain: https://ozone-unit-87928225.figma.site/

Tampilan di kerangka ini masih **tema netral bergaya Bali** (cokelat batik, emas, krem),
karena situs Figma tidak bisa dibaca otomatis. Cara menyamakan dengan desain:

1. Ambil screenshot tiap halaman desain Figma.
2. Isi tabel di bawah (warna bisa diambil dengan eyedropper dari screenshot).
3. Ubah warna di `lib/utils/app_theme.dart`, lalu minta AI menyesuaikan layar modul Anda
   dengan screenshot (lihat folder `prompts/`).

| Item | Nilai dari Figma |
|------|------------------|
| Warna utama | _#......_ |
| Warna aksen | _#......_ |
| Warna latar | _#......_ |
| Font | _..._ |
| Radius sudut kartu | _..._ |

## Halaman yang sudah ada di aplikasi

| Halaman | Modul | File |
|---------|-------|------|
| Katalog produk | 1 | `screens/katalog/catalog_screen.dart` |
| Tambah / ubah produk | 1 | `screens/katalog/product_form_screen.dart` |
| Form pesanan | 1 | `screens/katalog/order_form_screen.dart` |
| Daftar pesanan | 1 | `screens/katalog/order_list_screen.dart` |
| Produksi dapur | 2 | `screens/produksi/production_screen.dart` |
| Detail pesanan + pembayaran | 3 | `screens/pembayaran/order_detail_screen.dart` |
| Laporan penjualan | 3 | `screens/pembayaran/report_screen.dart` |
