import 'package:flutter/material.dart';
import '../models/cart_item.dart';
import '../models/product_model.dart';
import '../services/order_service.dart';

class CartProvider extends ChangeNotifier {
  final List<CartItem> _items = [];

  List<CartItem> get items => List.unmodifiable(_items);
  int get totalItems => _items.fold(0, (sum, i) => sum + i.quantity);

  void add(Product product) {
    final index = _items.indexWhere((c) => c.product.id == product.id);
    if (index >= 0) {
      _items[index].quantity++;
    } else {
      _items.add(CartItem(product: product));
    }
    notifyListeners();
  }

  void remove(Product product) {
    _items.removeWhere((c) => c.product.id == product.id);
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }

  /// checkout the cart by creating orders for [userId]
  Future<void> checkout(int userId) async {
    for (var item in _items) {
      await OrderService.create(userId, item.product.id, item.quantity);
    }
    clear();
  }
}
