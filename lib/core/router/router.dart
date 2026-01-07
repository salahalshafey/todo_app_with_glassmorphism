import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import '../../features/tasks/presentation/tasks_screen.dart';
import '../../features/tasks/presentation/task_detail_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/notifications_manager/presentation/notifications_manager_screen.dart';
import '../../features/analytics/presentation/analytics_screen.dart';
import '../../features/analytics/presentation/activity_log_screen.dart';

/// App route paths
class AppRoutes {
  static const home = '/';
  static const taskDetail = '/task/:id';
  static const settings = '/settings';
  static const notificationsManager = '/notifications';
  static const analytics = '/analytics';
  static const activityLog = '/analytics/activity';

  // Helper to build task detail path
  static String taskDetailPath(String id) => '/task/$id';
}

/// App router configuration
final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.home,
  routes: [
    // Main tasks screen
    GoRoute(
      path: AppRoutes.home,
      pageBuilder: (context, state) => CustomTransitionPage(
        key: state.pageKey,
        child: const TasksScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    ),

    // Task detail screen
    GoRoute(
      path: AppRoutes.taskDetail,
      pageBuilder: (context, state) {
        final taskId = state.pathParameters['id']!;
        return CustomTransitionPage(
          key: state.pageKey,
          child: TaskDetailScreen(taskId: taskId),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            const begin = Offset(1.0, 0.0);
            const end = Offset.zero;
            const curve = Curves.easeOutCubic;

            var tween = Tween(
              begin: begin,
              end: end,
            ).chain(CurveTween(curve: curve));
            var offsetAnimation = animation.drive(tween);

            return SlideTransition(position: offsetAnimation, child: child);
          },
        );
      },
    ),

    // Settings screen
    GoRoute(
      path: AppRoutes.settings,
      pageBuilder: (context, state) => CustomTransitionPage(
        key: state.pageKey,
        child: const SettingsScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const begin = Offset(0.0, 1.0);
          const end = Offset.zero;
          const curve = Curves.easeOutCubic;

          var tween = Tween(
            begin: begin,
            end: end,
          ).chain(CurveTween(curve: curve));
          var offsetAnimation = animation.drive(tween);

          return SlideTransition(position: offsetAnimation, child: child);
        },
      ),
    ),

    // Notifications Manager screen
    GoRoute(
      path: AppRoutes.notificationsManager,
      pageBuilder: (context, state) => CustomTransitionPage(
        key: state.pageKey,
        child: const NotificationsManagerScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: animation,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.95, end: 1.0).animate(
                CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
              ),
              child: child,
            ),
          );
        },
      ),
    ),

    // Analytics screen
    GoRoute(
      path: AppRoutes.analytics,
      pageBuilder: (context, state) => CustomTransitionPage(
        key: state.pageKey,
        child: const AnalyticsScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: animation,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.95, end: 1.0).animate(
                CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
              ),
              child: child,
            ),
          );
        },
      ),
    ),

    // Activity Log screen
    GoRoute(
      path: AppRoutes.activityLog,
      pageBuilder: (context, state) => CustomTransitionPage(
        key: state.pageKey,
        child: const ActivityLogScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const begin = Offset(1.0, 0.0);
          const end = Offset.zero;
          const curve = Curves.easeOutCubic;

          var tween = Tween(
            begin: begin,
            end: end,
          ).chain(CurveTween(curve: curve));
          var offsetAnimation = animation.drive(tween);

          return SlideTransition(position: offsetAnimation, child: child);
        },
      ),
    ),
  ],
);
