abstract final class CommandConfig {
  /// A timeout means unconfirmed, never physical failure or an automatic retry.
  static const confirmationWindow = Duration(seconds: 60);
}
