const Map<String, String> en = {
  // App
  'app_name': 'AJYAL',
  'app_name_native': 'أجيال',
  'app_tagline': 'Community initiatives & volunteer management',
  'app_tagline_long': 'Plan initiatives, coordinate volunteers and build funding proposals — in one place.',

  // Common actions
  'save': 'Save',
  'cancel': 'Cancel',
  'delete': 'Delete',
  'edit': 'Edit',
  'create': 'Create',
  'confirm': 'Confirm',
  'retry': 'Try again',
  'close': 'Close',
  'back': 'Back',
  'search': 'Search',
  'clear_filters': 'Clear filters',
  'loading': 'Loading…',
  'more': 'More',
  'open_menu': 'Open menu',

  // Feedback
  'success': 'Success',
  'error': 'Error',
  'info': 'Notice',
  'saved_successfully': 'Saved successfully',
  'deleted_successfully': 'Deleted successfully',

  // Errors
  'something_went_wrong': 'Something went wrong. Please try again.',
  'server_waking_up': 'The server is taking longer than usual to respond. It may be starting up — please try again in a moment.',
  'error_no_connection':
      'Cannot reach the server. Check your internet connection.',
  'request_cancelled': 'The request was cancelled.',
  'error_unauthorized': 'Your session is not valid. Please sign in.',
  'error_forbidden': 'You do not have permission to do this.',
  'error_not_found': 'The requested item was not found.',
  'error_conflict': 'This action conflicts with existing data.',
  'error_server': 'The server ran into a problem. Please try again later.',
  'error_unexpected_response': 'The server returned an unexpected response.',
  'session_expired': 'Your session has expired. Please sign in again.',

  // Validation
  'validation_required': 'This field is required',
  'validation_email': 'Enter a valid email address',
  'validation_phone': 'Enter a valid mobile number (e.g. 0599123456)',
  'validation_password_length': 'Password must be at least @min characters',
  'validation_min_length': 'Must be at least @min characters',
  'validation_passwords_match': 'Passwords do not match',
  'validation_positive_number': 'Enter a number greater than zero',
  'validation_non_negative_number': 'Enter zero or a positive number',

  // Roles
  'role_admin': 'Administrator',
  'role_coordinator': 'Coordinator',
  'role_volunteer': 'Volunteer',

  // Navigation sections
  'section_main': 'Overview',
  'section_operations': 'Operations',
  'section_planning': 'Planning',
  'section_administration': 'Administration',
  'section_account': 'Account',

  // Modules
  'dashboard': 'Dashboard',
  'initiatives': 'Initiatives',
  'volunteers': 'Volunteers',
  'assignments': 'Assignments',
  'my_assignments': 'My assignments',
  'events': 'Events & field days',
  'proposals': 'Proposals',
  'partners': 'Partners',
  'organizations': 'Organizations',
  'notifications': 'Notifications',
  'users': 'Users',
  'activity_logs': 'Activity logs',
  'profile': 'Profile',
  'settings': 'Settings',

  // Sub-pages
  'initiative_details': 'Initiative details',
  'initiative_form': 'Initiative',
  'volunteer_details': 'Volunteer details',
  'volunteer_form': 'Volunteer',
  'volunteer_import': 'Import volunteers (CSV)',
  'import_jobs': 'Import history',
  'bulk_assign': 'Bulk assign',
  'event_details': 'Event details',
  'event_form': 'Event',
  'proposal_details': 'Proposal details',
  'proposal_form': 'Proposal generator',

  // Auth
  'welcome_back': 'Welcome back',
  'login_subtitle': 'Sign in to continue to your workspace.',
  'email': 'Email',
  'password': 'Password',
  'show_password': 'Show password',
  'hide_password': 'Hide password',
  'sign_in': 'Sign in',
  'sign_out': 'Sign out',
  'no_account': 'New volunteer?',
  'create_account': 'Create an account',
  'register_title': 'Join as a volunteer',
  'register_subtitle':
      'Create your account to browse initiatives and follow your assignments.',
  'full_name': 'Full name',
  'phone': 'Mobile number',
  'phone_hint': '0599123456',
  'confirm_password': 'Confirm password',
  'have_account': 'Already have an account?',
  'registered_sign_in': 'Account created. You can sign in now.',
  'signed_in_as': 'Signed in as',

  // Splash / session restore
  'restoring_session': 'Restoring your session…',
  'offline_title': 'Cannot reach the server',
  'offline_message':
      'We could not verify your session. Check your connection and try again.',
  'sign_in_again': 'Sign in again',

  // Shell
  'toggle_theme': 'Toggle light/dark theme',
  'switch_language': 'العربية',
  'switch_language_tooltip': 'Switch language',
  'account_menu': 'Account menu',

  // Settings
  'appearance': 'Appearance',
  'theme': 'Theme',
  'theme_light': 'Light',
  'theme_dark': 'Dark',
  'theme_system': 'System',
  'language': 'Language',
  'language_ar': 'العربية',
  'language_en': 'English',
  'notification_prefs': 'Notification preferences',
  'notif_email': 'Email notifications',
  'notif_email_desc': 'Receive important updates by email.',
  'notif_in_app': 'In-app notifications',
  'notif_in_app_desc': 'Show notifications inside AJYAL.',
  'notif_assignment_alerts': 'Assignment alerts',
  'notif_assignment_alerts_desc':
      'Tell me when I am assigned to an initiative.',
  'notif_weekly_summary': 'Weekly summary',
  'notif_weekly_summary_desc': 'A short digest of the week’s activity.',
  'reset_preferences': 'Reset to defaults',
  'reset_preferences_confirm': 'Your theme, language and notification preferences will return to their defaults.',
  'preferences_reset': 'Preferences reset to defaults',
  'settings_sync_hint': 'Your preferences are saved to your account and follow you on every device.',

  // States
  'empty_title': 'Nothing here yet',
  'empty_message': 'There are no items to show.',
  'no_results_title': 'No results',
  'no_results_message': 'Try a different search or clear the filters.',
  'error_title': 'Could not load data',

  // Dialogs
  'confirm_delete_title': 'Delete this item?',
  'confirm_delete_message': 'This action cannot be undone.',

  // Pagination
  'page_of': 'Page @page of @total',
  'previous_page': 'Previous page',
  'next_page': 'Next page',
  'total_items': '@count items',

  // Module roadmap (screens not built yet)
  'module_pending_title': 'This screen is next on the roadmap',
  'module_pending_message': 'Navigation, permissions and data access for this module are in place. The screen itself is scheduled for @phase.',
  'phase_week2': 'week 2 (core CRUD screens)',
  'phase_week3': 'week 3 (advanced screens)',
  'phase_week4': 'week 4 (profile & polish)',
  'welcome_user': 'Welcome, @name',

  // Statuses (backend enum values, lower-cased)
  'status_draft': 'Draft',
  'status_active': 'Active',
  'status_completed': 'Completed',
  'status_cancelled': 'Cancelled',
  'status_assigned': 'Assigned',
  'status_confirmed': 'Confirmed',
  'status_submitted': 'Submitted',
  'status_approved': 'Approved',
  'status_rejected': 'Rejected',
  'status_eligible': 'Eligible',
  'status_needs_review': 'Needs review',
  'status_not_eligible': 'Not eligible',

  // Not found
  'page_not_found': 'Page not found',
  'page_not_found_message':
      'The page you are looking for does not exist or has moved.',
  'go_home': 'Go to home',
  // Shared list controls
  'refresh': 'Refresh',
  'clear_search': 'Clear search',
  'filters': 'Filters',
  'filter_all': 'All',
  'reset_filters': 'Reset filters',
  'remove_filter': 'Remove filter',
  'done': 'Done',
  'sort_by_value': 'Sort: @value',
  'sort_ascending': 'Ascending — tap for descending',
  'sort_descending': 'Descending — tap for ascending',
  'showing_range': 'Showing @first–@last of @total',
  'per_page': 'Per page',
  'clear_date': 'Clear date',

  // Shared form messages
  'validation_max_length': 'Must be at most @max characters',
  'validation_max_number': 'Must not be more than @max',
  'validation_end_before_start': 'End date cannot be before the start date',
  'form_has_errors': 'Please correct the highlighted fields.',
  'required_fields_hint': 'Fields marked * are required.',
  'discard_changes_title': 'Discard changes?',
  'discard_changes_message': 'Your unsaved changes will be lost.',
  'discard': 'Discard',
  'save_changes': 'Save changes',

  // Initiative categories (backend enum values, lower-cased)
  'category_food': 'Food',
  'category_health': 'Health',
  'category_education': 'Education',
  'category_shelter': 'Shelter',
  'category_water': 'Water',
  'category_psychosocial': 'Psychosocial support',
  'category_other': 'Other',

  // Initiatives — list
  'initiatives_intro':
      'Plan, track and follow community initiatives across Gaza.',
  'initiatives_search_hint': 'Search by title, description or location',
  'initiatives_total_zero': 'No initiatives',
  'initiatives_total_one': '1 initiative',
  'initiatives_total_other': '@count initiatives',
  'initiative_status': 'Status',
  'initiative_category': 'Category',
  'initiative_organization': 'Organization',
  'sort_newest': 'Newest',
  'sort_start_date': 'Start date',
  'sort_title': 'Title',
  'new_initiative': 'New initiative',
  'initiatives_empty_title': 'No initiatives yet',
  'initiatives_empty_staff': 'Create the first initiative to start planning activities and volunteers.',
  'initiatives_empty_volunteer':
      'There are no active initiatives right now. Check back soon.',
  'starts_on': 'Starts @date',
  'date_range': '@start – @end',
  'beneficiaries_count_one': '1 beneficiary',
  'beneficiaries_count_other': '@count beneficiaries',
  'volunteers_count_zero': 'No volunteers yet',
  'volunteers_count_one': '1 volunteer',
  'volunteers_count_other': '@count volunteers',

  // Initiatives — details
  'about_initiative': 'About this initiative',
  'schedule_and_location': 'Schedule & location',
  'scope_and_participation': 'Scope & participation',
  'ownership_and_record': 'Ownership & record',
  'start_date': 'Start date',
  'end_date': 'End date',
  'not_set': 'Not set',
  'not_available': 'Not available',
  'duration': 'Duration',
  'days_count_one': '1 day',
  'days_count_other': '@count days',
  'location': 'Location',
  'target_beneficiaries': 'Target beneficiaries',
  'budget': 'Budget',
  'events_count_label': 'Field events',
  'assigned_volunteers': 'Assigned volunteers',
  'coordinator': 'Coordinator',
  'created_on': 'Created',
  'updated_on': 'Last updated',
  'edit_initiative': 'Edit initiative',
  'delete_initiative_title': 'Delete this initiative?',
  'delete_initiative_message':
      '“@title” and its related records will be permanently removed.',
  'initiative_deleted': 'Initiative deleted',
  'initiative_not_found_title': 'Initiative not found',
  'initiative_not_found_message':
      'It may have been removed, or you may not have access to it.',
  'back_to_initiatives': 'Back to initiatives',

  // Initiatives — form
  'new_initiative_intro': 'Describe the initiative, where and when it takes place, and who it serves.',
  'edit_initiative_intro': 'Update the initiative details below.',
  'section_basic_info': 'Basic information',
  'section_where_when': 'Organization, place & time',
  'section_scope': 'Scope & budget',
  'initiative_title': 'Title',
  'initiative_description': 'Description',
  'initiative_description_hint':
      'What problem does it address, and what will volunteers do?',
  'status_create_hint':
      'Keep it as a draft until it is ready to be shown to volunteers.',
  'location_hint': 'e.g. Khan Younis – Al-Mawasi',
  'end_date_hint': 'Optional. Leave empty if ongoing.',
  'budget_usd': 'Budget (USD)',
  'create_initiative': 'Create initiative',
  'initiative_created': 'Initiative created',
  'initiative_updated': 'Initiative updated',
};
