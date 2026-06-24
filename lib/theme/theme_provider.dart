import 'package:ecowaste/theme/dark_theme.dart';
import 'package:ecowaste/theme/light_theme.dart';
import 'package:flutter/material.dart';

class ThemeProvider {
  ThemeData get lightTheme => lightThemeConf;
  ThemeData get darkTheme => darkThemeConf;
}
