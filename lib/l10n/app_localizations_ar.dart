// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'تدفق المهام';

  @override
  String get tasks => 'المهام';

  @override
  String get allTasks => 'كل المهام';

  @override
  String get activeTasks => 'النشطة';

  @override
  String get completedTasks => 'المكتملة';

  @override
  String get noTasks => 'لا توجد مهام بعد';

  @override
  String get noTasksDescription => 'اضغط على زر + لإنشاء مهمتك الأولى';

  @override
  String get noActiveTasks => 'لا توجد مهام نشطة';

  @override
  String get noCompletedTasks => 'لا توجد مهام مكتملة';

  @override
  String get addTask => 'إضافة مهمة';

  @override
  String get editTask => 'تعديل المهمة';

  @override
  String get deleteTask => 'حذف المهمة';

  @override
  String get taskTitle => 'العنوان';

  @override
  String get taskTitleHint => 'أدخل عنوان المهمة';

  @override
  String get taskDescription => 'الوصف';

  @override
  String get taskDescriptionHint => 'أدخل وصف المهمة (اختياري)';

  @override
  String get dueDate => 'تاريخ الاستحقاق';

  @override
  String get dueTime => 'وقت الاستحقاق';

  @override
  String get priority => 'الأولوية';

  @override
  String get category => 'الفئة';

  @override
  String get save => 'حفظ';

  @override
  String get cancel => 'إلغاء';

  @override
  String get delete => 'حذف';

  @override
  String get complete => 'إكمال';

  @override
  String get uncomplete => 'تحديد كمعلقة';

  @override
  String get priorityHigh => 'عالية';

  @override
  String get priorityMedium => 'متوسطة';

  @override
  String get priorityLow => 'منخفضة';

  @override
  String get categoryPersonal => 'شخصي';

  @override
  String get categoryWork => 'عمل';

  @override
  String get categoryShopping => 'تسوق';

  @override
  String get categoryHealth => 'صحة';

  @override
  String get categoryOther => 'أخرى';

  @override
  String get sortBy => 'ترتيب حسب';

  @override
  String get sortByCreatedDate => 'تاريخ الإنشاء';

  @override
  String get sortByDueDate => 'تاريخ الاستحقاق';

  @override
  String get sortByPriority => 'الأولوية';

  @override
  String get sortByTitle => 'العنوان';

  @override
  String get search => 'بحث';

  @override
  String get searchTasks => 'البحث في المهام...';

  @override
  String get settings => 'الإعدادات';

  @override
  String get appearance => 'المظهر';

  @override
  String get theme => 'السمة';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'داكن';

  @override
  String get themeSystem => 'النظام';

  @override
  String get language => 'اللغة';

  @override
  String get english => 'English';

  @override
  String get arabic => 'العربية';

  @override
  String get notifications => 'الإشعارات';

  @override
  String get notificationsManager => 'إدارة الإشعارات';

  @override
  String get enableNotifications => 'تفعيل الإشعارات';

  @override
  String get muteNotifications => 'كتم الإشعارات';

  @override
  String get muteFor1Hour => 'كتم لمدة ساعة';

  @override
  String get muteUntilTomorrow => 'كتم حتى الغد';

  @override
  String get unmute => 'إلغاء الكتم';

  @override
  String get reminder => 'تذكير';

  @override
  String get setReminder => 'تعيين تذكير';

  @override
  String get noReminder => 'بدون تذكير';

  @override
  String reminderBefore(int minutes) {
    return '$minutes دقيقة قبل';
  }

  @override
  String get snooze => 'تأجيل';

  @override
  String get snooze10Min => '+10 دقائق';

  @override
  String get snooze30Min => '+30 دقيقة';

  @override
  String get snooze1Hour => '+ساعة';

  @override
  String get notificationScheduled => 'تم جدولة التذكير';

  @override
  String get notificationCancelled => 'تم إلغاء التذكير';

  @override
  String get notificationSnoozed => 'تم تأجيل التذكير';

  @override
  String get analytics => 'التحليلات';

  @override
  String get reports => 'التقارير';

  @override
  String get analyticsReports => 'التحليلات والتقارير';

  @override
  String get today => 'اليوم';

  @override
  String get last7Days => 'آخر 7 أيام';

  @override
  String get last30Days => 'آخر 30 يوم';

  @override
  String get thisMonth => 'هذا الشهر';

  @override
  String get customRange => 'نطاق مخصص';

  @override
  String get selectDateRange => 'اختر نطاق التاريخ';

  @override
  String get totalTasks => 'إجمالي المهام';

  @override
  String get tasksCompleted => 'المكتملة';

  @override
  String get completionRate => 'معدل الإنجاز';

  @override
  String get overdueTasks => 'المتأخرة';

  @override
  String get avgCompletionTime => 'متوسط وقت الإنجاز';

  @override
  String get hours => 'ساعات';

  @override
  String get days => 'أيام';

  @override
  String get tasksByStatus => 'المهام حسب الحالة';

  @override
  String get tasksByPriority => 'المهام حسب الأولوية';

  @override
  String get tasksByCategory => 'المهام حسب الفئة';

  @override
  String get tasksOverTime => 'المهام عبر الزمن';

  @override
  String get created => 'تم إنشاؤها';

  @override
  String get completed => 'مكتملة';

  @override
  String get pending => 'معلقة';

  @override
  String get activityLog => 'سجل النشاط';

  @override
  String get taskCreated => 'تم إنشاء المهمة';

  @override
  String get taskCompleted => 'تم إكمال المهمة';

  @override
  String get taskDeleted => 'تم حذف المهمة';

  @override
  String get taskUpdated => 'تم تحديث المهمة';

  @override
  String get noActivity => 'لا يوجد نشاط بعد';

  @override
  String get export => 'تصدير';

  @override
  String get exportCSV => 'تصدير كـ CSV';

  @override
  String get exportSuccess => 'تم تصدير التقرير بنجاح';

  @override
  String get exportError => 'فشل تصدير التقرير';

  @override
  String get share => 'مشاركة';

  @override
  String get taskDetails => 'تفاصيل المهمة';

  @override
  String get createdAt => 'تم الإنشاء';

  @override
  String get completedAt => 'تم الإكمال';

  @override
  String get timeOpen => 'المدة مفتوحة';

  @override
  String get editCount => 'عدد التعديلات';

  @override
  String get notificationHistory => 'سجل الإشعارات';

  @override
  String get confirmDelete => 'تأكيد الحذف';

  @override
  String get confirmDeleteTask => 'هل أنت متأكد من حذف هذه المهمة؟';

  @override
  String get confirmDeleteAllCompleted => 'حذف جميع المهام المكتملة؟';

  @override
  String get confirmClearReminders => 'مسح جميع التذكيرات؟';

  @override
  String get yes => 'نعم';

  @override
  String get no => 'لا';

  @override
  String get taskCreatedSuccess => 'تم إنشاء المهمة';

  @override
  String get taskUpdatedSuccess => 'تم تحديث المهمة';

  @override
  String get taskDeletedSuccess => 'تم حذف المهمة';

  @override
  String get taskCompletedSuccess => 'تم إكمال المهمة';

  @override
  String get errorRequired => 'هذا الحقل مطلوب';

  @override
  String get errorGeneric => 'حدث خطأ ما';

  @override
  String get about => 'حول';

  @override
  String get version => 'الإصدار';

  @override
  String get privacyPolicy => 'سياسة الخصوصية';

  @override
  String get termsOfService => 'شروط الخدمة';
}
