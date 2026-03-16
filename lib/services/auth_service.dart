import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

import 'db_service.dart';
import 'api_service.dart';
import '../exceptions/app_exception.dart';

class AuthService {
  static String _hash(String input) {
    final bytes = utf8.encode(input);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  static Future<Map<String, dynamic>?> login(
      String email, String password) async {
    if (kIsWeb) {
      return await ApiService.login(email, password);
    }
    final hashed = _hash(password);
    return await DbService.login(email, hashed);
  }

  static Future<void> register(String nama, String email, String password,
      {String role = 'user'}) async {
    if (kIsWeb) {
      // forward registration to backend API
      await ApiService.register(nama, email, password);
      return;
    }
    final existing = await DbService.getUsers();
    final exists = existing.any(
        (u) => (u['email'] as String).toLowerCase() == email.toLowerCase());
    if (exists) {
      throw AppException('Email sudah terdaftar');
    }

    final hashed = _hash(password);
    await DbService.addUser(nama, email, hashed, role: role);
  }

  /// create a default admin user with password "admin" if none exist
  static Future<void> ensureDefaultAdmin() async {
    final users = await DbService.getUsers();
    final hasAdmin = users.any((u) => u['role'] == 'admin');
    if (!hasAdmin) {
      final hashed = _hash('admin');
      await DbService.addUser('Administrator', 'admin@example.com', hashed,
          role: 'admin');
    }
  }
}
