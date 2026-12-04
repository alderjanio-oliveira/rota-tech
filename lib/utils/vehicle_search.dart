import 'package:app_tracking/utils/utils.dart';

abstract final class VehicleSearch {
  static const minimumCharacters = 2;
  static String query(String value) {
    final normalized = Utils.normalizeSearch(value);
    return normalized.runes.length >= minimumCharacters ? normalized : '';
  }

  static bool matches(String name, String value) {
    final term = query(value);
    return term.isEmpty || Utils.normalizeSearch(name).contains(term);
  }
}
