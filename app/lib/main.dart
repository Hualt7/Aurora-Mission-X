import 'package:flutter/material.dart';
import 'package:flame/game.dart';
import 'game/lander_game.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const JustitiaApp());
}

class JustitiaApp extends StatelessWidget {
  const JustitiaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Justitia Quest',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF000010), // deep space feeling
        fontFamily: 'Roboto',
      ),
      home: const Scaffold(
        body: SafeArea(
          child: LanderGameWidget(),
        ),
      ),
    );
  }
}

class LanderGameWidget extends StatelessWidget {
  const LanderGameWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return GameWidget(
      game: LanderGame(),
    );
  }
}