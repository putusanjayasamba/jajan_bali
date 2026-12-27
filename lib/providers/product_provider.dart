import 'package:flutter/foundation.dart';

import '../models/product.dart';
import '../services/product_service.dart';
import 'load_status.dart';

/// MODUL 1: katalog produk.
class ProductProvider extends ChangeNotifier {
  ProductProvider({ProductService? service})
      : _service = service ?? ProductService();

  final ProductService _service;

  List<Product> items = const [];
  LoadStatus status = LoadStatus.loading;
  String? error;

  Future<void> load() async {
    status = LoadStatus.loading;
    notifyListeners();
    try {
      items = await _service.all();
      status = LoadStatus.ready;
      error = null;
    } catch (e) {
      status = LoadStatus.error;
      error = 'Gagal memuat produk: $e';
    }
    notifyListeners();
  }

  /// Mengembalikan pesan error, atau null jika berhasil.
  Future<String?> save(Product product) async {
    try {
      if (product.id == null) {
        await _service.insert(product);
      } else {
        await _service.update(product);
      }
    } catch (e) {
      return 'Gagal menyimpan produk: $e';
    }
    await load();
    return null;
  }

  Future<String?> remove(int id) async {
    try {
      await _service.delete(id);
    } catch (e) {
      return 'Gagal menghapus produk: $e';
    }
    await load();
    return null;
  }
}
