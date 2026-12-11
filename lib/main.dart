import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';

import 'core/localization/app_strings.dart';
import 'core/logging/app_logger.dart';
import 'core/logging/logger_app_logger.dart';
import 'core/navigation/app_root.dart';
import 'core/navigation/main_shell.dart';
import 'core/notifications/local_notification_service.dart';
import 'core/rating/review_requester.dart';
import 'core/settings/data/datasources/app_settings_local_datasource.dart';
import 'core/settings/data/datasources/rating_prompt_local_datasource.dart';
import 'core/settings/domain/entities/app_theme_preference.dart';
import 'core/settings/data/repositories/app_settings_repository_impl.dart';
import 'core/settings/domain/repositories/app_settings_repository.dart';
import 'core/telemetry/analytics_app_telemetry.dart';
import 'core/telemetry/analytics_bootstrap.dart';
import 'core/telemetry/analytics_reporter.dart';
import 'core/telemetry/app_telemetry.dart';
import 'core/telemetry/app_telemetry_config.dart';
import 'core/telemetry/crash_reporting_bootstrap.dart';
import 'core/telemetry/crashlytics_app_telemetry.dart';
import 'core/telemetry/logger_app_telemetry.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_cubit.dart';
import 'features/tags/domain/usecases/tag_maintenance_usecase.dart';
import 'features/mood/data/models/mood_model.dart';
import 'features/note_lock/data/local_auth_note_lock_authenticator.dart';
import 'features/note_lock/presentation/bloc/note_lock_cubit.dart';
import 'features/note_lock/presentation/widgets/note_lock_host.dart';
import 'features/onboarding/data/onboarding_state_data_source.dart';
import 'features/onboarding/domain/onboarding_gate.dart';
import 'features/onboarding/presentation/screens/onboarding_flow.dart';
import 'features/mood/data/repositories/mood_repository_impl.dart';
import 'features/mood/data/services/rating_prompt_service.dart';
import 'features/mood/data/services/json_mood_history_exporter.dart';
import 'features/mood/data/services/json_mood_history_reader.dart';
import 'features/mood/domain/usecases/import_mood_history_usecase.dart';
import 'features/mood/domain/usecases/export_mood_history_usecase.dart';
import 'features/mood/domain/usecases/get_moods_for_month_usecase.dart';
import 'features/mood/domain/usecases/get_monthly_mood_summary_usecase.dart';
import 'features/mood/domain/usecases/get_moods_usecase.dart';
import 'features/mood/domain/usecases/save_mood_usecase.dart';
import 'features/mood/presentation/bloc/calendar_cubit.dart';
import 'features/mood/presentation/bloc/mood_cubit.dart';
import 'features/purchases/data/datasources/revenue_cat_datasource.dart';
import 'features/purchases/data/revenue_cat_config.dart';
import 'features/purchases/data/repositories/mood_entitlements_repository_impl.dart';
import 'features/purchases/data/repositories/noop_mood_entitlements_repository.dart';
import 'features/purchases/domain/repositories/mood_entitlements_repository.dart';
import 'features/purchases/presentation/bloc/purchases_cubit.dart';
import 'features/watch/data/method_channel_watch_channel.dart';
import 'features/watch/data/noop_watch_channel.dart';
import 'features/watch/domain/repositories/watch_channel.dart';
import 'features/watch/domain/services/watch_sync_coordinator.dart';
import 'features/watch/domain/usecases/process_watch_inbox_usecase.dart';
import 'features/watch/domain/usecases/publish_watch_state_usecase.dart';
import 'features/watch/presentation/watch_sync_host.dart';

final navigatorKey = GlobalKey<NavigatorState>();
final mainShellKey = GlobalKey<MainShellState>();
bool _isHandlingReminderTap = false;

/// Abre el Log con la fecha de hoy cuando el usuario toca el recordatorio.
@visibleForTesting
Future<void> handleReminderTap() {
  if (_isHandlingReminderTap) {
    return Future.value();
  }
  _isHandlingReminderTap = true;
  final date = DateTime.now();
  final targetDate = DateTime(date.year, date.month, date.day);
  final completer = Completer<void>();

  void navigate() {
    final navigator = navigatorKey.currentState;
    final shell = mainShellKey.currentState;
    if (navigator == null || shell == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => navigate());
      return;
    }
    // Cierra los modales abiertos (editor de nota, hojas de compra) antes de
    // mostrar el Log con la fecha del recordatorio.
    navigator.popUntil((route) => route.isFirst);
    shell.showLog(targetDate);
    _isHandlingReminderTap = false;
    if (!completer.isCompleted) {
      completer.complete();
    }
  }

  navigate();
  return completer.future;
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final appLogger = LoggerAppLogger();
  final telemetryConfig = AppTelemetryConfig.fromEnvironment();
  // Before anything else so startup crashes are captured too. It never waits
  // on the user (no system dialogs), so it is safe ahead of runApp().
  final crashReporter = await initializeCrashReporting(
    logger: appLogger,
    config: telemetryConfig,
  );

  final appDocumentDir = await getApplicationDocumentsDirectory();
  await Hive.initFlutter(appDocumentDir.path);

  Hive.registerAdapter(MoodModelAdapter());

  await Hive.openBox<MoodModel>('moods');
  await Hive.openBox<dynamic>(AppSettingsLocalDataSource.boxName);

  final moodBox = Hive.box<MoodModel>('moods');
  final settingsBox = Hive.box<dynamic>(AppSettingsLocalDataSource.boxName);

  final appSettingsRepository = AppSettingsRepositoryImpl(
    AppSettingsLocalDataSource(settingsBox),
  );
  // The preference is read and applied to the SDK before any telemetry is
  // composed, so nothing is sent while the user has opted out.
  final savedSettings = await appSettingsRepository.getSettings();
  final usageAnalyticsEnabled = savedSettings.usageAnalyticsEnabled;
  final analyticsReporter = await initializeAnalytics(
    logger: appLogger,
    usageAnalyticsEnabled: usageAnalyticsEnabled,
    firebaseReady: isFirebaseInitialized(),
  );

  final loggerTelemetry = LoggerAppTelemetry(
    logger: appLogger,
    config: telemetryConfig,
  );
  AppTelemetry telemetry = loggerTelemetry;
  if (crashReporter != null) {
    telemetry = CrashlyticsAppTelemetry(
      delegate: telemetry,
      reporter: crashReporter,
      logger: appLogger,
      config: telemetryConfig,
    );
  }
  if (analyticsReporter != null) {
    telemetry = AnalyticsAppTelemetry(
      delegate: telemetry,
      reporter: analyticsReporter,
      logger: appLogger,
    );
  }
  final repository = MoodRepositoryImpl(moodBox, logger: appLogger);
  // Decided once, here, from the boxes already open: a brand-new install
  // (nothing finished, no entries) opens on the onboarding, which asks for the
  // notification permission itself.
  final onboardingState = OnboardingStateDataSource(settingsBox);
  final onboardingGate = OnboardingGate(
    isCompleted: () => onboardingState.isCompleted,
    hasEntries: () => moodBox.isNotEmpty,
  );
  final onboardingPending = onboardingGate.shouldShow;
  final notificationService = LocalNotificationService(
    onReminderTap: handleReminderTap,
    appSettingsRepository: appSettingsRepository,
    telemetry: telemetry,
  );
  final exportMoodHistory = ExportMoodHistoryUseCase(
    JsonMoodHistoryExporter(
      repository: repository,
      logger: appLogger,
      telemetry: telemetry,
    ),
  );
  final tagMaintenance = TagMaintenanceUseCase(repository);
  final importMoodHistory = ImportMoodHistoryUseCase(
    reader: JsonMoodHistoryReader(),
    repository: repository,
    logger: appLogger,
    telemetry: telemetry,
  );
  final ratingPromptService = RatingPromptService(
    getMoods: GetMoodsUseCase(repository),
    stateDataSource: RatingPromptLocalDataSource(settingsBox),
    reviewRequester: InAppReviewRequester(),
    telemetry: telemetry,
  );

  final revenueCatApiKey = revenueCatApiKeyFor(
    defaultTargetPlatform,
    iosKey: const String.fromEnvironment('REVENUECAT_IOS_API_KEY'),
    androidKey: const String.fromEnvironment('REVENUECAT_ANDROID_API_KEY'),
  );
  final MoodEntitlementsRepository moodEntitlementsRepository;
  if (revenueCatApiKey.isNotEmpty) {
    await RevenueCatDatasource.configure(revenueCatApiKey);
    moodEntitlementsRepository = MoodEntitlementsRepositoryImpl(
      RevenueCatDatasource(),
    );
  } else {
    // Never touch purchases_flutter before Purchases.configure() — doing so
    // crashes natively with an uncatchable Swift fatalError. Fall back to a
    // no-op repository (all premium moods locked) instead of taking down
    // the whole app when the key is missing, e.g. launching from VS Code's
    // "Run" button without a launch.json that sets --dart-define.
    appLogger.error(
      '${revenueCatKeyVariableFor(defaultTargetPlatform)} was not provided '
      'via --dart-define; purchases will not work.',
      tag: 'main',
    );
    moodEntitlementsRepository = const NoopMoodEntitlementsRepository();
  }

  // Apple Watch: solo iOS. Procesar el buzón y publicar el estado no espera
  // nada del usuario y arranca después de runApp (WatchSyncHost).
  final isIos = defaultTargetPlatform == TargetPlatform.iOS;
  final WatchChannel watchChannel =
      isIos ? MethodChannelWatchChannel() : const NoopWatchChannel();
  final watchSync = WatchSyncCoordinator(
    processInbox: ProcessWatchInboxUseCase(
      repository: repository,
      channel: watchChannel,
      isUnlocked: moodEntitlementsRepository.isUnlocked,
    ),
    publishState: PublishWatchStateUseCase(
      repository: repository,
      channel: watchChannel,
      isUnlocked: moodEntitlementsRepository.isUnlocked,
      strings: () => AppStrings.forLocale(PlatformDispatcher.instance.locale),
    ),
    channel: watchChannel,
    unlockedMoodIds: moodEntitlementsRepository.unlockedPremiumMoodIds(),
    logger: appLogger,
  );

  runApp(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider<WatchSyncCoordinator>.value(value: watchSync),
        RepositoryProvider<AppLogger>.value(value: appLogger),
        RepositoryProvider<AppTelemetry>.value(value: telemetry),
        RepositoryProvider<AnalyticsReporter>.value(
          value: analyticsReporter ?? const NoopAnalyticsReporter(),
        ),
        RepositoryProvider<AppSettingsRepository>.value(
          value: appSettingsRepository,
        ),
        RepositoryProvider<LocalNotificationService>.value(
          value: notificationService,
        ),
        RepositoryProvider<RatingPromptService>.value(
          value: ratingPromptService,
        ),
        RepositoryProvider<ExportMoodHistoryUseCase>.value(
          value: exportMoodHistory,
        ),
        RepositoryProvider<ImportMoodHistoryUseCase>.value(
          value: importMoodHistory,
        ),
        RepositoryProvider<TagMaintenanceUseCase>.value(
          value: tagMaintenance,
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) => ThemeCubit(savedSettings.themePreference),
          ),
          BlocProvider(
            create: (context) => MoodCubit(
              saveMood: SaveMoodUseCase(repository),
              getMoods: GetMoodsUseCase(repository),
              logger: appLogger,
              telemetry: telemetry,
            ),
          ),
          BlocProvider(
            create: (context) => CalendarCubit(
              initialMonth: DateTime.now(),
              getMonthlyMoodSummary: GetMonthlyMoodSummaryUseCase(
                GetMoodsForMonthUseCase(repository),
              ),
            ),
          ),
          BlocProvider(
            create: (context) => PurchasesCubit(
              moodEntitlementsRepository,
              telemetry: telemetry,
            ),
          ),
          BlocProvider(
            create: (context) => NoteLockCubit(
              authenticator: LocalAuthNoteLockAuthenticator(),
              telemetry: telemetry,
              enabled: savedSettings.noteLockEnabled,
              isSubscribed: () =>
                  context.read<PurchasesCubit>().state.subscription.isActive,
            ),
          ),
        ],
        child: NoteLockHost(
          child: isIos
              ? WatchSyncHost(child: _app(onboardingGate, onboardingState))
              : _app(onboardingGate, onboardingState),
        ),
      ),
    ),
  );

  // Runs after runApp() on purpose: initialize() awaits the native OS
  // notification-permission dialog, which never resolves until the user
  // interacts with it. Awaiting it before runApp() left the app stuck on
  // the launch screen until that dialog was dismissed (see proposal.md).
  // On a brand-new install the dialog waits for step 3 of the onboarding and
  // nothing is scheduled until the user chooses a time there.
  unawaited(
    notificationService
        .initialize(requestPermission: !onboardingPending)
        .then((launchedFromReminder) async {
      if (!onboardingPending) {
        await notificationService.scheduleDailyReminder();
      }
      if (launchedFromReminder) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          unawaited(handleReminderTap());
        });
      }
    }),
  );
}

MyApp _app(OnboardingGate gate, OnboardingStateDataSource state) =>
    MyApp(onboardingGate: gate, markOnboardingCompleted: state.markCompleted);

class MyApp extends StatelessWidget {
  const MyApp({
    super.key,
    this.onboardingGate = const OnboardingGate.skipped(),
    this.markOnboardingCompleted,
  });

  /// Whether the app opens on the onboarding; tests keep the default (never).
  final OnboardingGate onboardingGate;
  final Future<void> Function()? markOnboardingCompleted;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, AppThemePreference>(
      builder: (context, _) => MaterialApp(
        onGenerateTitle: (context) => AppStrings.of(context).appTitle,
        navigatorKey: navigatorKey,
        supportedLocales: AppStrings.supportedLocales,
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        theme: buildAppTheme(Brightness.light),
        darkTheme: buildAppTheme(Brightness.dark),
        themeMode: context.read<ThemeCubit>().themeMode,
        home: AppRoot(
          gate: onboardingGate,
          shell: MainShell(key: mainShellKey),
          onboardingBuilder: (onFinished) => OnboardingFlow.forApp(
            onFinished: onFinished,
            markCompleted: markOnboardingCompleted ?? () async {},
          ),
        ),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
