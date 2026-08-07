import 'package:flutter/material.dart';
import 'package:simsondoc/models/vehicle.dart';

class AddVehicleScreen extends StatefulWidget {
  const AddVehicleScreen({super.key});

  @override
  State<AddVehicleScreen> createState() => _AddVehicleScreenState();
}

class _AddVehicleScreenState extends State<AddVehicleScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _yearController = TextEditingController();

  String _model = "S51";
  String _ignition = "Vape";
  String _carburetor = "BVF 16N1-11";

  @override
  void dispose() {
    _nameController.dispose();
    _yearController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("🛵 Fahrzeug hinzufügen"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: "Fahrzeugname",
                ),
                validator: (value) =>
                    value == null || value.trim().isEmpty ? "Bitte Name eingeben" : null,
              ),
              const SizedBox(height: 20),
              DropdownButtonFormField<String>(
                value: _model,
                decoration: const InputDecoration(labelText: "Modell"),
                items: const [
                  DropdownMenuItem(value: "S50", child: Text("S50")),
                  DropdownMenuItem(value: "S51", child: Text("S51")),
                  DropdownMenuItem(value: "KR51/1", child: Text("KR51/1")),
                  DropdownMenuItem(value: "KR51/2", child: Text("KR51/2")),
                  DropdownMenuItem(value: "SR50", child: Text("SR50")),
                ],
                onChanged: (value) => setState(() => _model = value!),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _yearController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Baujahr",
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "Bitte Baujahr eingeben";
                  }
                  final year = int.tryParse(value);
                  if (year == null || year < 1950 || year > DateTime.now().year) {
                    return "Bitte ein gültiges Baujahr eingeben";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              DropdownButtonFormField<String>(
                value: _ignition,
                decoration: const InputDecoration(labelText: "Zündung"),
                items: const [
                  DropdownMenuItem(value: "Vape", child: Text("Vape")),
                  DropdownMenuItem(value: "Elektronik", child: Text("Elektronik")),
                  DropdownMenuItem(value: "Unterbrecher", child: Text("Unterbrecher")),
                ],
                onChanged: (value) => setState(() => _ignition = value!),
              ),
              const SizedBox(height: 20),
              DropdownButtonFormField<String>(
                value: _carburetor,
                decoration: const InputDecoration(labelText: "Vergaser"),
                items: const [
                  DropdownMenuItem(value: "BVF 16N1-11", child: Text("BVF 16N1-11")),
                  DropdownMenuItem(value: "BVF 16N3", child: Text("BVF 16N3")),
                  DropdownMenuItem(value: "Bing", child: Text("Bing")),
                ],
                onChanged: (value) => setState(() => _carburetor = value!),
              ),
              const SizedBox(height: 40),
              ElevatedButton(
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    final vehicle = Vehicle(
                      name: _nameController.text.trim(),
                      model: _model,
                      ignition: _ignition,
                      carburetor: _carburetor,
                      year: int.parse(_yearController.text),
                    );

                    Navigator.pop(context, vehicle);
                  }
                },
                child: const Text("Fahrzeug"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
