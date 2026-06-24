import 'package:flutter/material.dart';
import 'app_colors.dart';

extension CustomTheme on ThemeData {
  AppColors get appColors {
    return brightness == Brightness.light
        ? AppColors(
            baseWhite: Color(0xFFFFFFFF),
            greenishWhite: Color(0xFFFEFFEE),
            baseGrey: Color(0xFFDEDEDE),
            darkGrey: Color(0xFF868686),
            nearBlack: Color(0xFF40403C),
            baseBlack: Color(0xFF000000),
            darkGreen: Color(0xFF3B6E50),
            baseGreen: Color(0xFF56804B),
            lightGreen: Color(0xFF98B66E),
            chipGreen: Color(0xFFE5ECDA),
            deleteRed: Color(0xFFA33737),
            chipRed: Color(0xFFE7CDC0),
            searchBarColor: Color(0xFFFFFFFF),
          )
        : AppColors(
            baseWhite: Color(0xFF131317),
            greenishWhite: Color(0xFF1E201E),
            baseGrey: Color(0xFFDEDEDE),
            darkGrey: Color(0xFF868686),
            nearBlack: Color(0xFFFEFFEE),
            baseBlack: Color(0xFFFEFFEE),
            darkGreen: Color(0xFF98B66E),
            baseGreen: Color(0xFF98B66E),
            lightGreen: Color(0xFF98B66E),
            chipGreen: Color(0xFF3C3D37),
            deleteRed: Color(0xFFA33737),
            chipRed: Color(0xFFE7CDC0),
            searchBarColor: Color(0xFF131317),
          );
  }
}
