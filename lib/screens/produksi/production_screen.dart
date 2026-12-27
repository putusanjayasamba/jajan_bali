import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../logic/cutoff.dart';
import '../../logic/rules.dart';
import '../../providers/production_provider.dart';
import '../../utils/format.dart';
import '../../widgets/status_body.dart';

/// MODUL 2: kapasitas produksi harian dan daftar produksi per tanggal untuk dapur.
class ProductionScreen extends StatefulWidget {
  const ProductionScreen({super.key});

  @override
  State<ProductionScreen> createState() => _ProductionScreenState();
}

class _ProductionScreenState extends State<ProductionScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<ProductionProvider>().load();
    });
  }

  Future<void> _pickDate(ProductionProvider p) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: p.selectedDate,
      firstDate: now.subtract(const Duration(days: 30)),
      lastDate: now.add(const Duration(days: 180)),
      helpText: 'Tanggal ambil',
    );
    if (picked != null) p.setDate(picked);
  }

  void _shift(ProductionProvider p, int days) {
    final d = p.selectedDate;
    p.setDate(DateTime(d.year, d.month, d.day + days));
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<ProductionProvider>();
    final theme = Theme.of(context);
    final open = OrderCutoff.isOpen(p.selectedDate, DateTime.now());
    final deadline = OrderCutoff.deadlineFor(p.selectedDate);
    final progress = (p.used / Rules.dailyCapacity).clamp(0.0, 1.0);

    return Scaffold(
      appBar: AppBar(title: const Text('Produksi Dapur')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
            child: Row(
              children: [
                IconButton(
                  tooltip: 'Hari sebelumnya',
                  icon: const Icon(Icons.chevron_left),
                  onPressed: () => _shift(p, -1),
                ),
                Expanded(
                  child: TextButton.icon(
                    onPressed: () => _pickDate(p),
                    icon: const Icon(Icons.event),
                    label: Text(tanggalPanjang(p.selectedDate)),
                  ),
                ),
                IconButton(
                  tooltip: 'Hari berikutnya',
                  icon: const Icon(Icons.chevron_right),
                  onPressed: () => _shift(p, 1),
                ),
              ],
            ),
          ),
          Expanded(
            child: StatusBody(
              status: p.status,
              error: p.error,
              isEmpty: false,
              emptyMessage: '',
              onRetry: p.load,
              child: ListView(
                padding: const EdgeInsets.all(12),
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Kapasitas: ${p.used} / ${Rules.dailyCapacity} pcs',
                            style: theme.textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          LinearProgressIndicator(value: progress, minHeight: 10),
                          const SizedBox(height: 8),
                          Text('Sisa kapasitas: ${p.remaining} pcs'),
                          const SizedBox(height: 4),
                          Text(
                            open
                                ? 'Pemesanan dibuka sampai ${tanggalJam(deadline)}'
                                : 'Pemesanan ditutup (batas ${tanggalJam(deadline)})',
                            style: TextStyle(
                              color: open
                                  ? Colors.green.shade700
                                  : theme.colorScheme.error,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text('Daftar produksi', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 4),
                  if (p.rows.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Text('Belum ada pesanan untuk tanggal ini.'),
                    ),
                  for (final r in p.rows)
                    Card(
                      child: ListTile(
                        title: Text(r.productName),
                        trailing: Text(
                          '${r.qty} pcs',
                          style: theme.textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  if (p.orders.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text('Pesanan tanggal ini', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 4),
                    for (final o in p.orders)
                      Card(
                        child: ListTile(
                          title: Text(o.customerName),
                          subtitle: Text(
                            o.items.map((i) => '${i.productName} ${i.qty}').join(', '),
                          ),
                          trailing: Text('${o.totalQty} pcs'),
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
