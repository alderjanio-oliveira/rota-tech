import 'dart:convert';
import 'package:http/http.dart' as http;

class ReverseGeocodeService {
  Future<String?> getAddress(double lat, double lon) async {
    final url = Uri.parse(
      "https://nominatim.openstreetmap.org/reverse?lat=$lat&lon=$lon&format=json",
    );

    try {
      final response = await http.get(url, headers: {'User-Agent': 'RotaTec/1.0'}).timeout(const Duration(seconds: 8));
      if (response.statusCode != 200) return null;
      final data = json.decode(response.body);
      final name = data is Map ? data['display_name'] : null;
      return name is String ? simplifyAddress(name) : null;
    } catch (_) {
      return null;
    }
  }

  String simplifyAddress(String fullAddress) {
    final parts = fullAddress.split(',').map((e) => e.trim()).toList();

    // Queremos apenas 3 níveis:
    // Rua, Bairro, Cidade
    if (parts.length >= 3) {
      return "${parts[0]}, ${parts[1]}, ${parts[2]}";
    }

    // Se vier incompleto, retorna tudo mesmo
    return fullAddress;
  }
}
