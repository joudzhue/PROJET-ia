import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:image_picker/image_picker.dart';

Widget buildDiagnosisImagePreview({
  required XFile image,
  required Uint8List? imageBytes,
  required BoxFit fit,
}) {
  final Uint8List? bytes = imageBytes;
  if (bytes == null) {
    return const SizedBox.shrink();
  }

  return Image.memory(
    bytes,
    fit: fit,
  );
}
