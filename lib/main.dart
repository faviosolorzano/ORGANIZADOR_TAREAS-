import 'package:flutter/material.dart';
import 'datos/base_datos.dart';
import 'pantallas/lista_tareas.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AgendaApp());
}

class AgendaApp extends StatelessWidget {
  const AgendaApp({super.key, this.baseDatos});
  final BaseDatos? baseDatos;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Agenda Favio',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF6550BF)),
      scaffoldBackgroundColor: const Color(0xFFF5F6FB),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFFF5F6FB),
        centerTitle: false,
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: Color(0xED6550BF),
        foregroundColor: Colors.white,
        elevation: 3,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: const Color(0x85FFFFFF),
        selectedColor: const Color(0xDDDCD3F7),
        side: const BorderSide(color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: const Color(0xFFF4F0FC),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0x99FFFFFF),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(18)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Colors.white, width: 1.4),
        ),
      ),
    ),
    home: ListaTareas(baseDatos: baseDatos ?? BaseDatos.instancia),
  );
}
