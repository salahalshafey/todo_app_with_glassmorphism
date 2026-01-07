import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/theme/app_theme.dart';
import 'core/router/router.dart';
import 'core/services/notification_service.dart';
import 'data/models/task_model.dart';
import 'data/models/task_activity_model.dart';
import 'data/repositories/task_repository.dart';
import 'data/repositories/preferences_repository.dart';
import 'l10n/app_localizations.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive
  await Hive.initFlutter();

  // Register Hive adapters
  Hive.registerAdapter(PriorityAdapter());
  Hive.registerAdapter(TaskCategoryAdapter());
  Hive.registerAdapter(NotificationConfigAdapter());
  Hive.registerAdapter(TaskAdapter());
  Hive.registerAdapter(ActivityTypeAdapter());
  Hive.registerAdapter(TaskActivityAdapter());

  // Initialize repositories
  final preferencesRepo = PreferencesRepository();
  await preferencesRepo.init();

  final taskRepo = TaskRepository();
  await taskRepo.init();

  runApp(
    ProviderScope(
      overrides: [
        preferencesRepositoryProvider.overrideWithValue(preferencesRepo),
        taskRepositoryProvider.overrideWithValue(taskRepo),
      ],
      child: const TaskFlowApp(),
    ),
  );
}

/// Main application widget
class TaskFlowApp extends ConsumerStatefulWidget {
  const TaskFlowApp({super.key});

  @override
  ConsumerState<TaskFlowApp> createState() => _TaskFlowAppState();
}

class _TaskFlowAppState extends ConsumerState<TaskFlowApp> {
  @override
  void initState() {
    super.initState();
    _initializeNotifications();
  }

  Future<void> _initializeNotifications() async {
    final notificationService = ref.read(notificationServiceProvider);
    await notificationService.init();
    await notificationService.requestPermissions();

    // Set up notification tap handler for deep linking
    notificationService.onNotificationTap = (taskId) {
      appRouter.push('/task/$taskId');
    };

    // Reschedule any pending notifications
    await notificationService.rescheduleAllNotifications();
  }

  @override
  Widget build(BuildContext context) {
    final prefs = ref.watch(userPreferencesProvider);

    return MaterialApp.router(
      title: 'TaskFlow',
      debugShowCheckedModeBanner: false,

      // Theme configuration
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: prefs.flutterThemeMode,

      // Localization configuration
      locale: prefs.locale,
      supportedLocales: const [Locale('en'), Locale('ar')],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],

      // Router configuration
      routerConfig: appRouter,
    );
  }
}
