import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../services/product_service.dart';

class ProductProvider extends ChangeNotifier {
  List<Product> _items = [];
  bool _loading = false;
  String? _error;

  String _search = '';
  static const int _pageSize = 20;
  int _page = 1;

  List<Product> get items {
    // apply search filter first
    final filtered = _search.isEmpty
        ? _items
        : _items
            .where((p) => p.name.toLowerCase().contains(_search.toLowerCase()))
            .toList();
    // paginate
    final end = (_page * _pageSize).clamp(0, filtered.length);
    return filtered.sublist(0, end);
  }

  void loadMore() {
    _page++;
    notifyListeners();
  }

  set search(String s) {
    _search = s;
    _page = 1; // reset pagination when search changes
    notifyListeners();
  }

  bool get loading => _loading;
  String? get error => _error;

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _items = await ProductService.fetchAll();
      _page = 1; // reset pagination when list refreshes
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> add(Product p) async {
    _error = null;
    _loading = true;
    notifyListeners();
    try {
      await ProductService.create(p);
    } catch (e) {
      _error = e.toString();
    }
    await load();
  }

  Future<void> update(Product p) async {
    _error = null;
    _loading = true;
    notifyListeners();
    try {
      await ProductService.update(p);
    } catch (e) {
      _error = e.toString();
    }
    await load();
  }

  Future<void> delete(int id) async {
    _error = null;
    _loading = true;
    notifyListeners();
    try {
      await ProductService.delete(id);
    } catch (e) {
      _error = e.toString();
    }
    await load();
  }

  bool get hasMore {
    final filtered = _search.isEmpty
        ? _items
        : _items
            .where((p) => p.name.toLowerCase().contains(_search.toLowerCase()))
            .toList();
    return items.length < filtered.length;
  }
}
