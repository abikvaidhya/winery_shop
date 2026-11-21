import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

ThemeData customThemeData(BuildContext context) {
  double width = MediaQuery.of(context).size.width;
  double scale = (width / 375).clamp(0.85, 1.25);

  return ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: Colors.brown),
    primaryColor: Color(0xFF4B2475),
    iconTheme: IconThemeData(color: Colors.brown),
    // scaffoldBackgroundColor: Color(0xFF421A6C),
    scaffoldBackgroundColor: Colors.brown.shade200,
    cardColor: Colors.brown.shade200,
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.brown,
      elevation: 4,
      iconTheme: IconThemeData(color: CupertinoColors.white),
    ),
    datePickerTheme: DatePickerThemeData(
      headerHeadlineStyle: TextStyle(
        // fontSize: 20,
        // height: 2,
        color: CupertinoColors.white,
      ),
      weekdayStyle: TextStyle(
        // fontSize: 18,
        // height: 2,
        color: CupertinoColors.white,
      ),
      dayStyle: TextStyle(
        // fontSize: 18,
        // height: 2,
        color: CupertinoColors.white,
      ),
    ),
    fontFamily: 'Quicksand',
    textTheme: TextTheme(
      // content
      bodySmall: TextStyle(
        fontSize: 10 * scale,
        // color: Colors.white70,
        // height: 2,
      ),
      bodyMedium: TextStyle(
        fontSize: 11 * scale,
        // height: 2,
        // color: Colors.white70,
      ),
      bodyLarge: TextStyle(
        fontSize: 12 * scale,
        // height: 2,
        // color: Colors.white70,
      ),
      labelSmall: TextStyle(
        fontSize: 14 * scale,
        // color: Colors.white70,
        // height: 2,
        fontWeight: FontWeight.bold,
      ),
      labelMedium: TextStyle(
        fontSize: 15 * scale,
        // color: Colors.white70,
        // height: 2,
        fontWeight: FontWeight.bold,
      ),
      labelLarge: TextStyle(
        fontSize: 16 * scale,
        // color: Colors.white70,
        // height: 2,
        fontWeight: FontWeight.bold,
      ),

      // titles
      displaySmall: TextStyle(
        fontSize: 20 * scale,
        height: 2,
        // color: Colors.white
      ),
      displayMedium: TextStyle(
        fontSize: 22 * scale,
        height: 2,
        // color: Colors.white
      ),
      displayLarge: TextStyle(
        fontSize: 24 * scale,
        height: 3,
        color: Colors.white,
      ),
      titleSmall: TextStyle(
        fontSize: 26*scale,
        // color: Colors.white,
        height: 2,
        fontWeight: FontWeight.bold,
      ),
      titleMedium: TextStyle(
        fontSize: 28*scale,
        // color: Colors.white,
        height: 2,
        fontWeight: FontWeight.bold,
      ),
      titleLarge: TextStyle(
        fontSize: 30*scale,
        // color: Colors.white,
        height: 2,
        fontWeight: FontWeight.bold,
      ),

      // large texts
      headlineSmall: TextStyle(
        fontSize: 35*scale,
        height: 3,
        // color: Colors.whitecolor: Colors.white
      ),
      headlineMedium: TextStyle(
        fontSize: 40*scale,
        height: 3,
        // color: Colors.white
      ),
      headlineLarge: TextStyle(
        fontSize: 45*scale,
        height: 3,
        // color: Colors.white
      ),
    ),
  );
}
// class CustomThemeData {
//   static ThemeData appThemeData = ThemeData(
//     colorScheme: ColorScheme.fromSeed(seedColor: Colors.brown),
//     primaryColor: Color(0xFF4B2475),
//     iconTheme: IconThemeData(color: Colors.brown),
//     // scaffoldBackgroundColor: Color(0xFF421A6C),
//     scaffoldBackgroundColor: Colors.brown.shade200,
//     cardColor: Colors.brown.shade200,
//     appBarTheme: AppBarTheme(
//       backgroundColor: Colors.brown,
//       elevation: 4,
//       iconTheme: IconThemeData(color: CupertinoColors.white),
//     ),
//     datePickerTheme: DatePickerThemeData(
//       headerHeadlineStyle: TextStyle(
//         // fontSize: 20,
//         // height: 2,
//         color: CupertinoColors.white,
//       ),
//       weekdayStyle: TextStyle(
//         // fontSize: 18,
//         // height: 2,
//         color: CupertinoColors.white,
//       ),
//       dayStyle: TextStyle(
//         // fontSize: 18,
//         // height: 2,
//         color: CupertinoColors.white,
//       ),
//     ),
//     fontFamily: 'Quicksand',
//     textTheme: TextTheme(
//       // content
//       bodySmall: TextStyle(
//         fontSize: 12,
//         // color: Colors.white70,
//         // height: 2,
//       ),
//       bodyMedium: TextStyle(
//         fontSize: 14,
//         // height: 2,
//         // color: Colors.white70,
//       ),
//       bodyLarge: TextStyle(
//         fontSize: 16,
//         // height: 2,
//         // color: Colors.white70,
//       ),
//       labelSmall: TextStyle(
//         fontSize: 18,
//         // color: Colors.white70,
//         // height: 2,
//         fontWeight: FontWeight.bold,
//       ),
//       labelMedium: TextStyle(
//         fontSize: 20,
//         // color: Colors.white70,
//         // height: 2,
//         fontWeight: FontWeight.bold,
//       ),
//       labelLarge: TextStyle(
//         fontSize: 22,
//         // color: Colors.white70,
//         // height: 2,
//         fontWeight: FontWeight.bold,
//       ),
//
//       // titles
//       displaySmall: TextStyle(
//         fontSize: 24,
//         height: 2,
//         // color: Colors.white
//       ),
//       displayMedium: TextStyle(
//         fontSize: 26,
//         height: 2,
//         // color: Colors.white
//       ),
//       displayLarge: TextStyle(fontSize: 30, height: 3, color: Colors.white),
//       titleSmall: TextStyle(
//         fontSize: 30,
//         // color: Colors.white,
//         height: 2,
//         fontWeight: FontWeight.bold,
//       ),
//       titleMedium: TextStyle(
//         fontSize: 32,
//         // color: Colors.white,
//         height: 2,
//         fontWeight: FontWeight.bold,
//       ),
//       titleLarge: TextStyle(
//         fontSize: 34,
//         // color: Colors.white,
//         height: 2,
//         fontWeight: FontWeight.bold,
//       ),
//
//       // large texts
//       headlineSmall: TextStyle(
//         fontSize: 35,
//         height: 3,
//         // color: Colors.whitecolor: Colors.white
//       ),
//       headlineMedium: TextStyle(
//         fontSize: 40,
//         height: 3,
//         // color: Colors.white
//       ),
//       headlineLarge: TextStyle(
//         fontSize: 45,
//         height: 3,
//         // color: Colors.white
//       ),
//     ),
//   );
// }
