import 'package:flutter/foundation.dart' show kIsWeb;
import '../models/product_model.dart';
import '../exceptions/app_exception.dart';
import 'db_service.dart';
import 'api_service.dart';

class ProductService {
  static Future<List<Product>> fetchAll() async {
    if (kIsWeb) {
      final data = await ApiService.fetchProducts();
      return data.map((m) => Product.fromMap(m)).toList();
    }
    final data = await DbService.getProducts();
    return data.map((m) => Product.fromMap(m)).toList();
  }

  static Future<void> create(Product p) async {
    // verify product name uniqueness
    final all = await fetchAll();
    if (all.any((e) => e.name.toLowerCase() == p.name.toLowerCase())) {
      throw AppException('Produk dengan nama tersebut sudah ada');
    }
    if (kIsWeb) {
      throw AppException('Operasi CRUD produk belum tersedia di web');
    }
    await DbService.addProduct(p.name, p.price, p.description,
        imageUrl: p.imageUrl);
  }

  static Future<void> update(Product p) async {
    if (kIsWeb) {
      throw AppException('Operasi CRUD produk belum tersedia di web');
    }
    await DbService.updateProduct(p.id, p.name, p.price, p.description,
        imageUrl: p.imageUrl);
  }

  static Future<void> delete(int id) async {
    if (kIsWeb) {
      throw AppException('Operasi CRUD produk belum tersedia di web');
    }
    await DbService.deleteProduct(id);
  }
}
