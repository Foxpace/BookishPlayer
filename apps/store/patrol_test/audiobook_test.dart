import 'package:bookish_player/core/localization/generated/l10n.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/bookish_robot.dart';

void main() {
  bookishTest(
    'Given no files selected, When returning from import, Then the shelf is still empty',
    (app) async {
      // GIVEN
      await app.library.chooseAudio();
      await app.waitFor(S.current.importNoFilesSelected);

      // WHEN
      await app.library.returnFromImport();

      // THEN
      expect(app.text(S.current.quietShelfTitle), findsOneWidget);
    },
  );

  bookishTest(
    'Given an imported book, When saving a new title, Then the library shows the change',
    (app) async {
      // GIVEN
      const title = 'Moon Lake';
      const revisedTitle = 'Winter Lake';
      await app.library.importBook(title);

      // WHEN
      await app.library.renameBook(revisedTitle);

      // THEN
      await app.waitFor(revisedTitle);
      expect(app.text(title), findsNothing);
    },
  );

  bookishTest(
    'Given an open book, When starting a sleep timer, Then it shows the remaining minutes',
    (app) async {
      // GIVEN
      const title = 'Moon Lake';
      await app.library.importBook(title);
      await app.library.openBook(title);

      // WHEN
      await app.player.startTimer(S.current.minutesShort(45));
      await app.player.openTimer();

      // THEN
      expect(app.text(S.current.minutesRemaining(45)), findsOneWidget);
      expect(app.text(S.current.turnOffTimer), findsOneWidget);
    },
  );

  bookishTest(
    'Given an imported book, When searching by title, Then only matching books appear',
    (app) async {
      // GIVEN
      const title = 'Moon Lake';
      await app.library.importBook(title);

      // WHEN
      await app.library.search('forest');
      await app.waitFor(S.current.noBooksMatchFilters);
      await app.library.search('lake');

      // THEN
      expect(app.text(title), findsOneWidget);
      expect(app.text(S.current.noBooksMatchFilters), findsNothing);
    },
  );

  bookishTest(
    'Given the last book, When deleting it, Then the empty shelf returns',
    (app) async {
      // GIVEN
      const title = 'Moon Lake';
      await app.library.importBook(title);

      // WHEN
      await app.library.removeBook();

      // THEN
      await app.waitFor(S.current.quietShelfTitle);
      expect(app.text(title), findsNothing);
      expect(app.text(S.current.chooseAudiobooks), findsOneWidget);
    },
  );

  bookishTest(
    'Given an open book, When playing and pausing, Then playback can resume',
    (app) async {
      // GIVEN
      const title = 'Moon Lake';
      await app.library.importBook(title);
      await app.library.openBook(title);

      // WHEN
      await app.player.play();
      await app.player.pause();

      // THEN
      expect(app.player.playButton, findsOneWidget);
      expect(app.player.pauseButton, findsNothing);
    },
  );

  bookishTest(
    'Given an open book, When saving a note, Then it appears in the book notes',
    (app) async {
      // GIVEN
      const title = 'Moon Lake';
      const thought = 'The lake freezes overnight';
      await app.library.importBook(title);
      await app.library.openBook(title);

      // WHEN
      await app.player.addNote(thought);
      await app.player.openNotes();

      // THEN
      expect(app.text(thought), findsOneWidget);
      expect(app.text(S.current.noNotesYet), findsNothing);
    },
  );
}
