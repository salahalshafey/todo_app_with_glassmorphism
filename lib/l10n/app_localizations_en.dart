// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'TaskFlow';

  @override
  String get tasks => 'Tasks';

  @override
  String get allTasks => 'All Tasks';

  @override
  String get activeTasks => 'Active';

  @override
  String get completedTasks => 'Completed';

  @override
  String get noTasks => 'No tasks yet';

  @override
  String get noTasksDescription => 'Tap the + button to create your first task';

  @override
  String get noActiveTasks => 'No active tasks';

  @override
  String get noCompletedTasks => 'No completed tasks';

  @override
  String get addTask => 'Add Task';

  @override
  String get editTask => 'Edit Task';

  @override
  String get deleteTask => 'Delete Task';

  @override
  String get taskTitle => 'Title';

  @override
  String get taskTitleHint => 'Enter task title';

  @override
  String get taskDescription => 'Description';

  @override
  String get taskDescriptionHint => 'Enter task description (optional)';

  @override
  String get dueDate => 'Due Date';

  @override
  String get dueTime => 'Due Time';

  @override
  String get priority => 'Priority';

  @override
  String get category => 'Category';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get complete => 'Complete';

  @override
  String get uncomplete => 'Mark as Pending';

  @override
  String get priorityHigh => 'High';

  @override
  String get priorityMedium => 'Medium';

  @override
  String get priorityLow => 'Low';

  @override
  String get categoryPersonal => 'Personal';

  @override
  String get categoryWork => 'Work';

  @override
  String get categoryShopping => 'Shopping';

  @override
  String get categoryHealth => 'Health';

  @override
  String get categoryOther => 'Other';

  @override
  String get sortBy => 'Sort by';

  @override
  String get sortByCreatedDate => 'Created Date';

  @override
  String get sortByDueDate => 'Due Date';

  @override
  String get sortByPriority => 'Priority';

  @override
  String get sortByTitle => 'Title';

  @override
  String get search => 'Search';

  @override
  String get searchTasks => 'Search tasks...';

  @override
  String get settings => 'Settings';

  @override
  String get appearance => 'Appearance';

  @override
  String get theme => 'Theme';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeSystem => 'System';

  @override
  String get language => 'Language';

  @override
  String get english => 'English';

  @override
  String get arabic => 'العربية';

  @override
  String get notifications => 'Notifications';

  @override
  String get notificationsManager => 'Notifications Manager';

  @override
  String get enableNotifications => 'Enable Notifications';

  @override
  String get muteNotifications => 'Mute Notifications';

  @override
  String get muteFor1Hour => 'Mute for 1 hour';

  @override
  String get muteUntilTomorrow => 'Mute until tomorrow';

  @override
  String get unmute => 'Unmute';

  @override
  String get reminder => 'Reminder';

  @override
  String get setReminder => 'Set Reminder';

  @override
  String get noReminder => 'No reminder';

  @override
  String reminderBefore(int minutes) {
    return '$minutes min before';
  }

  @override
  String get snooze => 'Snooze';

  @override
  String get snooze10Min => '+10 min';

  @override
  String get snooze30Min => '+30 min';

  @override
  String get snooze1Hour => '+1 hour';

  @override
  String get notificationScheduled => 'Reminder scheduled';

  @override
  String get notificationCancelled => 'Reminder cancelled';

  @override
  String get notificationSnoozed => 'Reminder snoozed';

  @override
  String get analytics => 'Analytics';

  @override
  String get reports => 'Reports';

  @override
  String get analyticsReports => 'Analytics & Reports';

  @override
  String get today => 'Today';

  @override
  String get last7Days => 'Last 7 Days';

  @override
  String get last30Days => 'Last 30 Days';

  @override
  String get thisMonth => 'This Month';

  @override
  String get customRange => 'Custom Range';

  @override
  String get selectDateRange => 'Select Date Range';

  @override
  String get totalTasks => 'Total Tasks';

  @override
  String get tasksCompleted => 'Completed';

  @override
  String get completionRate => 'Completion Rate';

  @override
  String get overdueTasks => 'Overdue';

  @override
  String get avgCompletionTime => 'Avg. Completion Time';

  @override
  String get hours => 'hours';

  @override
  String get days => 'days';

  @override
  String get tasksByStatus => 'Tasks by Status';

  @override
  String get tasksByPriority => 'Tasks by Priority';

  @override
  String get tasksByCategory => 'Tasks by Category';

  @override
  String get tasksOverTime => 'Tasks Over Time';

  @override
  String get created => 'Created';

  @override
  String get completed => 'Completed';

  @override
  String get pending => 'Pending';

  @override
  String get activityLog => 'Activity Log';

  @override
  String get taskCreated => 'Task created';

  @override
  String get taskCompleted => 'Task completed';

  @override
  String get taskDeleted => 'Task deleted';

  @override
  String get taskUpdated => 'Task updated';

  @override
  String get noActivity => 'No activity yet';

  @override
  String get export => 'Export';

  @override
  String get exportCSV => 'Export as CSV';

  @override
  String get exportSuccess => 'Report exported successfully';

  @override
  String get exportError => 'Failed to export report';

  @override
  String get share => 'Share';

  @override
  String get taskDetails => 'Task Details';

  @override
  String get createdAt => 'Created';

  @override
  String get completedAt => 'Completed';

  @override
  String get timeOpen => 'Time Open';

  @override
  String get editCount => 'Edit Count';

  @override
  String get notificationHistory => 'Notification History';

  @override
  String get confirmDelete => 'Confirm Delete';

  @override
  String get confirmDeleteTask => 'Are you sure you want to delete this task?';

  @override
  String get confirmDeleteAllCompleted => 'Delete all completed tasks?';

  @override
  String get confirmClearReminders => 'Clear all reminders?';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get taskCreatedSuccess => 'Task created';

  @override
  String get taskUpdatedSuccess => 'Task updated';

  @override
  String get taskDeletedSuccess => 'Task deleted';

  @override
  String get taskCompletedSuccess => 'Task completed';

  @override
  String get errorRequired => 'This field is required';

  @override
  String get errorGeneric => 'Something went wrong';

  @override
  String get about => 'About';

  @override
  String get version => 'Version';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get termsOfService => 'Terms of Service';
}
