import 'package:flutter/material.dart';

void main() {
  runApp(const SimsonDocApp());
}

class SimsonDocApp extends StatelessWidget {
  const SimsonDocApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SimsonDoc',
      theme: ThemeData(
        brightness: Brightness.dark,
        colorSchemeSeed: Colors.red,
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  Widget menuButton(
      BuildContext context, IconData icon, String text) {
    return SizedBox(
      width: double.infinity,
      height: 70,
      child: ElevatedButton.icon(
        onPressed: () {},
        icon: Icon(icon, size: 30),
        label: Text(
          text,
          style: const TextStyle(fontSize: 20),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("🛵 SimsonDoc"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 20),
            const Text(
              "Die intelligente Diagnose- und Werkstatt-App",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 20),
            ),
            const SizedBox(height: 40),

            menuButton(context, Icons.build, "Diagnose"),

            const SizedBox(height: 20),

            menuButton(context, Icons.menu_book, "Werkstatt"),

            const SizedBox(height: 20),

            menuButton(context, Icons.handyman, "Wartung"),

            const SizedBox(height: 20),

            menuButton(context, Icons.settings, "Einstellungen"),

            const Spacer(),

            const Text(
              "Version 0.1.0",
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}