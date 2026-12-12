import 'dart:convert';
import 'dart:typed_data';

import 'package:discount_shop/shared/utils/file_sharer.dart';
import 'package:flutter/painting.dart';

/// A [FileSharer] that keeps what it was given instead of opening the
/// phone's share sheet.
class FakeFileSharer implements FileSharer {
  final shared = <({Uint8List bytes, String name, String mimeType})>[];

  /// The text of the last file shared.
  String get lastText => utf8.decode(shared.last.bytes);

  @override
  Future<void> share(
    Uint8List bytes, {
    required String name,
    required String mimeType,
    Rect? origin,
  }) async {
    shared.add((bytes: bytes, name: name, mimeType: mimeType));
  }
}
