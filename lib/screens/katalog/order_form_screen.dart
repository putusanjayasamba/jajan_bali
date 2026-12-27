import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../logic/capacity.dart';
import '../../logic/cutoff.dart';
import '../../logic/date_utils.dart';
import '../../logic/order_validator.dart';
import '../../logic/pricing.dart';
import '../../logic/rules.dart';
import '../../models/order_item.dart';
import '../../models/product.dart';
import '../../providers/load_status.dart';
import '../../providers/order_provider.dart';
import '../../providers/product_provider.dart';
import '../../utils/format.dart';
import '../../widgets/info_row.dart';

/// MODUL 1: form pemesanan oleh pelanggan (pilih tanggal ambil + jumlah per produk).
class OrderFormScreen extends StatefulWidget {
  const OrderFormScreen({super.key, this.initialProduct});

  final Product? initialProduct;

  @override
  State<OrderFormScreen> createState() => _OrderFormScreenState();
}

class _OrderFormScreenState extends State<OrderFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final Map<int, int> _qty = {};
  late DateTime _pickupDate;
  int _used = 0;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _pickupDate = OrderCutoff.earliestOpenDate(DateTime.now());
    final initial = widget.initialProduct?.id;
    if (initial != null) _qty[initial] = 1;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ProductProvider>().load();
      _loadUsed();
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadUsed() async {
    final used = await context.read<OrderProvider>().usedQty(_pickupDate);
    if (mounted) setState(() => _used = used);
  }

  Future<void> _pickDate() async {
    final first = OrderCutoff.earliestOpenDate(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: _pickupDate.isBefore(first) ? first : _pickupDate,
      firstDate: first,
      lastDate: first.add(const Duration(days: 90)),
      helpText: 'Tanggal ambil',
    );
    if (picked == null) return;
    setState(() => _pickupDate = dateOnly(picked));
    _loadUsed();
  }

  List<OrderItem> _items(List<Product> products) {
    return [
      for (final p in products)
        if ((_qty[p.id] ?? 0) > 0)
          Pricing.itemFor(
            productId: p.id!,
            productName: p.name,
            unitPrice: p.price,
            qty: _qty[p.id]!,
          ),
    ];
  }

  Future<void> _submit(List<Product> active) async {
    if (!_formKey.currentState!.validate()) return;
    final items = _items(active);
    if (items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih minimal satu produk dan isi jumlahnya.')),
      );
      return;
    }
    setState(() => _saving = true);
    final error = await context.read<OrderProvider>().placeOrder(
          customerName: _nameCtrl.text,
          phone: _phoneCtrl.text,
          pickupDate: _pickupDate,
          items: items,
        );
    if (!mounted) return;
    setState(() => _saving = false);
    if (error != null) {
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Pesanan ditolak'),
          content: Text(error),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Mengerti'),
            ),
          ],
        ),
      );
      _loadUsed();
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Pesanan berhasil dibuat. Lanjutkan dengan membayar DP.')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final productProvider = context.watch<ProductProvider>();
    final active = productProvider.items.where((p) => p.active && p.id != null).toList();
    final items = _items(active);
    final total = Pricing.orderTotal(items);
    final check = items.isEmpty
        ? null
        : OrderValidator.validate(
            items: items,
            pickupDate: _pickupDate,
            now: DateTime.now(),
            usedQty: _used,
          );
    final theme = Theme.of(context);
    final deadline = OrderCutoff.deadlineFor(_pickupDate);

    return Scaffold(
      appBar: AppBar(title: const Text('Pesanan Baru')),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: FilledButton(
            onPressed: _saving ? null : () => _submit(active),
            child: Text(_saving ? 'Menyimpan...' : 'Kirim Pesanan'),
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: 'Nama pelanggan'),
              textCapitalization: TextCapitalization.words,
              validator: (v) =>
                  (v ?? '').trim().isEmpty ? 'Nama pelanggan wajib diisi' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _phoneCtrl,
              decoration: const InputDecoration(labelText: 'Nomor WhatsApp / telepon'),
              keyboardType: TextInputType.phone,
              validator: (v) {
                final digits = (v ?? '').replaceAll(RegExp(r'\D'), '');
                if (digits.isEmpty) return 'Nomor telepon wajib diisi';
                if (digits.length < 9) return 'Nomor tidak valid (minimal 9 digit)';
                return null;
              },
            ),
            const SizedBox(height: 16),
            Card(
              child: ListTile(
                leading: const Icon(Icons.event),
                title: Text(tanggalPanjang(_pickupDate)),
                subtitle: Text(
                  'Sisa kapasitas: ${Capacity.remaining(_used)} dari ${Rules.dailyCapacity} pcs\n'
                  'Batas pesan: ${tanggalJam(deadline)}',
                ),
                isThreeLine: true,
                trailing: const Icon(Icons.edit_calendar),
                onTap: _pickDate,
              ),
            ),
            const SizedBox(height: 8),
            Text('Pilih produk', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            if (productProvider.status == LoadStatus.loading)
              const LinearProgressIndicator()
            else if (active.isEmpty)
              const Text('Belum ada produk aktif. Tambahkan produk di menu Katalog.'),
            for (final p in active) _qtyRow(p),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Ringkasan', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 8),
                    if (items.isEmpty) const Text('Belum ada produk dipilih.'),
                    for (final i in items) ...[
                      InfoRow('${i.productName} × ${i.qty}', rupiah(i.unitPrice * i.qty)),
                      if (i.discount > 0)
                        InfoRow(
                          '   Diskon ${Rules.discountPercent}%',
                          '- ${rupiah(i.discount)}',
                          color: Colors.green.shade700,
                        ),
                    ],
                    const Divider(),
                    InfoRow('Total', rupiah(total), bold: true),
                    InfoRow(
                      'DP ${Rules.dpPercent}% (dibulatkan ke Rp${Rules.dpRounding})',
                      rupiah(Pricing.dpFor(total)),
                    ),
                    if (check != null && !check.ok)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          check.message!,
                          style: TextStyle(color: theme.colorScheme.error),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _qtyRow(Product p) {
    final current = _qty[p.id] ?? 0;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                Text(
                  '${rupiah(p.price)} / pcs',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          SizedBox(
            width: 110,
            child: TextFormField(
              key: ValueKey('qty-${p.id}'),
              initialValue: current == 0 ? '' : '$current',
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                hintText: '0',
                suffixText: 'pcs',
                isDense: true,
              ),
              onChanged: (v) => setState(() => _qty[p.id!] = int.tryParse(v) ?? 0),
            ),
          ),
        ],
      ),
    );
  }
}
