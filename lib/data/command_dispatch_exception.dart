enum CommandFailure { rejected, sessionExpired, forbidden, conflict, timeout, network }

class CommandDispatchException implements Exception {
  final CommandFailure reason;
  final int? statusCode;
  const CommandDispatchException(this.reason, {this.statusCode});
  @override
  String toString() => 'CommandDispatchException(${reason.name}, HTTP $statusCode)';
}
