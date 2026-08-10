import 'package:flutter/material.dart';
import 'classifica.dart';
import 'compila_pronostico.dart';

class MainNavigationScreen extends StatefulWidget {
    const MainNavigationScreen({super.key});

    @override
    State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
    int _currentIndex = 0;

    final List<Widget> _screens = const [
        CompilaPronosticoScreen(),
        ClassificaScreen(),
    ];

    @override
    Widget build(BuildContext context) {
        return Scaffold(
            body: IndexedStack(
                index: _currentIndex,
                children: _screens,
            ),
            bottomNavigationBar: NavigationBar(
                selectedIndex: _currentIndex,
                onDestinationSelected: (index) {
                    setState(() {
                        _currentIndex = index;
                    });
                },
                destinations: const [
                    NavigationDestination(
                        icon: Icon(Icons.edit_note),
                        selectedIcon: Icon(Icons.edit_note, color: Color(0xFF004D66)),
                        label: 'Pronostico',
                    ),
                    NavigationDestination(
                        icon: Icon(Icons.leaderboard_outlined),
                        selectedIcon: Icon(Icons.leaderboard, color: Color(0xFF004D66)),
                        label: 'Classifica',
                    ),
                ],
            ),
        );
    }
}
