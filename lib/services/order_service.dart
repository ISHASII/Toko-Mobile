import '../models/order_model.dart';
import 'db_service.dart';

class OrderService {
  static Future<void> create(int userId, int productId, int qty) async {
    await DbService.createOrder(userId, productId, qty);
  }

  static Future<List<Order>> fetchForUser(int userId) async {
    final data = await DbService.getOrdersForUser(userId);
    return data.map((m) => Order.fromMap(m)).toList();
  }
}
