class OrderItem {
  const OrderItem({
    this.id,
    this.orderId,
    required this.productId,
    required this.productName,
    required this.unitPrice,
    required this.qty,
    required this.lineTotal,
  });

  final int? id;
  final int? orderId;
  final int productId;
  final String productName;
  final int unitPrice;
  final int qty;

  /// Total baris setelah diskon (sudah dihitung oleh Pricing).
  final int lineTotal;

  int get discount => unitPrice * qty - lineTotal;

  Map<String, Object?> toMap({int? orderId}) => {
        'id': id,
        'order_id': orderId ?? this.orderId,
        'product_id': productId,
        'product_name': productName,
        'unit_price': unitPrice,
        'qty': qty,
        'line_total': lineTotal,
      };

  factory OrderItem.fromMap(Map<String, Object?> m) {
    return OrderItem(
      id: m['id'] as int?,
      orderId: m['order_id'] as int?,
      productId: m['product_id'] as int,
      productName: m['product_name'] as String,
      unitPrice: m['unit_price'] as int,
      qty: m['qty'] as int,
      lineTotal: m['line_total'] as int,
    );
  }
}
