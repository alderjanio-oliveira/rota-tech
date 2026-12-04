import 'package:flutter/material.dart';

class Utils {
  choiceColorStatus(bool? status) {
    if (status == null) return Colors.grey;
    return status ? Colors.green : Colors.red;
  }

  /// Minúsculas e sem '-', para buscas que ignoram esse separador
  /// (ex.: "TSM-2I44" casa com "2i44" ou "tsm2i44").
  static String normalizeSearch(String value) {
    var normalized = value.trim().toLowerCase();
    const accents = {
      'á': 'a',
      'à': 'a',
      'â': 'a',
      'ã': 'a',
      'ä': 'a',
      'é': 'e',
      'è': 'e',
      'ê': 'e',
      'ë': 'e',
      'í': 'i',
      'ì': 'i',
      'î': 'i',
      'ï': 'i',
      'ó': 'o',
      'ò': 'o',
      'ô': 'o',
      'õ': 'o',
      'ö': 'o',
      'ú': 'u',
      'ù': 'u',
      'û': 'u',
      'ü': 'u',
      'ç': 'c',
      'ñ': 'n',
    };
    for (final entry in accents.entries) {
      normalized = normalized.replaceAll(entry.key, entry.value);
    }
    return normalized.replaceAll('-', '').replaceAll(RegExp(r'\s+'), ' ');
  }
}
