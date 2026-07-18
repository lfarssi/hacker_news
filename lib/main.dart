import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/app_state.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => AppState(),
      child: const HackerNewsApp(),
    ),
  );
}

class HackerNewsApp extends StatelessWidget {
  const HackerNewsApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hacker News',
      theme: ThemeData(
        primaryColor: const Color(0xFFFF6600), // HN Orange
        colorScheme: ColorScheme.fromSwatch().copyWith(
          primary: const Color(0xFFFF6600),
          secondary: const Color(0xFFFF6600),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFFF6600),
          foregroundColor: Colors.white,
        ),
        scaffoldBackgroundColor: const Color(0xFFF6F6EF), // HN Background
        fontFamily: 'Verdana', // Classic HN font feel
      ),
      home: const HomeScreen(),
    );
  }
}
