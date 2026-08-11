import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

abstract class PrefKeys {
  static const String ultimoControlloAttivita = 'ultimo_controllo_attivita';
  static const String nickname = 'user_nickname';
  static const String scelte = 'user_choices';
}

class PreferencesService {
  static Future<bool> set<T>(String key, T value) async {
    final prefs = await SharedPreferences.getInstance();

    if (value is String) {
      return await prefs.setString(key, value);
    } else if (value is int) {
      return await prefs.setInt(key, value);
    } else if (value is double) {
      return await prefs.setDouble(key, value);
    } else if (value is bool) {
      return await prefs.setBool(key, value);
    } else if (value is DateTime) {
      return await prefs.setString(key, value.toIso8601String());
    } else if {
      final jsonString = jsonEncode(value);
      return await prefs.setString(key, jsonString);
    } else {
      throw ArgumentError('Tipo non supportato da PreferencesService: ${value.runtimeType}');
    }
  }

  static Future<T?> get<T>(String key) async {
    final prefs = await SharedPreferences.getInstance();

    if (!prefs.containsKey(key)) return null;

    if (T == DateTime) {
      final isoString = prefs.getString(key);
      return isoString != null ? DateTime.tryParse(isoString) as T? : null;
    }

    if (_isMapType<T>()) {
      final jsonString = prefs.getString(key);
      if (jsonString == null) return null;
      try {
        final decoded = jsonDecode(jsonString);
        if (decoded is T) return decoded;
        if (decoded is Map) return decoded as T;
      } catch (_) {
        return null;
      }
    }

    final rawValue = prefs.get(key);
    if (rawValue is T) {
      return rawValue;
    }

    return null;
  }

  static bool _isMapType<T>() {
    return T == Map ||
      T == Map<String, dynamic> ||
      T == Map<String, String> ||
      T == Map<String, int>;
  }
  
  /// Rimuove una singola chiave
  static Future<bool> remove(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return await prefs.remove(key);
  }

  /// Verificata se una chiave esiste
  static Future<bool> containsKey(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(key);
  }

  /// Cancella tutte le preferenze memorizzate
  static Future<bool> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    return await prefs.clear();
  }
}
