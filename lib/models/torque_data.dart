import 'dart:convert';
import 'package:http/http.dart' as http;

class TorqueData {
  // Das ist die Basis-Liste, falls das Internet mal weg ist (Offline-Backup)
  static List<Map<String, String>> list = [
    {"pos": "1", "part": "Mutter am Kettenritzel vorn", "torque": "35 Nm"},
    {"pos": "2", "part": "Mutter M10x1 am Polrad", "torque": "20 Nm"},
    {"pos": "3", "part": "Mutter M6 am Zylinderkopf", "torque": "7 Nm"},
  ];

  // NEU: Diese Funktion lädt die Drehmomente live aus dem Internet
  static Future<void> fetchOnlineData() async {
    // Hier nutzen wir eine Test-JSON-Datei. Später kannst du hier deine eigene GitHub-URL einfügen!
    final url = Uri.parse('https://githubusercontent.com');
    
    try {
      final response = await http.get(url).timeout(const Duration(seconds: 5));
      
      if (response.statusCode == 200) {
        final List<dynamic> decodedData = jsonDecode(response.body);
        
        // Wenn Daten da sind, überschreiben wir die Offline-Liste mit den frischen Internet-Daten
        list = decodedData.map((item) {
          return {
            "pos": item["pos"]?.toString() ?? "",
            "part": item["part"]?.toString() ?? "",
            "torque": item["torque"]?.toString() ?? "",
          };
        }).toList();
        print("Live-Drehmomente erfolgreich aus dem Internet geladen!");
      }
    } catch (e) {
      // Falls kein Internet da ist oder GitHub down ist, läuft die App einfach stabil mit den Offline-Werten weiter
      print("Offline-Modus aktiv: Daten konnten nicht geladen werden ($e)");
    }
  }
}
