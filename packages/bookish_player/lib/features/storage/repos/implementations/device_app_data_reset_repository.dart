import 'dart:io';

import 'package:injectable/injectable.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sembast/sembast.dart';

import '../../../../core/database/bookish_database.dart';
import '../../../../core/platform/file_picker_gateway.dart';
import '../app_data_reset_repository.dart';

@LazySingleton(as: AppDataResetRepository)
class DeviceAppDataResetRepository implements AppDataResetRepository {
  DeviceAppDataResetRepository(BookishDatabase database, this._picker)
    : _database = database.database;

  final Database _database;
  final FilePickerGateway _picker;

  @override
  Future<void> clearAll() async {
    final (support, documents, temporary) = await (
      getApplicationSupportDirectory(),
      getApplicationDocumentsDirectory(),
      getTemporaryDirectory(),
    ).wait;

    await (
      clearAppData(
        database: _database,
        supportDirectory: support,
        documentsDirectory: documents,
        temporaryDirectory: temporary,
      ),
      _clearPickerCache(),
    ).wait;
  }

  Future<void> _clearPickerCache() async {
    try {
      await _picker.clearTemporaryFiles();
    } catch (_) {
      // The platform picker cache is best-effort and may not exist.
    }
  }
}

Future<void> clearAppData({
  required Database database,
  required Directory supportDirectory,
  required Directory documentsDirectory,
  required Directory temporaryDirectory,
}) async {
  await database.transaction((transaction) async {
    for (final name in BookishDatabase.appStoreNames) {
      await stringMapStoreFactory.store(name).delete(transaction);
    }
  });

  for (final name in const ['audiobooks', 'covers']) {
    await _deleteEntity(Directory(p.join(supportDirectory.path, name)));
  }

  if (documentsDirectory.existsSync()) {
    await for (final entity in documentsDirectory.list(followLinks: false)) {
      await _deleteEntity(entity);
    }
  }

  if (temporaryDirectory.existsSync()) {
    await for (final entity in temporaryDirectory.list(followLinks: false)) {
      if (p.basename(entity.path).startsWith('bookish_')) {
        await _deleteEntity(entity);
      }
    }
  }
}

Future<void> _deleteEntity(FileSystemEntity entity) async {
  if (entity.existsSync()) {
    await entity.delete(recursive: true);
  }
}
