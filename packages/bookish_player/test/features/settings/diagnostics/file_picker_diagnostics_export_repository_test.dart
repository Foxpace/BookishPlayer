import 'dart:io';
import 'dart:typed_data';

import 'package:bookish_player/core/platform/file_picker_gateway.dart';
import 'package:bookish_player/features/settings/diagnostics/repos/implementations/file_picker_diagnostics_export_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Exporting diagnostics', () {
    late _DiagnosticsPicker picker;
    late FilePickerDiagnosticsExportRepository exporter;
    late File source;

    setUp(() async {
      picker = _DiagnosticsPicker();
      exporter = FilePickerDiagnosticsExportRepository(picker);
      final directory = await Directory.systemTemp.createTemp(
        'bookish_diagnostics_',
      );
      addTearDown(() => directory.delete(recursive: true));
      source = File.fromUri(directory.uri.resolve('events.jsonl'));
    });

    test('Given a diagnostics log, When exported, Then the picker receives the original bytes and JSONL filename', () async {
      // GIVEN
      await source.writeAsString('{"event":"open"}\n{"event":"close"}\n');

      // WHEN
      final saved = await exporter.export(source.path);

      // THEN
      expect(saved, isTrue);
      expect(picker.filename, 'bookish-diagnostics.jsonl');
      expect(picker.contents, await source.readAsBytes());
    });

    test('Given a diagnostics log, When the user cancels, Then export returns false', () async {
      // GIVEN
      await source.create();
      picker.confirmed = false;

      // WHEN
      final saved = await exporter.export(source.path);

      // THEN
      expect(saved, isFalse);
      expect(picker.filename, isNotNull);
    });

    test(
      'Given a missing log, When exporting, Then the picker stays closed',
      () async {
        // WHEN
        final saved = await exporter.export(source.path);

        // THEN
        expect(saved, isFalse);
        expect(picker.filename, isNull);
      },
    );
  });
}

class _DiagnosticsPicker extends Fake implements FilePickerGateway {
  var confirmed = true;
  String? filename;
  Uint8List? contents;

  @override
  Future<bool> saveFile({
    required String filename,
    required Uint8List bytes,
  }) async {
    this.filename = filename;
    contents = bytes;
    return confirmed;
  }
}
