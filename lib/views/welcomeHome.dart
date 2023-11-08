// ignore_for_file: unnecessary_new
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:kong/globalData.dart';
import 'package:kong/unit/style.dart';
import 'package:kong/views/ddsHome.dart';
import 'package:kong/views/login.dart';
import 'package:kong/views/wukongHome.dart';
import 'package:provider/provider.dart';
import '../GetxController/pageStatus.dart';
import 'public/function/index.dart';
// ignore: camel_case_types
class welcomePgae extends StatefulWidget {
  const welcomePgae({super.key});
  @override
  State<welcomePgae> createState() => _welcomePgaeState();
}
// ignore: camel_case_types
class _welcomePgaeState extends State<welcomePgae> {
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
  }
  @override
  Widget build(BuildContext context) {
    context.read<GlobalData>().initLogin();
    return Scaffold(
        body: Stack(
      children: [
        Positioned(
          left: 0.h,
          top: 0.h,
          child: Container(
            width: 375.w,
            height: 281,
            decoration: const BoxDecoration(
              image: DecorationImage(
                  image: AssetImage('images/BG.png'), fit: BoxFit.cover),
            ),
          ),
        ),
        Positioned(
            left: 30.w,
            top: 42,
            child: Container(
              width: 315.w,
              height: 600.h,
              padding: EdgeInsets.fromLTRB(0, 35.h, 0, 0),
              margin: const EdgeInsets.all(0),
              alignment: Alignment.topLeft,
              child: Column(
                textDirection: TextDirection.ltr,
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(0, 0, 0, 16.h),
                    child: Wrap(
                      children: [
                        Container(
                          width: 52.w,
                          height: 52.w,
                          decoration: BoxDecoration(
                              color: Colors.white,
                              border: Border.all(
                                color: Colors.white,
                                width: 1,
                              ),
                              image: const DecorationImage(
                                  image: AssetImage('images/public/kong.png'),
                                  fit: BoxFit.cover),
                              shape: BoxShape.circle),
                        ),
                        // SizedBox(
                        //   width: 200.w,
                        //   height: 60.w,
                        //   child: Center(
                        //     child:
                        //         Text("appTitle", style: getTitleStyle(context))
                        //             .tr(),
                        //   ),
                        // )
                      ],
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(0, 0, 0, 8.h),
                    child: Text(
                      "welcomeTip1",
                      style: getTitleStyle(context),
                    ).tr(),
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(0, 0, 0, 20.h),
                    child: Text("welcomeTip2",
                            style: TextStyle(
                                // 文字颜色
                                color: const Color.fromARGB(185, 255, 255, 255),
                                // none 不显示装饰线条，underline 字体下方，overline 字体上方，lineThrough穿过文字
                                decoration: TextDecoration.none,
                                // solid 直线，double 双下划线，dotted 虚线，dashed 点下划线，wavy 波浪线
                                decorationStyle: TextDecorationStyle.solid,
                                // 装饰线的颜色
                                decorationColor:
                                    Theme.of(context).colorScheme.secondary,
                                // 文字大小
                                fontSize: 14.0,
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
                                textBaseline: TextBaseline.alphabetic))
                        .tr(),
                  ),
                  _cardPage(
                    onBack: () {
                      context.read<GlobalData>().initLogin();
                      // initUserInfo();
                    },
                  )
                ],
              ),
            )),
        if (!context.watch<GlobalData>().isLogin)
          Positioned(
            right: 24.w,
            top: 40,
            child: TextButton(
              onPressed: () {
                Get.to(const loginWeb())!
                    .then((value) => {context.read<GlobalData>().initLogin()});
              },
              child: const Text(
                'self.login',
                style: TextStyle(color: Colors.white, fontSize: 16),
              ).tr(),
            ),
          ),
         if (context.watch<GlobalData>().isLogin)
          Positioned(
            right: 24.w,
            top: 40,
            child: IconButton(
              onPressed: () {
               loadTheBaseMsg(context);
              },
              icon: Icon(Icons.refresh,color: Colors.white,),
            ),
          ),
        Positioned(
          right: 15.w,
          bottom: 5.h,
          child: Text(
            'v  '+version,
            style: TextStyle(color: Colors.black, fontSize: 12),
          ),
        )
      ],
    ));
  }
}
class _cardPage extends StatelessWidget {
  _cardPage({
    super.key,
    required this.onBack,
  });
  late final VoidCallback onBack;
  List<String> deviceType = ['DDS', 'WUKONG'];
  List<Widget> _deviceTypePage(context) {
    List<Widget> list = [];
    for (int index = 0; index < deviceType.length; index++) {
      list.add(
        Card(
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(8.0)),
          ),
          shadowColor: Theme.of(context).shadowColor, // 阴影颜色
          elevation: 8, // 阴影高度
          borderOnForeground: true, // 是否在 child 前绘制 border，默认为 true
          margin: const EdgeInsets.fromLTRB(5, 5, 5, 25), // 外边距
          child: SizedBox(
              width: 315.w,
              // height: 180,
              child: Wrap(
                children: [
                  GestureDetector(
                    onTap: () {
                      if (!Provider.of<GlobalData>(context, listen: false)
                          .isLogin) {
                        Get.to(const loginWeb());
                        return;
                      } else {
                        var toPage;
                        switch (index) {
                          case 0:
                            Get.put(pageStatusController()).setPageStatus(0);
                            toPage = ddsHome();
                            break;
                          case 1:
                            toPage = HomePage();
                            break;
                          case 2:
                            Get.put(pageStatusController()).setPageStatus(1);
                            toPage = ddsHome();
                            break;
                          default:
                        }
                        Get.to(toPage)!.then((value) => onBack());
                      }
                    },
                    child: Container(
                        width: 155.w,
                        // height: 180,
                        alignment: Alignment.topLeft,
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            textDirection: TextDirection.ltr,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Padding(
                                padding: const EdgeInsets.fromLTRB(0, 0, 0, 8),
                                child: Text(
                                  "welcomeDeviceType${index + 1}",
                                  textAlign: TextAlign.left,
                                  style: TextStyle(
                                      // 文字颜色
                                      color: Theme.of(context).primaryColor,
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
                                      fontSize: 18.0,
                                      // normal 正常，italic 斜体
                                      fontStyle: FontStyle.normal,
                                      // 字体的粗细
                                      fontWeight: FontWeight.bold,
                                      // 文字间的宽度
                                      letterSpacing: 1.5,
                                      // 文本行与行的高度，作为字体大小的倍数（取值1~2，如1.2）
                                      height: 1,
                                      //对齐文本的水平线:
                                      textBaseline: TextBaseline.alphabetic),
                                ).tr(),
                              ),
                              Padding(
                                  padding:
                                      const EdgeInsets.fromLTRB(0, 0, 0, 20),
                                  child: Text(
                                    "welcomeDeviceTitle${index + 1}",
                                    style: TextStyle(
                                        // 文字颜色
                                        color: Theme.of(context).hintColor,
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
                                        fontSize: 14.0,
                                        // normal 正常，italic 斜体
                                        fontStyle: FontStyle.normal,
                                        // 字体的粗细
                                        fontWeight: FontWeight.normal,
                                        // 文字间的宽度
                                        letterSpacing: 1,
                                        // 文本行与行的高度，作为字体大小的倍数（取值1~2，如1.2）
                                        height: 1.5,
                                        //对齐文本的水平线:
                                        textBaseline: TextBaseline.alphabetic),
                                  ).tr()),
                              Container(
                                  //设置 child 居中
                                  alignment: Alignment.center,
                                  height: 28,
                                  width: tr('welcomeDeviceBtn').length * 22,
                                  //边框设置
                                  decoration: new BoxDecoration(
                                    //背景
                                    color: Colors.white,
                                    //设置四周圆角 角度
                                    borderRadius: const BorderRadius.all(
                                        Radius.circular(14.0)),
                                    //设置四周边框
                                    border: new Border.all(
                                        width: 1, color: Theme.of(context).dividerColor),
                                  ),
                                  child: Center(
                                    child: Wrap(
                                      children: [
                                        Padding(
                                          padding: const EdgeInsets.fromLTRB(
                                              0, 2.5, 0, 0),
                                          child: Text("welcomeDeviceBtn",
                                                  textAlign: TextAlign.center,
                                                  textDirection:
                                                      TextDirection.rtl,
                                                  style: TextStyle(
                                                      // 文字颜色
                                                      fontFamily: 'PingFangSC-Regular',
                                                      color: Theme.of(context)
                                                          .primaryColor,
                                                      // none 不显示装饰线条，underline 字体下方，overline 字体上方，lineThrough穿过文字
                                                      decoration:
                                                          TextDecoration.none,
                                                      // solid 直线，double 双下划线，dotted 虚线，dashed 点下划线，wavy 波浪线
                                                      decorationStyle:
                                                          TextDecorationStyle
                                                              .solid,
                                                      // 装饰线的颜色
                                                      decorationColor:
                                                          Theme.of(context)
                                                              .colorScheme
                                                              .secondary,
                                                      // 文字大小
                                                      fontSize: 12.0,
                                                      // normal 正常，italic 斜体
                                                      fontStyle:
                                                          FontStyle.normal,
                                                      // 字体的粗细
                                                      fontWeight:
                                                          FontWeight.normal,
                                                      // 文字间的宽度
                                                      letterSpacing: 1.0,
                                                      // 文本行与行的高度，作为字体大小的倍数（取值1~2，如1.2）
                                                      height: 1,
                                                      //对齐文本的水平线:
                                                      textBaseline: TextBaseline
                                                          .alphabetic))
                                              .tr(),
                                        ),
                                        const Icon(Icons.chevron_right,
                                            size: 14)
                                      ],
                                    ),
                                  )),
                            ],
                          ),
                        )),
                  ),
                  SizedBox(
                      width: 130.w,
                      height: 140,
                      child: Stack(children: [
                        Positioned(
                            left: 0,
                            top: 0,
                            child: SizedBox(
                              width: 130.w,
                              height: 140,
                              child: Center(
                                child: Image.asset(
                                  'images/public/${deviceType[index]}.png',
                                  height: deviceType[index] == 'DDS'? 65 : 50,
                                ),
                              ),
                            )),
                        Positioned(
                            left: 40.w,
                            bottom: 20,
                            child: Container(
                              width: 40.w,
                              height: 0,
                              decoration: const BoxDecoration(
                                color: Color(0xFFD8D8D8),
                                boxShadow: [
                                  BoxShadow(
                                    color: Color(0xFFD8D8D8), // 阴影的颜色
                                    offset: Offset(0, -10), // 阴影与容器的距离
                                    blurRadius: 5.0, // 高斯的标准偏差与盒子的形状卷积。
                                    spreadRadius: 1.0, // 在应用模糊之前，框应该膨胀的量。
                                  ),
                                ],
                              ),
                            ))
                      ]))
                ],
              )),
        ),
      );
    }
    return list;
  }
  @override
  Widget build(BuildContext context) {
    return SizedBox(
        width: 345.w,
        height: 600.h - 100.h - 280,
        child: Scrollbar(
            child: SingleChildScrollView(
                child: Column(
          children: _deviceTypePage(context),
        ))));
  }
}
