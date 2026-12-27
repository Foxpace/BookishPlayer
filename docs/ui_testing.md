# UI testing

Run commands from the workspace root. Add `$HOME/.pub-cache/bin` to your
editor’s `PATH` and replace `DEVICE_ID` with an ID from `flutter devices`.

```sh
flutter pub get
dart pub global activate marionette_mcp 1.1.0
flutter pub global activate patrol_cli 4.10.0
flutter devices
```

## Run Patrol

**Use a disposable emulator or simulator.** Both variants share an app ID.
Patrol can uninstall Bookish and erase its data.

```sh
(cd apps/store && patrol test -d DEVICE_ID)
(cd apps/store && patrol test -d DEVICE_ID -t patrol_test/audiobook_test.dart)
(cd apps/store && patrol test -d DEVICE_ID --coverage --coverage-workspace)
(cd apps/internal && patrol test -d DEVICE_ID)
```

Workspace coverage includes the shared player in `apps/store/coverage/patrol_lcov.info`.
The internal app requires [Cactus setup](../packages/bookish_cactus_transcription/README.md).

## Explore a debug build

```sh
(cd apps/store && flutter run --debug -d DEVICE_ID)
```

Keep Flutter running. In Codex or VS Code, call Marionette’s `connect` with
the private Dart VM service URI Flutter prints. Use `get_interactive_elements`
to inspect the screen and `tap` with key `openSettings` to open settings.

## Add a scenario

Follow [audiobook_test.dart](../apps/store/patrol_test/audiobook_test.dart).
Use `bookishTest`, act through a robot and assert the visible result.
Keep finders, waits and scrolling in robots. Prefer `S.current` labels
and stable keys for unlabeled controls.

Test the system file picker and transcription inference separately.
