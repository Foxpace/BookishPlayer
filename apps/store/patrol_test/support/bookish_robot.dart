import 'dart:io';

import 'package:bookish_player/app/run_bookish.dart';
import 'package:bookish_player/core/database/bookish_database.dart';
import 'package:bookish_player/core/di/injection.dart';
import 'package:bookish_player/core/localization/generated/l10n.dart';
import 'package:bookish_player/core/platform/file_picker_gateway.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:patrol/patrol.dart';

import '../robots/library_robot.dart';
import '../robots/player_robot.dart';
import '../robots/settings_robot.dart';
import 'test_files.dart';

void bookishTest(String description, Future<void> Function(BookishRobot) body) {
  patrolTest(description, ($) async {
    final directory = await Directory.systemTemp.createTemp('bookish-test-');
    final files = TestFiles(directory);
    final platform = PathProviderPlatform.instance;
    PathProviderPlatform.instance = files;
    addTearDown(() async {
      PathProviderPlatform.instance = platform;
      await directory.delete(recursive: true);
    });

    final app = await createBookish(
      onDependenciesReady: () {
        // The player resolves the notes exporter during startup, before pumping.
        getIt.pushNewScope(
          init: (scope) => scope.registerSingleton<FilePickerGateway>(files),
        );
        addTearDown(() async {
          await getIt.popScope();
          await getIt<BookishDatabase>().database.close();
        });
      },
    );

    await $.pumpWidgetAndSettle(app);
    await $(S.current.yourLibrary).waitUntilVisible();
    await body(BookishRobot($, files));
  });
}

class BookishRobot {
  BookishRobot(this._tester, TestFiles files)
    : library = LibraryRobot(_tester, files),
      player = PlayerRobot(_tester),
      settings = SettingsRobot(_tester);

  final PatrolIntegrationTester _tester;
  final LibraryRobot library;
  final PlayerRobot player;
  final SettingsRobot settings;

  Finder text(String label) => find.text(label).hitTestable();

  Future<void> waitFor(String label) async {
    await _tester(label).waitUntilVisible();
  }
}
