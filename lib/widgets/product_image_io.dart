import 'dart:io';
import 'package:flutter/material.dart';

Widget productImageImpl(String? path, {double? height, BoxFit? fit}) {
  if (path == null) return const Center(child: Icon(Icons.image));
  return Image.file(File(path), height: height, fit: fit);
}
