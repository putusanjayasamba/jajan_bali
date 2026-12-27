import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/report_provider.dart';
import '../../utils/format.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/status_body.dart';

/// MODUL 3: laporan penjualan berdasarkan rentang tanggal ambil.
class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<ReportProvider>().load();
    });
  }

  Future<void> _pick(ReportProvider p, {required bool isFrom}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isFrom ? p.from : p.to,
      firstDate: DateTime(2024),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    if (isFrom) {
      p.setRange(picked, p.to.isBefore(picked) ? picked : p.to);
    } else {
      p.setRange(p.from.isAfter(picked) ? picked : p.from, picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<ReportProvider>();
    final r = p.report;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Laporan Penjualan')),
      body: StatusBody(
        status: p.status,
        error: p.error,
        isEmpty: false,
        emptyMessage: '',
        onRetry: p.load,
        child: ListView(
          padding: const EdgeInsets.all(12),
          children: [
            Text('Tanggal ambil', style: theme.textTheme.labelLarge),
            const SizedBox(height: 4),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _pick(p, isFrom: true),
                    icon: const Icon(Icons.event),
                    label: Text(tanggalPendek(p.from)),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: Text('s/d'),
                ),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _pick(p, isFrom: false),
                    icon: const Icon(Icons.event),
                    label: Text(tanggalPendek(p.to)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: StatCard(title: 'Jumlah pesanan', value: '${r.orderCount}'),
                ),
                Expanded(
                  child: StatCard(title: 'Total penjualan', value: rupiah(r.totalSales)),
                ),
              ],
            ),
            Row(
              children: [
                Expanded(
                  child: StatCard(title: 'Sudah diterima', value: rupiah(r.totalPaid)),
                ),
                Expanded(
                  child: StatCard(title: 'Belum dibayar', value: rupiah(r.outstanding)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text('Penjualan per produk', style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            if (r.perProduct.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Text('Belum ada pesanan pada rentang tanggal ini.'),
              ),
            for (final s in r.perProduct)
              Card(
                child: ListTile(
                  title: Text(s.name),
                  subtitle: Text('${s.qty} pcs'),
                  trailing: Text(
                    rupiah(s.revenue),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
