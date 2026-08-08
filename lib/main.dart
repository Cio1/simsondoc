import 'package:flutter/material.dart';
import 'package:simsondoc/screens/home_screen.dart';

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
          seedColor: const Color(0xFF143B32), 
          brightness: Brightness.dark,
          primary: const Color(0xFF3D8B6F),   
          surface: const Color(0xFF1A2421),   
          background: const Color(0xFF101614),
        ),

        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF143B32), 
          foregroundColor: Colors.white,      
          centerTitle: true,
          elevation: 4,
        ),

        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF143B32), 
            foregroundColor: Colors.white,            
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12), 
            ),
          ),
        ),

        checkboxTheme: CheckboxThemeData(
          fillColor: WidgetStateProperty.resolveWith<Color?>((states) {
            if (states.contains(WidgetState.selected)) {
              return const Color(0xFF3D8B6F); 
            }
            return null;
          }),
        ),
      ), // <-- Hier war der Klammerfehler, jetzt stimmt es!
      home: const HomeScreen(),
    );
  }
}
