import 'package:ecowaste/theme/theme_extension.dart';
import 'package:flutter/material.dart';

const actionPanelHeight = 90.0;
const contentPadding = 15.0;
const bottomMenuHeight = 75.0;

final mildBoxShadow = BoxShadow(
  color: baseTheme.appColors.baseBlack.withOpacity(0.2),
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

final baseTheme = ThemeData(brightness: Brightness.light);

final lightThemeConf = ThemeData(
  brightness: Brightness.light,
  colorSchemeSeed: Color(0xFF56804B),
  progressIndicatorTheme: ProgressIndicatorThemeData(
    color: baseTheme.appColors.baseGreen,
  ),
  chipTheme: ChipThemeData(
    backgroundColor: baseTheme.appColors.chipGreen,
    shape: StadiumBorder(),
    padding: EdgeInsets.all(8.0),
    labelStyle: headingSix.copyWith(color: baseTheme.appColors.baseGreen),
    side: BorderSide(
      color: baseTheme.appColors.chipGreen,
      width: 0,
    ),
    iconTheme: IconThemeData(
      color: baseTheme.appColors.baseGreen,
      size: 16.0,
    ),
  ),
  navigationBarTheme: NavigationBarThemeData(
    backgroundColor: baseTheme.appColors.baseWhite,
    indicatorColor: Colors.transparent,
    labelTextStyle: WidgetStateProperty.resolveWith<TextStyle>(
        (Set<WidgetState> states) => states.contains(WidgetState.selected)
            ? headingFive.copyWith(color: baseTheme.appColors.baseGreen)
            : headingFive.copyWith(color: baseTheme.appColors.baseGrey)),
    iconTheme: WidgetStateProperty.resolveWith<IconThemeData>(
      (Set<WidgetState> states) => states.contains(WidgetState.selected)
          ? IconThemeData(color: baseTheme.appColors.baseGreen)
          : IconThemeData(color: baseTheme.appColors.baseGrey),
    ),
  ),
  listTileTheme: ListTileThemeData(
    contentPadding: EdgeInsets.zero,
    iconColor: baseTheme.appColors.baseGreen,
    dense: true,
  ),
  bottomSheetTheme: BottomSheetThemeData(
    backgroundColor: baseTheme.appColors.greenishWhite,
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
          if (states.contains(WidgetState.disabled))
            return baseTheme.appColors.baseGrey;
          return baseTheme.appColors.darkGreen;
        },
      ),
      foregroundColor: WidgetStateProperty.resolveWith<Color>(
        (Set<WidgetState> states) {
          if (states.contains(WidgetState.disabled))
            return baseTheme.appColors.baseGrey;
          return baseTheme.appColors.greenishWhite;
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
      borderSide: BorderSide(
          color: baseTheme.appColors.nearBlack), // Green color when focused
    ),
    border: UnderlineInputBorder(
      borderSide: BorderSide(
          color:
              baseTheme.appColors.nearBlack), // Green color for default state
    ),
    hintStyle: TextStyle(
        color: baseTheme
            .appColors.darkGrey), // Optional: customize hint text color
    labelStyle: TextStyle(
        color:
            baseTheme.appColors.darkGrey), // Optional: change label text color
  ),
  sliderTheme: SliderThemeData(
    activeTrackColor: baseTheme.appColors.baseGreen,
    inactiveTrackColor: baseTheme.appColors.baseGrey,
    thumbColor: baseTheme.appColors.baseGreen,
    overlayColor: baseTheme.appColors.baseGreen.withOpacity(0.3),
    overlayShape: SliderComponentShape.noThumb,
    valueIndicatorColor: baseTheme.appColors.baseGreen,
    valueIndicatorTextStyle:
        headingSix.copyWith(color: baseTheme.appColors.baseWhite),
  ),
  textSelectionTheme: TextSelectionThemeData(
    cursorColor: baseTheme.appColors.baseGreen,
    selectionColor: baseTheme.appColors.baseGreen.withOpacity(0.3),
    selectionHandleColor: baseTheme.appColors.baseGreen,
  ),
  textButtonTheme: TextButtonThemeData(
    style: ButtonStyle(
      foregroundColor: WidgetStateProperty.resolveWith<Color>(
        (Set<WidgetState> states) {
          if (states.contains(WidgetState.disabled))
            return baseTheme.appColors.baseGrey;
          return baseTheme.appColors.darkGreen;
        },
      ),
    ),
  ),
);
