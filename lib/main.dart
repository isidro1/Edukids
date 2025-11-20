import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'screens/home_screen.dart';
import 'screens/sum_screen.dart';
import 'screens/subtract_screen.dart';
import 'screens/multiply_screen.dart';
import 'screens/divide_screen.dart';
import 'screens/memory_game_screen.dart';
import 'screens/calculator_screen.dart';
import 'screens/logic_challenges_screen.dart';
import 'screens/fractions_screen.dart';

void main() {
  runApp(const EduKidsApp());
}

class AppState extends ChangeNotifier {
  // Placeholder for shared app-wide states if needed in future
}

class EduKidsApp extends StatelessWidget {
  const EduKidsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AppState>(
      create: (_) => AppState(),
      child: MaterialApp(
        title: 'EduKids Interactive',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.orangeAccent),
          useMaterial3: true,
          brightness: Brightness.light,
          scaffoldBackgroundColor: Colors.white,
          textTheme: const TextTheme(
            bodyMedium: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            headlineMedium:
                TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orangeAccent,
              foregroundColor: Colors.white,
              textStyle:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              padding: const EdgeInsets.symmetric(vertical: 16),
              elevation: 6,
            ),
          ),
        ),
        initialRoute: '/',
        routes: {
          '/': (context) => const HomeScreen(),
          '/sum': (context) => const SumScreen(),
          '/subtract': (context) => const SubtractScreen(),
          '/multiply': (context) => const MultiplyScreen(),
          '/divide': (context) => const DivideScreen(),
          '/memory': (context) => const MemoryGameScreen(),
          '/calculator': (context) => const CalculatorScreen(),
          '/logic': (context) => const LogicChallengesScreen(),
          '/fractions': (context) => const FractionsScreen(),
        },
      ),
    );
  }
}
