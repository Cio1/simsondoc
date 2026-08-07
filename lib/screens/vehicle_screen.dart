import 'package:flutter/material.dart';
import 'package:simsondoc/models/vehicle.dart';
import 'package:simsondoc/screens/add_vehicle_screen.dart';
import 'package:simsondoc/screens/workshop_screen.dart';
import 'package:simsondoc/services/storage_service.dart';

class VehicleScreen extends StatefulWidget {
  const VehicleScreen({super.key});

  @override
  State<VehicleScreen> createState() => _VehicleScreenState();
}

class _VehicleScreenState extends State<VehicleScreen> {
  List<Vehicle> vehicles = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _initGarage();
  }

  Future<void> _initGarage() async {
    final loadedVehicles = await StorageService.loadVehicles();
    
    setState(() {
      if (loadedVehicles.isEmpty) {
        vehicles = [
          Vehicle(
            name: "Meine Simson",
            model: "S51 B2-4",
            ignition: "Vape",
            carburetor: "BVF 16N1-11",
            year: 1988,
            notes: "Zündung mit Messuhr exakt auf 1,8 mm vor OT eingestellt und abgeblitzt.",
            oilChecked: true,
            sparkChecked: true,
            chainChecked: true,
            carbChecked: true,
            currentKm: 12500,
            lastServiceKm: 12200,
          ),
          Vehicle(
            name: "Schwalbe",
            model: "KR51/2",
            ignition: "Elektronik",
            carburetor: "16N1-12",
            year: 1985,
            notes: "Zündkerze: Isolator ZM 14-260",
            oilChecked: false,
            sparkChecked: true,
            chainChecked: false,
            carbChecked: false,
            currentKm: 8400,
            lastServiceKm: 8400,
          ),
        ];
        StorageService.saveVehicles(vehicles);
      } else {
        vehicles = loadedVehicles;
      }
      isLoading = false;
    });
  }

  Future<void> _addVehicle() async {
    final Vehicle? newVehicle = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddVehicleScreen()),
    );

    if (!mounted) return;

    if (newVehicle != null) {
      setState(() {
        vehicles.add(newVehicle);
      });
      await StorageService.saveVehicles(vehicles);
    }
  }

  Future<void> _deleteVehicle(int index, Vehicle vehicle) async {
    setState(() {
      vehicles.removeAt(index);
    });
    await StorageService.saveVehicles(vehicles);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("${vehicle.name} wurde aus der Garage entfernt"),
        action: SnackBarAction(
          label: "Rückgängig",
          onPressed: () {
            setState(() {
              vehicles.insert(index, vehicle);
            });
            StorageService.saveVehicles(vehicles);
          },
        ),
      ),
    );
  }

  // JETZT INTELLIGENT: Berechnet den Status aus Häkchen UND Kilometern!
  Map<String, dynamic> _getHealthStatus(Vehicle vehicle) {
    int checkedCount = 0;
    if (vehicle.oilChecked) checkedCount++;
    if (vehicle.sparkChecked) checkedCount++;
    if (vehicle.chainChecked) checkedCount++;
    if (vehicle.carbChecked) checkedCount++;

    final int kmSinceService = vehicle.currentKm - vehicle.lastServiceKm;

    // Fall 1: Intervall komplett überschritten (> 5000 km) -> Knallrot!
    if (kmSinceService >= 5000) {
      return {
        'color': Colors.red,
        'text': '🔴 Intervall überschritten',
        'subText': 'Wartung überfällig seit ${kmSinceService - 5000} km! • Tacho: ${vehicle.currentKm} km'
      };
    } 
    // Fall 2: Keine Häkchen gesetzt -> Rot
    else if (checkedCount == 0) {
      return {
        'color': Colors.red,
        'text': '🔴 Handlungsbedarf (0/4)',
        'subText': 'Moped braucht dringend Service! • Tacho: ${vehicle.currentKm} km'
      };
    }
    // Fall 3: Service rückt näher (>= 4000 km) ODER es fehlen Häkchen -> Orange
    else if (kmSinceService >= 4000 || checkedCount < 4) {
      return {
        'color': Colors.orange,
        'text': '🟡 Service bald fällig ($checkedCount/4)',
        'subText': 'Seit Service gelaufen: $kmSinceService km • Tacho: ${vehicle.currentKm} km'
      };
    } 
    // Fall 4: Alles perfekt (Alle Häkchen und unter 4000 km gelaufen) -> Grün
    else {
      return {
        'color': Colors.green,
        'text': '🟢 Alles in Ordnung',
        'subText': 'Letzte Wartung vor $kmSinceService km • Tacho: ${vehicle.currentKm} km'
      };
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("🛵 Meine Garage"),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addVehicle,
        child: const Icon(Icons.add),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : vehicles.isEmpty
              ? const Center(child: Text("Deine Garage ist leer. Füge ein Moped hinzu!"))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: vehicles.length,
                  itemBuilder: (context, index) {
                    final vehicle = vehicles[index];
                    final status = _getHealthStatus(vehicle);

                    return Dismissible(
                      key: Key("${vehicle.name}_${vehicle.year}_$index"),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.delete, color: Colors.white, size: 30),
                      ),
                      onDismissed: (direction) {
                        _deleteVehicle(index, vehicle);
                      },
                      child: Card(
                        elevation: 4,
                        margin: const EdgeInsets.only(bottom: 16),
                        child: ListTile(
                          onTap: () async {
                            final Vehicle? updatedVehicle = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => WorkshopScreen(vehicle: vehicle),
                              ),
                            );

                            if (updatedVehicle != null && mounted) {
                              setState(() {
                                vehicles[index] = updatedVehicle;
                              });
                              await StorageService.saveVehicles(vehicles);
                            }
                          },
                          leading: Icon(
                            Icons.two_wheeler,
                            size: 40,
                            color: status['color'],
                          ),
                          title: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                vehicle.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 20,
                                ),
                              ),
                              Text(
                                status['text'],
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: status['color'],
                                ),
                              ),
                            ],
                          ),
                          subtitle: Text(
                            "${status['subText']}\n"
                            "${vehicle.model} • Zündung: ${vehicle.ignition} • Vergaser: ${vehicle.carburetor}",
                          ),
                          isThreeLine: true,
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
