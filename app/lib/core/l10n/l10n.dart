import 'package:flutter/widgets.dart';

import '../../l10n/generated/app_localizations.dart';
import '../network/api_exception.dart';

export '../../l10n/generated/app_localizations.dart';

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

extension ApiErrorText on AppLocalizations {
  /// Human message for any error thrown by a repository.
  String errorText(Object error) => switch (error) {
    NetworkException() => networkError,
    ForbiddenException(:final message) => message ?? forbiddenError,
    ApiException(:final message) when message != null && message.isNotEmpty =>
      message,
    _ => unknownError,
  };
}
