import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const SimsonDoc());
}

class SimsonDoc extends StatelessWidget {
  const SimsonDoc({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SimsonDoc',
      debugShowCheckedModeBanner: false,

      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.red,
          brightness: Brightness.dark,
        ),
      ),

      home: const HomeScreen(),
    );
  }
}