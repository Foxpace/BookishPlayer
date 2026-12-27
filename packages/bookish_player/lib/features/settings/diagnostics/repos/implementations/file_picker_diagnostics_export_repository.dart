import 'dart:io';

import 'package:injectable/injectable.dart';

import '../../../../../core/platform/file_picker_gateway.dart';
import '../diagnostics_export_repository.dart';

@LazySingleton(as: DiagnosticsExportRepository)
class FilePickerDiagnosticsExportRepository
    implements DiagnosticsExportRepository {
  const FilePickerDiagnosticsExportRepository(this._picker);

  final FilePickerGateway _picker;

  @override
  Future<bool> export(String sourcePath) async {
    final source = File(sourcePath);
    if (!source.existsSync()) {
      return false;
    }
    return _picker.saveFile(
      filename: 'bookish-diagnostics.jsonl',
      bytes: await source.readAsBytes(),
    );
  }
}
