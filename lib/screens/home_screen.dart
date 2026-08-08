import 'package:flutter/material.dart';
import 'diagnose_screen.dart';
import 'vehicle_screen.dart';
import 'settings_screen.dart';
import 'wartung_screen.dart'; // Import der neuen Seite

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  List<Widget> _getPages() {
    return [
      HomePage(
        onNavigateToDiagnose: () => setState(() => _selectedIndex = 1),
        onNavigateToVehicles: () => setState(() => _selectedIndex = 2),
        onOpenWartungPage: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const WartungScreen()));
        },
      ),
      const DiagnoseScreen(),
      const VehicleScreen(),
      const SettingsScreen(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _getPages()[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.red,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        onTap: (index) => setState(() => _selectedIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.build), label: "Diagnose"),
          BottomNavigationBarItem(icon: Icon(Icons.two_wheeler), label: "Fahrzeug"),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: "Einstellungen"),
        ],
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  final VoidCallback onNavigateToDiagnose;
  final VoidCallback onNavigateToVehicles;
  final VoidCallback onOpenWartungPage; // NEU

  const HomePage({
    super.key,
    required this.onNavigateToDiagnose,
    required this.onNavigateToVehicles,
    required this.onOpenWartungPage,
  });

  Widget menuCard(IconData icon, String title, String subtitle, VoidCallback onTap) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.all(20),
        leading: Icon(icon, size: 40),
        title: Text(title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 20),
            const Text("🛵 SimsonDoc", style: TextStyle(fontSize: 34, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            const Text("Dein digitaler Werkstatthelfer", style: TextStyle(fontSize: 18)),
            const SizedBox(height: 40),
            menuCard(Icons.build, "Diagnose", "Interaktive Fehlersuche", onNavigateToDiagnose),
            menuCard(Icons.menu_book, "Werkstatt", "Daten und Anleitungen", onNavigateToVehicles),
            menuCard(Icons.handyman, "Wartung", "Service und Checklisten", onOpenWartungPage), // Verknüpfung geordnet!
          ],
        ),
      ),
    );
  }
}
