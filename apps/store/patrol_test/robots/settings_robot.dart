import 'package:bookish_player/core/localization/generated/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:patrol/patrol.dart';

class SettingsRobot {
  SettingsRobot(this._tester);

  final PatrolIntegrationTester _tester;

  Brightness get brightness =>
      Theme.of(_tester.tester.element(_tester(S.current.settingsTitle)))
          .brightness;

  Future<void> chooseTheme(String theme) async {
    await _tester(theme).scrollTo();
    await _tester(theme).tap();
  }

  Future<void> openInsights() =>
      _tester(S.current.listeningInsightsTitle).tap();

  Future<void> selectPeriod(String period) async {
    await _tester(period).scrollTo();
    await _tester(period).tap();
  }

  Future<void> openStorage() => _tester(S.current.storageAssistantTitle).tap();

  Future<void> reviewReset() async {
    await _tester(S.current.erase).scrollTo();
    await _tester(S.current.erase).tap();
  }

  Future<void> cancelReset() => _tester(S.current.cancel).tap();

  Future<void> exportBackup() async {
    await _tester(S.current.exportBackup).scrollTo();
    await _tester(S.current.exportBackup).tap();
  }

  Future<void> restoreBackup() async {
    await _tester(S.current.restoreBackup).scrollTo();
    await _tester(S.current.restoreBackup).tap();
  }
}
