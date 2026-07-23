import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:image_picker/image_picker.dart';

Widget buildDiagnosisImagePreview({
  required XFile image,
  required Uint8List? imageBytes,
  required BoxFit fit,
}) {
  if (kIsWeb) {
    final Uint8List? bytes = imageBytes;
    if (bytes == null) {
      return const SizedBox.shrink();
    }

    return Image.memory(
      bytes,
      fit: fit,
    );
  }

  return Image.file(
    File(image.path),
    fit: fit,
  );
}
