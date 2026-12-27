import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/mode_provider.dart';
import 'katalog/catalog_screen.dart';
import 'katalog/order_list_screen.dart';
import 'pembayaran/report_screen.dart';
import 'produksi/production_screen.dart';

/// Kerangka utama dengan sakelar mode (Pelanggan / Pemilik) dan navigasi bawah.
/// Setiap layar memuat ulang datanya saat dibuka (initState).
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  static const List<Widget> _pages = [
    CatalogScreen(),
    OrderListScreen(),
    ProductionScreen(),
    ReportScreen(),
  ];

  static const List<NavigationDestination> _destinations = [
    NavigationDestination(
      icon: Icon(Icons.storefront_outlined),
      selectedIcon: Icon(Icons.storefront),
      label: 'Katalog',
    ),
    NavigationDestination(
      icon: Icon(Icons.receipt_long_outlined),
      selectedIcon: Icon(Icons.receipt_long),
      label: 'Pesanan',
    ),
    NavigationDestination(
      icon: Icon(Icons.soup_kitchen_outlined),
      selectedIcon: Icon(Icons.soup_kitchen),
      label: 'Produksi',
    ),
    NavigationDestination(
      icon: Icon(Icons.bar_chart_outlined),
      selectedIcon: Icon(Icons.bar_chart),
      label: 'Laporan',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final mode = context.watch<ModeProvider>().mode;
    final bool pelanggan = mode == AppMode.pelanggan;
    // Saat mode pelanggan, tab dapur/laporan tidak tersedia: tampilkan Katalog untuk sementara.
    final int index = pelanggan && _index > 1 ? 0 : _index;

    return Scaffold(
      body: Column(
        children: [
          _ModeBar(mode: mode),
          Expanded(child: _pages[index]),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: pelanggan
            ? _destinations.sublist(0, 2)
            : _destinations,
      ),
    );
  }
}

/// Bar atas untuk berpindah peran: Pelanggan atau Pemilik UMKM.
class _ModeBar extends StatelessWidget {
  const _ModeBar({required this.mode});

  final AppMode mode;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fg = mode == AppMode.pemilik
        ? theme.colorScheme.onPrimaryContainer
        : theme.colorScheme.onSecondaryContainer;

    return Container(
      color: mode == AppMode.pemilik
          ? theme.colorScheme.primaryContainer
          : theme.colorScheme.secondaryContainer,
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
      child: SafeArea(
        bottom: false,
        child: Row(
          children: [
            Icon(
              mode == AppMode.pemilik
                  ? Icons.admin_panel_settings_outlined
                  : Icons.person_outline,
              size: 18,
              color: fg,
            ),
            const SizedBox(width: 6),
            Text('Mode', style: theme.textTheme.labelLarge?.copyWith(color: fg)),
            const Spacer(),
            SegmentedButton<AppMode>(
              segments: const [
                ButtonSegment(
                  value: AppMode.pelanggan,
                  label: Text('Pelanggan'),
                  icon: Icon(Icons.person_outline, size: 16),
                ),
                ButtonSegment(
                  value: AppMode.pemilik,
                  label: Text('Pemilik'),
                  icon: Icon(Icons.storefront_outlined, size: 16),
                ),
              ],
              selected: {mode},
              showSelectedIcon: false,
              onSelectionChanged: (selected) =>
                  context.read<ModeProvider>().setMode(selected.first),
              style: const ButtonStyle(
                visualDensity: VisualDensity.compact,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
