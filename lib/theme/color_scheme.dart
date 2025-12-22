
import 'package:flutter/material.dart';

const Color primaryColor = Color(0xFF6200EE);
const Color primaryColorDark = Color(0xFF3700B3);
const Color accentColor = Color(0xFF03DAC6);

const ColorScheme colorScheme = ColorScheme(
  primary: primaryColor,
  primaryContainer: primaryColorDark,
  secondary: accentColor,
  secondaryContainer: accentColor,
  surface: Colors.white,
  error: Colors.red,
  onPrimary: Colors.white,
  onSecondary: Colors.black,
  onSurface: Colors.black,
  onError: Colors.white,
  brightness: Brightness.light,
);
