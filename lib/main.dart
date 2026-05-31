import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart'; // ← Ajout important
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('fr_FR', null); // ← Initialisation des dates en français
  runApp(const MeteoFlowApp());
}

class MeteoFlowApp extends StatelessWidget {
  const MeteoFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MeteoFlow',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        primaryColor: Colors.blue,
        scaffoldBackgroundColor: const Color(0xFF0A0E21),
      ),
      home: const HomeScreen(),
    );
  }
}