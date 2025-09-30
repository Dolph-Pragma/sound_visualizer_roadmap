import 'package:flutter/material.dart';
import 'features/visualizer/presentation/visualizer_screen.dart';

class WavesApp extends StatelessWidget {
  const WavesApp({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = ThemeData(
      brightness: Brightness.dark,
      colorScheme: const ColorScheme.dark(
        primary: Color(0xFF00D1B2),
        secondary: Color(0xFF7C4DFF),
      ),
      scaffoldBackgroundColor: const Color(0xFF0F1115),
      useMaterial3: true,
    );

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Waves in real time',
      theme: dark,
      home: const VisualizerScreen(),
    );
  }
}
