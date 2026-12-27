import 'package:flutter_test/flutter_test.dart';
import 'package:jajan_bali_po/providers/mode_provider.dart';

void main() {
  test('Mode awal adalah Pemilik', () {
    final mode = ModeProvider();
    expect(mode.mode, AppMode.pemilik);
    expect(mode.isPemilik, isTrue);
    expect(mode.isPelanggan, isFalse);
    expect(mode.mode.label, 'Pemilik');
  });

  test('Beralih mode memberi notifikasi hanya saat mode berubah', () {
    final mode = ModeProvider();
    var notifies = 0;
    mode.addListener(() => notifies++);

    mode.setMode(AppMode.pelanggan);
    expect(mode.mode, AppMode.pelanggan);
    expect(mode.isPelanggan, isTrue);
    expect(mode.mode.label, 'Pelanggan');
    expect(notifies, 1);

    mode.setMode(AppMode.pelanggan);
    expect(notifies, 1);
  });
}
