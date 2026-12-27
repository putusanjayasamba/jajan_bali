import '../logic/payment_rules.dart';

class Payment {
  const Payment({
    this.id,
    required this.orderId,
    required this.type,
    required this.amount,
    required this.paidAt,
  });

  final int? id;
  final int orderId;
  final PaymentType type;
  final int amount;
  final String paidAt;

  Map<String, Object?> toMap() => {
        'id': id,
        'order_id': orderId,
        'type': type.name,
        'amount': amount,
        'paid_at': paidAt,
      };

  factory Payment.fromMap(Map<String, Object?> m) {
    return Payment(
      id: m['id'] as int?,
      orderId: m['order_id'] as int,
      type: PaymentType.values.byName(m['type'] as String),
      amount: m['amount'] as int,
      paidAt: m['paid_at'] as String,
    );
  }
}
