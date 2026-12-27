import 'dart:io';

import 'package:bookish_player/core/localization/generated/l10n.dart';
import 'package:bookish_player/features/library/ui/widgets/book_actions_menu.dart';
import 'package:material_ui/material_ui.dart';
import 'package:patrol/patrol.dart';

import '../support/test_files.dart';

class LibraryRobot {
  LibraryRobot(this._tester, this._files);

  final PatrolIntegrationTester _tester;
  final TestFiles _files;

  Future<void> openSettings() => _tester(#openSettings).tap();

  Future<void> openNotes() => _tester(Icons.notes_rounded).tap();

  Future<void> chooseAudio({String? title}) async {
    _files.audioTitle = title;
    await _tester(S.current.chooseAudiobooks).tap();
    if (Platform.isIOS) {
      await _tester(S.current.copyFromFiles).tap();
    }
  }

  Future<void> importBook(String title) async {
    await chooseAudio(title: title);
    await _tester(title).waitUntilVisible();
  }

  Future<void> openBook(String title) => _tester(title).tap();

  Future<void> returnFromImport() => _tester(S.current.backToLibrary).tap();

  Future<void> renameBook(String newTitle) async {
    await _tester(BookActionsMenu).tap();
    await _tester(S.current.editMetadata).tap();
    await _tester(EditableText).first.enterText(newTitle);
    await _tester(S.current.saveDetails).scrollTo(view: _tester(ListView));
    await _tester(S.current.saveDetails).tap();
    await _tester(BackButton).tap();
  }

  Future<void> search(String query) => _tester(EditableText).enterText(query);

  Future<void> removeBook() async {
    await _tester(BookActionsMenu).tap();
    await _tester(S.current.removeFromDevice).tap();
    await _tester(S.current.deleteEverything).tap();
  }
}
