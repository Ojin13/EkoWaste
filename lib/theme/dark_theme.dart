import 'package:ecowaste/theme/app_colors.dart';
import 'package:ecowaste/theme/theme_extension.dart';
import 'package:flutter/material.dart';

const actionPanelHeight = 90.0;
const contentPadding = 15.0;
const bottomMenuHeight = 75.0;

final mildBoxShadow = BoxShadow(
  color: baseBlack.withOpacity(0.2),
  offset: Offset(0, -3),
  blurRadius: 10.0,
  spreadRadius: 0,
);

const headingSix = TextStyle(
  fontFamily: 'Poppins',
  fontWeight: FontWeight.w600,
  fontSize: 10.0,
);

final TextStyle headingSixLight =
    headingSix.copyWith(fontWeight: FontWeight.w500);

const headingFive = TextStyle(
  fontFamily: 'Poppins',
  fontWeight: FontWeight.w500,
  fontSize: 13.0,
);

const headingFour = TextStyle(
  fontFamily: 'Poppins',
  fontWeight: FontWeight.w500,
  fontSize: 14.0,
);

const headingThree = TextStyle(
  fontFamily: 'Poppins',
  fontWeight: FontWeight.w500,
  fontSize: 16.0,
);

const headingTwo = TextStyle(
  fontFamily: 'Poppins',
  fontWeight: FontWeight.w500,
  fontSize: 18.0,
);

const headingOne = TextStyle(
  fontFamily: 'Poppins',
  fontWeight: FontWeight.w500,
  fontSize: 22.0,
);

final TextStyle headingOneBold =
    headingOne.copyWith(fontWeight: FontWeight.w700);
final TextStyle headingTwoBold =
    headingTwo.copyWith(fontWeight: FontWeight.w700);

final baseTheme = ThemeData(brightness: Brightness.dark);

final darkThemeConf = ThemeData(
  brightness: Brightness.dark,
  colorSchemeSeed: Color(0xFF56804B),
  progressIndicatorTheme: ProgressIndicatorThemeData(
    color: baseGreen,
  ),
  appBarTheme: AppBarTheme(
    iconTheme: IconThemeData(color: greenishWhite),
    backgroundColor: Color(0xFF131317),
  ),
  chipTheme: ChipThemeData(
    backgroundColor: chipGreen,
    shape: StadiumBorder(),
    padding: EdgeInsets.all(8.0),
    labelStyle: headingSix.copyWith(color: baseGreen),
    side: BorderSide(
      color: chipGreen,
      width: 0,
    ),
    iconTheme: IconThemeData(
      color: baseGreen,
      size: 16.0,
    ),
  ),
  navigationBarTheme: NavigationBarThemeData(
    backgroundColor: baseWhite,
    indicatorColor: Colors.transparent,
    labelTextStyle: WidgetStateProperty.resolveWith<TextStyle>(
        (Set<WidgetState> states) => states.contains(WidgetState.selected)
            ? headingFive.copyWith(color: baseGreen)
            : headingFive.copyWith(color: baseGrey2)),
    iconTheme: WidgetStateProperty.resolveWith<IconThemeData>(
      (Set<WidgetState> states) => states.contains(WidgetState.selected)
          ? const IconThemeData(color: baseGreen)
          : const IconThemeData(color: baseGrey2),
    ),
  ),
  listTileTheme: ListTileThemeData(
    contentPadding: EdgeInsets.zero,
    iconColor: baseGreen,
    dense: true,
  ),
  bottomSheetTheme: BottomSheetThemeData(
    backgroundColor: greenishWhite,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.only(
        topLeft: Radius.circular(20.0),
        topRight: Radius.circular(20.0),
      ),
    ),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ButtonStyle(
      backgroundColor: WidgetStateProperty.resolveWith<Color>(
        (Set<WidgetState> states) {
          if (states.contains(WidgetState.disabled)) return baseGrey;
          return darkGreen;
        },
      ),
      foregroundColor: WidgetStateProperty.resolveWith<Color>(
        (Set<WidgetState> states) {
          if (states.contains(WidgetState.disabled)) return baseGrey;
          return greenishWhite;
        },
      ),
      shape: WidgetStateProperty.resolveWith<OutlinedBorder>(
        (Set<WidgetState> states) => RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.0),
        ),
      ),
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    focusedBorder: UnderlineInputBorder(
      borderSide: BorderSide(color: nearBlack), // Green color when focused
    ),
    border: UnderlineInputBorder(
      borderSide: BorderSide(color: nearBlack), // Green color for default state
    ),
    hintStyle:
        TextStyle(color: darkGrey), // Optional: customize hint text color
    labelStyle: TextStyle(color: darkGrey), // Optional: change label text color
  ),
  sliderTheme: SliderThemeData(
    activeTrackColor: baseGreen,
    inactiveTrackColor: baseGrey,
    thumbColor: baseGreen,
    overlayColor: baseGreen.withOpacity(0.3),
    overlayShape: SliderComponentShape.noThumb,
    valueIndicatorColor: baseGreen,
    valueIndicatorTextStyle: headingSix.copyWith(color: baseWhite),
  ),
  textSelectionTheme: TextSelectionThemeData(
    cursorColor: baseGreen,
    selectionColor: baseGreen.withOpacity(0.3),
    selectionHandleColor: baseGreen,
  ),
  textButtonTheme: TextButtonThemeData(
    style: ButtonStyle(
      foregroundColor: WidgetStateProperty.resolveWith<Color>(
        (Set<WidgetState> states) {
          if (states.contains(WidgetState.disabled)) return baseGrey;
          return darkGreen;
        },
      ),
    ),
  ),
);
