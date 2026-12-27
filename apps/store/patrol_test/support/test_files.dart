import 'dart:io';
import 'dart:typed_data';

import 'package:bookish_player/core/platform/file_picker_gateway.dart';
import 'package:bookish_player/core/platform/picked_local_file.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

/// Each test has its own Sembast database and managed files, including on iOS
/// where the app's sandbox can survive across test launches.
class TestFiles extends PathProviderPlatform implements FilePickerGateway {
  TestFiles(this.directory);

  final Directory directory;
  String? audioTitle;
  Uint8List? backup;

  @override
  Future<String> getApplicationSupportPath() async => directory.path;

  @override
  Future<String> getTemporaryPath() async => directory.path;

  @override
  Future<String> getApplicationDocumentsPath() async => directory.path;

  @override
  Future<List<PickedLocalFile>> pickAudioFiles(List<String> extensions) async {
    final title = audioTitle;
    if (title == null) return [];

    final file = File('${directory.path}/source.wav');
    await file.writeAsBytes(_silentRecording());
    return [
      PickedLocalFile(
        name: '$title.wav',
        path: file.path,
        sizeBytes: await file.length(),
      ),
    ];
  }

  @override
  Future<void> clearTemporaryFiles() async {}

  @override
  Future<PickedLocalFile?> pickImage() async => null;

  @override
  Future<Uint8List?> pickJsonBytes() async => backup;

  @override
  Future<bool> saveFile({
    required String filename,
    required Uint8List bytes,
  }) async {
    backup = bytes;
    return true;
  }
}

// A minute of mono 16-bit PCM allows real decoding and seeking without assets.
Uint8List _silentRecording() {
  const sampleRate = 8000;
  const bytesPerSecond = sampleRate * 2;
  const audioSize = bytesPerSecond * 60;
  final bytes = Uint8List(44 + audioSize);
  bytes.setRange(0, 4, 'RIFF'.codeUnits);
  bytes.setRange(8, 16, 'WAVEfmt '.codeUnits);
  bytes.setRange(36, 40, 'data'.codeUnits);

  ByteData.sublistView(bytes)
    ..setUint32(4, 36 + audioSize, Endian.little)
    ..setUint32(16, 16, Endian.little)
    ..setUint16(20, 1, Endian.little)
    ..setUint16(22, 1, Endian.little)
    ..setUint32(24, sampleRate, Endian.little)
    ..setUint32(28, bytesPerSecond, Endian.little)
    ..setUint16(32, 2, Endian.little)
    ..setUint16(34, 16, Endian.little)
    ..setUint32(40, audioSize, Endian.little);
  return bytes;
}
