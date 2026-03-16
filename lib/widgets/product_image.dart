import 'package:flutter/material.dart';

import 'product_image_io.dart' if (dart.library.html) 'product_image_stub.dart';

Widget productImage(String? path, {double? height, BoxFit? fit}) {
  return productImageImpl(path, height: height, fit: fit);
}
