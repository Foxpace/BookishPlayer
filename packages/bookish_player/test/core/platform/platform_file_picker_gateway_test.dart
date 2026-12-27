import 'dart:typed_data';

import 'package:bookish_player/core/platform/platform_file_picker_gateway.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Saving files through the platform picker', () {
    late _PlatformPicker platform;
    late PlatformFilePickerGateway picker;

    setUp(() {
      platform = _PlatformPicker();
      picker = PlatformFilePickerGateway(platform);
    });

    test('Given a backup, When saving, Then the platform receives the filename and bytes', () async {
      // GIVEN
      platform.destination = Uri.parse('content://documents/backup.json');
      final bytes = Uint8List.fromList([123, 125]);

      // WHEN
      final saved = await picker.saveFile(
        filename: 'backup.json',
        bytes: bytes,
      );

      // THEN
      expect(saved, isTrue);
      expect(platform.filename, 'backup.json');
      expect(platform.contents, bytes);
    });

    test('Given an open save dialog, When the user cancels, Then saving returns false', () async {
      // WHEN
      final saved = await picker.saveFile(
        filename: 'notes.md',
        bytes: Uint8List(0),
      );

      // THEN
      expect(saved, isFalse);
    });
  });
}

class _PlatformPicker extends FilePickerPlatform {
  Uri? destination;
  String? filename;
  Uint8List? contents;

  @override
  Future<Uri?> saveFile({
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
    String? dialogTitle,
    String? initialDirectory,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileSaving,
    DarwinOptions darwinOptions = const DarwinOptions(),
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async {
    filename = fileName;
    contents = bytes;
    return destination;
  }
}
