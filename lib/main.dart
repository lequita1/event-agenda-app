import 'package:flutter/material.dart';
import 'screens/home_shell.dart';

void main() {
  runApp(const EventAgendaApp());
}

class EventAgendaApp extends StatelessWidget {
  const EventAgendaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Event Agenda',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF7C4DFF),
          brightness: Brightness.dark,
        ),
      ),
      home: const HomeShell(),
    );
  }
}