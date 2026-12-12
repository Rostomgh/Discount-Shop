import 'dart:typed_data';
import 'dart:ui';

import 'package:share_plus/share_plus.dart';

/// Hands a file the app made (e.g. the history exported as CSV) to the
/// phone's share sheet, where the partner saves it to their files or sends
/// it. The screens read it from DepInj, so tests can give a fake.
class FileSharer {
  const FileSharer();

  /// Shares [bytes] as the file [name] of type [mimeType]. [origin] is where
  /// the button that asked is on the screen: iPads point the sheet at it.
  Future<void> share(
    Uint8List bytes, {
    required String name,
    required String mimeType,
    Rect? origin,
  }) async {
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile.fromData(bytes, name: name, mimeType: mimeType)],
        fileNameOverrides: [name],
        sharePositionOrigin: origin,
      ),
    );
  }
}
