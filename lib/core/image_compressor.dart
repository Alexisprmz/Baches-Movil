import 'dart:typed_data';

import 'image_compressor_stub.dart'
    if (dart.library.js_interop) 'image_compressor_web.dart';

Future<({Uint8List bytes, String fileName})> compressReportPhoto(
  Uint8List rawBytes,
  String originalName,
) => compressReportPhotoImpl(rawBytes, originalName);
