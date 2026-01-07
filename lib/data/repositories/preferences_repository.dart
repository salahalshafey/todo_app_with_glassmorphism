import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Theme mode preference options
enum ThemeModeOption { light, dark, system }

/// User preferences state
class UserPreferences {
  final ThemeModeOption themeMode;
  final Locale locale;
  final bool notificationsEnabled;
  final bool notificationsMuted;
  final DateTime? muteUntil;
  final int defaultReminderMinutes;
  final String defaultTimeRange;
  final String defaultGrouping;

  const UserPreferences({
    this.themeMode = ThemeModeOption.system,
    this.locale = const Locale('en'),
    this.notificationsEnabled = true,
    this.notificationsMuted = false,
    this.muteUntil,
    this.defaultReminderMinutes = 30,
    this.defaultTimeRange = 'last7Days',
    this.defaultGrouping = 'status',
  });

  UserPreferences copyWith({
    ThemeModeOption? themeMode,
    Locale? locale,
    bool? notificationsEnabled,
    bool? notificationsMuted,
    DateTime? muteUntil,
    int? defaultReminderMinutes,
    String? defaultTimeRange,
    String? defaultGrouping,
  }) {
    return UserPreferences(
      themeMode: themeMode ?? this.themeMode,
      locale: locale ?? this.locale,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      notificationsMuted: notificationsMuted ?? this.notificationsMuted,
      muteUntil: muteUntil ?? this.muteUntil,
      defaultReminderMinutes:
          defaultReminderMinutes ?? this.defaultReminderMinutes,
      defaultTimeRange: defaultTimeRange ?? this.defaultTimeRange,
      defaultGrouping: defaultGrouping ?? this.defaultGrouping,
    );
  }

  /// Get Flutter ThemeMode from preference
  ThemeMode get flutterThemeMode {
    switch (themeMode) {
      case ThemeModeOption.light:
        return ThemeMode.light;
      case ThemeModeOption.dark:
        return ThemeMode.dark;
      case ThemeModeOption.system:
        return ThemeMode.system;
    }
  }

  /// Check if notifications are currently muted
  bool get isCurrentlyMuted {
    if (!notificationsMuted) return false;
    if (muteUntil == null) return true;
    return DateTime.now().isBefore(muteUntil!);
  }
}

/// Provider for preferences repository
final preferencesRepositoryProvider = Provider<PreferencesRepository>((ref) {
  return PreferencesRepository();
});

/// Provider for user preferences state
final userPreferencesProvider =
    StateNotifierProvider<UserPreferencesNotifier, UserPreferences>((ref) {
      final repository = ref.watch(preferencesRepositoryProvider);
      return UserPreferencesNotifier(repository);
    });

/// Repository for managing user preferences
class PreferencesRepository {
  static const String _themeModeKey = 'theme_mode';
  static const String _localeKey = 'locale';
  static const String _notificationsEnabledKey = 'notifications_enabled';
  static const String _notificationsMutedKey = 'notifications_muted';
  static const String _muteUntilKey = 'mute_until';
  static const String _defaultReminderKey = 'default_reminder_minutes';
  static const String _defaultTimeRangeKey = 'default_time_range';
  static const String _defaultGroupingKey = 'default_grouping';

  SharedPreferences? _prefs;

  /// Initialize the repository
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  /// Load all preferences
  UserPreferences loadPreferences() {
    if (_prefs == null) return const UserPreferences();

    final themeModeIndex = _prefs!.getInt(_themeModeKey) ?? 2;
    final localeCode = _prefs!.getString(_localeKey) ?? 'en';
    final notificationsEnabled =
        _prefs!.getBool(_notificationsEnabledKey) ?? true;
    final notificationsMuted = _prefs!.getBool(_notificationsMutedKey) ?? false;
    final muteUntilMs = _prefs!.getInt(_muteUntilKey);
    final defaultReminderMinutes = _prefs!.getInt(_defaultReminderKey) ?? 30;
    final defaultTimeRange =
        _prefs!.getString(_defaultTimeRangeKey) ?? 'last7Days';
    final defaultGrouping = _prefs!.getString(_defaultGroupingKey) ?? 'status';

    return UserPreferences(
      themeMode: ThemeModeOption.values[themeModeIndex],
      locale: Locale(localeCode),
      notificationsEnabled: notificationsEnabled,
      notificationsMuted: notificationsMuted,
      muteUntil: muteUntilMs != null
          ? DateTime.fromMillisecondsSinceEpoch(muteUntilMs)
          : null,
      defaultReminderMinutes: defaultReminderMinutes,
      defaultTimeRange: defaultTimeRange,
      defaultGrouping: defaultGrouping,
    );
  }

  /// Save theme mode
  Future<void> saveThemeMode(ThemeModeOption mode) async {
    await _prefs?.setInt(_themeModeKey, mode.index);
  }

  /// Save locale
  Future<void> saveLocale(Locale locale) async {
    await _prefs?.setString(_localeKey, locale.languageCode);
  }

  /// Save notifications enabled
  Future<void> saveNotificationsEnabled(bool enabled) async {
    await _prefs?.setBool(_notificationsEnabledKey, enabled);
  }

  /// Save notifications muted
  Future<void> saveNotificationsMuted(bool muted, DateTime? until) async {
    await _prefs?.setBool(_notificationsMutedKey, muted);
    if (until != null) {
      await _prefs?.setInt(_muteUntilKey, until.millisecondsSinceEpoch);
    } else {
      await _prefs?.remove(_muteUntilKey);
    }
  }

  /// Save default reminder minutes
  Future<void> saveDefaultReminderMinutes(int minutes) async {
    await _prefs?.setInt(_defaultReminderKey, minutes);
  }

  /// Save default time range
  Future<void> saveDefaultTimeRange(String range) async {
    await _prefs?.setString(_defaultTimeRangeKey, range);
  }

  /// Save default grouping
  Future<void> saveDefaultGrouping(String grouping) async {
    await _prefs?.setString(_defaultGroupingKey, grouping);
  }
}

/// State notifier for user preferences
class UserPreferencesNotifier extends StateNotifier<UserPreferences> {
  final PreferencesRepository _repository;

  UserPreferencesNotifier(this._repository) : super(const UserPreferences()) {
    _loadPreferences();
  }

  void _loadPreferences() {
    state = _repository.loadPreferences();
  }

  /// Set theme mode
  Future<void> setThemeMode(ThemeModeOption mode) async {
    state = state.copyWith(themeMode: mode);
    await _repository.saveThemeMode(mode);
  }

  /// Set locale
  Future<void> setLocale(Locale locale) async {
    state = state.copyWith(locale: locale);
    await _repository.saveLocale(locale);
  }

  /// Toggle notifications enabled
  Future<void> setNotificationsEnabled(bool enabled) async {
    state = state.copyWith(notificationsEnabled: enabled);
    await _repository.saveNotificationsEnabled(enabled);
  }

  /// Mute notifications
  Future<void> muteNotifications({Duration? duration}) async {
    final muteUntil = duration != null ? DateTime.now().add(duration) : null;
    state = state.copyWith(notificationsMuted: true, muteUntil: muteUntil);
    await _repository.saveNotificationsMuted(true, muteUntil);
  }

  /// Unmute notifications
  Future<void> unmuteNotifications() async {
    state = state.copyWith(notificationsMuted: false);
    await _repository.saveNotificationsMuted(false, null);
  }

  /// Set default reminder minutes
  Future<void> setDefaultReminderMinutes(int minutes) async {
    state = state.copyWith(defaultReminderMinutes: minutes);
    await _repository.saveDefaultReminderMinutes(minutes);
  }

  /// Set default time range
  Future<void> setDefaultTimeRange(String range) async {
    state = state.copyWith(defaultTimeRange: range);
    await _repository.saveDefaultTimeRange(range);
  }

  /// Set default grouping
  Future<void> setDefaultGrouping(String grouping) async {
    state = state.copyWith(defaultGrouping: grouping);
    await _repository.saveDefaultGrouping(grouping);
  }
}
