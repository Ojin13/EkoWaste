import 'dart:ui';

// Gray scale
const baseWhite = Color(0xFFFFFFFF);
const greenishWhite = Color(0xFFFEFFEE);
const baseGrey = Color(0xFFDEDEDE);
const baseGrey2 = Color(0xFFC6C6C6);
const darkGrey = Color(0xFF868686);
const nearBlack = Color(0xFF40403C);
const baseBlack = Color(0xFF000000);

// Green scale
const darkGreen = Color(0xFF3B6E50);
const baseGreen = Color(0xFF56804B);
const lightGreen = Color(0xFF98B66E);
const chipGreen = Color(0xFFE5ECDA);

// Delete/error scale
const deleteRed = Color(0xFFA33737);
const chipRed = Color(0xFFE7CDC0);

class AppColors {
  // Gray scale
  final Color baseWhite;
  final Color greenishWhite;
  final Color baseGrey;
  final Color darkGrey;
  final Color nearBlack;
  final Color baseBlack;

  // Green scale
  final Color darkGreen;
  final Color baseGreen;
  final Color lightGreen;
  final Color chipGreen;

  // Delete/error scale
  final Color deleteRed;
  final Color chipRed;

  // Element specific colors
  final Color searchBarColor;

  AppColors({
    required this.baseWhite,
    required this.greenishWhite,
    required this.baseGrey,
    required this.darkGrey,
    required this.nearBlack,
    required this.baseBlack,
    required this.darkGreen,
    required this.baseGreen,
    required this.lightGreen,
    required this.chipGreen,
    required this.deleteRed,
    required this.chipRed,
    required this.searchBarColor,
  });
}
