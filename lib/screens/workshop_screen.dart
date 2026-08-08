import 'package:flutter/material.dart';
import 'package:simsondoc/models/vehicle.dart';
import 'package:simsondoc/models/torque_data.dart'; // Importiert die Drehmomente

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
  
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";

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

    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _notesController.dispose();
    _currentKmController.dispose();
    _lastServiceKmController.dispose();
    _searchController.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    // Holt sich die Liste aus der anderen Datei und filtert sie live
    final filteredTorques = TorqueData.list.where((item) {
      return item["part"]!.toLowerCase().contains(_searchQuery);
    }).toList();

    return Scaffold(
      appBar: AppBar(title: Text("🛠️ Werkstatt: ${widget.vehicle.name}")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Technische Daten
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Technische Daten", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    const Divider(height: 20),
                    _buildDataRow("Modell:", widget.vehicle.model),
                    _buildDataRow("Baujahr:", "${widget.vehicle.year}"),
                    _buildDataRow("Zündung:", widget.vehicle.ignition),
                    _buildDataRow("Vergaser:", widget.vehicle.carburetor),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            
            // Drehmomente-Tabelle mit funktionierender Live-Suche
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Anzugsdrehmomente (DDR-Vorgabe)", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: "Bauteil suchen... (z.B. Polrad)",
                        prefixIcon: const Icon(Icons.search),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        contentPadding: const EdgeInsets.symmetric(vertical: 8),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Table(
                      border: TableBorder.symmetric(inside: BorderSide(color: Colors.grey.shade800, width: 0.5)),
                      columnWidths: const {
                        0: FlexColumnWidth(1),
                        1: FlexColumnWidth(5),
                        2: FlexColumnWidth(2),
                      },
                      children: [
                        const TableRow(
                          children: [
                            Padding(padding: EdgeInsets.all(6), child: Text("Pos.", style: TextStyle(fontWeight: FontWeight.bold))),
                            Padding(padding: EdgeInsets.all(6), child: Text("Bauteil", style: TextStyle(fontWeight: FontWeight.bold))),
                            Padding(padding: EdgeInsets.all(6), child: Text("Drehmoment", style: TextStyle(fontWeight: FontWeight.bold))),
                          ],
                        ),
                        ...filteredTorques.map((item) {
                          return TableRow(
                            children: [
                              Padding(padding: const EdgeInsets.all(6), child: Text(item["pos"]!, style: const TextStyle(color: Colors.grey))),
                              Padding(padding: const EdgeInsets.all(6), child: Text(item["part"]!)),
                              Padding(padding: const EdgeInsets.all(6), child: Text(item["torque"]!, style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.w500))),
                            ],
                          );
                        }),
                      ],
                    ),
                    if (filteredTorques.isEmpty)
                      const Padding(padding: EdgeInsets.all(16.0), child: Center(child: Text("Kein Bauteil gefunden."))),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            
            // Tacho & Service
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Tachostand & Service-Intervall", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    const Divider(height: 16),
                    Row(
                      children: [
                        Expanded(child: TextField(controller: _currentKmController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "Aktueller Tacho (km)", border: OutlineInputBorder()))),
                        const SizedBox(width: 16),
                        Expanded(child: TextField(controller: _lastServiceKmController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "Letzter Service bei (km)", border: OutlineInputBorder()))),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextButton.icon(
                      onPressed: () => setState(() => _lastServiceKmController.text = _currentKmController.text),
                      icon: const Icon(Icons.build_circle),
                      label: const Text("Service JETZT durchgeführt"),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            
            // Checklisten & Notizen
            const Text("Wartungs-Checkliste", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Card(
              elevation: 4,
              child: Column(
                children: [
                  CheckboxListTile(title: const Text("⚙️ Getriebeöl wechseln"), subtitle: const Text("400ml ADDINOL GL80W • Alle 10.000 km / 1x im Jahr"), value: _oilChecked, onChanged: (bool? value) => setState(() => _oilChecked = value ?? false)),
                  CheckboxListTile(title: const Text("⚡ Zündkerze prüfen"), subtitle: const Text("Abstand 0,4 mm • Alle 3.000 km prüfen / 1x im Jahr"), value: _sparkChecked, onChanged: (bool? value) => setState(() => _sparkChecked = value ?? false)),
                  CheckboxListTile(title: const Text("⛓️ Kettenspannung & Fettung"), subtitle: const Text("2cm Spiel prüfen • Alle 1.000 km oder bei Bedarf"), value: _chainChecked, onChanged: (bool? value) => setState(() => _chainChecked = value ?? false)),
                  CheckboxListTile(title: const Text("⛽ Vergaser reinigen"), subtitle: const Text("Wanne spülen & Düsen frei pusten • Alle 5.000 km / 1x im Jahr"), value: _carbChecked, onChanged: (bool? value) => setState(() => _carbChecked = value ?? false)),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const Text("Schrauber-Notizen", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextField(controller: _notesController, maxLines: 4, decoration: InputDecoration(hintText: "Reparaturen eintragen...", border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: () {
                  final updatedVehicle = widget.vehicle.copyWith(
                    notes: _notesController.text,
                    oilChecked: _oilChecked,
                    sparkChecked: _sparkChecked,
                    chainChecked: _chainChecked,
                    carbChecked: _carbChecked,
                    currentKm: int.tryParse(_currentKmController.text.trim()) ?? widget.vehicle.currentKm,
                    lastServiceKm: int.tryParse(_lastServiceKmController.text.trim()) ?? widget.vehicle.lastServiceKm,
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
