import 'package:cse340_final/providers/drawing_provider.dart';
import 'package:cse340_final/providers/game_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cse340_final/screens/start_screen.dart';

// Main method for Drawing App
void main() async {

  runApp(MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (context) =>
          DrawingProvider(),
        ),
        ChangeNotifierProvider(
          create: (context) =>
          GameProvider(),
        )
      ],
      child: const MainApp()));
}

// MainApp for drawing app that extends a Stateless Widget
class MainApp extends StatelessWidget {
  // Constructor for MainApp
  const MainApp({super.key});

  // Build method for Main drawing app
  // Parameters:
  //   - BuildContext context
  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: StartScreen(),
    );
  }

}
