import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../logic/date_utils.dart';
import '../../logic/payment_rules.dart';
import '../../logic/rules.dart';
import '../../models/order.dart';
import '../../models/payment.dart';
import '../../providers/load_status.dart';
import '../../providers/order_provider.dart';
import '../../providers/payment_provider.dart';
import '../../utils/format.dart';
import '../../widgets/info_row.dart';
import '../../widgets/status_chip.dart';

/// MODUL 3: detail pesanan, pembayaran DP dan pelunasan, riwayat pembayaran.
class OrderDetailScreen extends StatefulWidget {
  const OrderDetailScreen({
    super.key,
    required this.orderId,
    this.readOnly = false,
  });

  final int orderId;

  /// Mode pelanggan: hanya melihat rincian & riwayat, tanpa aksi kasir.
  final bool readOnly;

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  late Future<List<Payment>> _history;
  bool _paying = false;

  @override
  void initState() {
    super.initState();
    _history = context.read<PaymentProvider>().history(widget.orderId);
  }

  Future<void> _pay(Order order, PaymentDue due) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Catat pembayaran ${due.type.label}?'),
        content: Text('Jumlah: ${rupiah(due.amount)}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Catat'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;

    setState(() => _paying = true);
    final payments = context.read<PaymentProvider>();
    final orders = context.read<OrderProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final error = await payments.pay(order);
    await orders.load();
    if (!mounted) return;
    setState(() {
      _paying = false;
      _history = payments.history(order.id!);
    });
    messenger.showSnackBar(
      SnackBar(content: Text(error ?? 'Pembayaran ${due.type.label} tercatat.')),
    );
  }

  Future<void> _delete(Order order) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus pesanan?'),
        content: const Text('Pesanan dan riwayat pembayarannya akan dihapus.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final orders = context.read<OrderProvider>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final error = await orders.remove(order.id!);
    if (error != null) {
      messenger.showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final orders = context.watch<OrderProvider>();
    Order? order;
    for (final o in orders.orders) {
      if (o.id == widget.orderId) order = o;
    }
    if (order == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail Pesanan')),
        body: Center(
          child: orders.status == LoadStatus.loading
              ? const CircularProgressIndicator()
              : const Text('Pesanan tidak ditemukan.'),
        ),
      );
    }

    final theme = Theme.of(context);
    final due = PaymentRules.nextDue(
      total: order.total,
      dp: order.dpAmount,
      paid: order.paidAmount,
    );
    final current = order;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Pesanan'),
        actions: [
          if (!widget.readOnly)
            IconButton(
              tooltip: 'Hapus pesanan',
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _delete(current),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  order.customerName,
                  style: theme.textTheme.titleLarge,
                ),
              ),
              StatusChip(order.status),
            ],
          ),
          Text(order.phone),
          const SizedBox(height: 4),
          Text('Ambil: ${tanggalPanjang(parseDateKey(order.pickupDate))}'),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Rincian', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  for (final i in order.items) ...[
                    InfoRow(
                      '${i.productName} × ${i.qty}',
                      rupiah(i.unitPrice * i.qty),
                    ),
                    if (i.discount > 0)
                      InfoRow(
                        '   Diskon ${Rules.discountPercent}%',
                        '- ${rupiah(i.discount)}',
                        color: Colors.green.shade700,
                      ),
                  ],
                  const Divider(),
                  InfoRow('Total', rupiah(order.total), bold: true),
                  InfoRow('DP (${Rules.dpPercent}%)', rupiah(order.dpAmount)),
                  InfoRow('Sudah dibayar', rupiah(order.paidAmount)),
                  InfoRow('Sisa', rupiah(order.remaining), bold: true),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (due == null)
            const Card(
              child: ListTile(
                leading: Icon(Icons.check_circle, color: Colors.green),
                title: Text('Pesanan sudah lunas'),
              ),
            )
          else if (widget.readOnly)
            Card(
              child: ListTile(
                leading: const Icon(Icons.info_outline),
                title: Text(
                  'Menunggu ${due.type.label} ${rupiah(due.amount)}',
                ),
                subtitle: const Text('Pembayaran dicatat oleh pihak UMKM.'),
              ),
            )
          else
            FilledButton.icon(
              onPressed: _paying ? null : () => _pay(current, due),
              icon: const Icon(Icons.payments_outlined),
              label: Text('Bayar ${due.type.label} ${rupiah(due.amount)}'),
            ),
          const SizedBox(height: 16),
          Text('Riwayat pembayaran', style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          FutureBuilder<List<Payment>>(
            future: _history,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              if (snapshot.hasError) {
                return const Text('Gagal memuat riwayat pembayaran.');
              }
              final list = snapshot.data ?? const [];
              if (list.isEmpty) return const Text('Belum ada pembayaran.');
              return Column(
                children: [
                  for (final p in list)
                    ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.receipt_outlined),
                      title: Text('${p.type.label} • ${rupiah(p.amount)}'),
                      subtitle: Text(tanggalJam(DateTime.parse(p.paidAt))),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
