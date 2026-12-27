import 'package:flutter/material.dart';

import '../logic/payment_rules.dart';

/// Label status pembayaran pesanan.
class StatusChip extends StatelessWidget {
  const StatusChip(this.status, {super.key});

  final PaymentStatus status;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      PaymentStatus.menungguDp => Colors.orange.shade800,
      PaymentStatus.dpDibayar => Colors.blue.shade700,
      PaymentStatus.lunas => Colors.green.shade700,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        border: Border.all(color: color),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status.label,
        style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}
