enum PaymentStatus { menungguDp, dpDibayar, lunas }

extension PaymentStatusLabel on PaymentStatus {
  String get label => switch (this) {
        PaymentStatus.menungguDp => 'Menunggu DP',
        PaymentStatus.dpDibayar => 'DP dibayar',
        PaymentStatus.lunas => 'Lunas',
      };
}

enum PaymentType { dp, pelunasan }

extension PaymentTypeLabel on PaymentType {
  String get label => this == PaymentType.dp ? 'DP' : 'Pelunasan';
}

/// Pembayaran berikutnya yang harus dilakukan pelanggan.
class PaymentDue {
  const PaymentDue(this.type, this.amount);
  final PaymentType type;
  final int amount;
}

class PaymentRules {
  PaymentRules._();

  static int remaining(int total, int paid) {
    final r = total - paid;
    return r < 0 ? 0 : r;
  }

  static PaymentStatus status({
    required int total,
    required int dp,
    required int paid,
  }) {
    if (paid >= total) return PaymentStatus.lunas;
    if (paid >= dp) return PaymentStatus.dpDibayar;
    return PaymentStatus.menungguDp;
  }

  /// null jika sudah lunas.
  static PaymentDue? nextDue({
    required int total,
    required int dp,
    required int paid,
  }) {
    if (paid < dp) return PaymentDue(PaymentType.dp, dp - paid);
    if (paid < total) return PaymentDue(PaymentType.pelunasan, total - paid);
    return null;
  }
}
