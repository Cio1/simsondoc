import 'dart:convert';
import 'dart:io';
import 'package:simsondoc/models/vehicle.dart';

class StorageService {
  static const String _fileName = 'saved_vehicles.json';
  static const String _statsFileName = 'diagnose_stats.json'; // NEU: Datei für die Lern-Statistik

  // Fahrzeuge speichern
  static Future<void> saveVehicles(List<Vehicle> vehicles) async {
    try {
      final file = File(_fileName);
      final jsonList = vehicles.map((v) => v.toJson()).toList();
      await file.writeAsString(jsonEncode(jsonList));
    } catch (e) {
      print("Fehler beim Speichern der Fahrzeuge: $e");
    }
  }

  // Fahrzeuge laden
  static Future<List<Vehicle>> loadVehicles() async {
    try {
      final file = File(_fileName);
      if (await file.exists()) {
        final String contents = await file.readAsString();
        final List<dynamic> jsonList = jsonDecode(contents);
        return jsonList.map((item) => Vehicle.fromJson(item)).toList();
      }
    } catch (e) {
      print("Fehler beim Laden der Fahrzeuge: $e");
    }
    return [];
  }

  // NEU: Speichert, welcher Bereich wie oft defekt war
  static Future<void> saveDefectClick(String defectArea) async {
    try {
      final stats = await loadStats();
      stats[defectArea] = (stats[defectArea] ?? 0) + 1; // Zähler um 1 erhöhen
      final file = File(_statsFileName);
      await file.writeAsString(jsonEncode(stats));
    } catch (e) {
      print("Fehler beim Speichern der Statistik: $e");
    }
  }

  // NEU: Lädt die gelernten Häufigkeiten aus der Festplatte
  static Future<Map<String, int>> loadStats() async {
    try {
      final file = File(_statsFileName);
      if (await file.exists()) {
        final String contents = await file.readAsString();
        final Map<String, dynamic> decoded = jsonDecode(contents);
        return decoded.map((key, value) => MapEntry(key, value as int));
      }
    } catch (e) {
      print("Fehler beim Laden der Statistik: $e");
    }
    // Standardwerte, wenn die App noch neu ist
    return {'zuendung': 0, 'vergaser': 0, 'elektrik': 0, 'sprit': 0};
  }
}
