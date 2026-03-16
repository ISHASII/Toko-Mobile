import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String _baseUrl = 'http://localhost:8080';

  static Future<Map<String, dynamic>?> login(
      String email, String password) async {
    final uri = Uri.parse('$_baseUrl/login');
    final resp = await http.post(uri,
        headers: {'content-type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}));
    if (resp.statusCode == 200) {
      return jsonDecode(resp.body) as Map<String, dynamic>;
    } else if (resp.statusCode == 403) {
      return null;
    } else {
      throw Exception('Server error (${resp.statusCode}): ${resp.body}');
    }
  }

  static Future<void> register(
      String nama, String email, String password) async {
    final uri = Uri.parse('$_baseUrl/register');
    final resp = await http.post(uri,
        headers: {'content-type': 'application/json'},
        body: jsonEncode({'nama': nama, 'email': email, 'password': password}));
    if (resp.statusCode != 200) {
      throw Exception('Register failed (${resp.statusCode}): ${resp.body}');
    }
  }

  static Future<List<Map<String, dynamic>>> fetchProducts() async {
    final uri = Uri.parse('$_baseUrl/products');
    final resp = await http.get(uri);
    if (resp.statusCode == 200) {
      final list = jsonDecode(resp.body) as List;
      return list.cast<Map<String, dynamic>>();
    } else {
      throw Exception('Server error (${resp.statusCode}): ${resp.body}');
    }
  }

  static Future<void> createProduct(Map<String, dynamic> data) async {
    final uri = Uri.parse('$_baseUrl/products');
    final resp = await http.post(uri,
        headers: {'content-type': 'application/json'}, body: jsonEncode(data));
    if (resp.statusCode != 200) {
      throw Exception(
          'Create product failed (${resp.statusCode}): ${resp.body}');
    }
  }

  static Future<void> updateProduct(int id, Map<String, dynamic> data) async {
    final uri = Uri.parse('$_baseUrl/products/$id');
    final resp = await http.put(uri,
        headers: {'content-type': 'application/json'}, body: jsonEncode(data));
    if (resp.statusCode != 200) {
      throw Exception(
          'Update product failed (${resp.statusCode}): ${resp.body}');
    }
  }

  static Future<void> deleteProduct(int id) async {
    final uri = Uri.parse('$_baseUrl/products/$id');
    final resp = await http.delete(uri);
    if (resp.statusCode != 200) {
      throw Exception(
          'Delete product failed (${resp.statusCode}): ${resp.body}');
    }
  }

  static Future<void> placeOrder(int userId, int productId, int qty) async {
    final uri = Uri.parse('$_baseUrl/orders');
    final resp = await http.post(uri,
        headers: {'content-type': 'application/json'},
        body: jsonEncode(
            {'userId': userId, 'productId': productId, 'quantity': qty}));
    if (resp.statusCode != 200) {
      throw Exception('Order failed (${resp.statusCode}): ${resp.body}');
    }
  }

  static Future<List<Map<String, dynamic>>> fetchOrders(int userId) async {
    final uri = Uri.parse('$_baseUrl/orders/$userId');
    final resp = await http.get(uri);
    if (resp.statusCode == 200) {
      final list = jsonDecode(resp.body) as List;
      return list.cast<Map<String, dynamic>>();
    } else {
      throw Exception('Fetch orders failed (${resp.statusCode}): ${resp.body}');
    }
  }

  // additional methods like addProduct etc. can be added later
}
