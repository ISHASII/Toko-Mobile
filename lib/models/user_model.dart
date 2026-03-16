class User {
  final int id;
  final String nama;
  final String email;
  final String role; // "admin" atau "user"

  User(
      {required this.id,
      required this.nama,
      required this.email,
      required this.role});

  factory User.fromMap(Map<String, dynamic> m) => User(
        id: m['id'],
        nama: m['nama'],
        email: m['email'],
        role: m['role'],
      );
}
