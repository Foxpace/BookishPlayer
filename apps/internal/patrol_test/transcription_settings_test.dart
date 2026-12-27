import 'package:bookish_player/core/localization/generated/l10n.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:patrol/patrol.dart';

import 'transcription_robot.dart';

void main() {
  patrolTest(
    'Given the internal app, When opening settings, Then local transcription is available',
    ($) async {
      // GIVEN
      final app = TranscriptionRobot($);
      await app.launch();

      // WHEN
      await app.openTranscriptionSettings();

      // THEN
      expect(
        find.text(S.current.localTranscriptionDescription),
        findsOneWidget,
      );
    },
  );
}
