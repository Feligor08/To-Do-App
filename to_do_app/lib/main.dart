import 'dart:io';
import 'package:flutter/material.dart';

// Hier importieren wir deinen neu erstellten Mobile-Screen!
import 'presentation/mobile/mobile_home_screen.dart'; 
import 'presentation/desktop/desktop_home_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'To-Do-App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const DeviceResponsiveWrapper(),
    );
  }
}

class DeviceResponsiveWrapper extends StatelessWidget {
  const DeviceResponsiveWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    // 1. Windows Desktop (Lenovo Laptop)
    if (Platform.isWindows) {
      return const DesktopHomeScreen(); // Lädt das neue Desktop-Layout
    }

    // 2. Android / iPadOS
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth > 600) {
          // Tablet Layout (iPad) nutzt ebenfalls das komfortable Spaltenlayout
          return const DesktopHomeScreen(); 
        } else {
          // Smartphone Layout (Galaxy S26 Ultra)
          return const MobileHomeScreen(); 
        }
      },
    );
  }
}