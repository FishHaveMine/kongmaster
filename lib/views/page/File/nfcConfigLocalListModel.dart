import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:kong/unit/style.dart';

TextStyle getTitleStyle(context) {
  TextStyle titleStyle = new TextStyle(
      // 文字颜色
      color: Theme.of(context).colorScheme.secondary,
      // none 不显示装饰线条，underline 字体下方，overline 字体上方，lineThrough穿过文字
      decoration: TextDecoration.none,
      // solid 直线，double 双下划线，dotted 虚线，dashed 点下划线，wavy 波浪线
      decorationStyle: TextDecorationStyle.solid,
      // 装饰线的颜色
      decorationColor: Theme.of(context).colorScheme.secondary,
      // 文字大小
      fontSize: 16.0,
      // normal 正常，italic 斜体
      fontStyle: FontStyle.normal,
      // 字体的粗细
      fontWeight: FontWeight.normal,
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

String TimeCheck(value) {
  return value < 10 ? '0' + value.toString() : value.toString();
}

class SendCommentPage extends StatelessWidget {
  static Future<T?> show2<T>(BuildContext context) {
    return Navigator.of(context).push(
      PageRouteBuilder(
        // 关键
        opaque: false,
        pageBuilder: (BuildContext context, Animation<double> animation,
            Animation<double> secondaryAnimation) {
          return SendCommentPage();
        },
      ),
    );
  }

  SendCommentPage({super.key});

  final focusNode = FocusNode();
  final controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    // 加个小延迟
    Timer(const Duration(milliseconds: 50), (() {
      focusNode.requestFocus();
    }));

    return Scaffold(
        // 关键
        backgroundColor: Colors.black.withAlpha((255 * 0.4).toInt()),
        body: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            //撑起上部分
            Expanded(child: GestureDetector(
              onTap: () {
                Navigator.pop(context);
                // Get.back();
              },
            )),

            Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20.0),
                  topRight: Radius.circular(20.0),
                ),
                border: Border(
                  top: BorderSide(color: Colors.white),
                  left: BorderSide(color: Colors.white),
                  right: BorderSide(color: Colors.white),
                  bottom: BorderSide(color: Colors.white),
                ),
              ),
              margin: const EdgeInsets.fromLTRB(0, 25, 0, 0),
              padding: const EdgeInsets.fromLTRB(0, 15, 0, 15),
              width: double.infinity,
              child: Center(
                  child: Text(
                tr('setfilename'),
                style: getBottomSheetTitleStyle(context),
              )),
            ),
            Container(
                padding: const EdgeInsets.fromLTRB(25, 10, 25, 10),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(
                    top: BorderSide(color: Colors.white),
                    left: BorderSide(color: Colors.white),
                    right: BorderSide(color: Colors.white),
                    bottom: BorderSide(color: Colors.white),
                  ),
                ),
                child: TextField(
                  controller: controller,
                  cursorColor: Colors.black,
                  decoration: InputDecoration(
                    hintText: tr('configSettingTipName'),
                  ),
                  focusNode: focusNode,
                  minLines: 1,
                  maxLines: 1,
                )),
            Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(
                    top: BorderSide(color: Colors.white),
                    left: BorderSide(color: Colors.white),
                    right: BorderSide(color: Colors.white),
                    bottom: BorderSide(color: Colors.white),
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(40, 10, 40, 8),
                width: double.infinity,
                child: ElevatedButton(
                    style: ButtonStyle(
                        //定义文本的样式 这里设置的文本颜色，但是是不会起作用的
                        textStyle: MaterialStateProperty.all(
                            const TextStyle(fontSize: 14)),
                        // 设置按钮圆角大小
                        shape: MaterialStateProperty.all(
                            const RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.all(Radius.circular(8))))),
                    onPressed: () {
                      String BackName = controller.text.replaceAll(" ", "");
                      if (BackName == '') {
                        SmartDialog.showToast(tr('configSettingToastName'));
                      } else {
                        Navigator.pop(context, BackName);
                      }
                      // Get.back(result: controller.text);
                    },
                    child: const Text("determine").tr())),
          ],
        ));
  }
}
