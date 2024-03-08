import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:kong/globalData.dart';
import 'package:kong/unit/style.dart';
import 'package:kong/views/page/UserCenter/loginNeed2.dart';

import 'contactUs.dart';
import 'loginNeed1.dart';

// ignore: camel_case_types
class aboutUs extends StatefulWidget {
  const aboutUs({super.key});

  @override
  State<aboutUs> createState() => _aboutUsState();
}

// ignore: camel_case_types
class _aboutUsState extends State<aboutUs> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
            title: const Text('aboutUsTitle').tr(),flexibleSpace: Container(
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
        body: Stack(
          children: [
            Positioned(
                left: 15.w,
                top: 58 + 44,
                child: Container(
                  width: 345.w,
                  height: 600.h,
                  padding: EdgeInsets.fromLTRB(0, 35.h, 0, 0),
                  margin: const EdgeInsets.all(0),
                  alignment: Alignment.topLeft,
                  child: Column(
                    textDirection: TextDirection.ltr,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Center(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisSize: MainAxisSize.max,
                          children: [
                            Center(
                                child: Image.asset(
                              'images/konglogo.png',
                              width: 90,
                            )),
                            const Padding(
                              padding: EdgeInsets.fromLTRB(0, 12, 0, 12),
                            ),
                            Center(
                              child: Text("appTitle",
                                      style: TextStyle(
                                          // 文字颜色
                                          color: Colors.black,
                                          // none 不显示装饰线条，underline 字体下方，overline 字体上方，lineThrough穿过文字
                                          decoration: TextDecoration.none,
                                          // solid 直线，double 双下划线，dotted 虚线，dashed 点下划线，wavy 波浪线
                                          decorationStyle:
                                              TextDecorationStyle.solid,
                                          // 装饰线的颜色
                                          decorationColor: Theme.of(context)
                                              .colorScheme
                                              .secondary,
                                          // 文字大小
                                          fontSize: 16.0,
                                          // normal 正常，italic 斜体
                                          fontStyle: FontStyle.normal,
                                          // 字体的粗细
                                          fontWeight: FontWeight.w600,
                                          // 文字间的宽度
                                          letterSpacing: 1.0,
                                          // 文本行与行的高度，作为字体大小的倍数（取值1~2，如1.2）
                                          height: 1,
                                          //对齐文本的水平线:
                                          //TextBaseline.alphabetic：文本基线是标准的字母基线
                                          //TextBaseline.ideographic：文字基线是表意字基线；
                                          //如果字符本身超出了alphabetic 基线，那么ideograhpic基线位置在字符本身的底部。
                                          textBaseline:
                                              TextBaseline.alphabetic))
                                  .tr(),
                            ),
                            Padding(
                              padding: EdgeInsets.all(2),
                            ),
                            Center(
                              child: Text("v "+version,
                                  style: TextStyle(
                                      // 文字颜色
                                      color: Color.fromRGBO(102,102,96,1),
                                      // none 不显示装饰线条，underline 字体下方，overline 字体上方，lineThrough穿过文字
                                      decoration: TextDecoration.none,
                                      // solid 直线，double 双下划线，dotted 虚线，dashed 点下划线，wavy 波浪线
                                      decorationStyle:
                                          TextDecorationStyle.solid,
                                      // 装饰线的颜色
                                      decorationColor: Theme.of(context)
                                          .colorScheme
                                          .secondary,
                                      // 文字大小
                                      fontSize: 12.0,
                                      // normal 正常，italic 斜体
                                      fontStyle: FontStyle.normal,
                                      // 字体的粗细
                                      fontWeight: FontWeight.w400,
                                      // 文字间的宽度
                                      letterSpacing: 1.0,
                                      // 文本行与行的高度，作为字体大小的倍数（取值1~2，如1.2）
                                      height: 1,
                                      //对齐文本的水平线:
                                      //TextBaseline.alphabetic：文本基线是标准的字母基线
                                      //TextBaseline.ideographic：文字基线是表意字基线；
                                      //如果字符本身超出了alphabetic 基线，那么ideograhpic基线位置在字符本身的底部。
                                      textBaseline: TextBaseline.alphabetic)),
                            ),
                            Padding(
                              padding: EdgeInsets.all(12),
                            ),
                          ],
                        ),
                      ),
                      Card(
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.all(Radius.circular(15.0)),
                        ),
                        // shadowColor: Theme.of(context).shadowColor, // 阴影颜色
                        // elevation: 5, // 阴影高度
                        borderOnForeground:
                            true, // 是否在 child 前绘制 border，默认为 true
                        margin: const EdgeInsets.fromLTRB(5, 5, 5, 5), // 外边距
                        child: Column(
                          children: [
                            ListTile(
                              onTap: () {
                                Get.to(const loginNeed2());
                              },
                              title: Text('aboutUsTitle1',
                                      style: getTipTitle(context))
                                  .tr(),
                              trailing: Wrap(
                                children: const [Icon(Icons.chevron_right)],
                              ),
                            ),
                            Divider(
                              height: 1, // Divider 组件高度
                              thickness: 1, // 分割线线宽，分割线居于 Divider 中心
                              indent: 15, // 分割线左侧间距
                              endIndent: 15, // 分割线右侧间距
                              color: Theme.of(context).backgroundColor, // 分割线颜色
                            ),
                            ListTile(
                              onTap: () {
                                Get.to(const loginNeed1());
                              },
                              title: Text('aboutUsTitle2',
                                      style: getTipTitle(context))
                                  .tr(),
                              trailing: Wrap(
                                children: const [Icon(Icons.chevron_right)],
                              ),
                            ),
                            Divider(
                              height: 1, // Divider 组件高度
                              thickness: 1, // 分割线线宽，分割线居于 Divider 中心
                              indent: 15, // 分割线左侧间距
                              endIndent: 15, // 分割线右侧间距
                              color: Theme.of(context).backgroundColor, // 分割线颜色
                            ),
                            ListTile(
                              onTap: () {
                                Get.to(const contactUs());
                              },
                              title: Text('aboutUsTitle3',
                                      style: getTipTitle(context))
                                  .tr(),
                              trailing: Wrap(
                                children: const [Icon(Icons.chevron_right)],
                              ),
                            ),
                            Divider(
                              height: 1, // Divider 组件高度
                              thickness: 1, // 分割线线宽，分割线居于 Divider 中心
                              indent: 15, // 分割线左侧间距
                              endIndent: 15, // 分割线右侧间距
                              color: Theme.of(context).backgroundColor, // 分割线颜色
                            ),
                          ],
                        ),
                      )
                    ],
                  ),
                ))
          ],
        ));
  }
}
