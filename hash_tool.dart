import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';

void main() {
  stdout.write('Masukkan password yang ingin di-hash: ');

  // Membaca input dari terminal
  String? password = stdin.readLineSync(encoding: utf8);

  if (password != null && password.isNotEmpty) {
    var bytes = utf8.encode(password);
    var digest = sha256.convert(bytes);

    print('\n---------------------------------------------------------');
    print('Password Asli : $password');
    print('Hasil SHA256  : $digest');
    print('---------------------------------------------------------');
    print('Gunakan kode di atas untuk kolom password di SQL INSERT.');
  } else {
    print('Password tidak boleh kosong!');
  }
}
