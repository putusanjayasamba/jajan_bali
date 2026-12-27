import 'package:intl/intl.dart';

final NumberFormat _rupiah =
    NumberFormat.currency(locale: 'id_ID', symbol: 'Rp', decimalDigits: 0);

/// 105000 -> "Rp105.000"
String rupiah(int value) => _rupiah.format(value);

/// "Sabtu, 20 Desember 2026" (butuh initializeDateFormatting('id_ID') di main).
String tanggalPanjang(DateTime d) =>
    DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(d);

/// "Sab, 20 Des 2026"
String tanggalPendek(DateTime d) =>
    DateFormat('EEE, d MMM yyyy', 'id_ID').format(d);

/// "19 Des 2026 15.00"
String tanggalJam(DateTime d) =>
    DateFormat('d MMM yyyy HH.mm', 'id_ID').format(d);
