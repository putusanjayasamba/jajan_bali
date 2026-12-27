# Panduan Kelompok: Pembagian Modul dan Git

## Pembagian kerja

Setiap anggota memegang **satu folder**, jadi hampir tidak ada konflik saat digabung.

| Modul | Folder utama | Provider |
|-------|--------------|----------|
| 1. Katalog & pemesanan | `lib/screens/katalog/` | `product_provider.dart`, `order_provider.dart` |
| 2. Produksi dapur | `lib/screens/produksi/` | `production_provider.dart` |
| 3. Pembayaran & laporan | `lib/screens/pembayaran/` | `payment_provider.dart`, `report_provider.dart` |

Yang **dipakai bersama** dan sebaiknya tidak diubah sendiri-sendiri:
`lib/logic/`, `lib/models/`, `lib/services/`, `lib/utils/`, `pubspec.yaml`, `lib/main.dart`.
Kalau perlu mengubah, bilang di grup dulu.

## Langkah kerja tiap anggota

1. Buka `prompts/00_KONTEKS_BERSAMA.md`, salin seluruh isinya ke AI.
2. Salin juga prompt modul milik Anda (`prompts/MODUL_1_...md`, dst.).
3. Lampirkan screenshot desain Figma untuk halaman modul Anda.
4. Tempel kode hasil AI ke file di folder modul Anda.
5. Jalankan `flutter analyze` dan `flutter test`. Keduanya harus bersih.
6. Commit dan push (lihat di bawah).

## Git

**Satu orang** (ketua) membuat repository di GitHub, lalu:

```bash
cd jajan_bali_po
git init
git add .
git commit -m "chore: kerangka awal aplikasi"
git branch -M main
git remote add origin https://github.com/<akun>/<repo>.git
git push -u origin main
```

Tambahkan dua anggota lain sebagai collaborator, dan undang akun dosen (atau buat repo public).

**Anggota lain:**

```bash
git clone https://github.com/<akun>/<repo>.git
cd jajan_bali_po
flutter create . --project-name jajan_bali_po --platforms=android
rm -f test/widget_test.dart
flutter pub get
```

**Setiap anggota bekerja di branch sendiri:**

```bash
git checkout -b modul-1-katalog        # modul-2-produksi / modul-3-pembayaran
# ...kerjakan...
git add lib/screens/katalog lib/providers/product_provider.dart
git commit -m "feat(katalog): sesuaikan tampilan dengan desain"
git pull origin main --rebase          # ambil perubahan terbaru dulu
git push -u origin modul-1-katalog
```

Lalu buka Pull Request di GitHub ke `main`, minta satu teman memeriksa, dan merge.

Format pesan commit yang disarankan: `feat(modul): ...`, `fix(modul): ...`, `docs: ...`, `test: ...`.

## Sebelum mengumpulkan

- [ ] `flutter analyze` tanpa error
- [ ] `flutter test` semua lulus
- [ ] README: isi NIM dan tempel minimal 4 screenshot
- [ ] APK release sudah dibuat
- [ ] Video demo 3 sampai 5 menit (semua fitur wajib)
- [ ] Siap diminta mengubah satu aturan di `lib/logic/rules.dart` lalu menjalankan ulang `flutter test`
