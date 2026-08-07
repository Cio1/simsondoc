import 'package:flutter/material.dart';

class DiagnoseScreen extends StatefulWidget {
  const DiagnoseScreen({super.key});

  @override
  State<DiagnoseScreen> createState() => _DiagnoseScreenState();
}

class _DiagnoseScreenState extends State<DiagnoseScreen> {
  int step = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("🔧 Diagnose"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: step == 0
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      "Springt der Motor an?",
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 40),

                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          step = 1;
                        });
                      },
                      child: const Text("✅ Ja"),
                    ),

                    const SizedBox(height: 15),

                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          step = 2;
                        });
                      },
                      child: const Text("❌ Nein"),
                    ),
                  ],
                )
              : step == 1
                  ? const Text(
                      "➡ Motor läuft.\nJetzt prüfen wir den nächsten Fehler.",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 24),
                    )
                  : const Text(
                      "➡ Prüfe zuerst Zündfunken und Kraftstoffversorgung.",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 24),
                    ),
        ),
      ),
    );
  }
}