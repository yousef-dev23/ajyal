import '../../../core/models/user_role.dart';
import '../../auth/models/user.dart';
import 'initiative.dart';

/// Which initiative actions the UI offers to the signed-in user.
///
/// UX only: the backend enforces permissions and answers 403 otherwise.
/// Rules follow the agreed role matrix and stay conservative where it is
/// silent (see the backend questions document):
/// - create: admin, coordinator;
/// - edit: admin; a coordinator only for initiatives they coordinate;
/// - delete: admin;
/// - volunteers: read-only, active initiatives only.
abstract final class InitiativePermissions {
  static bool canCreate(User? user) => user != null && user.role.isStaff;

  static bool canEdit(User? user, Initiative initiative) {
    if (user == null) return false;
    return switch (user.role) {
      UserRole.admin => true,
      UserRole.coordinator =>
        initiative.coordinatorId != null && initiative.coordinatorId == user.id,
      UserRole.volunteer => false,
    };
  }

  static bool canDelete(User? user) => user?.role == UserRole.admin;

  /// Volunteers only see active initiatives (the server filters the list).
  static bool canFilterByStatus(User? user) => user?.role.isStaff ?? false;
}
