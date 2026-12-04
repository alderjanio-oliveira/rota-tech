/// Safe diagnostics: never include a response body, cookie, or client details.
enum ClientDevicesFailure { request, invalidResponse, timeout }

class ClientDevicesException implements Exception {
  final ClientDevicesFailure reason;
  final int? statusCode;
  const ClientDevicesException(this.reason, {this.statusCode});
  @override
  String toString() => 'ClientDevicesException(${reason.name}, HTTP $statusCode)';
}
