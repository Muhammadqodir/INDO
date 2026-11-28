import '../../../core/l10n/l10n.dart';
import '../domain/app_user.dart';

extension RoleLabel on UserRole {
  String label(AppLocalizations l10n) => switch (this) {
    UserRole.admin => l10n.roleAdmin,
    UserRole.foreman => l10n.roleForeman,
  };
}
