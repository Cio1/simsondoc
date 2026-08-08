import 'dart:convert';
import 'package:http/http.dart' as http;

class TorqueData {
  static List<Map<String, String>> list = [
    {"pos": "1", "part": "Mutter am Kettenritzel vorn", "torque": "35 Nm"},
    {"pos": "2", "part": "Mutter M10x1 am Polrad", "torque": "20 Nm"},
    {"pos": "3", "part": "Mutter M6 am Zylinderkopf", "torque": "7 Nm"},
  ];

  static Future<void> fetchOnlineData() async {
    final url = Uri.parse('https://githubusercontent.com');
    
    try {
      final response = await http.get(url).timeout(const Duration(seconds: 5));
      
      // NEU: Wir lassen uns den Server-Status im Terminal anzeigen!
      print("Internet-Verbindung aufgebaut! Status-Code: ${response.statusCode}");

      if (response.statusCode == 200) {
        final List<dynamic> decodedData = jsonDecode(response.body);
        
        list = decodedData.map((item) {
          return {
            "pos": item["pos"]?.toString() ?? "",
            "part": item["part"]?.toString() ?? "",
            "torque": item["torque"]?.toString() ?? "",
          };
        }).toList();
        print("Live-Drehmomente erfolgreich aus dem Internet geladen!");
      } else {
        // NEU: Zeigt uns, wenn GitHub die Datei nicht findet (z.B. Fehler 404)
        print("GitHub hat geantwortet, aber Datei nicht gefunden oder gesperrt.");
      }
    } catch (e) {
      print("Offline-Modus aktiv: Netzwerkfehler ($e)");
    }
  }
}
