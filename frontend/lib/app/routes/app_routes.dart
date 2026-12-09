/// Every route name in the app. Navigate with `Get.toNamed(Routes.x)`.
abstract final class Routes {
  // Public
  static const splash = '/';
  static const login = '/login';
  static const register = '/register';

  // Dashboard
  static const dashboard = '/dashboard';

  // Initiatives
  static const initiatives = '/initiatives';
  static const initiativeDetails = '/initiatives/details';
  static const initiativeForm = '/initiatives/form';

  /// Ids travel in the query string (`?id=`) rather than as navigation
  /// arguments, so a refreshed or shared web URL reopens the same record.
  static String initiativeDetailsFor(String id) =>
      '$initiativeDetails?id=${Uri.encodeQueryComponent(id)}';
  static String initiativeEditFor(String id) =>
      '$initiativeForm?id=${Uri.encodeQueryComponent(id)}';

  // Volunteers
  static const volunteers = '/volunteers';
  static const volunteerDetails = '/volunteers/details';
  static const volunteerForm = '/volunteers/form';
  static const volunteerImport = '/volunteers/import';
  static const importJobs = '/import-jobs';

  // Assignments
  static const assignments = '/assignments';
  static const assignmentsBulk = '/assignments/bulk';
  static const myAssignments = '/assignments/me';

  // Events
  static const events = '/events';
  static const eventDetails = '/events/details';
  static const eventForm = '/events/form';

  // Proposals
  static const proposals = '/proposals';
  static const proposalDetails = '/proposals/details';
  static const proposalForm = '/proposals/form';

  // Partners & organizations
  static const partners = '/partners';
  static const organizations = '/organizations';

  // Notifications
  static const notifications = '/notifications';

  // Administration
  static const users = '/users';
  static const activityLogs = '/activity-logs';

  // Account
  static const profile = '/profile';
  static const settings = '/settings';
}
