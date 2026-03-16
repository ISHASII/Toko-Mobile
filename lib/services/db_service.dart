import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:postgres/postgres.dart';
import '../config.dart';
import '../exceptions/app_exception.dart';

class DbService {
  static Future<Connection> _openConn() async {
    if (kIsWeb) {
      throw AppException(
          'Tidak bisa terhubung ke database dari build web. Gunakan backend API.');
    }
    try {
      return await Connection.open(
        Endpoint(
          host: AppConfig.dbHost,
          database: AppConfig.dbName,
          username: AppConfig.dbUser,
          password: AppConfig.dbPassword,
          port: AppConfig.dbPort,
        ),
        settings: const ConnectionSettings(sslMode: SslMode.disable),
      );
    } catch (e) {
      throw AppException('Gagal terkoneksi ke database: $e');
    }
  }

  // --- AUTHENTICATION ---
  static Future<Map<String, dynamic>?> login(
      String email, String password) async {
    final conn = await _openConn();
    final result = await conn.execute(
      Sql.named(
          'SELECT id, nama, email, role FROM users WHERE email = @email AND password = @pass'),
      parameters: {'email': email, 'pass': password},
    );
    await conn.close();
    if (result.isNotEmpty) {
      final row = result.first;
      return {
        'id': row[0],
        'nama': row[1],
        'email': row[2],
        'role': row[3],
      };
    }
    return null;
  }

  // --- CRUD OPERATIONS ---
  static Future<List<Map<String, dynamic>>> getUsers() async {
    final conn = await _openConn();
    final result = await conn
        .execute('SELECT id, nama, email, role FROM users ORDER BY id ASC');
    await conn.close();
    return result
        .map((r) => {
              'id': r[0],
              'nama': r[1],
              'email': r[2],
              'role': r[3],
            })
        .toList();
  }

  /// register a new user
  static Future<void> addUser(String nama, String email, String pass,
      {String role = 'user'}) async {
    final conn = await _openConn();
    await conn.execute(
      Sql.named(
          'INSERT INTO users (nama, email, password, role) VALUES (@n, @e, @p, @r)'),
      parameters: {'n': nama, 'e': email, 'p': pass, 'r': role},
    );
    await conn.close();
  }

  static Future<void> deleteUser(int id) async {
    final conn = await _openConn();
    await conn.execute(
      Sql.named('DELETE FROM users WHERE id = @id'),
      parameters: {'id': id},
    );
    await conn.close();
  }

  // --- PRODUCT OPERATIONS ---
  static Future<List<Map<String, dynamic>>> getProducts() async {
    final conn = await _openConn();
    List<List<dynamic>> res;
    try {
      res = await conn.execute(
          'SELECT id, name, price, description, image_url FROM products ORDER BY id ASC');
    } catch (e) {
      final msg = e.toString();
      if (msg.contains('42703') ||
          msg.contains('column') && msg.contains('image_url')) {
        res = await conn.execute(
            'SELECT id, name, price, description FROM products ORDER BY id ASC');
      } else {
        rethrow;
      }
    }
    await conn.close();
    return res.map((r) {
      return {
        'id': r[0],
        'name': r[1],
        'price': r[2],
        'description': r[3],
        if (r.length > 4) 'image_url': r[4],
      };
    }).toList();
  }

  static Future<void> addProduct(String name, double price, String description,
      {String? imageUrl}) async {
    final conn = await _openConn();
    await conn.execute(
        Sql.named(
            'INSERT INTO products (name, price, description, image_url) VALUES (@n, @p, @d, @i)'),
        parameters: {'n': name, 'p': price, 'd': description, 'i': imageUrl});
    await conn.close();
  }

  static Future<void> updateProduct(
      int id, String name, double price, String description,
      {String? imageUrl}) async {
    final conn = await _openConn();
    await conn.execute(
        Sql.named(
            'UPDATE products SET name=@n, price=@p, description=@d, image_url=@i WHERE id=@id'),
        parameters: {
          'id': id,
          'n': name,
          'p': price,
          'd': description,
          'i': imageUrl
        });
    await conn.close();
  }

  static Future<void> deleteProduct(int id) async {
    final conn = await _openConn();
    await conn.execute(
      Sql.named('DELETE FROM products WHERE id = @id'),
      parameters: {'id': id},
    );
    await conn.close();
  }

  static Future<void> createOrder(int userId, int productId, int qty) async {
    final conn = await _openConn();
    await conn.execute(
        Sql.named(
            'INSERT INTO orders (product_id, user_id, quantity) VALUES (@p, @u, @q)'),
        parameters: {'p': productId, 'u': userId, 'q': qty});
    await conn.close();
  }

  static Future<List<Map<String, dynamic>>> getOrdersForUser(int userId) async {
    final conn = await _openConn();
    final res = await conn.execute(
        Sql.named(
            'SELECT o.id, p.name, o.quantity FROM orders o JOIN products p ON o.product_id=p.id WHERE o.user_id=@u'),
        parameters: {'u': userId});
    await conn.close();
    return res.map((r) => {'id': r[0], 'product': r[1], 'qty': r[2]}).toList();
  }
}
