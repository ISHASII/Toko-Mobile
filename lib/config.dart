import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppConfig {
  static String get dbHost => dotenv.env['DB_HOST'] ?? 'localhost';
  static int get dbPort => int.tryParse(dotenv.env['DB_PORT'] ?? '') ?? 5432;
  static String get dbName => dotenv.env['DB_NAME'] ?? 'belajar_flutter';
  static String get dbUser => dotenv.env['DB_USER'] ?? 'postgres';

  // password is sensitive: load from env variable or use fallback.
  static String get dbPassword => dotenv.env['DB_PASSWORD'] ?? '';
}
