import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'features/image_controller.dart';
import 'ui/intro_overlay.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => ImageController())],
      child: const PixelForgeApp(),
    ),
  );
}

class PixelForgeApp extends StatelessWidget {
  const PixelForgeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pixel Forge',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF121212),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF00E5FF), // Cyber Cyan
          secondary: Color(0xFFAA00FF), // Neon Purple
          surface: Color(0xFF1E1E1E),
        ),
        useMaterial3: true,
      ),
      // Always start with Intro/Onboarding
      home: const IntroOverlay(),
    );
  }
}