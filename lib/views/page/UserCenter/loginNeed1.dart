/*
 * @Author: FishHaveMine 751174479@qq.com
 * @Date: 2023-05-31 17:08:39
 * @LastEditors: FishHaveMine 751174479@qq.com
 * @LastEditTime: 2024-02-23 11:25:42
 * @FilePath: /kong_matser/lib/views/page/UserCenter/loginNeed1.dart
 * @Description: 这是默认设置,请设置`customMade`, 打开koroFileHeader查看配置 进行设置: https://github.com/OBKoro1/koro1FileHeader/wiki/%E9%85%8D%E7%BD%AE
 */
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_widget_from_html_core/flutter_widget_from_html_core.dart';
import 'package:kong/views/loginUnit.dart';
import 'package:url_launcher/url_launcher.dart';

// ignore: camel_case_types
class loginNeed1 extends StatefulWidget {
  const loginNeed1({super.key});

  @override
  State<loginNeed1> createState() => _loginNeed1State();
}

// ignore: camel_case_types
class _loginNeed1State extends State<loginNeed1> {
  TapGestureRecognizer _registProtocolRecognizer = TapGestureRecognizer();
  @override
  void initState() {
    _registProtocolRecognizer = TapGestureRecognizer();
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();

    ///销毁
    _registProtocolRecognizer.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Get MediaQueryData object for current context
    MediaQueryData mediaQueryData = MediaQuery.of(context);

    // Get screen height in logical pixels
    double screenHeight = mediaQueryData.size.height;

    // Get height of app bar
    double appBarHeight = AppBar().preferredSize.height;

    // Calculate remaining height for page content
    double contentHeight = MediaQuery.of(context).size.height -
        appBarHeight -
        MediaQuery.of(context).padding.top -
        MediaQuery.of(context).padding.bottom;
    return Scaffold(
        appBar: AppBar(
            title: const Text('aboutUsTitle2').tr(),
            flexibleSpace: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color.fromRGBO(29, 94, 141, 1),
                    Color.fromRGBO(31, 100, 144, 1),
                  ],
                ),
              ),
            ),
            centerTitle: true,
            actions: const []),
        body: SafeArea(
            child: Container(
          width: 375.w,
          height: contentHeight,
          margin: const EdgeInsets.all(15),
          decoration: BoxDecoration(
              color: Colors.white,
              //设置四周圆角 角度
              borderRadius: const BorderRadius.all(Radius.circular(10.0)),
              //设置四周边框
              border: Border.all(width: 1, color: Theme.of(context).dividerColor,),
              boxShadow: [
                // BoxShadow(
                //   color: Theme.of(context).shadowColor,
                //   offset: Offset(2, 8), // 阴影与容器的距离
                //   blurRadius: 5.0, // 高斯的标准偏差与盒子的形状卷积。
                //   spreadRadius: 1.0, // 在应用模糊之前，框应该膨胀的量。
                // ),
              ]),
          alignment: Alignment.topLeft,
          child: Container(
              padding: const EdgeInsets.fromLTRB(15, 35, 15, 35),
              alignment: Alignment.topLeft,
              width: 345.w,
              height: 560.h - 30,
              child: Scrollbar(
                  child: SingleChildScrollView(
                      child: HtmlWidget(loginNeed1HtmlWidget)))),
        )));
  }
}

class infoText extends StatelessWidget {
  String title;
  String con;
  infoText({super.key, required this.title, required this.con});

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(
        title,
        style: const TextStyle(
            color: Color.fromRGBO(68, 68, 68, 1),
            fontSize: 14,
            fontWeight: FontWeight.w400),
      ),
      const Padding(padding: EdgeInsets.fromLTRB(0, 8, 0, 0)),
      Text(
        con,
        style: const TextStyle(
            color: Color.fromRGBO(68, 68, 68, 1),
            fontSize: 14,
            fontWeight: FontWeight.w500),
      ),
    ]);
  }
}
