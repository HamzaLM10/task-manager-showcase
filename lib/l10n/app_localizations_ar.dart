// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'hamza_app';

  @override
  String get welcomeBack => 'أهلاً بعودتك';

  @override
  String get signInSubtitle => 'سجّل الدخول إلى حساب المدير';

  @override
  String get emailAddress => 'البريد الإلكتروني';

  @override
  String get password => 'كلمة المرور';

  @override
  String get signIn => 'تسجيل الدخول';

  @override
  String get secureAndTrusted => 'آمن وموثوق';

  @override
  String get optionLight => 'فاتح';

  @override
  String get optionDark => 'داكن';

  @override
  String get optionSystem => 'النظام';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageTitle => 'اللغة';

  @override
  String get languageSubtitle => 'اختر لغة التطبيق، ويتبعها اتجاه الواجهة.';

  @override
  String get languageSystem => 'لغة الجهاز';

  @override
  String get errorNetwork =>
      'لا يوجد اتصال بالإنترنت. تحقق من الشبكة وحاول مرة أخرى.';

  @override
  String get errorUnauthorized => 'انتهت الجلسة. سجّل الدخول من جديد.';

  @override
  String get errorForbidden => 'ليست لديك صلاحية لتنفيذ هذا الإجراء.';

  @override
  String get errorNotFound => 'العنصر المطلوب غير موجود.';

  @override
  String get errorValidation => 'بعض البيانات المدخلة غير صحيحة.';

  @override
  String get errorServer => 'حدث خطأ في الخادم. حاول لاحقاً.';

  @override
  String get errorUnknown => 'حدث خطأ غير متوقع. حاول مرة أخرى.';

  @override
  String get forgotPassword => 'نسيت كلمة المرور؟';

  @override
  String get fieldRequired => 'هذا الحقل مطلوب.';

  @override
  String get showPassword => 'إظهار كلمة المرور';

  @override
  String get hidePassword => 'إخفاء كلمة المرور';

  @override
  String get errorInvalidCredentials =>
      'البريد الإلكتروني أو كلمة المرور غير صحيحة.';

  @override
  String get errorManagerOnly => 'هذا التطبيق مخصص للمديرين فقط.';

  @override
  String get errorAccountDisabled => 'حسابك غير نشط أو الشركة موقوفة.';

  @override
  String get createAccount => 'إنشاء حساب';

  @override
  String get createAccountSubtitle => 'سجّل شركتك للبدء';

  @override
  String get managerName => 'اسمك الكامل';

  @override
  String get companyName => 'اسم الشركة';

  @override
  String get companyNameEn => 'اسم الشركة بالإنجليزية (اختياري)';

  @override
  String get teamSize => 'حجم الفريق';

  @override
  String get teamSize1to5 => '1–5 أشخاص';

  @override
  String get teamSize6to20 => '6–20 شخصاً';

  @override
  String get teamSize21to50 => '21–50 شخصاً';

  @override
  String get teamSize51to100 => '51–100 شخص';

  @override
  String get teamSize101plus => 'أكثر من 100 شخص';

  @override
  String get verifyVia => 'التحقق عبر';

  @override
  String get channelEmail => 'البريد الإلكتروني';

  @override
  String get channelWhatsapp => 'واتساب';

  @override
  String get phoneNumber => 'رقم الهاتف مع رمز الدولة';

  @override
  String get confirmPassword => 'تأكيد كلمة المرور';

  @override
  String get passwordsMismatch => 'كلمتا المرور غير متطابقتين.';

  @override
  String get invalidEmail => 'أدخل بريداً إلكترونياً صحيحاً.';

  @override
  String get invalidPhone => 'أدخل رقم هاتف صحيحاً، مثل +9639XXXXXXXX.';

  @override
  String get fieldInvalid => 'يرجى التحقق من هذا الحقل.';

  @override
  String get alreadyHaveAccount => 'لديك حساب بالفعل؟';

  @override
  String get noAccountYet => 'ليس لديك حساب؟';

  @override
  String get verifyTitle => 'تحقق من حسابك';

  @override
  String verifySubtitleEmail(String email) {
    return 'أرسلنا كوداً من 6 خانات إلى $email.';
  }

  @override
  String verifySubtitleWhatsapp(String phone) {
    return 'أرسلنا كوداً إلى $phone عبر واتساب.';
  }

  @override
  String get verificationCode => 'كود التحقق';

  @override
  String get verify => 'تحقق';

  @override
  String get resendCode => 'إعادة إرسال الكود';

  @override
  String resendIn(int seconds) {
    return 'إعادة الإرسال بعد $seconds ث';
  }

  @override
  String get codeResent => 'تم إرسال كود جديد.';

  @override
  String get editDetails => 'تعديل البيانات';

  @override
  String get errorInvalidCode => 'الكود غير صحيح أو منتهي الصلاحية.';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navProjects => 'المشاريع';

  @override
  String get navTasks => 'المهام';

  @override
  String get navMore => 'المزيد';

  @override
  String get quickAddTitle => 'إضافة سريعة';

  @override
  String get quickAddTask => 'مهمة جديدة';

  @override
  String get quickAddProject => 'مشروع جديد';

  @override
  String get comingSoon => 'قريباً';

  @override
  String get comingSoonSubtitle => 'نعمل على هذه الميزة وستتوفر قريباً.';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get cancel => 'إلغاء';

  @override
  String get notifications => 'الإشعارات';

  @override
  String get featureUnavailable => 'هذا القسم غير متاح لشركتك.';

  @override
  String homeGreeting(String name) {
    return 'مرحباً $name 👋';
  }

  @override
  String get homeGreetingSubtitle => 'لنحقق المزيد من الإنجازات اليوم';

  @override
  String get statEmployees => 'موظف';

  @override
  String get statOverdue => 'متأخرة';

  @override
  String get statCompleted => 'مكتملة';

  @override
  String get statProjects => 'مشاريع';

  @override
  String get completionTitle => 'إجمالي إنجاز المهام';

  @override
  String completionOfTotal(int completed, int total) {
    return '$completed من $total مهمة مكتملة';
  }

  @override
  String get completionNoTasks => 'لا توجد مهام بعد';

  @override
  String overdueCount(int count) {
    return '$count متأخرة';
  }

  @override
  String unassignedCount(int count) {
    return '$count بلا مسؤول';
  }

  @override
  String get upcomingTasks => 'المهام القادمة';

  @override
  String get viewAll => 'عرض الكل';

  @override
  String get noUpcomingTasks => 'لا توجد مهام قادمة.';

  @override
  String get today => 'اليوم';

  @override
  String get tomorrow => 'غداً';

  @override
  String get priorityLow => 'منخفضة';

  @override
  String get priorityMedium => 'متوسطة';

  @override
  String get priorityHigh => 'عالية';

  @override
  String get priorityUrgent => 'عاجلة';

  @override
  String get tasksSectionTitle => 'المهام';

  @override
  String get projectsSectionTitle => 'المشاريع';

  @override
  String get ticketRequestsTitle => 'طلبات الموظفين';

  @override
  String get byStatus => 'حسب الحالة';

  @override
  String get allTasksOnTime => 'جميع المهام تسير في موعدها';

  @override
  String overdueTasksBanner(int count) {
    return '$count مهام متأخرة';
  }

  @override
  String get statusNotStarted => 'لم يبدأ';

  @override
  String get statusInProgress => 'قيد التنفيذ';

  @override
  String get statusBlocked => 'متوقفة';

  @override
  String get statusCompleted => 'مكتملة';

  @override
  String get ticketPending => 'قيد الانتظار';

  @override
  String get ticketApproved => 'مقبولة';

  @override
  String get ticketRejected => 'مرفوضة';

  @override
  String get ticketInProgress => 'قيد التنفيذ';

  @override
  String get ticketCompleted => 'مكتملة';

  @override
  String get workReportsTitle => 'تقارير العمل';

  @override
  String get reportsToday => 'اليوم';

  @override
  String get reportsThisWeek => 'هذا الأسبوع';

  @override
  String get reportsThisMonth => 'هذا الشهر';

  @override
  String lastUpdated(String time) {
    return 'آخر تحديث: $time';
  }

  @override
  String get sectionAppearance => 'المظهر';

  @override
  String get sectionSections => 'الأقسام';

  @override
  String get signOut => 'تسجيل الخروج';

  @override
  String get signOutConfirmTitle => 'تسجيل الخروج؟';

  @override
  String get signOutConfirmBody =>
      'ستحتاج إلى تسجيل الدخول من جديد لاستخدام التطبيق.';

  @override
  String get moreTeam => 'الأعضاء';

  @override
  String get moreTicketRequests => 'طلبات الموظفين';

  @override
  String get moreAnnouncements => 'التعاميم';

  @override
  String get moreSharedFiles => 'الملفات المشتركة';

  @override
  String get moreWorkReports => 'التقارير';

  @override
  String get morePlatforms => 'الحسابات والمنصات';

  @override
  String get moreAuditLogs => 'سجل التدقيق';

  @override
  String get membersTitle => 'الأعضاء';

  @override
  String get membersSubtitle => 'إدارة فريق عملك، وإرسال الدعوات للانضمام';

  @override
  String get addMember => 'إضافة عضو';

  @override
  String get addPosition => 'إضافة مسمى وظيفي';

  @override
  String get tabMembers => 'الأعضاء';

  @override
  String get tabPositions => 'المسميات الوظيفية';

  @override
  String get tabInvitations => 'دعوات الانضمام';

  @override
  String get searchMembersHint => 'البحث بالاسم أو البريد الإلكتروني...';

  @override
  String get filterTitle => 'تصفية الأعضاء';

  @override
  String get filterRole => 'الدور';

  @override
  String get filterStatus => 'الحالة';

  @override
  String get filterAll => 'الكل';

  @override
  String get roleManager => 'مدير';

  @override
  String get roleEmployee => 'موظف';

  @override
  String get statusActive => 'نشط';

  @override
  String get statusInactive => 'غير نشط';

  @override
  String get applyFilters => 'تطبيق';

  @override
  String get resetFilters => 'إعادة ضبط';

  @override
  String get noPosition => 'بلا مسمى وظيفي';

  @override
  String get membersEmpty => 'لا يوجد أعضاء بعد.';

  @override
  String get membersNoResults => 'لا توجد نتائج مطابقة.';

  @override
  String get youBadge => 'أنت';

  @override
  String get actionChangePosition => 'تغيير المسمى الوظيفي';

  @override
  String get actionActivate => 'تفعيل الحساب';

  @override
  String get actionDeactivate => 'تعطيل الحساب';

  @override
  String get actionDelete => 'حذف العضو';

  @override
  String get choosePosition => 'اختر المسمى الوظيفي';

  @override
  String get removePosition => 'إزالة المسمى الوظيفي';

  @override
  String get deleteMemberTitle => 'حذف العضو؟';

  @override
  String deleteMemberBody(String name) {
    return 'سيتم حذف $name من الشركة.';
  }

  @override
  String get deactivateMemberTitle => 'تعطيل الحساب؟';

  @override
  String deactivateMemberBody(String name) {
    return 'لن يتمكن $name من تسجيل الدخول حتى تعيد تفعيل حسابه.';
  }

  @override
  String get delete => 'حذف';

  @override
  String get deactivate => 'تعطيل';

  @override
  String get save => 'حفظ';

  @override
  String get changesSaved => 'تم الحفظ.';

  @override
  String get memberDeleted => 'تم حذف العضو.';

  @override
  String get positionsEmpty => 'لا توجد مسميات وظيفية بعد.';

  @override
  String get positionNameLabel => 'اسم المسمى الوظيفي';

  @override
  String get positionActiveLabel => 'مفعّل';

  @override
  String get newPositionTitle => 'مسمى وظيفي جديد';

  @override
  String get editPositionTitle => 'تعديل المسمى الوظيفي';

  @override
  String get positionCreated => 'تمت إضافة المسمى الوظيفي.';

  @override
  String get invitationsEmpty => 'لا توجد دعوات.';

  @override
  String get inviteMemberTitle => 'دعوة عضو جديد';

  @override
  String get inviteMemberHint =>
      'سنرسل دعوة إلى البريد الإلكتروني ليُنشئ العضو حسابه وينضم إلى فريقك.';

  @override
  String get positionFieldLabel => 'المسمى الوظيفي';

  @override
  String get sendInvitation => 'إرسال الدعوة';

  @override
  String get invitationSent => 'تم إرسال الدعوة.';

  @override
  String get noActivePositions =>
      'أضف مسمى وظيفياً مفعّلاً أولاً لتتمكن من إرسال الدعوات.';

  @override
  String get invitationPending => 'قيد الانتظار';

  @override
  String get invitationAccepted => 'مقبولة';

  @override
  String get invitationExpired => 'منتهية';

  @override
  String get invitationRevoked => 'ملغاة';

  @override
  String get revokeInvitationTitle => 'إلغاء الدعوة؟';

  @override
  String revokeInvitationBody(String email) {
    return 'لن يتمكن $email من الانضمام بهذه الدعوة.';
  }

  @override
  String get revokeInvitation => 'إلغاء الدعوة';

  @override
  String get invitationRevokedDone => 'تم إلغاء الدعوة.';

  @override
  String get timeAgoNow => 'الآن';

  @override
  String timeAgoHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'منذ $count ساعة',
      many: 'منذ $count ساعة',
      few: 'منذ $count ساعات',
      two: 'منذ ساعتين',
      one: 'منذ ساعة',
    );
    return '$_temp0';
  }

  @override
  String timeAgoDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'منذ $count يوم',
      many: 'منذ $count يوماً',
      few: 'منذ $count أيام',
      two: 'منذ يومين',
      one: 'منذ يوم',
    );
    return '$_temp0';
  }

  @override
  String get projectsTitle => 'المشاريع';

  @override
  String get projectsSubtitle =>
      'استعرض جميع مشاريع شركتك وراقب المواعيد النهائية بسهولة.';

  @override
  String get searchProjectsHint => 'ابحث عن مشروع...';

  @override
  String get newProject => 'مشروع جديد';

  @override
  String get projectsTotal => 'إجمالي المشاريع';

  @override
  String get projectsEmpty => 'لا توجد مشاريع بعد.';

  @override
  String get projectsNoResults => 'لا توجد مشاريع تطابق البحث أو الفلاتر.';

  @override
  String get filterProjectsTitle => 'تصفية المشاريع';

  @override
  String get filterPriority => 'الأولوية';

  @override
  String get filterDateRange => 'نطاق التاريخ';

  @override
  String get filterFrom => 'من';

  @override
  String get filterTo => 'إلى';

  @override
  String get selectDate => 'اختر التاريخ';

  @override
  String daysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'متبقي $count يوم',
      many: 'متبقي $count يوماً',
      few: 'متبقي $count أيام',
      two: 'متبقي يومان',
      one: 'متبقي يوم واحد',
      zero: 'ينتهي اليوم',
    );
    return '$_temp0';
  }

  @override
  String daysOverdue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'متأخر $count يوم',
      many: 'متأخر $count يوماً',
      few: 'متأخر $count أيام',
      two: 'متأخر بيومين',
      one: 'متأخر بيوم واحد',
    );
    return '$_temp0';
  }

  @override
  String get projectDetailsTitle => 'تفاصيل المشروع';

  @override
  String get projectDurationTitle => 'الجدول الزمني';

  @override
  String get projectStart => 'البداية';

  @override
  String get projectEnd => 'النهاية';

  @override
  String get projectDescriptionTitle => 'الوصف';

  @override
  String get projectTeamTitle => 'الفريق';

  @override
  String get projectCreatedBy => 'المنشئ';

  @override
  String get projectDevelopers => 'المطوّرون المعيّنون';

  @override
  String get projectNoTeam => 'لم يُعيَّن أي مطوّر بعد.';

  @override
  String get projectAttachmentsTitle => 'المرفقات';

  @override
  String get projectNoAttachments => 'لا توجد مرفقات.';

  @override
  String get copyLink => 'نسخ الرابط';

  @override
  String get linkCopied => 'تم نسخ الرابط';

  @override
  String get projectTasksTitle => 'مهام المشروع';

  @override
  String get projectNoTasks => 'لا توجد مهام في هذا المشروع بعد.';

  @override
  String get projectTabDetails => 'التفاصيل';

  @override
  String get projectTabTasks => 'المهام';

  @override
  String get projectTabComments => 'التعليقات';

  @override
  String get projectTabMedia => 'الوسائط';

  @override
  String get projectTimeCaption => 'الوقت';

  @override
  String get projectPriorityLabel => 'الأولوية';

  @override
  String get projectStatusLabel => 'الحالة';

  @override
  String get projectCompletionTitle => 'نسبة الإنجاز';

  @override
  String get projectViewDetails => 'عرض التفاصيل';

  @override
  String projectTasksInProgress(int count) {
    return '$count قيد التنفيذ';
  }

  @override
  String projectTasksRemaining(int count) {
    return '$count متبقية';
  }

  @override
  String get projectManageTasks => 'إدارة المهام';

  @override
  String get edit => 'تعديل';

  @override
  String get projectMediaTitle => 'الصور والفيديو';

  @override
  String get projectFilesTitle => 'الملفات';

  @override
  String get fileOpenFailed => 'تعذّر فتح الملف. تحقق من الاتصال وحاول مجدداً.';

  @override
  String get fileNoApp => 'لا يوجد تطبيق على الجهاز يستطيع فتح هذا الملف.';

  @override
  String get commentsEmpty => 'لا توجد تعليقات بعد';

  @override
  String get commentsEmptyHint => 'لا توجد تعليقات بعد. ابدأ النقاش مع فريقك.';

  @override
  String get commentHint => 'اكتب تعليقاً…';

  @override
  String get commentReplyHint => 'اكتب رداً…';

  @override
  String commentReplyingTo(String name) {
    return 'رد على $name';
  }

  @override
  String get commentEditing => 'تعديل التعليق';

  @override
  String get commentReply => 'رد';

  @override
  String get commentLike => 'أعجبني';

  @override
  String get commentEdited => 'معدّل';

  @override
  String get commentNew => 'جديد';

  @override
  String get commentDeleteTitle => 'حذف التعليق';

  @override
  String get commentDeleteBody => 'سيُحذف هذا التعليق نهائياً.';

  @override
  String commentViewReplies(int count) {
    return 'عرض الردود ($count)';
  }

  @override
  String get commentLoadMore => 'عرض المزيد من التعليقات';

  @override
  String get commentAttach => 'إرفاق ملفات';

  @override
  String get commentSend => 'إرسال';

  @override
  String commentMaxFiles(int count) {
    return 'يمكنك إرفاق $count ملفات كحد أقصى.';
  }

  @override
  String commentFileTooLarge(String name) {
    return '$name أكبر من 10 ميغابايت.';
  }

  @override
  String get projectFormEditTitle => 'تعديل المشروع';

  @override
  String get projectFormPreview => 'معاينة حيّة';

  @override
  String get projectFormPreviewName => 'اسم المشروع';

  @override
  String get projectFormBasics => 'الأساسيات';

  @override
  String get projectNameLabel => 'اسم المشروع';

  @override
  String get projectNameHint => 'مثال: تطبيق العملاء';

  @override
  String get projectNameRequired => 'أدخل اسم المشروع.';

  @override
  String get projectNameTooLong => 'الاسم لا يتجاوز 255 حرفاً.';

  @override
  String get projectDescriptionHint => 'ما هو هذا المشروع؟ (اختياري)';

  @override
  String get projectFormSchedule => 'الجدول الزمني';

  @override
  String projectDurationDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يوم',
      many: '$count يوماً',
      few: '$count أيام',
      two: 'يومان',
      one: 'يوم واحد',
    );
    return '$_temp0';
  }

  @override
  String get projectPresetWeek => 'أسبوع';

  @override
  String get projectPresetTwoWeeks => 'أسبوعان';

  @override
  String get projectPresetMonth => 'شهر';

  @override
  String get projectPresetThreeMonths => '3 أشهر';

  @override
  String get projectPresetsLabel => 'مدة سريعة';

  @override
  String get projectFormStatusPriority => 'الحالة والأولوية';

  @override
  String get projectFormTeam => 'الفريق';

  @override
  String get projectFormAddMember => 'إضافة عضو';

  @override
  String get projectFormPickMembers => 'اختيار أعضاء الفريق';

  @override
  String get projectFormSearchMembers => 'ابحث عن عضو';

  @override
  String get projectFormNoMembers => 'لا يوجد أعضاء.';

  @override
  String projectFormMembersSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عضو',
      many: '$count عضواً',
      few: '$count أعضاء',
      two: 'عضوان',
      one: 'عضو واحد',
      zero: 'لا أحد',
    );
    return '$_temp0';
  }

  @override
  String get projectFormDone => 'تم';

  @override
  String get projectFormNoTeamSelected => 'لم يُعيَّن أحد بعد.';

  @override
  String get projectFormAttachments => 'المرفقات';

  @override
  String get projectFormAddFiles => 'إضافة ملفات';

  @override
  String projectFormFilesHint(int max) {
    return 'حتى $max ملفات، كل ملف 10 ميغابايت';
  }

  @override
  String get projectFormNewFile => 'جديد';

  @override
  String projectFormMaxFiles(int max) {
    return 'يمكنك إرفاق $max ملفات كحد أقصى.';
  }

  @override
  String get projectFormCreate => 'إنشاء المشروع';

  @override
  String get projectFormSave => 'حفظ التعديلات';

  @override
  String get projectCreated => 'تم إنشاء المشروع.';

  @override
  String get projectUpdated => 'تم تحديث المشروع.';

  @override
  String get projectDeleted => 'تم حذف المشروع.';

  @override
  String get projectDeleteTitle => 'حذف المشروع؟';

  @override
  String projectDeleteBody(String name) {
    return 'سيُحذف \"$name\" وبياناته، ولا يمكن التراجع.';
  }

  @override
  String get projectDiscardTitle => 'تجاهل التغييرات؟';

  @override
  String get projectDiscardBody => 'ستضيع تغييراتك غير المحفوظة.';

  @override
  String get projectDiscardConfirm => 'تجاهل';

  @override
  String get tasksTitle => 'المهام';

  @override
  String get tasksSubtitle => 'المهام المستقلة التي ليست ضمن مشروع.';

  @override
  String get searchTasksHint => 'ابحث عن مهمة...';

  @override
  String get newTask => 'مهمة جديدة';

  @override
  String get tasksTotal => 'إجمالي المهام';

  @override
  String get tasksEmpty => 'لا توجد مهام مستقلة بعد.';

  @override
  String get tasksNoResults => 'لا توجد مهام تطابق البحث أو الفلاتر.';

  @override
  String get filterTasksTitle => 'تصفية المهام';

  @override
  String taskAssigneesDone(int done, int total) {
    return 'أنهى $done من $total';
  }

  @override
  String get taskFormEditTitle => 'تعديل المهمة';

  @override
  String get taskTitleLabel => 'عنوان المهمة';

  @override
  String get taskTitleHint => 'مثال: مراجعة التقرير الشهري';

  @override
  String get taskTitleRequired => 'أدخل عنوان المهمة.';

  @override
  String get taskTitleTooLong => 'يجب ألا يتجاوز العنوان 255 حرفاً.';

  @override
  String get taskDescriptionHint => 'ما المطلوب إنجازه؟ (اختياري)';

  @override
  String get taskFormPreviewName => 'عنوان المهمة';

  @override
  String get taskFormCreate => 'إنشاء المهمة';

  @override
  String get taskCreated => 'تم إنشاء المهمة.';

  @override
  String get taskUpdated => 'تم تحديث المهمة.';

  @override
  String get taskTeamRequired => 'عيّن موظفاً واحداً على الأقل.';

  @override
  String taskFormInProject(String name) {
    return 'ضمن مشروع: $name';
  }

  @override
  String get taskDetailsTitle => 'تفاصيل المهمة';

  @override
  String get taskProgressCaption => 'الإنجاز';

  @override
  String get taskAssigneesTitle => 'الفريق';

  @override
  String get taskNoAssignees => 'لم يُعيَّن أحد لهذه المهمة.';

  @override
  String taskAssigneeDoneOn(String date) {
    return 'أنهى في $date';
  }

  @override
  String get taskDeleteTitle => 'حذف المهمة؟';

  @override
  String taskDeleteBody(String title) {
    return 'سيتم حذف «$title» مع تعليقاتها ومرفقاتها نهائياً.';
  }

  @override
  String get taskDeleted => 'تم حذف المهمة.';

  @override
  String timeAgoMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'منذ $count دقيقة',
      many: 'منذ $count دقيقة',
      few: 'منذ $count دقائق',
      two: 'منذ دقيقتين',
      one: 'منذ دقيقة',
    );
    return '$_temp0';
  }

  @override
  String get notifTabUnread => 'غير المقروءة';

  @override
  String get notifTabRead => 'المقروءة';

  @override
  String get notifMarkAllRead => 'تعليم الكل كمقروء';

  @override
  String get notifAllMarkedRead => 'تم تعليم كل الإشعارات كمقروءة';

  @override
  String get notifEmptyAll => 'لا توجد إشعارات بعد';

  @override
  String get notifEmptyUnread => 'لا شيء جديد، كل الإشعارات مقروءة';

  @override
  String get notifEmptyRead => 'لا توجد إشعارات مقروءة بعد';

  @override
  String get notifTitleTaskCompleted => 'اكتملت مهمة';

  @override
  String get notifTitleTaskAssigned => 'إسناد مهمة';

  @override
  String get notifTitleTaskCreated => 'مهمة جديدة';

  @override
  String get notifTitleTaskUpdated => 'تحديث مهمة';

  @override
  String get notifTitleTaskDeleted => 'حذف مهمة';

  @override
  String get notifTitleProjectCreated => 'مشروع جديد';

  @override
  String get notifTitleProjectUpdated => 'تحديث مشروع';

  @override
  String get notifTitleProjectDeleted => 'حذف مشروع';

  @override
  String get notifTitleComment => 'تعليق جديد';

  @override
  String get notifTitleMember => 'تحديث في الفريق';

  @override
  String get notifTitleTicket => 'طلب موظف';

  @override
  String get notifTitleAnnouncement => 'تعميم';

  @override
  String get notifTitleWorkReport => 'تقرير عمل';

  @override
  String get notifTitleGeneric => 'إشعار';

  @override
  String get permRolesView => 'عرض الأدوار والصلاحيات';

  @override
  String get permRolesManage => 'إدارة الأدوار التابعة';

  @override
  String get permRolesAssign => 'تعيين أدوار وصلاحيات الأعضاء التابعين';

  @override
  String get permProjectsViewAll => 'عرض جميع المشاريع';

  @override
  String get permProjectsViewSubordinates => 'عرض مشاريع الأعضاء التابعين';

  @override
  String get permProjectsCreate => 'إنشاء المشاريع';

  @override
  String get permProjectsUpdate => 'تعديل المشاريع';

  @override
  String get permProjectsDelete => 'حذف المشاريع';

  @override
  String get permTasksViewAll => 'عرض جميع المهام';

  @override
  String get permTasksViewSubordinates => 'عرض مهام الأعضاء التابعين';

  @override
  String get permTasksCreate => 'إنشاء المهام';

  @override
  String get permTasksUpdate => 'تعديل المهام';

  @override
  String get permTasksDelete => 'حذف المهام';

  @override
  String get permTasksChangeStatus => 'تغيير حالة المهام';

  @override
  String get permWorkReportsViewAll => 'عرض جميع تقارير العمل';

  @override
  String get permWorkReportsViewSubordinates =>
      'عرض تقارير عمل الأعضاء التابعين';

  @override
  String get permTicketRequestsManage => 'إدارة طلبات الموظفين';

  @override
  String get permTicketRequestsViewSubordinates => 'عرض طلبات الأعضاء التابعين';

  @override
  String get permAnnouncementsManage => 'نشر الإعلانات وإدارتها';

  @override
  String get permSharedDocumentsManage => 'إدارة المستندات المشتركة';

  @override
  String get permArchiveView => 'عرض الأرشيف الإلكتروني';

  @override
  String get permArchiveDownload => 'تنزيل مستندات الأرشيف';

  @override
  String get permArchiveCreate => 'إضافة مستندات للأرشيف';

  @override
  String get permArchiveUpdate => 'تعديل مستندات الأرشيف';

  @override
  String get permArchiveDelete => 'حذف مستندات الأرشيف';

  @override
  String get permArchiveCategoriesManage => 'إدارة تصنيفات الأرشيف';

  @override
  String get permArchiveRemindersReceive => 'استلام تذكيرات الأرشيف';

  @override
  String get permPlatformsManage => 'إدارة المنصات وحساباتها';

  @override
  String get permUsersView => 'عرض أعضاء الشركة';

  @override
  String get permUsersManage =>
      'إدارة الأعضاء التابعين (تفعيل، مسمى وظيفي، حذف)';

  @override
  String get permUsersInvite => 'دعوة أعضاء جدد';

  @override
  String get permPositionsManage => 'إدارة المسميات الوظيفية';

  @override
  String get permDashboardView => 'عرض لوحة الإحصائيات';

  @override
  String get permAuditLogsView => 'عرض سجل التدقيق';

  @override
  String get permCommentsModerate => 'إدارة تعليقات الآخرين';

  @override
  String get permGroupGeneral => 'الإدارة العامة';

  @override
  String get permGroupProjects => 'المشاريع';

  @override
  String get permGroupTasks => 'المهام';

  @override
  String get permGroupWorkReports => 'تقارير العمل';

  @override
  String get permGroupTicketRequests => 'الطلبات';

  @override
  String get permGroupAnnouncements => 'الإعلانات';

  @override
  String get permGroupSharedDocuments => 'المستندات المشتركة';

  @override
  String get permGroupArchive => 'الأرشيف الإلكتروني';

  @override
  String get permGroupPlatforms => 'المنصات';

  @override
  String get permGroupDashboard => 'لوحة الإحصائيات';

  @override
  String get permGroupAuditLogs => 'سجل التدقيق';

  @override
  String get moreRoles => 'الأدوار والصلاحيات';

  @override
  String get rolesTitle => 'الأدوار والصلاحيات';

  @override
  String get rolesSubtitle => 'أنشئ هيكل فريقك وحدّد صلاحيات كل دور.';

  @override
  String get searchRolesHint => 'ابحث في الأدوار…';

  @override
  String get rolesCompany => 'الشركة';

  @override
  String get rolesCompanyTopLevel => 'المستوى الأعلى في النظام';

  @override
  String get rolesEmpty => 'لا توجد أدوار بعد. أنشئ أول دور.';

  @override
  String get rolesNoResults => 'لا توجد أدوار مطابقة للبحث.';

  @override
  String get newRole => 'دور جديد';

  @override
  String get roleNoDescription => 'بدون وصف';

  @override
  String rolePermissionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count صلاحية',
      many: '$count صلاحية',
      few: '$count صلاحيات',
      two: 'صلاحيتان',
      one: 'صلاحية واحدة',
    );
    return '$_temp0';
  }

  @override
  String roleMembersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عضو',
      many: '$count عضواً',
      few: '$count أعضاء',
      two: 'عضوان',
      one: 'عضو واحد',
    );
    return '$_temp0';
  }

  @override
  String roleChildrenCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دور فرعي',
      many: '$count دوراً فرعياً',
      few: '$count أدوار فرعية',
      two: 'دوران فرعيان',
      one: 'دور فرعي',
    );
    return '$_temp0';
  }

  @override
  String get roleDetailsTitle => 'تفاصيل الدور';

  @override
  String get roleGrantedPermissions => 'الصلاحيات الممنوحة';

  @override
  String get roleAssignedMembers => 'الأعضاء المعيّنون';

  @override
  String get roleChildRoles => 'الأدوار الفرعية المباشرة';

  @override
  String get roleNoMembers => 'لا يوجد أعضاء مسندون لهذا الدور.';

  @override
  String get roleNoChildren => 'لا توجد أدوار فرعية تحت هذا الدور.';

  @override
  String get roleNoPermissions => 'لا توجد صلاحيات في هذا الدور بعد.';

  @override
  String get roleShowPermissions => 'عرض التفاصيل';

  @override
  String get roleHidePermissions => 'إخفاء التفاصيل';

  @override
  String get roleEdit => 'تعديل الدور';

  @override
  String get roleAssignMembers => 'تعيين أعضاء';

  @override
  String get roleAddChild => 'إضافة دور فرعي';

  @override
  String get roleDelete => 'حذف الدور';

  @override
  String get roleDeleteTitle => 'حذف هذا الدور؟';

  @override
  String roleDeleteBody(String name) {
    return 'سيُحذف الدور «$name» نهائياً.';
  }

  @override
  String get roleDeleted => 'تم حذف الدور';

  @override
  String get roleDeleteBlocked =>
      'لا يمكن حذف دور له أدوار فرعية أو أعضاء نشطون.';

  @override
  String get roleFormNewTitle => 'إنشاء دور جديد';

  @override
  String get roleFormEditTitle => 'تعديل الدور';

  @override
  String get roleStepInfo => 'بيانات الدور';

  @override
  String get roleStepPlace => 'الموقع في الشجرة';

  @override
  String get roleStepPermissions => 'الصلاحيات';

  @override
  String get roleStepReview => 'المراجعة والحفظ';

  @override
  String get roleNameLabel => 'اسم الدور';

  @override
  String get roleNameHint => 'أدخل اسم الدور';

  @override
  String get roleNameRequired => 'أدخل اسم الدور';

  @override
  String get roleNameTooLong => 'لا يتجاوز الاسم 100 حرف';

  @override
  String get roleDescriptionLabel => 'الوصف (اختياري)';

  @override
  String get roleDescriptionHint => 'وصف مختصر لمسؤوليات هذا الدور…';

  @override
  String get rolePickParent => 'اختر الدور الأب في الهيكل';

  @override
  String get roleParentHint => 'الدور الذي تختاره سيكون فوق هذا الدور مباشرة.';

  @override
  String get roleResultingPath => 'المسار الناتج';

  @override
  String get roleParentLabel => 'الدور الأب';

  @override
  String roleLevel(int level) {
    return 'المستوى $level';
  }

  @override
  String get rolePermissionsSearchHint => 'ابحث في الصلاحيات…';

  @override
  String rolePermissionsSelected(int selected, int total) {
    return '$selected / $total';
  }

  @override
  String get roleSelectAll => 'تحديد الكل';

  @override
  String get roleClearAll => 'مسح';

  @override
  String get roleAllFeatures => 'كل الميزات';

  @override
  String roleRequires(String names) {
    return 'يتطلب: $names';
  }

  @override
  String roleDependenciesAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'أُضيفت $count صلاحية مطلوبة',
      many: 'أُضيفت $count صلاحية مطلوبة',
      few: 'أُضيفت $count صلاحيات مطلوبة',
      two: 'أُضيفت صلاحيتان مطلوبتان',
      one: 'أُضيفت صلاحية مطلوبة',
    );
    return '$_temp0';
  }

  @override
  String roleDependentsRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'أُلغيت $count صلاحية تابعة',
      many: 'أُلغيت $count صلاحية تابعة',
      few: 'أُلغيت $count صلاحيات تابعة',
      two: 'أُلغيت صلاحيتان تابعتان',
      one: 'أُلغيت صلاحية تابعة',
    );
    return '$_temp0';
  }

  @override
  String get rolePermissionsNone => 'لم تُحدَّد أي صلاحية';

  @override
  String get roleReviewGroups => 'الصلاحيات المضمّنة';

  @override
  String get roleFormCreate => 'إنشاء الدور';

  @override
  String get roleFormSave => 'حفظ التعديلات';

  @override
  String get roleCreated => 'تم إنشاء الدور';

  @override
  String get roleUpdated => 'تم تحديث الدور';

  @override
  String get roleStepDone => 'تم';

  @override
  String roleAssignTitle(String name) {
    return 'تعيين الأعضاء للدور — $name';
  }

  @override
  String get roleAssignSubtitle =>
      'أضف أو أزل الأعضاء المرتبطين بهذا الدور مباشرة. يمكن للعضو حمل أكثر من دور.';

  @override
  String roleAssignTabAll(int count) {
    return 'الكل ($count)';
  }

  @override
  String roleAssignTabAssigned(int count) {
    return 'المعيّنون ($count)';
  }

  @override
  String get roleAssignSearchHint => 'ابحث باسم العضو أو البريد الإلكتروني…';

  @override
  String get roleAssignAction => 'تعيين';

  @override
  String get roleUnassignAction => 'إزالة';

  @override
  String get roleAssignNoMembers => 'لا يوجد موظفون لعرضهم.';

  @override
  String get roleAssignSavedInstantly => 'يتم حفظ التغييرات فوراً';

  @override
  String get roleClose => 'إغلاق';

  @override
  String get actionAssignRoles => 'تعيين الأدوار';

  @override
  String get memberRolesTitle => 'أدوار العضو';

  @override
  String get memberRolesHint => 'اختر الأدوار التي يحملها هذا العضو.';

  @override
  String get announcementsTitle => 'التعاميم';

  @override
  String get announcementsSubtitle =>
      'انشر تعاميم لكل الموظفين أو لموظفين محددين.';

  @override
  String get searchAnnouncementsHint => 'ابحث في التعاميم…';

  @override
  String get newAnnouncement => 'تعميم جديد';

  @override
  String get announcementsEmpty => 'لا توجد تعاميم بعد. انشر أول تعميم.';

  @override
  String get announcementsNoResults => 'لا توجد تعاميم مطابقة للبحث.';

  @override
  String get announcementAudienceAll => 'كل الموظفين';

  @override
  String get announcementAudienceSelected => 'موظفون محددون';

  @override
  String get announcementAudienceAllHint => 'جميع موظفي الشركة النشطين';

  @override
  String get announcementAudienceSelectedHint =>
      'اختيار أعضاء معينين فقط بالاسم';

  @override
  String announcementRecipientsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count موظف',
      many: '$count موظفاً',
      few: '$count موظفين',
      two: 'موظفان',
      one: 'موظف واحد',
    );
    return '$_temp0';
  }

  @override
  String get announcementViewDetails => 'عرض التفاصيل';

  @override
  String get announcementDetailsTitle => 'تفاصيل التعميم';

  @override
  String announcementReadProgress(int read, int total) {
    return 'قرأه $read من $total';
  }

  @override
  String get announcementRecipientsTitle => 'المستلمون';

  @override
  String get announcementTabAll => 'الكل';

  @override
  String get announcementTabRead => 'قرأوا';

  @override
  String get announcementTabUnread => 'لم يقرأوا';

  @override
  String get announcementNotRead => 'لم يقرأ بعد';

  @override
  String get announcementRecipientsFailed => 'تعذّر تحميل المستلمين.';

  @override
  String get announcementNoRecipients => 'لا يوجد مستلمون لعرضهم.';

  @override
  String get announcementEdit => 'تعديل التعميم';

  @override
  String get announcementDelete => 'حذف التعميم';

  @override
  String get announcementDeleteTitle => 'حذف هذا التعميم؟';

  @override
  String announcementDeleteBody(String title) {
    return 'سيُحذف التعميم «$title» نهائياً.';
  }

  @override
  String get announcementDeleted => 'تم حذف التعميم';

  @override
  String get announcementFormNewTitle => 'تعميم جديد';

  @override
  String get announcementFormEditTitle => 'تعديل التعميم';

  @override
  String get announcementPreviewTitle => 'المعاينة';

  @override
  String get announcementPreviewFallback => 'عنوان التعميم';

  @override
  String get announcementStepContent => 'المحتوى';

  @override
  String get announcementStepAudience => 'المستلمون';

  @override
  String get announcementTitleLabel => 'العنوان';

  @override
  String get announcementTitleHint => 'عنوان مختصر وواضح';

  @override
  String get announcementTitleRequired => 'أدخل العنوان';

  @override
  String get announcementTitleTooLong => 'لا يتجاوز العنوان 150 حرفاً';

  @override
  String get announcementBodyLabel => 'نص التعميم';

  @override
  String get announcementBodyHint => 'اكتب نص التعميم هنا…';

  @override
  String get announcementBodyRequired => 'أدخل نص التعميم';

  @override
  String get announcementNotifyHint =>
      'سيتم إشعار المستلمين فوراً عند النشر، وستتمكن من متابعة حالة القراءة من صفحة التعميم.';

  @override
  String get announcementAudienceLocked =>
      'لا يمكن تغيير المستلمين بعد النشر. يمكنك تعديل العنوان والنص فقط.';

  @override
  String get announcementNeedRecipients => 'اختر موظفاً واحداً على الأقل.';

  @override
  String get announcementPublish => 'نشر التعميم';

  @override
  String get announcementSave => 'حفظ التعديلات';

  @override
  String get announcementPublished => 'تم نشر التعميم';

  @override
  String get announcementUpdated => 'تم تحديث التعميم';

  @override
  String get ticketRequestsSubtitle =>
      'راجع طلبات الموظفين واتخذ القرار المناسب بالموافقة أو الرفض.';

  @override
  String get searchTicketsHint => 'ابحث في الطلبات...';

  @override
  String get ticketTabPending => 'المعلقة';

  @override
  String get ticketTabAccepted => 'المقبولة';

  @override
  String get ticketTabRejected => 'المرفوضة';

  @override
  String get ticketStatusPending => 'معلق';

  @override
  String get ticketStatusApproved => 'مقبول';

  @override
  String get ticketStatusRejected => 'مرفوض';

  @override
  String get ticketStatusInProgress => 'قيد التنفيذ';

  @override
  String get ticketStatusCompleted => 'مكتمل';

  @override
  String get ticketStatusUnknown => 'غير معروف';

  @override
  String get ticketFilterTitle => 'تصفية الطلبات';

  @override
  String get ticketFilterScope => 'عرض';

  @override
  String get ticketScopeAll => 'كل الطلبات';

  @override
  String get ticketScopeCreated => 'التي أنشأتها';

  @override
  String get ticketScopeAssigned => 'المسندة إليّ';

  @override
  String get ticketFilterEmployee => 'الموظف';

  @override
  String get ticketFilterAllEmployees => 'كل الموظفين';

  @override
  String get ticketSearchEmployeesHint => 'ابحث عن موظف...';

  @override
  String get ticketsEmpty => 'لا توجد طلبات بعد.';

  @override
  String get ticketsEmptyPending => 'لا توجد طلبات معلقة.';

  @override
  String get ticketsEmptyAccepted => 'لا توجد طلبات مقبولة.';

  @override
  String get ticketsEmptyRejected => 'لا توجد طلبات مرفوضة.';

  @override
  String get ticketsNoResults => 'لا توجد طلبات مطابقة.';

  @override
  String get ticketAssignedTo => 'تم إسناد الطلب إلى:';

  @override
  String get ticketNotAssigned => 'لم يُسند بعد';

  @override
  String get ticketViewDetails => 'عرض التفاصيل';

  @override
  String get ticketApprove => 'موافقة';

  @override
  String get ticketReject => 'رفض';

  @override
  String get ticketApproveTitle => 'الموافقة على الطلب؟';

  @override
  String get ticketRejectTitle => 'رفض الطلب';

  @override
  String get ticketRejectHint => 'سبب الرفض (مطلوب)';

  @override
  String get ticketApprovedDone => 'تمت الموافقة على الطلب.';

  @override
  String get ticketRejectedDone => 'تم رفض الطلب.';

  @override
  String get ticketAssignedDone => 'تم حفظ الإسناد.';

  @override
  String get ticketAssign => 'إسناد';

  @override
  String get ticketDetailsTitle => 'تفاصيل الطلب';

  @override
  String get ticketDescriptionTitle => 'وصف الطلب';

  @override
  String get ticketNoDescription => 'لا يوجد وصف.';

  @override
  String get ticketRequester => 'مقدّم الطلب';

  @override
  String get ticketUnknownRequester => 'بيانات مقدّم الطلب غير متاحة.';

  @override
  String get ticketSubmittedOn => 'تاريخ الطلب';

  @override
  String get ticketReviewedBy => 'المراجعة بواسطة';

  @override
  String get ticketReviewedOn => 'تاريخ المراجعة';

  @override
  String get ticketRejectionReason => 'سبب الرفض';

  @override
  String get ticketAssigneesTitle => 'الموظفون المسند إليهم';

  @override
  String get ticketNoAssignees => 'لم يُسند الطلب لأي موظف بعد.';

  @override
  String get ticketAssignmentNote => 'ملاحظة الإسناد';

  @override
  String get ticketCompletionNote => 'ملاحظة الإنجاز';

  @override
  String get ticketManageAssignees => 'إسناد الموظفين';

  @override
  String get ticketEditAssignees => 'تعديل المسند إليهم';

  @override
  String get ticketAssignTitle => 'إسناد الطلب';

  @override
  String get ticketAssignHint => 'اختر الموظفين الذين سيتولون هذا الطلب.';

  @override
  String get ticketAssignNoteHint => 'ملاحظة (اختيارية)';

  @override
  String get ticketAssignConfirm => 'إسناد';

  @override
  String get ticketNoEmployees => 'لا يوجد موظفون نشطون لعرضهم.';

  @override
  String ticketApproveBody(String title) {
    return 'سيتم قبول الطلب «$title».';
  }

  @override
  String ticketAssignSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم اختيار $count موظف',
      many: 'تم اختيار $count موظفاً',
      few: 'تم اختيار $count موظفين',
      two: 'تم اختيار موظفين',
      one: 'تم اختيار موظف',
      zero: 'لم يتم اختيار أحد',
    );
    return '$_temp0';
  }

  @override
  String get sharedDocsTitle => 'الملفات المشتركة';

  @override
  String get sharedDocsSubtitle => 'المستندات التي شاركتها مع موظفيك';

  @override
  String get newSharedDocument => 'مستند جديد';

  @override
  String get searchSharedDocsHint => 'ابحث بالعنوان أو اسم الملف';

  @override
  String get sharedDocsEmpty => 'لا توجد ملفات مشتركة بعد.';

  @override
  String get sharedDocsNoResults => 'لا توجد مستندات مطابقة للبحث.';

  @override
  String get sharedDocsFilterTitle => 'تصفية المستندات';

  @override
  String get sharedDocsFilterDates => 'تاريخ النشر';

  @override
  String get sharedCategoryPdf => 'PDF';

  @override
  String get sharedCategoryImage => 'صور';

  @override
  String get sharedCategoryDocument => 'مستندات';

  @override
  String get sharedCategorySpreadsheet => 'جداول';

  @override
  String get sharedCategoryOther => 'أخرى';

  @override
  String get sharedDocDetailsTitle => 'تفاصيل المستند';

  @override
  String get sharedDocOpenFile => 'فتح الملف';

  @override
  String get sharedDocFileInfo => 'معلومات الملف';

  @override
  String get sharedDocFileName => 'اسم الملف';

  @override
  String get sharedDocFileSize => 'الحجم';

  @override
  String get sharedDocPublishedAt => 'تاريخ النشر';

  @override
  String get sharedDocUpdatedAt => 'آخر تعديل';

  @override
  String get sharedDocDescriptionTitle => 'الوصف والملاحظات';

  @override
  String get sharedDocEdit => 'تعديل المستند';

  @override
  String get sharedDocDelete => 'حذف المستند';

  @override
  String get sharedDocDeleteTitle => 'حذف هذا المستند؟';

  @override
  String sharedDocDeleteBody(String title) {
    return 'سيُحذف المستند «$title» نهائياً ويفقد الموظفون الوصول إليه.';
  }

  @override
  String get sharedDocDeleted => 'تم حذف المستند';

  @override
  String get sharedDocFormNewTitle => 'مستند مشترك جديد';

  @override
  String get sharedDocFormEditTitle => 'تعديل المستند';

  @override
  String get sharedDocStepTitle => 'عنوان المستند المشترك';

  @override
  String get sharedDocStepFile => 'الملف وتفاصيل المستند';

  @override
  String get sharedDocStepDescription => 'الوصف والملاحظات (اختياري)';

  @override
  String get sharedDocTitleLabel => 'عنوان المستند';

  @override
  String get sharedDocTitleHint => 'أدخل عنوان المستند…';

  @override
  String get sharedDocTitleRequired => 'يرجى إدخال عنوان المستند';

  @override
  String get sharedDocPickFile => 'اضغط لاختيار ملف من جهازك';

  @override
  String get sharedDocFileHint =>
      'PDF أو Word أو Excel أو صور أو ملفات مضغوطة (حتى 10 ميغابايت)';

  @override
  String get sharedDocFileRequired => 'يرجى اختيار الملف المطلوب رفعه';

  @override
  String get sharedDocFileLocked =>
      'لا يمكن استبدال الملف بعد النشر. لتغييره احذف المستند وارفع مستنداً جديداً.';

  @override
  String get sharedDocDescriptionHint =>
      'أضف وصفاً توضيحياً لمحتوى المستند أو تعليمات خاصة للمستلمين…';

  @override
  String get sharedDocPreviewFallback => 'عنوان المستند';

  @override
  String get sharedDocPublish => 'نشر المستند';

  @override
  String get sharedDocSave => 'حفظ التعديلات';

  @override
  String get sharedDocPublished => 'تم نشر المستند';

  @override
  String get sharedDocUpdated => 'تم تحديث المستند';

  @override
  String get reportsSubtitle => 'راجع تقارير العمل التي يرسلها موظفوك.';

  @override
  String get searchReportsHint => 'ابحث في التقارير…';

  @override
  String get reportsEmpty => 'لا توجد تقارير عمل بعد.';

  @override
  String get reportsNoResults => 'لا توجد تقارير مطابقة للبحث.';

  @override
  String reportsTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تقرير',
      many: '$count تقريراً',
      few: '$count تقارير',
      two: 'تقريران',
      one: 'تقرير واحد',
    );
    return '$_temp0';
  }

  @override
  String get reportGeneral => 'تقرير عام';

  @override
  String get reportGeneralHint => 'هذا التقرير غير مرتبط بأي مشروع أو مهمة.';

  @override
  String get reportDetailsTitle => 'تفاصيل التقرير';

  @override
  String get reportCreatedBy => 'أنشأه';

  @override
  String get reportCreatedAt => 'تاريخ الإنشاء';

  @override
  String get reportProjectsTitle => 'المشاريع';

  @override
  String get reportTasksTitle => 'المهام';

  @override
  String get reportNoNote => 'لم تُكتب ملاحظات لهذا العنصر.';

  @override
  String reportProjectsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مشروع',
      many: '$count مشروعاً',
      few: '$count مشاريع',
      two: 'مشروعان',
      one: 'مشروع واحد',
    );
    return '$_temp0';
  }

  @override
  String reportTasksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مهمة',
      many: '$count مهمة',
      few: '$count مهام',
      two: 'مهمتان',
      one: 'مهمة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get auditLogsTitle => 'سجل التدقيق';

  @override
  String get auditLogsEmpty => 'لا توجد سجلات تدقيق.';

  @override
  String get auditLogChanges => 'التغييرات';

  @override
  String get auditLogNoChanges => 'لا توجد تغييرات مسجلة.';

  @override
  String get auditLogAction => 'الإجراء';

  @override
  String get auditLogSubject => 'نوع العنصر';

  @override
  String get auditLogAll => 'الكل';

  @override
  String get auditLogDateFrom => 'من تاريخ';

  @override
  String get auditLogDateTo => 'إلى تاريخ';

  @override
  String get auditSubjectProject => 'مشروع';

  @override
  String get auditSubjectTask => 'مهمة';

  @override
  String get auditSubjectWorkReport => 'تقرير عمل';

  @override
  String get auditSubjectTicketRequest => 'طلب';

  @override
  String get auditSubjectAnnouncement => 'تعميم';

  @override
  String get auditSubjectSharedDocument => 'ملف مشترك';

  @override
  String accountLockedFor(String remaining) {
    return 'حاول مرة أخرى بعد $remaining.';
  }

  @override
  String get backToSignIn => 'العودة إلى تسجيل الدخول';

  @override
  String get biometricConfirmToEnable =>
      'أكد هويتك لتفعيل تسجيل الدخول بالبصمة.';

  @override
  String get biometricEnableFailed => 'تعذر تفعيل تسجيل الدخول بالبصمة.';

  @override
  String get biometricFailed => 'فشلت المصادقة بالبصمة.';

  @override
  String get biometricLockedOut => 'تم قفل تسجيل الدخول بالبصمة مؤقتاً.';

  @override
  String get biometricLogin => 'تسجيل الدخول بالبصمة';

  @override
  String get biometricMoreSubtitle =>
      'استخدم البصمة أو الوجه لتسجيل الدخول بسرعة.';

  @override
  String get biometricPromptReason => 'تحقق من هويتك لتسجيل الدخول.';

  @override
  String get biometricTitle => 'تسجيل الدخول بالبصمة';

  @override
  String get biometricUnavailable =>
      'المصادقة بالبصمة غير متاحة على هذا الجهاز.';

  @override
  String get biometricUnlockTitle => 'فتح باستخدام البصمة';

  @override
  String get changeRecoveryMethod => 'اختيار طريقة استرداد أخرى';

  @override
  String get continueAction => 'متابعة';

  @override
  String get errorRateLimited => 'عدد المحاولات كبير. حاول مرة أخرى لاحقاً.';

  @override
  String get forgotPasswordSubtitle => 'استعد الوصول إلى حسابك.';

  @override
  String get forgotPasswordTitle => 'نسيت كلمة المرور';

  @override
  String get loginIdentifier => 'البريد الإلكتروني أو رقم الهاتف';

  @override
  String get newPassword => 'كلمة المرور الجديدة';

  @override
  String get orUsePassword => 'أو استخدم كلمة المرور';

  @override
  String get passwordResetSuccess => 'تمت إعادة تعيين كلمة المرور بنجاح';

  @override
  String get passwordResetSuccessBody =>
      'يمكنك الآن تسجيل الدخول باستخدام كلمة المرور الجديدة.';

  @override
  String recoveryCodeSentTo(String destination) {
    return 'تم إرسال رمز التحقق إلى $destination.';
  }

  @override
  String get recoveryNoOptions => 'لا توجد طرق استرداد متاحة لهذا الحساب.';

  @override
  String get recoveryOptionEmail => 'البريد الإلكتروني';

  @override
  String get recoveryOptionOther => 'رسالة نصية';

  @override
  String get recoveryOptionWhatsapp => 'واتساب';

  @override
  String recoveryOptionsSubtitle(String identifier) {
    return 'اختر طريقة استرداد الوصول إلى $identifier.';
  }

  @override
  String get recoveryOptionsTitle => 'استرداد حسابك';

  @override
  String get resetPasswordAction => 'إعادة تعيين كلمة المرور';

  @override
  String get sendRecoveryCode => 'إرسال رمز التحقق';

  @override
  String tooManyRequestsFor(String remaining) {
    return 'حاول مرة أخرى بعد $remaining.';
  }

  @override
  String get auditLogsSubtitle => 'من غيّر ماذا ومتى';

  @override
  String get auditLogFilterTitle => 'تصفية السجل';

  @override
  String get auditLogDateRange => 'الفترة الزمنية';

  @override
  String get auditLogDetailsTitle => 'تفاصيل السجل';

  @override
  String get auditLogSubjectName => 'العنصر';

  @override
  String get auditLogRecordId => 'رقم العنصر';

  @override
  String get auditLogWhen => 'التاريخ والوقت';

  @override
  String get auditLogBefore => 'قبل';

  @override
  String get auditLogAfter => 'بعد';

  @override
  String get auditSystemActor => 'النظام';

  @override
  String get auditValueYes => 'نعم';

  @override
  String get auditValueNo => 'لا';

  @override
  String auditChangesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تغيير',
      many: '$count تغييراً',
      few: '$count تغييرات',
      two: 'تغييران',
      one: 'تغيير واحد',
    );
    return '$_temp0';
  }

  @override
  String get auditSubjectArchiveDocument => 'مستند أرشيف';

  @override
  String get auditSubjectArchiveCategory => 'تصنيف أرشيف';

  @override
  String get auditSubjectPlatformAccount => 'حساب منصة';

  @override
  String get auditSubjectTenant => 'الشركة';

  @override
  String get auditSubjectUser => 'عضو';

  @override
  String get auditSubjectRole => 'دور';

  @override
  String get auditVerbCreated => 'إنشاء';

  @override
  String get auditVerbUpdated => 'تعديل';

  @override
  String get auditVerbDeleted => 'حذف';

  @override
  String get auditVerbRestored => 'استعادة';

  @override
  String get auditVerbApproved => 'قبول';

  @override
  String get auditVerbRejected => 'رفض';

  @override
  String get auditVerbAssigned => 'إسناد';

  @override
  String get auditVerbStatusChanged => 'تغيير الحالة';

  @override
  String get auditVerbOverallStatusChanged => 'تغيير الحالة العامة';

  @override
  String get auditVerbEmployeeAssignmentStatusChanged => 'تغيير حالة موظف';

  @override
  String get auditVerbAssignedEmployeesChanged => 'تغيير المسؤولين';

  @override
  String get auditVerbContextsChanged => 'تغيير عناصر التقرير';

  @override
  String get auditVerbAttachmentsAdded => 'إضافة مرفقات';

  @override
  String get auditVerbAttachmentDeleted => 'حذف مرفق';

  @override
  String get auditVerbFileReplaced => 'استبدال الملف';

  @override
  String get auditVerbBrandingUpdated => 'تحديث الهوية';

  @override
  String get auditVerbLogoUpdated => 'تحديث الشعار';

  @override
  String get auditVerbRoleChanged => 'تغيير الأدوار';

  @override
  String get auditVerbPermissionsChanged => 'تغيير الصلاحيات';

  @override
  String get auditVerbContactVerificationRequested => 'طلب توثيق وسيلة تواصل';

  @override
  String get auditVerbContactVerified => 'توثيق وسيلة تواصل';

  @override
  String get auditVerbContactVerificationCancelled => 'إلغاء توثيق وسيلة تواصل';

  @override
  String get auditVerbContactChanged => 'تغيير وسيلة تواصل';

  @override
  String get auditVerbContactRemoved => 'إزالة وسيلة تواصل';

  @override
  String get auditFieldName => 'الاسم';

  @override
  String get auditFieldTitle => 'العنوان';

  @override
  String get auditFieldDescription => 'الوصف';

  @override
  String get auditFieldBody => 'النص';

  @override
  String get auditFieldStatus => 'الحالة';

  @override
  String get auditFieldPriority => 'الأولوية';

  @override
  String get auditFieldStartDate => 'تاريخ البداية';

  @override
  String get auditFieldEndDate => 'تاريخ النهاية';

  @override
  String get auditFieldAssignees => 'المسؤولون';

  @override
  String get auditFieldIsActive => 'نشط';

  @override
  String get auditFieldEmail => 'البريد الإلكتروني';

  @override
  String get auditFieldPhone => 'الهاتف';

  @override
  String get auditFieldPosition => 'المسمى الوظيفي';

  @override
  String get auditFieldAudience => 'المستلمون';

  @override
  String get auditFieldRoles => 'الأدوار';

  @override
  String get auditFieldPermissions => 'الصلاحيات';

  @override
  String get auditFieldParentRole => 'الدور الأب';

  @override
  String get auditFieldFileName => 'اسم الملف';

  @override
  String get auditFieldNote => 'ملاحظة';

  @override
  String get auditFieldRejectionReason => 'سبب الرفض';

  @override
  String get inviteMemberHintWhatsapp =>
      'سنرسل دعوة عبر واتساب ليُنشئ العضو حسابه وينضم إلى فريقك.';

  @override
  String get inviteRolesLabel => 'الأدوار (الصلاحيات)';

  @override
  String get inviteRolesHint =>
      'اختر الأدوار التي تحدد ما يستطيع الموظف فعله. يلزم دور واحد على الأقل.';

  @override
  String get inviteRolesRequired => 'اختر دوراً واحداً على الأقل.';

  @override
  String get inviteNoRoles =>
      'لا توجد أدوار. أنشئ دوراً أولاً من الأدوار والصلاحيات.';

  @override
  String get inviteDeliveryFailed => 'تعذّر تسليم رسالة واتساب.';

  @override
  String get phoneFieldHelper =>
      'اختر رمز الدولة، أو اكتب الرقم كاملاً بادئاً بـ +.';

  @override
  String get countrySearchHint => 'ابحث باسم الدولة أو الرمز';

  @override
  String get countryNoResults => 'لا توجد دول مطابقة';

  @override
  String get moreArchive => 'الأرشيف الإلكتروني';

  @override
  String get archiveTitle => 'الأرشيف الإلكتروني';

  @override
  String get archiveSubtitle => 'مستندات الشركة الرسمية وتواريخ انتهائها';

  @override
  String get archiveNewDocument => 'مستند جديد';

  @override
  String get archiveSearchHint => 'ابحث باسم المستند';

  @override
  String archiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مستند',
      many: '$count مستنداً',
      few: '$count مستندات',
      two: 'مستندان',
      one: 'مستند واحد',
    );
    return '$_temp0';
  }

  @override
  String get archiveEmpty => 'لا توجد مستندات في الأرشيف بعد';

  @override
  String get archiveNoResults => 'لا توجد مستندات مطابقة';

  @override
  String get archiveUncategorized => 'بدون تصنيف';

  @override
  String get archiveFilterTitle => 'تصفية وترتيب';

  @override
  String get archiveFilterStatus => 'الحالة';

  @override
  String get archiveFilterIssued => 'تاريخ الإصدار';

  @override
  String get archiveFilterExpiry => 'تاريخ الانتهاء';

  @override
  String get archiveSortBy => 'ترتيب حسب';

  @override
  String get archiveSortCreated => 'تاريخ الإضافة';

  @override
  String get archiveSortExpiry => 'تاريخ الانتهاء';

  @override
  String get archiveSortIssued => 'تاريخ الإصدار';

  @override
  String get archiveSortName => 'الاسم';

  @override
  String get archiveSortAsc => 'تصاعدي';

  @override
  String get archiveSortDesc => 'تنازلي';

  @override
  String get archiveStatusPermanent => 'دائم';

  @override
  String get archiveStatusValid => 'ساري';

  @override
  String get archiveStatusExpiringSoon => 'ينتهي قريباً';

  @override
  String get archiveStatusExpired => 'منتهٍ';

  @override
  String archiveExpiredAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'انتهى منذ $count يوم',
      many: 'انتهى منذ $count يوماً',
      few: 'انتهى منذ $count أيام',
      two: 'انتهى منذ يومين',
      one: 'انتهى منذ يوم واحد',
    );
    return '$_temp0';
  }

  @override
  String archiveNotifyDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يوم',
      many: '$count يوماً',
      few: '$count أيام',
      two: 'يومان',
      one: 'يوم واحد',
    );
    return '$_temp0';
  }

  @override
  String get archiveDetailsTitle => 'تفاصيل المستند';

  @override
  String get archiveOpenFile => 'فتح المستند';

  @override
  String get archiveDownload => 'تنزيل';

  @override
  String get archiveInfoTitle => 'معلومات المستند';

  @override
  String get archiveFieldName => 'العنوان';

  @override
  String get archiveFieldReference => 'الرقم المرجعي';

  @override
  String get archiveFieldCategory => 'التصنيف';

  @override
  String get archiveFieldAuthority => 'الجهة المصدرة';

  @override
  String get archiveFieldIssued => 'تاريخ الإصدار';

  @override
  String get archiveFieldExpires => 'تاريخ الانتهاء';

  @override
  String get archiveFieldStatus => 'الحالة';

  @override
  String get archiveFieldNotify => 'التنبيه قبل الانتهاء';

  @override
  String get archiveFieldUploadedBy => 'تم الرفع بواسطة';

  @override
  String get archiveFieldAdded => 'تاريخ الإضافة';

  @override
  String get archiveFieldFile => 'اسم الملف';

  @override
  String get archivePermanentValue => 'بدون انتهاء';

  @override
  String get archiveNotesTitle => 'ملاحظات';

  @override
  String get archiveDelete => 'نقل إلى المحذوفات';

  @override
  String get archiveDeleteTitle => 'نقل المستند إلى المحذوفات؟';

  @override
  String archiveDeleteBody(String name) {
    return 'سيُنقل المستند «$name» إلى المحذوفات ويمكنك استعادته خلال 30 يوماً.';
  }

  @override
  String get archiveDeleted => 'نُقل المستند إلى المحذوفات.';

  @override
  String get archiveFormNewTitle => 'إضافة مستند';

  @override
  String get archiveFormEditTitle => 'تعديل المستند';

  @override
  String get archivePreviewFallback => 'عنوان المستند';

  @override
  String get archiveStepBasics => 'المعلومات الأساسية';

  @override
  String get archiveStepFile => 'الملف';

  @override
  String get archiveStepDates => 'التواريخ والتنبيه';

  @override
  String get archiveStepNotes => 'ملاحظات';

  @override
  String get archiveNameLabel => 'العنوان';

  @override
  String get archiveNameHint => 'أدخل عنوان المستند';

  @override
  String get archiveNameRequired => 'العنوان مطلوب';

  @override
  String get archiveReferenceLabel => 'الرقم المرجعي (اختياري)';

  @override
  String get archiveReferenceHint => 'مثال: DOC-2026-001';

  @override
  String get archiveAuthorityLabel => 'الجهة المصدرة (اختياري)';

  @override
  String get archiveAuthorityHint => 'مثال: وزارة التجارة';

  @override
  String get archiveCategoryLabel => 'التصنيف';

  @override
  String get archiveNoCategory => 'بدون';

  @override
  String get archiveAddCategory => 'تصنيف جديد';

  @override
  String get archiveCategoryNameLabel => 'اسم التصنيف';

  @override
  String get archivePickFile => 'اضغط لاختيار ملف';

  @override
  String get archiveFileHint => 'PDF أو صور أو Word أو Excel (حتى 10 ميغابايت)';

  @override
  String get archiveFileRequired => 'اختر ملفاً للمستند';

  @override
  String get archiveReplaceFile => 'استبدال الملف';

  @override
  String get archiveKeepFile => 'اتركه كما هو للإبقاء على الملف الحالي.';

  @override
  String get archiveIssuedOn => 'تاريخ الإصدار';

  @override
  String get archiveExpiresOn => 'تاريخ الانتهاء';

  @override
  String get archivePermanentLabel => 'مستند دائم (بدون تاريخ انتهاء)';

  @override
  String get archiveExpiryRequired =>
      'اختر تاريخ الانتهاء أو اجعل المستند دائماً';

  @override
  String get archiveExpiryBeforeIssue => 'تاريخ الانتهاء قبل تاريخ الإصدار';

  @override
  String get archiveNotifyLabel => 'التنبيه قبل الانتهاء';

  @override
  String get archiveNotifyCustom => 'مخصص';

  @override
  String get archiveNotifyCustomLabel => 'عدد الأيام (من 1 إلى 365)';

  @override
  String get archiveNotifyInvalid => 'أدخل رقماً بين 1 و365';

  @override
  String get archiveNotesHint => 'أضف أي ملاحظات إضافية…';

  @override
  String get archiveSave => 'حفظ المستند';

  @override
  String get archiveAdded => 'أُضيف المستند إلى الأرشيف.';

  @override
  String get archiveUpdated => 'تم تحديث المستند.';

  @override
  String get archiveCategoriesTitle => 'التصنيفات';

  @override
  String get archiveCategoriesEmpty => 'لا توجد تصنيفات بعد. أضف أول تصنيف.';

  @override
  String get archiveCategoryAdd => 'إضافة';

  @override
  String get archiveCategoryDeleteTitle => 'حذف التصنيف؟';

  @override
  String archiveCategoryDeleteBody(String name) {
    return 'سيُحذف التصنيف «$name».';
  }

  @override
  String get archiveCategoryDeleteBlocked =>
      'لا يمكن حذف تصنيف يحتوي مستندات. انقلها إلى تصنيف آخر أولاً.';

  @override
  String get archiveTrashTitle => 'المحذوفات';

  @override
  String get archiveTrashSubtitle => 'تُحفظ المستندات المحذوفة 30 يوماً';

  @override
  String get archiveTrashEmpty => 'سلة المحذوفات فارغة';

  @override
  String get archiveRestore => 'استعادة';

  @override
  String get archiveRestored => 'تمت استعادة المستند.';

  @override
  String archivePurgeIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'يُحذف نهائياً بعد $count يوم',
      many: 'يُحذف نهائياً بعد $count يوماً',
      few: 'يُحذف نهائياً بعد $count أيام',
      two: 'يُحذف نهائياً بعد يومين',
      one: 'يُحذف نهائياً بعد يوم',
      zero: 'يُحذف نهائياً اليوم',
    );
    return '$_temp0';
  }

  @override
  String archiveDeletedOn(String date) {
    return 'حُذف في $date';
  }
}
