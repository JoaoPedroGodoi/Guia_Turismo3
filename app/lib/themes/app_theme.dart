import 'package:flutter/material.dart';

/// Cores e estilo do app em um só lugar.
class AppTheme {
  static ThemeData get claro => ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      );
}
