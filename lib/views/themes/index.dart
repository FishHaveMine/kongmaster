import 'package:flutter/material.dart';

class Themes {
  static final green = ThemeData.light().copyWith(
    brightness: Brightness.light,
    shadowColor: Colors.black,
    primaryColor: Colors.black,
    accentColor: Color.fromARGB(255, 2, 120, 255),
    scaffoldBackgroundColor: Colors.green,
    appBarTheme: AppBarTheme(
        backgroundColor: Colors.green,
        textTheme:
            TextTheme(headline6: TextStyle(color: Colors.white, fontSize: 30))),
  );
  static final black = ThemeData.dark().copyWith(
      brightness: Brightness.dark,
      shadowColor: Colors.white,
      primaryColor: Colors.white,
      accentColor: Color.fromARGB(255, 2, 120, 255),
      scaffoldBackgroundColor: Color.fromARGB(255, 59, 59, 59),
      appBarTheme: AppBarTheme(
          backgroundColor: Color.fromARGB(255, 59, 59, 59),
          textTheme: TextTheme(
              headline6: TextStyle(color: Colors.white, fontSize: 30))),
      elevatedButtonTheme: ElevatedButtonThemeData(
          style: ButtonStyle(
            foregroundColor: MaterialStateProperty.all(Colors.white), 
            backgroundColor: MaterialStateProperty.all(Color.fromARGB(255, 2, 120, 255)))));

  static final white = ThemeData.light().copyWith(
      brightness: Brightness.light,
      shadowColor: Color.fromARGB(255, 59, 59, 59),
      primaryColor: Color.fromARGB(255, 59, 59, 59),
      accentColor: Color.fromARGB(255, 2, 120, 255),
      scaffoldBackgroundColor: Colors.white,
      appBarTheme: AppBarTheme(
          backgroundColor: Color.fromARGB(255, 2, 120, 255),
          textTheme: TextTheme(
              headline6: TextStyle(color: Colors.black, fontSize: 30))),
      elevatedButtonTheme: ElevatedButtonThemeData(
          style: ButtonStyle(
            foregroundColor: MaterialStateProperty.all(Colors.white), 
            backgroundColor: MaterialStateProperty.all(Color.fromARGB(255, 2, 120, 255)))));
}
