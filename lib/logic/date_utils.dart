/// Kunci tanggal berformat yyyy-MM-dd (dipakai di database dan perbandingan).
String dateKey(DateTime d) {
  final y = d.year.toString().padLeft(4, '0');
  final m = d.month.toString().padLeft(2, '0');
  final day = d.day.toString().padLeft(2, '0');
  return '$y-$m-$day';
}

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

DateTime parseDateKey(String key) => DateTime.parse(key);
