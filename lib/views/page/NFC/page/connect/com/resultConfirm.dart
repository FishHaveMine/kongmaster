import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class ResultConfirm extends StatelessWidget {
  static var resultStatus = true.obs;
  static var tipTitle = "${tr('self.connect')}${tr('success')}".obs;
  static var tipDescription = "${tr('conntectTip1')}".obs;
  static var isTapClose = true.obs;
  static Future<T?> show<T>(BuildContext context, bool isSuccess,
      {tip_Title = "",
      tip_Description = "",
      tapClose = true,
      isDialog = false}) async {
    isTapClose.value = tapClose;
    resultStatus.value = isSuccess;
    if (tip_Title != "") {
      tipTitle.value = tip_Title;
    } else {
      tipTitle.value = isSuccess
          ? "${tr('self.connect')}${tr('success')}"
          : "${tr('self.connect')}${tr('failure')}";
    }
    if (tip_Description != "") {
      tipDescription.value = tip_Description;
    } else {
      tipDescription.value =
          isSuccess ? tr('conntectTip1') : tr('conntectTip2');
    }

    return showDialog(
        context: context,
        builder: (BuildContext context) {
          return Center(child: ResultConfirm());
        });
    // return Navigator.of(context).push(
    //   PageRouteBuilder(
    //     // 关键
    //     opaque: false,
    //     pageBuilder: (BuildContext context, Animation<double> animation,
    //         Animation<double> secondaryAnimation) {
    //       return ResultConfirm();
    //     },
    //   ),
    // );
  }

  ResultConfirm({super.key});

  final focusNode = FocusNode();
  final controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    // 加个小延迟
    Timer(const Duration(milliseconds: 50), (() {
      focusNode.requestFocus();
    }));

    Future.delayed(const Duration(seconds: 3), () {
      try {
        Navigator.pop(context, true);
      } catch (e) {}
    });

    return Center(
        child: !resultStatus.value
            ? Container(
                padding: const EdgeInsets.all(0),
                width: 320,
                height: 220,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  //设置四周圆角 角度
                  borderRadius: BorderRadius.all(Radius.circular(10.0)),
                  //设置四周边框
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      'images/NFC_failNew.png',
                      width: 120,
                      height: 120,
                    ),
                    const Padding(padding: EdgeInsets.all(2)),
                    Text(tipTitle.value, style: getTipTitle(context)).tr(),
                    TextButton(
                        onPressed: () {
                          Navigator.pop(context, true);
                        },
                        child: Text(tipDescription.value,
                                style: getTipContent(context))
                            .tr()),
                  ],
                ))
            : Container(
                padding: const EdgeInsets.all(0),
                width: 320,
                height: 240,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  //设置四周圆角 角度
                  borderRadius: BorderRadius.all(Radius.circular(10.0)),
                  //设置四周边框
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      'images/NFC_successNew.png',
                      width: 120,
                      height: 120,
                    ),
                    const Padding(padding: EdgeInsets.all(2)),
                    Text(tipTitle.value, style: getTipTitle(context)).tr(),
                    // Text(tipDescription.value,
                    //         style: getTipContent(context))
                    //     .tr(),
                    // SizedBox(
                    //   width: double.infinity, // 宽度值必须设置为double.infinity
                    //   height: 48,
                    //   child: ElevatedButton(
                    //       style: ButtonStyle(
                    //           //定义文本的样式 这里设置的文本颜色，但是是不会起作用的
                    //           textStyle: MaterialStateProperty.all(
                    //               const TextStyle(fontSize: 16)),
                    //           // 设置按钮圆角大小
                    //           shape: MaterialStateProperty.all(
                    //               const RoundedRectangleBorder(
                    //                   borderRadius: BorderRadius.all(
                    //                       Radius.circular(8))))),
                    //       onPressed: () {
                    //         Navigator.pop(context, true);
                    //       },
                    //       child: Text("conntectBtn").tr()),
                    // )
                  ],
                )));
  }
}

TextStyle getTipTitle(context) {
  // 获取当前的语言
  Locale currentLocale = context.locale;

  // 获取语言代码和国家代码
  String languageCode = currentLocale.languageCode;
  TextStyle titleStyle = TextStyle(
      // 文字颜色
      color: const Color.fromRGBO(38, 38, 38, 1),
      fontFamily: 'APPLE MID',
      // none 不显示装饰线条，underline 字体下方，overline 字体上方，lineThrough穿过文字
      decoration: TextDecoration.none,
      // solid 直线，double 双下划线，dotted 虚线，dashed 点下划线，wavy 波浪线
      decorationStyle: TextDecorationStyle.solid,
      // 装饰线的颜色
      decorationColor: Theme.of(context).colorScheme.secondary,
      // 文字大小
      fontSize: languageCode == "en" ? 16 : 20.0,
      // normal 正常，italic 斜体
      fontStyle: FontStyle.normal,
      // 字体的粗细
      fontWeight: FontWeight.w500,
      // 文字间的宽度
      letterSpacing: 1.0,
      // 文本行与行的高度，作为字体大小的倍数（取值1~2，如1.2）
      height: 1,
      //对齐文本的水平线:
      //TextBaseline.alphabetic：文本基线是标准的字母基线
      //TextBaseline.ideographic：文字基线是表意字基线；
      //如果字符本身超出了alphabetic 基线，那么ideograhpic基线位置在字符本身的底部。
      textBaseline: TextBaseline.alphabetic);
  return titleStyle;
}

TextStyle getTipContent(context) {
  // 获取当前的语言
  Locale currentLocale = context.locale;

  // 获取语言代码和国家代码
  String languageCode = currentLocale.languageCode;
  TextStyle titleStyle = TextStyle(
      // 文字颜色
      color: const Color.fromRGBO(18, 80, 123, 1),
      // none 不显示装饰线条，underline 字体下方，overline 字体上方，lineThrough穿过文字
      decoration: TextDecoration.none,
      // solid 直线，double 双下划线，dotted 虚线，dashed 点下划线，wavy 波浪线
      decorationStyle: TextDecorationStyle.solid,
      // 装饰线的颜色
      decorationColor: Theme.of(context).colorScheme.secondary,
      // 文字大小
      fontSize: languageCode == "en" ? 14 : 16.0,
      // normal 正常，italic 斜体
      fontStyle: FontStyle.normal,
      // 字体的粗细
      // fontWeight: FontWeight.w200,
      // 文字间的宽度
      letterSpacing: 1.0,
      // 文本行与行的高度，作为字体大小的倍数（取值1~2，如1.2）
      height: 1,
      //对齐文本的水平线:
      //TextBaseline.alphabetic：文本基线是标准的字母基线
      //TextBaseline.ideographic：文字基线是表意字基线；
      //如果字符本身超出了alphabetic 基线，那么ideograhpic基线位置在字符本身的底部。
      textBaseline: TextBaseline.alphabetic);
  return titleStyle;
}
