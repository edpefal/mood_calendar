// Screenshot-only entrypoint (not shipped): seeds sample data, unlocks every
// premium mood and skips the notification permission flow so the app can be
// captured in a clean, repeatable state. Today's entry is seeded, so the Log
// opens in its "Saved" state; the capture scripts tap Edit to reach the grid.
//
//   flutter run -t tool/screenshots/main.dart -d <simulator>
//
// Pass --dart-define=REVENUECAT_IOS_API_KEY=<key> to use the real store
// catalog instead of the all-unlocked fake (needed for the store screenshot).
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:mood_calendar/core/telemetry/analytics_reporter.dart';
import 'package:mood_calendar/core/localization/app_strings.dart';
import 'package:mood_calendar/core/theme/app_theme.dart';
import 'package:mood_calendar/core/theme/theme_cubit.dart';
import 'package:mood_calendar/core/logging/app_logger.dart';
import 'package:mood_calendar/core/logging/logger_app_logger.dart';
import 'package:mood_calendar/core/notifications/local_notification_service.dart';
import 'package:mood_calendar/core/rating/review_requester.dart';
import 'package:mood_calendar/core/settings/data/datasources/app_settings_local_datasource.dart';
import 'package:mood_calendar/core/settings/data/datasources/rating_prompt_local_datasource.dart';
import 'package:mood_calendar/core/settings/data/repositories/app_settings_repository_impl.dart';
import 'package:mood_calendar/core/settings/domain/repositories/app_settings_repository.dart';
import 'package:mood_calendar/core/telemetry/app_telemetry_config.dart';
import 'package:mood_calendar/core/telemetry/logger_app_telemetry.dart';
import 'package:mood_calendar/features/mood/data/models/mood_model.dart';
import 'package:mood_calendar/features/mood/data/repositories/mood_repository_impl.dart';
import 'package:mood_calendar/features/mood/data/services/rating_prompt_service.dart';
import 'package:mood_calendar/features/mood/domain/entities/mood_definition.dart';
import 'package:mood_calendar/features/mood/data/services/json_mood_history_exporter.dart';
import 'package:mood_calendar/features/mood/data/services/json_mood_history_reader.dart';
import 'package:mood_calendar/features/mood/domain/usecases/import_mood_history_usecase.dart';
import 'package:mood_calendar/features/mood/domain/usecases/export_mood_history_usecase.dart';
import 'package:mood_calendar/features/mood/domain/usecases/get_moods_for_month_usecase.dart';
import 'package:mood_calendar/features/mood/domain/usecases/get_monthly_mood_summary_usecase.dart';
import 'package:mood_calendar/features/mood/domain/usecases/get_moods_usecase.dart';
import 'package:mood_calendar/features/mood/domain/usecases/save_mood_usecase.dart';
import 'package:mood_calendar/features/mood/presentation/bloc/calendar_cubit.dart';
import 'package:mood_calendar/features/mood/presentation/bloc/mood_cubit.dart';
import 'package:mood_calendar/core/navigation/main_shell.dart';
import 'package:mood_calendar/features/note_lock/domain/note_lock_authenticator.dart';
import 'package:mood_calendar/features/note_lock/presentation/bloc/note_lock_cubit.dart';
import 'package:mood_calendar/features/note_lock/presentation/widgets/note_lock_host.dart';
import 'package:mood_calendar/features/purchases/data/datasources/revenue_cat_datasource.dart';
import 'package:mood_calendar/features/purchases/data/repositories/mood_entitlements_repository_impl.dart';
import 'package:mood_calendar/features/purchases/domain/entities/subscription_plan.dart';
import 'package:mood_calendar/features/purchases/domain/entities/subscription_status.dart';
import 'package:mood_calendar/features/purchases/domain/repositories/mood_entitlements_repository.dart';
import 'package:mood_calendar/features/purchases/presentation/bloc/purchases_cubit.dart';

/// Every day of the previous month, in order. `null` = no entry that day, so
/// the monthly summary shows a realistic streak (days 10-23 = 14 in a row).
const List<String?> _previousMonthMoods = [
  'happy', 'calm', 'happy', 'confident', 'calm', 'neutral', 'sad', null, //
  null, 'happy', 'happy', 'romantic', 'calm', 'happy', 'confident', 'calm',
  'angry', 'happy', 'brave', 'happy', 'calm', 'happy', 'confident', null,
  'anxious', 'calm', 'happy', 'shy', 'happy', 'calm',
];

/// Today's entry carries a note so the note editor has real content.
const Map<String, String> _todayNote = {
  'en': 'Coffee with Ana and a long walk by the river. A really good day.',
  'es': 'Café con Ana y un largo paseo junto al río. Un día muy bueno.',
  'de':
      'Kaffee mit Ana und ein langer Spaziergang am Fluss. Ein richtig guter Tag.',
  'fr':
      'Un café avec Ana et une longue promenade au bord de la rivière. Une très bonne journée.',
  'it':
      'Un caffè con Ana e una lunga passeggiata lungo il fiume. Una giornata davvero bella.',
};

/// Day 15 of the previous month: the entry the calendar capture opens to show
/// the day detail (mood, time logged and note).
const int _detailDay = 15;

const Map<String, String> _detailNote = {
  'en': 'Finally finished the project I kept postponing. Proud of myself.',
  'es': 'Por fin terminé el proyecto que venía posponiendo. ¡Qué satisfacción!',
  'de':
      'Endlich das Projekt abgeschlossen, das ich ständig aufgeschoben habe. Stolz auf mich.',
  'fr':
      'J’ai enfin terminé le projet que je repoussais sans cesse. Quelle fierté !',
  'it':
      'Ho finalmente finito il progetto che rimandavo da tempo. Che soddisfazione!',
};

/// The capture script creates `screenshot_lock` next to the Hive files (the
/// app's Documents folder) to capture the note lock on: the lock is enabled and
/// the session starts locked. Neither a launch environment variable nor `HOME`
/// reached the app in the simulator, so the marker is looked up from the box.
bool _noteLockOn = false;

/// A `screenshot_locale` file next to `screenshot_lock` holds a language code that
/// overrides the device language (Android 12 and older cannot set a language per app).
String? _forcedLanguage;

/// A device that always has a passcode and always accepts it, so the lock can
/// be shown without the system prompt.
class _ScreenshotAuthenticator implements NoteLockAuthenticator {
  @override
  Future<bool> isAvailable() async => true;

  @override
  Future<bool> authenticate(String reason) async => true;
}

class _AllUnlockedEntitlementsRepository implements MoodEntitlementsRepository {
  const _AllUnlockedEntitlementsRepository();

  @override
  bool isUnlocked(String moodId) => true;

  @override
  Stream<Set<String>> unlockedPremiumMoodIds() async* {
    yield premiumMoodDefinitions.map((mood) => mood.id).toSet();
  }

  @override
  Stream<SubscriptionStatus> subscriptionStatus() async* {
    // Active, so Insights and the other Premium features are not blurred.
    yield SubscriptionStatus(
      isActive: true,
      plan: SubscriptionPlanType.annual,
      expiresAt: DateTime.now().add(const Duration(days: 300)),
    );
  }

  @override
  Future<List<SubscriptionPlan>> availablePlans() async => const [];

  @override
  Future<void> purchasePlan(SubscriptionPlanType plan) async {}

  @override
  Future<void> restorePurchases() async {}
}

Future<void> _seed(Box<MoodModel> moodBox, Box<dynamic> settingsBox) async {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final languageCode = _forcedLanguage ??
      WidgetsBinding.instance.platformDispatcher.locale.languageCode;

  await moodBox.clear();
  await settingsBox.clear();

  String keyFor(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  Future<void> put(DateTime date, String moodId,
      {String? note, DateTime? loggedAt}) {
    final definition = allMoodDefinitions.firstWhere((m) => m.id == moodId);
    return moodBox.put(
      keyFor(date),
      MoodModel(
        date: date,
        mood: definition.assetPath,
        note: note,
        intensity: definition.intensity,
        loggedAt: loggedAt,
      ),
    );
  }

  final previousMonth = DateTime(today.year, today.month - 1);
  for (var i = 0; i < _previousMonthMoods.length; i++) {
    final moodId = _previousMonthMoods[i];
    if (moodId == null) continue;
    final day = i + 1;
    await put(
      DateTime(previousMonth.year, previousMonth.month, day),
      moodId,
      note: day == _detailDay
          ? (_detailNote[languageCode] ?? _detailNote['en'])
          : null,
      loggedAt: day == _detailDay
          ? DateTime(previousMonth.year, previousMonth.month, day, 21, 12)
          : null,
    );
  }

  const thisMonthMoods = ['happy', 'calm', 'confident', 'happy', 'calm'];
  for (var day = 1; day < today.day && day <= thisMonthMoods.length; day++) {
    await put(DateTime(today.year, today.month, day), thisMonthMoods[day - 1]);
  }

  await put(
    today,
    'happy',
    note: _todayNote[languageCode] ?? _todayNote['en'],
  );

  // Reminder shown as enabled at 8 PM, and the rating prompt already spent so
  // the system dialog never covers a screenshot.
  await settingsBox.put('note_lock_enabled', _noteLockOn);
  await settingsBox.put('daily_reminder_enabled', true);
  await settingsBox.put('daily_reminder_hour', 20);
  await settingsBox.put('daily_reminder_minute', 0);
  await settingsBox.put('rating_prompt_attempts', 2);
  await settingsBox.put(
    'rating_prompt_last_attempt_at',
    now.millisecondsSinceEpoch,
  );
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  Hive.registerAdapter(MoodModelAdapter());
  final moodBox = await Hive.openBox<MoodModel>('moods');
  final settingsBox =
      await Hive.openBox<dynamic>(AppSettingsLocalDataSource.boxName);
  final markerDir = File(settingsBox.path!).parent.path;
  _noteLockOn = File('$markerDir/screenshot_lock').existsSync();
  final localeMarker = File('$markerDir/screenshot_locale');
  _forcedLanguage =
      localeMarker.existsSync() ? localeMarker.readAsStringSync().trim() : null;
  await _seed(moodBox, settingsBox);

  final appLogger = LoggerAppLogger();
  final telemetry = LoggerAppTelemetry(
    logger: appLogger,
    config: AppTelemetryConfig.fromEnvironment(),
  );
  final repository = MoodRepositoryImpl(moodBox, logger: appLogger);
  final appSettingsRepository = AppSettingsRepositoryImpl(
    AppSettingsLocalDataSource(settingsBox),
  );
  // Never initialized on purpose: initialize() asks for notification
  // permission, which would put a system dialog on top of the screenshots.
  final notificationService = LocalNotificationService(
    onReminderTap: () async {},
    appSettingsRepository: appSettingsRepository,
    telemetry: telemetry,
  );
  final ratingPromptService = RatingPromptService(
    getMoods: GetMoodsUseCase(repository),
    stateDataSource: RatingPromptLocalDataSource(settingsBox),
    reviewRequester: InAppReviewRequester(),
    telemetry: telemetry,
  );

  final exportMoodHistory = ExportMoodHistoryUseCase(
    JsonMoodHistoryExporter(
      repository: repository,
      logger: appLogger,
      telemetry: telemetry,
    ),
  );

  const revenueCatApiKey = String.fromEnvironment('REVENUECAT_IOS_API_KEY');
  final MoodEntitlementsRepository entitlements;
  if (revenueCatApiKey.isNotEmpty) {
    await RevenueCatDatasource.configure(revenueCatApiKey);
    entitlements = MoodEntitlementsRepositoryImpl(RevenueCatDatasource());
  } else {
    entitlements = const _AllUnlockedEntitlementsRepository();
  }

  runApp(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AppLogger>.value(value: appLogger),
        // Analytics is never initialized here: nothing leaves the device.
        RepositoryProvider<AnalyticsReporter>.value(
          value: const NoopAnalyticsReporter(),
        ),
        RepositoryProvider<ExportMoodHistoryUseCase>.value(
          value: exportMoodHistory,
        ),
        RepositoryProvider<ImportMoodHistoryUseCase>.value(
          value: ImportMoodHistoryUseCase(
            reader: JsonMoodHistoryReader(),
            repository: repository,
            logger: appLogger,
            telemetry: telemetry,
          ),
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
      ],
      child: MultiBlocProvider(
        providers: [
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
          BlocProvider(create: (context) => ThemeCubit()),
          BlocProvider(create: (context) => PurchasesCubit(entitlements)),
          // The lock is off unless the capture asks for it (see _noteLockOn).
          BlocProvider(
            create: (context) => NoteLockCubit(
              authenticator: _ScreenshotAuthenticator(),
              telemetry: telemetry,
              isSubscribed: () => true,
              enabled: _noteLockOn,
            )..refreshAvailability(),
          ),
        ],
        child: const NoteLockHost(child: _ScreenshotApp()),
      ),
    ),
  );
}

class _ScreenshotApp extends StatelessWidget {
  const _ScreenshotApp();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      locale: _forcedLanguage == null ? null : Locale(_forcedLanguage!),
      supportedLocales: AppStrings.supportedLocales,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: buildAppTheme(Brightness.light),
      darkTheme: buildAppTheme(Brightness.dark),
      themeMode: ThemeMode.system,
      home: const MainShell(),
      debugShowCheckedModeBanner: false,
    );
  }
}
