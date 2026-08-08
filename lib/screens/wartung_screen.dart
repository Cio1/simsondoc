import 'package:flutter/material.dart';
import 'package:simsondoc/models/vehicle.dart';
import 'package:simsondoc/services/storage_service.dart';

class WartungScreen extends StatefulWidget {
  const WartungScreen({super.key});

  @override
  State<WartungScreen> createState() => _WartungScreenState();
}

class _WartungScreenState extends State<WartungScreen> {
  List<Vehicle> _vehicles = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final list = await StorageService.loadVehicles();
    setState(() {
      _vehicles = list;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("🔧 Globale Wartungsübersicht")),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _vehicles.isEmpty
              ? const Center(child: Text("Keine Mopeds in der Garage."))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _vehicles.length,
                  itemBuilder: (context, index) {
                    final v = _vehicles[index];
                    final int kmSince = v.currentKm - v.lastServiceKm;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 16),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(v.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.amber)),
                            Text("Seit Service gelaufen: $kmSince km / 5000 km", style: const TextStyle(color: Colors.grey)),
                            const Divider(),
                            _buildCheckRow("⚙️ Getriebeöl gewechselt", v.oilChecked),
                            _buildCheckRow("⚡ Zündkerze geprüft", v.sparkChecked),
                            _buildCheckRow("⛓️ Kette gefettet & gespannt", v.chainChecked),
                            _buildCheckRow("⛽ Vergaser gereinigt", v.carbChecked),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }

  Widget _buildCheckRow(String label, bool isChecked) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(isChecked ? Icons.check_circle : Icons.cancel, color: isChecked ? Colors.green : Colors.red, size: 20),
          const SizedBox(width: 10),
          Text(label, style: const TextStyle(fontSize: 16)),
        ],
      ),
    );
  }
}
