import 'package:flutter/material.dart';
import 'main_screen.dart';

void main() {
    runApp(const PalioPronosticiApp());
}

//const Color myBurgundy = Color(0xFF800020);

class PalioPronosticiApp extends StatelessWidget {
    const PalioPronosticiApp({super.key});

    @override
    Widget build(BuildContext context) {
        return MaterialApp(
            title: 'Pronostici Monte Palio',
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
                useMaterial3: true,
                colorScheme: ColorScheme.fromSeed(
                    seedColor: const Color(0xFF1E88E5), // Blu oceano
                    brightness: Brightness.light,
                ),
                scaffoldBackgroundColor: const Color(0xFFF0F4F8),
                appBarTheme: const AppBarTheme(
                    backgroundColor: Color(0xFF1565C0),
                    foregroundColor: Colors.white,
                    centerTitle: true,
                    elevation: 2,
                ),
            ),
            home: const MainNavigationScreen(),
        );
    }
}
