import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../logic/rules.dart';
import '../../models/product.dart';
import '../../providers/mode_provider.dart';
import '../../providers/product_provider.dart';
import '../../utils/format.dart';
import '../../widgets/status_body.dart';
import 'order_form_screen.dart';
import 'product_form_screen.dart';

/// MODUL 1: katalog produk (lihat, tambah, ubah, hapus) dan tombol pesan.
class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<ProductProvider>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProductProvider>();
    final bool isPelanggan =
        context.watch<ModeProvider>().mode == AppMode.pelanggan;
    final produk = isPelanggan
        ? provider.items.where((p) => p.active).toList()
        : provider.items;
    return Scaffold(
      appBar: AppBar(title: const Text('Katalog Jajan Bali')),
      floatingActionButton: isPelanggan
          ? null
          : FloatingActionButton.extended(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProductFormScreen()),
              ),
              icon: const Icon(Icons.add),
              label: const Text('Produk'),
            ),
      body: StatusBody(
        status: provider.status,
        error: provider.error,
        isEmpty: produk.isEmpty,
        emptyMessage: isPelanggan
            ? 'Belum ada produk yang tersedia.'
            : 'Belum ada produk. Tekan tombol Produk untuk menambah.',
        onRetry: provider.load,
        child: ListView.builder(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
          itemCount: produk.length,
          itemBuilder: (_, i) => _ProductCard(
            product: produk[i],
            isPelanggan: isPelanggan,
          ),
        ),
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({required this.product, required this.isPelanggan});

  final Product product;
  final bool isPelanggan;

  Future<void> _confirmDelete(BuildContext context) async {
    final provider = context.read<ProductProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus produk?'),
        content: Text('"${product.name}" akan dihapus dari katalog. '
            'Pesanan lama tidak terpengaruh.'),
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
    if (ok != true) return;
    final error = await provider.remove(product.id!);
    if (error != null) messenger.showSnackBar(SnackBar(content: Text(error)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    product.name,
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
                Text(
                  rupiah(product.price),
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            if (product.description.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(product.description),
            ],
            const SizedBox(height: 4),
            Text(
              'Diskon ${Rules.discountPercent}% untuk pesan '
              '${Rules.discountMinQty} pcs atau lebih',
              style: theme.textTheme.bodySmall,
            ),
            if (!isPelanggan && !product.active)
              Text('Nonaktif (tidak tampil saat memesan)',
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: theme.colorScheme.error)),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (!isPelanggan) ...[
                  IconButton(
                    tooltip: 'Ubah',
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ProductFormScreen(product: product),
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Hapus',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => _confirmDelete(context),
                  ),
                  const SizedBox(width: 4),
                ],
                FilledButton(
                  onPressed: product.active
                      ? () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  OrderFormScreen(initialProduct: product),
                            ),
                          )
                      : null,
                  child: const Text('Pesan'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
