import 'dart:convert';
import 'dart:js_interop';
import 'dart:typed_data';

@JS('_compressReportImageBase64')
external JSPromise<JSString> _compressReportImageBase64(JSString base64Input);

Future<({Uint8List bytes, String fileName})> compressReportPhotoImpl(
  Uint8List rawBytes,
  String originalName,
) async {
  try {
    final inputB64 = base64Encode(rawBytes);
    final resultJs = await _compressReportImageBase64(inputB64.toJS).toDart;
    final outputB64 = resultJs.toDart;
    if (outputB64.isNotEmpty) {
      final compressed = base64Decode(outputB64);
      final baseName = originalName.contains('.')
          ? originalName.substring(0, originalName.lastIndexOf('.'))
          : (originalName.isEmpty ? 'evidencia' : originalName);
      return (bytes: compressed, fileName: '$baseName.jpg');
    }
  } catch (_) {
    // Fallback si el navegador no logra recomprimir el formato
  }
  return (bytes: rawBytes, fileName: originalName);
}
