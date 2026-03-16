class Order {
  final int id;
  final String productName;
  final int quantity;

  Order({required this.id, required this.productName, required this.quantity});

  factory Order.fromMap(Map<String, dynamic> m) => Order(
        id: m['id'],
        productName: m['product'],
        quantity: m['qty'],
      );
}
