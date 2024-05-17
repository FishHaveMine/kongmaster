/*
 * @Author: FishHaveMine 751174479@qq.com
 * @Date: 2022-09-07 09:14:46
 * @LastEditors: FishHaveMine 751174479@qq.com
 * @LastEditTime: 2024-04-19 09:32:06
 * @FilePath: /kong_matser/lib/views/themes/index.dart
 * @Description: 这是默认设置,请设置`customMade`, 打开koroFileHeader查看配置 进行设置: https://github.com/OBKoro1/koro1FileHeader/wiki/%E9%85%8D%E7%BD%AE
 */
import 'package:flutter/material.dart';
class Themes {
  static final green = ThemeData.light().copyWith(
    // textTheme: const TextTheme(
    //   bodyText2: TextStyle(
    //     fontFamily: 'PingFang'
    //   )
    // ),
    backgroundColor: const Color.fromRGBO(243, 243, 243, 1),
    dividerColor: const Color(0xF0F0F0),
    brightness: Brightness.light,
    shadowColor: Colors.black,
    primaryColor: Colors.black,
    scaffoldBackgroundColor: Colors.green,
    appBarTheme: const AppBarTheme(
        backgroundColor: Colors.green,
        textTheme:
            TextTheme(headline6: TextStyle(color: Colors.white, fontSize: 30))),
    colorScheme:
        ColorScheme.fromSwatch().copyWith(secondary: const Color(0xFF135888)),
  );
  static final black = ThemeData.dark().copyWith(
      brightness: Brightness.dark,
      shadowColor: Colors.white,
      primaryColor: Colors.white,
      scaffoldBackgroundColor: const Color.fromARGB(255, 59, 59, 59),
      appBarTheme: const AppBarTheme(
          backgroundColor: Color.fromARGB(255, 59, 59, 59),
          textTheme: TextTheme(
              headline6: TextStyle(color: Colors.white, fontSize: 30))),
      elevatedButtonTheme: ElevatedButtonThemeData(
          style: ButtonStyle(
              foregroundColor: MaterialStateProperty.all(Colors.white),
              backgroundColor:
                  MaterialStateProperty.all(const Color.fromARGB(255, 2, 120, 255)))),
      colorScheme: ColorScheme.fromSwatch()
          .copyWith(secondary: const Color.fromARGB(255, 2, 120, 255)));
  static final white = ThemeData.light().copyWith(
      // textTheme: const TextTheme(
      //   bodyText2: TextStyle(
      //     fontFamily: 'PingFang',
      //     fontSize: 14,
      //     color: const Color.fromRGBO(15, 17, 28, 0.75),
      //   ),
      //   subtitle1: TextStyle(
      //     fontFamily: 'PingFang',
      //     fontSize: 14,
      //     color: const Color.fromRGBO(15, 17, 28, 0.75),
      //   ),
      // ),
      brightness: Brightness.light,
      indicatorColor: const Color.fromRGBO(15, 17, 28, 0.75),
      toggleableActiveColor: const Color.fromRGBO(18,80,123,1),
      focusColor: const Color.fromRGBO(25, 80, 123, 1),
      shadowColor: Color.fromARGB(38, 18, 79, 123),
      dividerColor: const Color.fromRGBO(0, 0, 0, 0.06),
      hintColor: const Color.fromRGBO(169, 169, 169, 1),
      primaryColor: Colors.black,
      disabledColor: const Color.fromRGBO(133, 133, 133, 0.316),
      unselectedWidgetColor: const Color.fromRGBO(13,13,13,0.5),
      backgroundColor: const Color.fromRGBO(247,247,247,1),
      appBarTheme: const AppBarTheme(
          shadowColor: Colors.transparent,
          backgroundColor: Color.fromRGBO(31, 100, 144, 1),
          titleTextStyle:TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w500),
          textTheme: TextTheme(
              headline6: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w500))),
      elevatedButtonTheme: ElevatedButtonThemeData(
          style: ButtonStyle(
              foregroundColor: MaterialStateProperty.all(Colors.white),
              backgroundColor:
                  MaterialStateProperty.all(const Color.fromRGBO(18, 80, 123, 1)))),
      colorScheme: ColorScheme.fromSwatch()
          .copyWith(secondary: const Color.fromRGBO(18, 80, 123, 1)));
}
