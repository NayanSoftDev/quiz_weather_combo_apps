import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:quiz_weather_combo_apps/screens/view/home_screen.dart';
import 'package:quiz_weather_combo_apps/services/providers/quiz_provider.dart';
import 'package:quiz_weather_combo_apps/services/providers/weather_provider.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => QuizProvider()),
        ChangeNotifierProvider(create: (_) => WeatherProvider()),
      ],
      child: MaterialApp(
        title: 'Quiz & Weather Combo',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          useMaterial3: true,
        ),
        home: const HomeScreen(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}