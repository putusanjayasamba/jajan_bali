import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../logic/date_utils.dart';
import '../../providers/mode_provider.dart';
import '../../providers/order_provider.dart';
import '../../utils/format.dart';
import '../../widgets/status_body.dart';
import '../../widgets/status_chip.dart';
import '../pembayaran/order_detail_screen.dart';
import 'order_form_screen.dart';

/// MODUL 1: daftar pesanan pelanggan (diurutkan menurut tanggal ambil).
class OrderListScreen extends StatefulWidget {
  const OrderListScreen({super.key});

  @override
  State<OrderListScreen> createState() => _OrderListScreenState();
}

class _OrderListScreenState extends State<OrderListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<OrderProvider>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<OrderProvider>();
    final bool isPelanggan =
        context.watch<ModeProvider>().mode == AppMode.pelanggan;
    return Scaffold(
      appBar: AppBar(
        title: Text(isPelanggan ? 'Pesanan Saya' : 'Pesanan'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const OrderFormScreen()),
        ),
        icon: const Icon(Icons.add_shopping_cart),
        label: const Text('Pesanan Baru'),
      ),
      body: StatusBody(
        status: provider.status,
        error: provider.error,
        isEmpty: provider.orders.isEmpty,
        emptyMessage: 'Belum ada pesanan.',
        onRetry: provider.load,
        child: ListView.builder(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
          itemCount: provider.orders.length,
          itemBuilder: (_, i) {
            final o = provider.orders[i];
            return Card(
              child: ListTile(
                title: Text(o.customerName),
                subtitle: Text(
                  'Ambil ${tanggalPendek(parseDateKey(o.pickupDate))} • ${o.totalQty} pcs',
                ),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      rupiah(o.total),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    StatusChip(o.status),
                  ],
                ),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => OrderDetailScreen(
                      orderId: o.id!,
                      readOnly: isPelanggan,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
