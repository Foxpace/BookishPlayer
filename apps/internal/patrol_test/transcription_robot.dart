import 'package:bookish_internal/main.dart' show registerCactusTranscription;
import 'package:bookish_player/app/app_capabilities.dart';
import 'package:bookish_player/app/run_bookish.dart';
import 'package:bookish_player/core/localization/generated/l10n.dart';
import 'package:patrol/patrol.dart';

class TranscriptionRobot {
  TranscriptionRobot(this._tester);

  final PatrolIntegrationTester _tester;

  Future<void> launch() async {
    final app = await createBookish(
      capabilities: const AppCapabilities(transcriptionEnabled: true),
      registerOptionalDependencies: registerCactusTranscription,
    );
    await _tester.pumpWidgetAndSettle(app);
    await _tester(S.current.yourLibrary).waitUntilVisible();
  }

  Future<void> openTranscriptionSettings() async {
    await _tester(#openSettings).tap();
    await _tester(S.current.localTranscriptionTitle).scrollTo();
  }
}
