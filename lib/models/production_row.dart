/// Satu baris daftar produksi dapur: nama produk dan total pcs untuk satu tanggal.
class ProductionRow {
  const ProductionRow({required this.productName, required this.qty});

  final String productName;
  final int qty;

  Map<String, Object?> toMap() => {'product_name': productName, 'qty': qty};

  factory ProductionRow.fromMap(Map<String, Object?> m) {
    return ProductionRow(
      productName: m['product_name'] as String,
      qty: (m['qty'] as num).toInt(),
    );
  }
}
