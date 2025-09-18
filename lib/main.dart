import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'screens/connection_screen.dart';
import 'screens/control_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cruise Control',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
      routes: {
        '/home': (context) => const HomeScreen(),
        '/connection': (context) => const ConnectionScreen(),
        '/control': (context) => const ControlScreen(),
      },
    );
  }
}