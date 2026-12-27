import 'package:bookish_player/core/localization/generated/l10n.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/widgets.dart';

import 'support/bookish_robot.dart';

void main() {
  bookishTest(
    'Given appearance settings, When switching from light to dark, Then the theme changes',
    (app) async {
      // GIVEN
      final labels = S.current;
      await app.library.openSettings();
      await app.settings.chooseTheme(labels.themeLight);
      expect(app.settings.brightness, Brightness.light);

      // WHEN
      await app.settings.chooseTheme(labels.themeDark);

      // THEN
      expect(app.settings.brightness, Brightness.dark);
    },
  );

  bookishTest(
    'Given an empty library, When opening the gallery, Then it explains the empty notes list',
    (app) async {
      // GIVEN
      final labels = S.current;

      // WHEN
      await app.library.openNotes();

      // THEN
      await app.waitFor(labels.notesEmptyDescription);
      expect(app.text(labels.yourNotes), findsOneWidget);
    },
  );

  bookishTest(
    'Given no listening history, When selecting a month, Then insights show the last thirty days',
    (app) async {
      // GIVEN
      final labels = S.current;
      await app.library.openSettings();
      await app.settings.openInsights();

      // WHEN
      await app.settings.selectPeriod(labels.month);

      // THEN
      expect(app.text(labels.lastThirtyDays), findsOneWidget);
      expect(app.text(labels.emptyListeningHistory), findsOneWidget);
    },
  );

  bookishTest(
    'Given the storage report, When cancelling a reset, Then the report stays open',
    (app) async {
      // GIVEN
      final labels = S.current;
      await app.library.openSettings();
      await app.settings.openStorage();
      await app.waitFor(labels.allLibraryFilesAvailable);

      // WHEN
      await app.settings.reviewReset();
      await app.waitFor(labels.eraseAllDataQuestion);
      await app.settings.cancelReset();

      // THEN
      expect(app.text(labels.storageAssistantTitle), findsOneWidget);
      expect(app.text(labels.eraseAllDataQuestion), findsNothing);
    },
  );

  bookishTest(
    'Given a local backup, When restoring it, Then Bookish confirms the restore',
    (app) async {
      // GIVEN
      final labels = S.current;
      await app.library.openSettings();
      await app.settings.exportBackup();
      await app.waitFor(labels.backupExported);

      // WHEN
      await app.settings.restoreBackup();

      // THEN
      await app.waitFor(labels.backupRestored);
      expect(app.text(labels.backupRestored), findsOneWidget);
    },
  );
}
