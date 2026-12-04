import 'package:app_tracking/core/i18n/app_copy.dart';
import 'package:app_tracking/data/command_dispatch_exception.dart';

String commandFailureCopy(CommandDispatchException? failure) {
  final copy = AppCopy.current;
  if (failure == null) return copy.commandNotConfirmed;
  return switch (failure.reason) {
    CommandFailure.sessionExpired => copy.commandSessionExpired,
    CommandFailure.forbidden => copy.commandForbidden,
    CommandFailure.conflict => copy.commandConflict,
    CommandFailure.timeout => copy.commandTimeout,
    CommandFailure.network => copy.commandNetwork,
    CommandFailure.rejected => '${copy.commandRejected}${failure.statusCode == null ? '' : ' (HTTP ${failure.statusCode})'}',
  };
}
