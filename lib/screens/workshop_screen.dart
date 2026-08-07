import 'package:flutter/material.dart';
import 'package:simsondoc/models/vehicle.dart';

class WorkshopScreen extends StatefulWidget {
  final Vehicle vehicle;

  const WorkshopScreen({super.key, required this.vehicle});

  @override
  State<WorkshopScreen> createState() => _WorkshopScreenState();
}

class _WorkshopScreenState extends State<WorkshopScreen> {
  late TextEditingController _notesController;
  late TextEditingController _currentKmController;
  late TextEditingController _lastServiceKmController;
  
  late bool _oilChecked;
  late bool _sparkChecked;
  late bool _chainChecked;
  late bool _carbChecked;

  @override
  void initState() {
    super.initState();
    _notesController = TextEditingController(text: widget.vehicle.notes);
    _currentKmController = TextEditingController(text: "${widget.vehicle.currentKm}");
    _lastServiceKmController = TextEditingController(text: "${widget.vehicle.lastServiceKm}");
    
    _oilChecked = widget.vehicle.oilChecked;
    _sparkChecked = widget.vehicle.sparkChecked;
    _chainChecked = widget.vehicle.chainChecked;
    _carbChecked = widget.vehicle.carbChecked;
  }

  @override
  void dispose() {
    _notesController.dispose();
    _currentKmController.dispose();
    _lastServiceKmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("🛠️ Werkstatt: ${widget.vehicle.name}"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Technische Daten Karte
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Technische Daten",
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const Divider(height: 20),
                    _buildDataRow("Modell:", widget.vehicle.model),
                    _buildDataRow("Baujahr:", "${widget.vehicle.year}"),
                    _buildDataRow("Zündung:", widget.vehicle.ignition),
                    _buildDataRow("Vergaser:", widget.vehicle.carburetor),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // 2. Tacho & Service Karte
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Tachostand & Service-Intervall",
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const Divider(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _currentKmController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: "Aktueller Tacho (km)",
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: TextField(
                            controller: _lastServiceKmController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: "Letzter Service bei (km)",
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextButton.icon(
                      onPressed: () {
                        setState(() {
                          _lastServiceKmController.text = _currentKmController.text;
                        });
                      },
                      icon: const Icon(Icons.build_circle),
                      label: const Text("Service JETZT durchgeführt (Tacho übernehmen)"),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // 3. Wartungs-Checkliste Karte
            const Text(
              "Wartungs-Checkliste",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Card(
              elevation: 4,
              child: Column(
                children: [
                  CheckboxListTile(
                    title: const Text("⚙️ Getriebeöl wechseln"),
                    subtitle: const Text("400ml ADDINOL GL80W • Intervall: Alle 10.000 km oder 1x im Jahr"),
                    value: _oilChecked,
                    onChanged: (bool? value) {
                      setState(() => _oilChecked = value ?? false);
                    },
                  ),
                  CheckboxListTile(
                    title: const Text("⚡ Zündkerze prüfen"),
                    subtitle: const Text("Abstand 0,4 mm • Intervall: Alle 3.000 km prüfen / 1x im Jahr"),
                    value: _sparkChecked,
                    onChanged: (bool? value) {
                      setState(() => _sparkChecked = value ?? false);
                    },
                  ),
                  CheckboxListTile(
                    title: const Text("⛓️ Kettenspannung & Fettung"),
                    subtitle: const Text("2cm Spiel prüfen • Intervall: Alle 1.000 km oder bei Bedarf"),
                    value: _chainChecked,
                    onChanged: (bool? value) {
                      setState(() => _chainChecked = value ?? false);
                    },
                  ),
                  CheckboxListTile(
                    title: const Text("⛽ Vergaser reinigen"),
                    subtitle: const Text("Wanne spülen & Düsen frei pusten • Intervall: Alle 5.000 km oder 1x im Jahr"),
                    value: _carbChecked,
                    onChanged: (bool? value) {
                      setState(() => _carbChecked = value ?? false);
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // 4. Schrauber-Notizen Bereich
            const Text(
              "Schrauber-Notizen",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _notesController,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: "Trage hier deine Reparaturen, Teilenummern oder To-Dos ein...",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.red, width: 2),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // 5. Speichern Button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: () {
                  // FEHLERBEHEBUNG: .trim() entfernt unsichtbare Leerzeichen, damit int.parse niemals fehlschlägt!
                  final String currentKmText = _currentKmController.text.trim();
                  final String lastServiceKmText = _lastServiceKmController.text.trim();

                  final int parsedCurrentKm = int.tryParse(currentKmText) ?? widget.vehicle.currentKm;
                  final int parsedLastServiceKm = int.tryParse(lastServiceKmText) ?? widget.vehicle.lastServiceKm;

                  final updatedVehicle = widget.vehicle.copyWith(
                    notes: _notesController.text,
                    oilChecked: _oilChecked,
                    sparkChecked: _sparkChecked,
                    chainChecked: _chainChecked,
                    carbChecked: _carbChecked,
                    currentKm: parsedCurrentKm,
                    lastServiceKm: parsedLastServiceKm,
                  );
                  Navigator.pop(context, updatedVehicle);
                },
                icon: const Icon(Icons.save),
                label: const Text("Änderungen speichern", style: TextStyle(fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDataRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 16)),
          Text(value, style: const TextStyle(fontSize: 16, color: Colors.blueGrey)),
        ],
      ),
    );
  }
}
