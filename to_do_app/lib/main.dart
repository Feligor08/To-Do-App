import 'dart:io';
import 'package:flutter/material.dart';

// 1. Die Zündung: Hier startet die App
void main() {
  runApp(const MyApp());
}

// 2. Das Haupt-App-Widget
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'To-Do-App', // <-- Hier wurde der Name angepasst
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const DeviceResponsiveWrapper(),
    );
  }
}

// 3. Die Geräte-Weiche
class DeviceResponsiveWrapper extends StatelessWidget {
  const DeviceResponsiveWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    // Prüfen, ob wir auf dem Lenovo Laptop (Windows) sind
    if (Platform.isWindows) {
      return const Scaffold(
        body: Center(child: Text('Desktop Layout (Lenovo Flex 5)', style: TextStyle(fontSize: 24))),
      );
    }

    // Wenn Android/iOS, prüfen wir die Breite für Tablet oder Smartphone
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth > 600) {
          // Breiter Bildschirm = iPad
          return const Scaffold(
            body: Center(child: Text('Tablet Layout (iPad)', style: TextStyle(fontSize: 24, color: Colors.blue))),
          );
        } else {
          // Schmaler Bildschirm = Smartphone (S26 Ultra)
          return const Scaffold(
            body: Center(child: Text('Mobile Layout (Galaxy S26 Ultra)', style: TextStyle(fontSize: 24, color: Colors.green))),
          );
        }
      },
    );
  }
}