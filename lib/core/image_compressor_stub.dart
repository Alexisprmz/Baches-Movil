import 'dart:typed_data';

Future<({Uint8List bytes, String fileName})> compressReportPhotoImpl(
  Uint8List rawBytes,
  String originalName,
) async {
  return (bytes: rawBytes, fileName: originalName);
}
