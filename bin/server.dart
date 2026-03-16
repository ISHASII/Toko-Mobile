import 'dart:convert';
import 'dart:io';

import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as io;
import 'package:shelf_router/shelf_router.dart';
import 'package:my_first_app/services/db_service.dart';
import 'package:my_first_app/services/auth_service.dart';
import 'package:my_first_app/models/product_model.dart';
import 'package:my_first_app/exceptions/app_exception.dart';

Future<Response> _login(Request req) async {
  try {
    final payload = jsonDecode(await req.readAsString());
    final email = payload['email'] as String?;
    final password = payload['password'] as String?;
    if (email == null || password == null) {
      return Response(400, body: jsonEncode({'error': 'invalid payload'}));
    }
    final user = await AuthService.login(email, password);
    if (user == null) {
      return Response.forbidden(jsonEncode({'error': 'invalid credentials'}));
    }
    return Response.ok(jsonEncode(user),
        headers: {'content-type': 'application/json'});
  } catch (e) {
    return Response.internalServerError(
        body: jsonEncode({'error': e.toString()}));
  }
}

Future<Response> _getProducts(Request req) async {
  try {
    final data = await DbService.getProducts();
    return Response.ok(jsonEncode(data),
        headers: {'content-type': 'application/json'});
  } catch (e) {
    return Response.internalServerError(
        body: jsonEncode({'error': e.toString()}));
  }
}

Future<void> main(List<String> args) async {
  try {
    await AuthService.ensureDefaultAdmin();
  } catch (e) {
    print('error creating default admin: $e');
  }

  final app = Router();

  app.post('/login', _login);

  app.post('/register', (Request req) async {
    try {
      final payload = jsonDecode(await req.readAsString());
      final nama = payload['nama'] as String?;
      final email = payload['email'] as String?;
      final password = payload['password'] as String?;
      if (nama == null || email == null || password == null) {
        return Response(400, body: jsonEncode({'error': 'invalid payload'}));
      }
      await AuthService.register(nama, email, password);
      return Response.ok(jsonEncode({'status': 'ok'}),
          headers: {'content-type': 'application/json'});
    } catch (e) {
      if (e is AppException) {
        return Response(400,
            body: jsonEncode({'error': e.message}),
            headers: {'content-type': 'application/json'});
      }
      return Response.internalServerError(
          body: jsonEncode({'error': e.toString()}));
    }
  });

  // products CRUD
  app.get('/products', _getProducts);

  app.post('/products', (Request req) async {
    try {
      final payload = jsonDecode(await req.readAsString());
      final prod = Product.fromMap(payload);
      await DbService.addProduct(prod.name, prod.price, prod.description,
          imageUrl: prod.imageUrl);
      return Response.ok(jsonEncode({'status': 'ok'}),
          headers: {'content-type': 'application/json'});
    } catch (e) {
      return Response.internalServerError(
          body: jsonEncode({'error': e.toString()}));
    }
  });

  app.put('/products/<id>', (Request req, String id) async {
    try {
      final payload = jsonDecode(await req.readAsString());
      final prod = Product.fromMap(payload);
      await DbService.updateProduct(
          int.parse(id), prod.name, prod.price, prod.description,
          imageUrl: prod.imageUrl);
      return Response.ok(jsonEncode({'status': 'ok'}),
          headers: {'content-type': 'application/json'});
    } catch (e) {
      return Response.internalServerError(
          body: jsonEncode({'error': e.toString()}));
    }
  });

  app.delete('/products/<id>', (Request req, String id) async {
    try {
      await DbService.deleteProduct(int.parse(id));
      return Response.ok(jsonEncode({'status': 'ok'}),
          headers: {'content-type': 'application/json'});
    } catch (e) {
      return Response.internalServerError(
          body: jsonEncode({'error': e.toString()}));
    }
  });

  // orders
  app.post('/orders', (Request req) async {
    try {
      final payload = jsonDecode(await req.readAsString());
      final uid = payload['userId'] as int?;
      final pid = payload['productId'] as int?;
      final qty = payload['quantity'] as int?;
      if (uid == null || pid == null || qty == null) {
        return Response(400, body: jsonEncode({'error': 'invalid payload'}));
      }
      await DbService.createOrder(uid, pid, qty);
      return Response.ok(jsonEncode({'status': 'ok'}),
          headers: {'content-type': 'application/json'});
    } catch (e) {
      return Response.internalServerError(
          body: jsonEncode({'error': e.toString()}));
    }
  });

  app.get('/orders/<userId>', (Request req, String userId) async {
    try {
      final data = await DbService.getOrdersForUser(int.parse(userId));
      return Response.ok(jsonEncode(data),
          headers: {'content-type': 'application/json'});
    } catch (e) {
      return Response.internalServerError(
          body: jsonEncode({'error': e.toString()}));
    }
  });

  Middleware cors = (Handler handler) {
    return (Request request) async {
      if (request.method == 'OPTIONS') {
        return Response.ok('', headers: {
          'Access-Control-Allow-Origin': '*',
          'Access-Control-Allow-Headers': '*',
          'Access-Control-Allow-Methods': 'GET,POST,PUT,DELETE,OPTIONS'
        });
      }
      final resp = await handler(request);
      return resp.change(headers: {'Access-Control-Allow-Origin': '*'});
    };
  };

  final handler = Pipeline()
      .addMiddleware(logRequests())
      .addMiddleware(cors)
      .addHandler(app);

  final port = int.parse(Platform.environment['PORT'] ?? '8080');
  final server = await io.serve(handler, InternetAddress.anyIPv4, port);
  print('Server listening on port \\$port');
}
