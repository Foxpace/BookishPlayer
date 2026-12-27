import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:marionette_flutter/marionette_flutter.dart';
import 'package:marionette_material/marionette_material.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../core/diagnostics/app_error_handler.dart';
import '../core/di/injection.dart';
import '../features/player/cubits/player_cubit.dart';
import '../features/settings/cubits/settings_cubit.dart';
import 'app_capabilities.dart';
import 'app_bootstrapper.dart';
import 'bookish_app.dart';
import 'dependency_registration.dart';

Future<void> runBookish({
  AppCapabilities capabilities = const AppCapabilities(),
  Future<void> Function()? registerOptionalDependencies,
}) async {
  if (kDebugMode) {
    MarionetteBinding.ensureInitialized(
      const MarionetteConfiguration().withMaterialUi(),
    );
  } else {
    WidgetsFlutterBinding.ensureInitialized();
  }

  final app = await createBookish(
    capabilities: capabilities,
    registerOptionalDependencies: registerOptionalDependencies,
    onDependenciesReady: () => getIt<AppErrorHandler>().install(),
  );
  runApp(app);
}

/// Patrol supplies its own binding, error handlers and widget pump.
Future<BookishAppRoot> createBookish({
  AppCapabilities capabilities = const AppCapabilities(),
  Future<void> Function()? registerOptionalDependencies,
  VoidCallback? onDependenciesReady,
}) async {
  getIt.registerSingleton<AppCapabilities>(capabilities);
  if (capabilities.transcriptionEnabled &&
      registerOptionalDependencies == null) {
    throw StateError(
      'Transcription requires an optional dependency registrar.',
    );
  }

  await registerOptionalDependencies?.call();
  await configureDependencies(
    environments: {
      productionEnvironment,
      if (capabilities.transcriptionEnabled) internalEnvironment,
    },
  );

  onDependenciesReady?.call();

  final packageInfo = await PackageInfo.fromPlatform();
  getIt.registerSingleton<PackageInfo>(packageInfo);
  await getIt<AppBootstrapper>().initialize();
  return _createAppRoot();
}

BookishAppRoot _createAppRoot() => BookishAppRoot(
  settingsCubit: getIt<SettingsCubit>(),
  playerCubit: getIt<PlayerCubit>(),
  router: getIt<GoRouter>(),
);

class BookishAppRoot extends StatefulWidget {
  const BookishAppRoot({
    required this.settingsCubit,
    required this.playerCubit,
    required this.router,
    super.key,
  });

  final SettingsCubit settingsCubit;
  final PlayerCubit playerCubit;
  final GoRouter router;

  @override
  State<BookishAppRoot> createState() => _BookishAppRootState();
}

class _BookishAppRootState extends State<BookishAppRoot> {
  late final SettingsCubit _settingsCubit;
  late final PlayerCubit _playerCubit;

  @override
  void initState() {
    super.initState();
    _settingsCubit = widget.settingsCubit..load();
    _playerCubit = widget.playerCubit;
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _settingsCubit),
        BlocProvider.value(value: _playerCubit),
      ],
      child: BookishApp(router: widget.router),
    );
  }
}
