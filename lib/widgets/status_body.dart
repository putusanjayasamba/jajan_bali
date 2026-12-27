import 'package:flutter/material.dart';

import '../providers/load_status.dart';

/// Menampilkan keadaan memuat, error (dengan tombol coba lagi), data kosong,
/// atau isi utama. Dipakai di semua layar daftar.
class StatusBody extends StatelessWidget {
  const StatusBody({
    super.key,
    required this.status,
    required this.error,
    required this.isEmpty,
    required this.emptyMessage,
    required this.onRetry,
    required this.child,
  });

  final LoadStatus status;
  final String? error;
  final bool isEmpty;
  final String emptyMessage;
  final VoidCallback onRetry;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    switch (status) {
      case LoadStatus.loading:
        return const Center(child: CircularProgressIndicator());
      case LoadStatus.error:
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 48),
                const SizedBox(height: 12),
                Text(error ?? 'Terjadi kesalahan.', textAlign: TextAlign.center),
                const SizedBox(height: 12),
                FilledButton(onPressed: onRetry, child: const Text('Coba lagi')),
              ],
            ),
          ),
        );
      case LoadStatus.ready:
        if (isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.inbox_outlined, size: 48),
                  const SizedBox(height: 12),
                  Text(emptyMessage, textAlign: TextAlign.center),
                ],
              ),
            ),
          );
        }
        return child;
    }
  }
}
