# Konteks bersama (tempel ini ke AI PERTAMA, sebelum prompt modul)

Saya mengerjakan bagian dari aplikasi Flutter bersama 2 teman satu kelompok.
Kerangka proyek sudah jadi dan berjalan; tugas saya menyesuaikan/menyempurnakan **satu modul** saja.

## Aplikasi
**Jajan Bali PO**: aplikasi pre-order kue dan jajan Bali. Pesanan diterima sebelum hari produksi.

## Aturan bisnis (JANGAN diubah)
- Kapasitas produksi 200 pcs per tanggal ambil, untuk semua produk.
- Pesanan untuk suatu tanggal ditutup H-1 pukul 15.00.
- Pesan 50 pcs atau lebih untuk satu produk: diskon 10% untuk produk itu.
- DP 50% dari total, dibulatkan ke atas ke kelipatan Rp1.000.
- Contoh: 30 pcs Rp3.500 -> total Rp105.000, DP Rp53.000. 60 pcs Rp3.500 -> total Rp189.000, DP Rp95.000. Sisa kapasitas 20 pcs, pesan 30 pcs -> ditolak.

Semua aturan ini ada di `lib/logic/` (Dart murni, tanpa widget) dan sudah diuji di `test/`.
Semua angka ada di `lib/logic/rules.dart`.

## Teknologi
Flutter stable terbaru, Dart 3, Material 3, state management **Provider**, database **sqflite**, paket `intl`.

## Struktur
```
lib/models/      kelas model + fromMap/toMap
lib/logic/       aturan bisnis murni (JANGAN diubah tanpa izin tim)
lib/services/    akses SQLite
lib/providers/   ChangeNotifier per modul
lib/screens/     katalog/ (Modul 1), produksi/ (Modul 2), pembayaran/ (Modul 3)
lib/widgets/     komponen bersama: StatusBody (memuat/error/kosong), InfoRow, StatusChip, StatCard
lib/utils/       app_theme.dart (warna), format.dart (rupiah, tanggal)
test/            unit test
```

## Ketentuan dosen yang HARUS tetap terpenuhi
- Minimal 4 layar yang saling terhubung dengan navigasi.
- Model punya `fromMap` dan `toMap`.
- Data tersimpan di perangkat dan tetap ada setelah aplikasi ditutup.
- Entitas utama bisa ditambah, dilihat, diubah, dihapus (CRUD).
- Setiap form punya validasi dan pesan error yang jelas.
- Logika dipisah dari tampilan (jangan tulis aturan bisnis di dalam widget).
- Ada tampilan data kosong, sedang memuat, dan error (pakai `StatusBody`).
- `flutter analyze` tanpa error dan `flutter test` lulus.

## Aturan kerja
- Ubah HANYA file di folder modul saya (disebut di prompt modul). Jika perlu mengubah file lain, jelaskan kenapa dan minta saya konfirmasi ke tim.
- Jangan ubah nama kelas/fungsi publik di `logic/`, `models/`, `services/` karena dipakai modul lain.
- Berikan **file lengkap** (bukan potongan), siap disalin, lengkap dengan import.
- Gunakan bahasa Indonesia untuk semua teks di layar.
- Setelah selesai, beri daftar file yang berubah dan cara mengujinya.
