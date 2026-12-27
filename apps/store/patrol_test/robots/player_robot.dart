import 'package:bookish_player/core/localization/generated/l10n.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:patrol/patrol.dart';

class PlayerRobot {
  PlayerRobot(this._tester);

  final PatrolIntegrationTester _tester;

  Finder get playButton =>
      find.widgetWithIcon(FilledButton, Icons.play_arrow_rounded);
  Finder get pauseButton =>
      find.widgetWithIcon(FilledButton, Icons.pause_rounded);

  Future<void> play() => _tester(playButton).tap();
  Future<void> pause() async {
    await _tester(pauseButton).tap();
    await _tester(playButton).waitUntilVisible();
  }

  Future<void> openTimer() => _tester(S.current.timer).tap();

  Future<void> startTimer(String duration) async {
    await openTimer();
    await _tester(duration).first.tap();
    await _tester(S.current.acceptSleepTimer).tap();
  }

  Future<void> addNote(String text) async {
    await _tester(S.current.notes).tap();
    await _tester(Icons.add_rounded).tap();
    await _tester(EditableText).enterText(text);
    await _tester(S.current.saveNote).tap();
  }

  Future<void> openNotes() => _tester(S.current.notes).tap();
}
