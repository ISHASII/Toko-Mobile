# My Shop App

Sebuah aplikasi Flutter sederhana dengan dua peran pengguna:

> **Penting:** jika kamu menjalankan versi sebelumnya dari proyek ini,
> pastikan tabel `products` memiliki kolom `image_url`. Jika belum, jalankan:
>
> ```sql
> ALTER TABLE products ADD COLUMN image_url TEXT;
> ```

- **Admin**: dapat membuat, membaca, memperbarui, dan menghapus produk.
- **User**: dapat melihat daftar produk, menambah ke keranjang, dan melakukan checkout.

Identitas pengguna disimpan di database PostgreSQL lokal.

## Fitur

1. Registrasi dan login.
2. Role-based navigation (admin vs user).
3. CRUD produk untuk admin, melalui lapisan service/provider untuk pemisahan logika.
4. Keranjang belanja dan checkout untuk user.
5. Riwayat pesanan user.
6. Koneksi ke PostgreSQL via paket `postgres`.
7. Pencarian/filter produk berdasarkan nama (tersedia di antarmuka admin & user).
8. Paging sederhana (tombol "Load more") untuk daftar produk panjang.

UI dibuat menggunakan komponen Material dengan tema warna teal, card modern, dan state management menggunakan `provider`. Semua halaman dirancang agar terlihat menarik dan profesional. Pencarian dan pagination memudahkan navigasi ketika jumlah produk banyak.

## Struktur Folder dan Arsitektur

Kode dipisahkan menurut "layer" untuk menjaga kebersihan dan keamanan:

- `models/` – representasi data (User, Product, dll).
- `services/` – logika akses database (AuthService, ProductService, OrderService).
- `providers/` – `ChangeNotifier` untuk state management dan komunikasi antara UI dan service.
- `screens/` – antarmuka pengguna dibagi per fitur dan per-role.
- `config.dart` – parameter konfigurasi (host, nama db, kredensial) terpusat.

Prinsip utama:

1. **Pemindahan logika** dari widget ke service/provider.
2. **Hashing password** sebelum disimpan (lihat `AuthService`).
3. **Dependensi terpusat** dan mudah diganti (DbService hanya dipakai oleh service layer).
4. **Provider** untuk mengikat data ke UI dan memicu pembaruan otomatis.

## Pembuatan Tabel

```
lib/
 ├ main.dart
 ├ models/                (User, Product, Order, CartItem)
 ├ providers/             (CartProvider)
 ├ services/              (DbService untuk PostgreSQL)
 └ screens/
    ├ login_screen.dart
    ├ register_screen.dart
    ├ admin/
    │   ├ admin_home.dart
    │   └ product_form.dart
    └ user/
        ├ product_list.dart
        └ cart_screen.dart
```

## Configuration and Environment

⚠️ **Web builds cannot connect directly to PostgreSQL.**
The `postgres` driver uses TCP sockets which are unavailable in browsers, so the app
will throw an error if you try to login from a web target. To use the app on web you
have two options:

1. Run the app on a desktop/mobile target (Windows, macOS, Linux, Android, iOS).
2. Run a small backend HTTP server that proxies requests to the database; the web
   app will call that server instead of talking directly to Postgres.

A simple Dart server is provided in `bin/server.dart`. This backend will
run on the **same machine** as the database and expose HTTP endpoints that the
web app can call. When the server starts it also ensures the default admin user
exists.

To launch the backend from the project root run:

```bash
dart pub get
dart run bin/server.dart
```

You should see output like `Server listening on port 8080`.

Keep the server running while you work with the web client. Then start the web
app in a separate terminal:

```bash
flutter run -d chrome
```

The client automatically switches to HTTP mode when it detects `kIsWeb`. It
uses `ApiService` which targets `http://localhost:8080` (change the base URL in
`lib/services/api_service.dart` if your server runs elsewhere).

The backend currently supports these HTTP routes (all under `/`):

- `POST /login`
  - request body: `{"email":"...","password":"..."}`
  - success: 200 JSON user record (`id`,`nama`,`email`,`role`)
  - 403 if credentials invalid

- `POST /register`
  - body: `{"nama":"...","email":"...","password":"..."}`
  - 200 `{status: "ok"}` on success
  - 400 with `{error:"..."}` if email already exists or payload invalid

- `GET /products`
  - returns 200 JSON array of products
  - each product object contains at least `id`,`name`,`price`,`description`
    and may include `image_url`

- `POST /products`
  - body: full product map (see model in code)
  - creates new product, returns 200 on success

- `PUT /products/<id>`
  - body: updated product map
  - updates product with given ID

- `DELETE /products/<id>`
  - deletes the product

- `POST /orders`
  - body: `{"userId":1,"productId":2,"quantity":3}`
  - records a new order

- `GET /orders/<userId>`
  - returns list of orders for the specified user

All endpoints return JSON and include CORS headers to permit browser
access. When running the Flutter web client it will automatically point at
`http://localhost:8080` (change `_baseUrl` in `lib/services/api_service.dart`
if your server is elsewhere).

You can extend the server by editing `bin/server.dart` and adding new
handlers using `app.get`, `app.post`, etc. Utility functions from
`DbService`/`AuthService` are available to keep the logic consistent with the
native app.

You may extend the server code to handle product creation, updates, orders, etc.
All calls are proxied to `DbService`, so your existing database logic is reused.

The project now reads database connection settings from environment variables using the `flutter_dotenv` package. Create a file named `.env` in the `assets/` directory (for web) and also
keep a copy of the same file in the project root (for desktop/mobile):

```text
DB_HOST=localhost
DB_PORT=5432
DB_NAME=belajar_flutter
DB_USER=postgres
DB_PASSWORD=supersecret
```

**Important**: Do **not** commit the `.env` file with real secrets to source control. Put it in `.gitignore` (and consider ignoring the `assets/.env` path).

To make the file available on **web builds**, add it as an asset in `pubspec.yaml` (this is already done in the sample). The `.env` should live under an `assets/` directory:

```yaml
flutter:
  assets:
    - assets/.env
```

If the file is missing, the app will still run; loading is wrapped in a try/catch.

Whenever you run the Flutter app, `main.dart` will attempt to load the `.env` file automatically (and will ignore a 404 on web or if the file is absent).

The `lib/config.dart` class reads these values with sensible defaults.

## Database dan Tabel

Gunakan PostgreSQL (localhost) dan buat database `belajar_flutter`.
Ikuti langkah berikut secara berurutan:

1. **Buka terminal psql** atau tool lain seperti pgAdmin.
2. Jalankan skrip untuk membuat database dan tabel:

   ```sql
   CREATE DATABASE belajar_flutter;
   \c belajar_flutter

   CREATE TABLE users (
       id SERIAL PRIMARY KEY,
       nama TEXT NOT NULL,
       email TEXT UNIQUE NOT NULL,
       password TEXT NOT NULL,
       role TEXT NOT NULL DEFAULT 'user'
   );

   CREATE TABLE products (
       id SERIAL PRIMARY KEY,
       name TEXT NOT NULL,
       price NUMERIC NOT NULL,
       description TEXT,
       image_url TEXT,
       user_id INT REFERENCES users(id),
       quantity INT NOT NULL
   );
   ```

3. **Kredensial dan koneksi**:
   - Setelah tabel dibuat, pastikan `lib/config.dart` berisi nilai yang benar untuk
     host, port, nama database, user, dan password.
   - Contoh di config: `dbHost='localhost'` (atau `10.0.2.2` pada emulator Android).
   - Jika Anda mengubah port server atau nama pengguna, sesuaikanlah di situ.

4. **Akun admin**:
   - Aplikasi secara otomatis akan memeriksa dan membuat akun admin default ketika pertama
     kali dijalankan. Akunnya:
     - Email: `admin@example.com`
     - Password: `admin` (disimpan sebagai hash SHA256)
   - Anda **tidak perlu** menambahkan akun ini secara manual.
   - Jika ingin membuat admin dengan SQL sendiri, Anda harus menyimpan password dalam bentuk
     hash. Lakukan hashing dengan perintah Dart berikut di terminal:
     ```bash
     dart -r "import 'dart:convert'; import 'package:crypto/crypto.dart'; print(sha256.convert(utf8.encode('admin')));"
     ```
     lalu gunakan hasilnya di perintah insert:
     ```sql
     INSERT INTO users (nama,email,password,role)
     VALUES ('Administrator','admin@example.com',
        '<hash-dari-python/kommand-di-atas>', 'admin');
     ```

5. **Verifikasi**:
   - Setelah database siap, jalankan aplikasinya dengan `flutter run`.
   - Login menggunakan admin default untuk memastikan semuanya bekerja.
   - Jika terdapat kesalahan koneksi (contoh: "Socket error: FormatException"),
     periksa kembali `config.dart` dan pastikan server PostgreSQL berjalan dan menerima
     koneksi pada host/port tersebut.

> Ubah host, nama database, dan kredensial di `DbService._openConn` jika perlu.

## Menjalankan Proyek

1. Pastikan Flutter sudah terinstall dan `flutter doctor` bersih.
2. Install dependensi:

   ```bash
   flutter pub get
   ```

3. Pastikan server PostgreSQL berjalan dan database telah dibuat.
4. Jalankan aplikasi pada emulator atau perangkat fisik:

   ```bash
   flutter run
   ```

5. Layar pertama adalah login. Gunakan akun admin contoh di atas atau registrasi user baru.

## Catatan

- Password telah di‑hash SHA256 sebelum disimpan (lihat `AuthService`). Pastikan menukar dengan algoritma lebih kuat untuk produk nyata.
- Semua input yang berpotensi duplikat (email, nama produk) diperiksa di layer service, dan jika ditemukan, `AppException` dilemparkan. Provider menampilkan pesan kesalahan sesuai.
- Konfigurasi database sekarang terpusat di `lib/config.dart`; ubah sana untuk host/port/user/password agar sesuai dengan server Anda.

- Pada saat aplikasi pertama kali dijalankan `AuthService` akan memeriksa apakah sudah ada akun admin. Jika belum,
  sebuah admin default dibuat secara otomatis dengan email `admin@example.com` dan password `admin` (password
  di-hash SHA256). Anda dapat mengganti akun ini langsung di database atau menggunakan fungsi `AuthService`.

- Jika kredensial salah atau server tidak berjalan, driver akan melempar "Socket error: FormatException..."; pastikan file ini tidak berisi kata sandi placeholder.
- Untuk keamanan terbaik, jangan menyimpan kredensial langsung di repo; gunakan variabel lingkungan (`.env`) atau solusi secure storage. Paket `flutter_secure_storage` sudah ditambahkan ke `pubspec.yaml` dan bisa digunakan untuk menyimpan token, session, atau data sensitif lainnya secara terenkripsi di perangkat.
- UI masih minimal; silakan kembangkan dengan tema, gambar, dan animasi.

## Pengembangan Lanjutan

- Tambahkan halaman riwayat pesanan user.
- Gunakan `flutter_bloc` atau `riverpod` untuk state management yang lebih terstruktur.
- Integrasikan Firebase/REST API jika ingin menyimpan data secara cloud.

---
