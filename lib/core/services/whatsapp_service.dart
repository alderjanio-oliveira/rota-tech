import 'package:url_launcher/url_launcher.dart';

class WhatsAppService {
  final Future<bool> Function(Uri) _launch;
  WhatsAppService({Future<bool> Function(Uri)? launch})
    : _launch = launch ?? ((uri) => launchUrl(uri, mode: LaunchMode.externalApplication));
  static String? phoneNumber(String value) {
    final raw = value.trim();
    var digits = raw.replaceAll(RegExp(r'\D'), '');
    if (raw.startsWith('00')) digits = digits.substring(2);
    if (digits.length < 8 || digits.length > 15) return null;
    if (!raw.startsWith('+') && !raw.startsWith('00') && (digits.length == 10 || digits.length == 11)) digits = '55$digits';
    return digits;
  }

  static Uri? messageUri({required String phone, required String message}) {
    final number = phoneNumber(phone);
    if (number == null) return null;
    return Uri.https('wa.me', '/$number', {'text': message});
  }

  Future<bool> openShare({required String message}) => _launch(Uri.https('wa.me', '/', {'text': message}));

  Future<bool> openMessage({required String phone, required String message}) async {
    final uri = messageUri(phone: phone, message: message);
    return uri != null && await _launch(uri);
  }
}
