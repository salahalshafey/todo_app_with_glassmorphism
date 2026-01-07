import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/glassmorphism.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/repositories/preferences_repository.dart';
import '../../../l10n/app_localizations.dart';

/// Settings screen for theme, language, and notification preferences
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(userPreferencesProvider);
    final l10n = AppLocalizations.of(context)!;

    return Container(
      decoration: BoxDecoration(gradient: context.backgroundGradient),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: GlassAppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.pop(),
          ),
          title: Text(
            l10n.settings,
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Appearance section
              Text(
                l10n.appearance,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              GlassContainer(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // Theme selection
                    _SettingsRow(
                      icon: Icons.palette_outlined,
                      title: l10n.theme,
                      child: DropdownButton<ThemeModeOption>(
                        value: prefs.themeMode,
                        underline: const SizedBox(),
                        dropdownColor: context.isDark
                            ? AppColors.darkSurface
                            : AppColors.lightSurface,
                        items: [
                          DropdownMenuItem(
                            value: ThemeModeOption.light,
                            child: Row(
                              children: [
                                const Icon(Icons.light_mode, size: 18),
                                const SizedBox(width: 8),
                                Text(l10n.themeLight),
                              ],
                            ),
                          ),
                          DropdownMenuItem(
                            value: ThemeModeOption.dark,
                            child: Row(
                              children: [
                                const Icon(Icons.dark_mode, size: 18),
                                const SizedBox(width: 8),
                                Text(l10n.themeDark),
                              ],
                            ),
                          ),
                          DropdownMenuItem(
                            value: ThemeModeOption.system,
                            child: Row(
                              children: [
                                const Icon(Icons.settings_suggest, size: 18),
                                const SizedBox(width: 8),
                                Text(l10n.themeSystem),
                              ],
                            ),
                          ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            ref
                                .read(userPreferencesProvider.notifier)
                                .setThemeMode(value);
                          }
                        },
                      ),
                    ),

                    const Divider(height: 24),

                    // Language selection
                    _SettingsRow(
                      icon: Icons.language,
                      title: l10n.language,
                      child: DropdownButton<Locale>(
                        value: prefs.locale,
                        underline: const SizedBox(),
                        dropdownColor: context.isDark
                            ? AppColors.darkSurface
                            : AppColors.lightSurface,
                        items: [
                          DropdownMenuItem(
                            value: const Locale('en'),
                            child: Text(l10n.english),
                          ),
                          DropdownMenuItem(
                            value: const Locale('ar'),
                            child: Text(l10n.arabic),
                          ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            ref
                                .read(userPreferencesProvider.notifier)
                                .setLocale(value);
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Notifications section
              Text(
                l10n.notifications,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              GlassContainer(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // Enable notifications
                    _SettingsRow(
                      icon: Icons.notifications_outlined,
                      title: l10n.enableNotifications,
                      child: Switch(
                        value: prefs.notificationsEnabled,
                        onChanged: (value) {
                          ref
                              .read(userPreferencesProvider.notifier)
                              .setNotificationsEnabled(value);
                        },
                        activeColor: AppColors.primaryGradientStart,
                      ),
                    ),

                    const Divider(height: 24),

                    // Mute notifications
                    _SettingsRow(
                      icon: prefs.isCurrentlyMuted
                          ? Icons.notifications_off
                          : Icons.notifications_paused,
                      title: l10n.muteNotifications,
                      subtitle: prefs.isCurrentlyMuted
                          ? 'Muted until ${_formatMuteTime(prefs.muteUntil)}'
                          : null,
                      child: prefs.isCurrentlyMuted
                          ? TextButton(
                              onPressed: () {
                                ref
                                    .read(userPreferencesProvider.notifier)
                                    .unmuteNotifications();
                              },
                              child: Text(l10n.unmute),
                            )
                          : PopupMenuButton<Duration>(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryGradientStart
                                      .withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  l10n.muteNotifications,
                                  style: const TextStyle(
                                    color: AppColors.primaryGradientStart,
                                  ),
                                ),
                              ),
                              onSelected: (duration) {
                                ref
                                    .read(userPreferencesProvider.notifier)
                                    .muteNotifications(duration: duration);
                              },
                              itemBuilder: (context) => [
                                PopupMenuItem(
                                  value: const Duration(hours: 1),
                                  child: Text(l10n.muteFor1Hour),
                                ),
                                PopupMenuItem(
                                  value: Duration(
                                    hours: 24 - DateTime.now().hour + 8,
                                  ),
                                  child: Text(l10n.muteUntilTomorrow),
                                ),
                              ],
                            ),
                    ),

                    const Divider(height: 24),

                    // Default reminder time
                    _SettingsRow(
                      icon: Icons.timer_outlined,
                      title: 'Default Reminder',
                      child: DropdownButton<int>(
                        value: prefs.defaultReminderMinutes,
                        underline: const SizedBox(),
                        dropdownColor: context.isDark
                            ? AppColors.darkSurface
                            : AppColors.lightSurface,
                        items: [10, 30, 60, 120].map((minutes) {
                          return DropdownMenuItem(
                            value: minutes,
                            child: Text(
                              minutes < 60
                                  ? '$minutes min before'
                                  : '${minutes ~/ 60}h before',
                            ),
                          );
                        }).toList(),
                        onChanged: (value) {
                          if (value != null) {
                            ref
                                .read(userPreferencesProvider.notifier)
                                .setDefaultReminderMinutes(value);
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // About section
              Text(l10n.about, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              GlassContainer(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _SettingsRow(
                      icon: Icons.info_outline,
                      title: l10n.version,
                      child: Text(
                        '1.0.0',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  String _formatMuteTime(DateTime? until) {
    if (until == null) return 'indefinitely';
    return '${until.hour}:${until.minute.toString().padLeft(2, '0')}';
  }
}

class _SettingsRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget child;

  const _SettingsRow({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: context.textSecondaryColor),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleMedium),
              if (subtitle != null)
                Text(subtitle!, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
        child,
      ],
    );
  }
}
