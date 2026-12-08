const Map<String, String> ar = {
  // App
  'app_name': 'أجيال',
  'app_name_native': 'AJYAL',
  'app_tagline': 'إدارة المبادرات المجتمعية والمتطوعين',
  'app_tagline_long':
      'خطّط للمبادرات، ونسّق المتطوعين، وأعدّ مقترحات التمويل — في مكان واحد.',

  // Common actions
  'save': 'حفظ',
  'cancel': 'إلغاء',
  'delete': 'حذف',
  'edit': 'تعديل',
  'create': 'إنشاء',
  'confirm': 'تأكيد',
  'retry': 'إعادة المحاولة',
  'close': 'إغلاق',
  'back': 'رجوع',
  'search': 'بحث',
  'clear_filters': 'مسح عوامل التصفية',
  'loading': 'جارٍ التحميل…',
  'more': 'المزيد',
  'open_menu': 'فتح القائمة',

  // Feedback
  'success': 'تم بنجاح',
  'error': 'خطأ',
  'info': 'تنبيه',
  'saved_successfully': 'تم الحفظ بنجاح',
  'deleted_successfully': 'تم الحذف بنجاح',

  // Errors
  'something_went_wrong': 'حدث خطأ ما. يرجى المحاولة مرة أخرى.',
  'server_waking_up': 'يستغرق الخادم وقتًا أطول من المعتاد للاستجابة، وقد يكون قيد التشغيل. يرجى المحاولة بعد قليل.',
  'error_no_connection': 'تعذّر الوصول إلى الخادم. تحقّق من اتصالك بالإنترنت.',
  'request_cancelled': 'تم إلغاء الطلب.',
  'error_unauthorized': 'جلستك غير صالحة. يرجى تسجيل الدخول.',
  'error_forbidden': 'ليست لديك صلاحية للقيام بهذا الإجراء.',
  'error_not_found': 'العنصر المطلوب غير موجود.',
  'error_conflict': 'يتعارض هذا الإجراء مع بيانات موجودة.',
  'error_server': 'واجه الخادم مشكلة. يرجى المحاولة لاحقًا.',
  'error_unexpected_response': 'أعاد الخادم استجابة غير متوقعة.',
  'session_expired': 'انتهت صلاحية جلستك. يرجى تسجيل الدخول مرة أخرى.',

  // Validation
  'validation_required': 'هذا الحقل مطلوب',
  'validation_email': 'أدخل بريدًا إلكترونيًا صحيحًا',
  'validation_phone': 'أدخل رقم جوال صحيحًا (مثال: 0599123456)',
  'validation_password_length': 'يجب ألا تقل كلمة المرور عن @min أحرف',
  'validation_min_length': 'يجب ألا يقل عن @min أحرف',
  'validation_passwords_match': 'كلمتا المرور غير متطابقتين',
  'validation_positive_number': 'أدخل رقمًا أكبر من صفر',
  'validation_non_negative_number': 'أدخل صفرًا أو رقمًا موجبًا',

  // Roles
  'role_admin': 'مدير النظام',
  'role_coordinator': 'منسّق',
  'role_volunteer': 'متطوع',

  // Navigation sections
  'section_main': 'نظرة عامة',
  'section_operations': 'العمليات',
  'section_planning': 'التخطيط',
  'section_administration': 'الإدارة',
  'section_account': 'الحساب',

  // Modules
  'dashboard': 'لوحة التحكم',
  'initiatives': 'المبادرات',
  'volunteers': 'المتطوعون',
  'assignments': 'التكليفات',
  'my_assignments': 'تكليفاتي',
  'events': 'الأنشطة الميدانية',
  'proposals': 'المقترحات',
  'partners': 'الشركاء',
  'organizations': 'المؤسسات',
  'notifications': 'الإشعارات',
  'users': 'المستخدمون',
  'activity_logs': 'سجل النشاطات',
  'profile': 'الملف الشخصي',
  'settings': 'الإعدادات',

  // Sub-pages
  'initiative_details': 'تفاصيل المبادرة',
  'initiative_form': 'مبادرة',
  'volunteer_details': 'تفاصيل المتطوع',
  'volunteer_form': 'متطوع',
  'volunteer_import': 'استيراد المتطوعين (CSV)',
  'import_jobs': 'سجل الاستيراد',
  'bulk_assign': 'تكليف جماعي',
  'event_details': 'تفاصيل النشاط',
  'event_form': 'نشاط ميداني',
  'proposal_details': 'تفاصيل المقترح',
  'proposal_form': 'مولّد المقترحات',

  // Auth
  'welcome_back': 'مرحبًا بعودتك',
  'login_subtitle': 'سجّل الدخول للمتابعة إلى مساحة عملك.',
  'email': 'البريد الإلكتروني',
  'password': 'كلمة المرور',
  'show_password': 'إظهار كلمة المرور',
  'hide_password': 'إخفاء كلمة المرور',
  'sign_in': 'تسجيل الدخول',
  'sign_out': 'تسجيل الخروج',
  'no_account': 'متطوع جديد؟',
  'create_account': 'إنشاء حساب',
  'register_title': 'انضم كمتطوع',
  'register_subtitle': 'أنشئ حسابك لتصفّح المبادرات ومتابعة تكليفاتك.',
  'full_name': 'الاسم الكامل',
  'phone': 'رقم الجوال',
  'phone_hint': '0599123456',
  'confirm_password': 'تأكيد كلمة المرور',
  'have_account': 'لديك حساب بالفعل؟',
  'registered_sign_in': 'تم إنشاء الحساب. يمكنك تسجيل الدخول الآن.',
  'signed_in_as': 'مسجّل الدخول باسم',

  // Splash / session restore
  'restoring_session': 'جارٍ استعادة جلستك…',
  'offline_title': 'تعذّر الوصول إلى الخادم',
  'offline_message':
      'لم نتمكن من التحقق من جلستك. تحقّق من اتصالك وحاول مجددًا.',
  'sign_in_again': 'تسجيل الدخول من جديد',

  // Shell
  'toggle_theme': 'التبديل بين الوضع الفاتح والداكن',
  'switch_language': 'English',
  'switch_language_tooltip': 'تغيير اللغة',
  'account_menu': 'قائمة الحساب',

  // Settings
  'appearance': 'المظهر',
  'theme': 'السمة',
  'theme_light': 'فاتح',
  'theme_dark': 'داكن',
  'theme_system': 'حسب النظام',
  'language': 'اللغة',
  'language_ar': 'العربية',
  'language_en': 'English',
  'notification_prefs': 'تفضيلات الإشعارات',
  'notif_email': 'إشعارات البريد الإلكتروني',
  'notif_email_desc': 'استلم التحديثات المهمة عبر البريد الإلكتروني.',
  'notif_in_app': 'الإشعارات داخل التطبيق',
  'notif_in_app_desc': 'عرض الإشعارات داخل أجيال.',
  'notif_assignment_alerts': 'تنبيهات التكليف',
  'notif_assignment_alerts_desc': 'أعلِمني عند تكليفي بمبادرة.',
  'notif_weekly_summary': 'الملخص الأسبوعي',
  'notif_weekly_summary_desc': 'موجز قصير لنشاطات الأسبوع.',
  'reset_preferences': 'استعادة الإعدادات الافتراضية',
  'reset_preferences_confirm':
      'ستعود السمة واللغة وتفضيلات الإشعارات إلى قيمها الافتراضية.',
  'preferences_reset': 'تمت استعادة الإعدادات الافتراضية',
  'settings_sync_hint': 'تُحفظ تفضيلاتك في حسابك وترافقك على جميع أجهزتك.',

  // States
  'empty_title': 'لا يوجد شيء هنا بعد',
  'empty_message': 'لا توجد عناصر لعرضها.',
  'no_results_title': 'لا توجد نتائج',
  'no_results_message': 'جرّب بحثًا مختلفًا أو امسح عوامل التصفية.',
  'error_title': 'تعذّر تحميل البيانات',

  // Dialogs
  'confirm_delete_title': 'حذف هذا العنصر؟',
  'confirm_delete_message': 'لا يمكن التراجع عن هذا الإجراء.',

  // Pagination
  'page_of': 'صفحة @page من @total',
  'previous_page': 'الصفحة السابقة',
  'next_page': 'الصفحة التالية',
  'total_items': '@count عنصر',

  // Module roadmap (screens not built yet)
  'module_pending_title': 'هذه الشاشة هي التالية في خطة العمل',
  'module_pending_message': 'التنقل والصلاحيات والوصول إلى البيانات لهذه الوحدة جاهزة. الشاشة نفسها مجدولة في @phase.',
  'phase_week2': 'الأسبوع الثاني (شاشات العمليات الأساسية)',
  'phase_week3': 'الأسبوع الثالث (الشاشات المتقدمة)',
  'phase_week4': 'الأسبوع الرابع (الملف الشخصي والتحسينات)',
  'welcome_user': 'مرحبًا، @name',

  // Statuses (backend enum values, lower-cased)
  'status_draft': 'مسودة',
  'status_active': 'نشطة',
  'status_completed': 'مكتملة',
  'status_cancelled': 'ملغاة',
  'status_assigned': 'مُكلَّف',
  'status_confirmed': 'مؤكَّد',
  'status_submitted': 'مُرسَل',
  'status_approved': 'مقبول',
  'status_rejected': 'مرفوض',
  'status_eligible': 'مؤهَّل',
  'status_needs_review': 'بحاجة إلى مراجعة',
  'status_not_eligible': 'غير مؤهَّل',

  // Not found
  'page_not_found': 'الصفحة غير موجودة',
  'page_not_found_message': 'الصفحة التي تبحث عنها غير موجودة أو تم نقلها.',
  'go_home': 'العودة إلى الرئيسية',
};
