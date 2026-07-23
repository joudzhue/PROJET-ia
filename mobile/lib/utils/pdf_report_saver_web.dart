// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use

import 'dart:html' as html;
import 'dart:typed_data';

Future<void> saveAndOpenPdf(Uint8List bytes, String fileName) async {
  final html.Blob blob = html.Blob(<Object>[bytes], 'application/pdf');
  final String url = html.Url.createObjectUrlFromBlob(blob);
  html.AnchorElement(href: url)
    ..download = fileName
    ..target = '_blank'
    ..click();
  html.Url.revokeObjectUrl(url);
}
