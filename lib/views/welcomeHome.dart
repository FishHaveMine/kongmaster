// ignore_for_file: unnecessary_new

import 'dart:io';

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:kong/globalData.dart';
import 'package:kong/unit/style.dart';
import 'package:kong/views/login.dart';
import 'package:kong/views/page/NFC/ddsHome.dart';

import 'package:kong/views/page/UserCenter/userCenter.dart';
import 'package:kong/views/wukongHome.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../GetxController/pageStatus.dart';
import '../unit/confirm.dart';
import 'page/VRF/index.dart';
import 'public/function/index.dart';
import 'testPage/StackedBar100Chart.dart';

// ignore: camel_case_types
class welcomePgae extends StatefulWidget {
  const welcomePgae({super.key});
  @override
  State<welcomePgae> createState() => _welcomePgaeState();
}

// ignore: camel_case_types
class _welcomePgaeState extends State<welcomePgae> {
  static const platform = MethodChannel('samples.flutter.dev/battery');
  // Get battery level.
  String _batteryLevel = 'battery';
  Future<void> _getBatteryLevel() async {
    Get.to(barCharts());
    // String batteryLevel;
    // try {
    //   var result = await platform.invokeMethod('getLongParse');
    //   batteryLevel = '$result';
    // } on PlatformException catch (e) {
    //   batteryLevel = "Failed to get battery level: '${e.message}'.";
    // }
    // setState(() {
    //   _batteryLevel = batteryLevel;
    // });
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    getAppVersion(context);
    checkversion(context);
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
            height: 281 + 44,
            decoration: const BoxDecoration(
              image: DecorationImage(
                  image: AssetImage('images/BG.png'), fit: BoxFit.cover),
            ),
          ),
        ),
        Positioned(
            left: 30.w,
            top: 42 + 44,
            child: Container(
                width: 315.w,
                height: 560.h - (42 + 65),
                padding: EdgeInsets.fromLTRB(0, 35.h, 0, 0),
                margin: const EdgeInsets.all(0),
                alignment: Alignment.topLeft,
                child: SingleChildScrollView(
                  child: Column(
                    textDirection: TextDirection.ltr,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(0, 0, 0, 16),
                        child: Wrap(
                          children: [
                            GestureDetector(
                                onTap: () async {
                                  // Get.to(userPage(showBack:true));
                                  Navigator.of(context).push(
                                    CupertinoPageRoute(
                                      builder: (context) =>
                                          userPage(showBack: true),
                                    ),
                                  );
                                },
                                child: Row(
                                  children: [
                                    Container(
                                      width: 52.w,
                                      height: 52.w,
                                      decoration: const BoxDecoration(
                                          color: Colors.white,
                                          border: null,
                                          image: DecorationImage(
                                              alignment: Alignment.bottomCenter,
                                              image: AssetImage(
                                                  'images/public/kongSmall.png'),
                                              fit: BoxFit.cover),
                                          shape: BoxShape.circle),
                                    ),
                                    const Padding(padding: EdgeInsets.all(8)),

                                    // TextButton(onPressed: (){_getBatteryLevel();}, child: Text(_batteryLevel)),
                                    if (context.watch<GlobalData>().isLogin)
                                      Text(
                                        context.watch<GlobalData>().UserNmae,
                                        style: getTitleStyle(context),
                                      )
                                  ],
                                )),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(0, 0, 0, 8),
                        child: Text(
                          tr("welcomeTip1"),
                          style: getTitleStyle(context),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(0, 0, 0, 20),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 375.w - 80,
                              child: Text("welcomeTip2",
                                      style: TextStyle(
                                          // 文字颜色
                                          color: const Color.fromARGB(
                                              185, 255, 255, 255),
                                          fontFamily: 'APPLE MID',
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
                                          fontWeight: FontWeight.w400,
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
                            )
                          ],
                        ),
                      ),
                      _cardPage(
                        onBack: () {
                          context.read<GlobalData>().initLogin();
                          // initUserInfo();
                        },
                      ),
                    ],
                  ),
                ))),
        if (!context.watch<GlobalData>().isLogin)
          Positioned(
            right: 5.w,
            top: 60,
            child: TextButton(
              onPressed: () {
                Get.to(const loginWeb())!.then((value) => {
                      getAppVersion(context),
                      context.read<GlobalData>().initLogin()
                    });
              },
              child: const Text(
                'self.login',
                style: TextStyle(color: Colors.white, fontSize: 16),
              ).tr(),
            ),
          ),
        if (context.watch<GlobalData>().isLogin)
          Positioned(
            right: 5.w,
            top: 60,
            child: IconButton(
              onPressed: () async {
                bool isget = await divConfirmDialog(context,
                    confirmDescription: tr('loadTheBaseMsg'));
                if (isget) {
                  await getAppVersion(context);
                  loadTheBaseMsg(context);
                }
              },
              icon: const Icon(
                Icons.refresh,
                color: Colors.white,
              ),
            ),
          ),
        Positioned(
          right: 0.w,
          bottom: 0.h,
          child: Container(
            width: 720.w,
            padding: EdgeInsets.fromLTRB(10.w, 10.w, 15.w, 10.w),
            color: const Color.fromRGBO(249, 249, 249, 1),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${tr("internalVersion")}  $externalVersion($internalVersion)',
                  style: const TextStyle(color: Colors.black, fontSize: 12),
                ),
                const SizedBox(
                  height: 5,
                ),
                GestureDetector(
                    onTap: () async {
                      try {
                        String filePath = 'https://beian.miit.gov.cn/';
                        if (await canLaunch(filePath)) {
                          await launch(filePath);
                        } else {
                          print('无法打开文件：$filePath');
                        }
                      } catch (e) {}
                    },
                    child: const Text(
                      '备案号：粤ICP备15025917号-10A',
                      style: TextStyle(color: Colors.black, fontSize: 12),
                    )),
              ],
            ),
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
  List<String> deviceType = ['DDS'];

  final publicController _selfController = Get.put(publicController());
  List<Widget> _deviceTypePage(context, languageCode) {
    List<Widget> list = [];
    for (int index = 0; index < deviceType.length; index++) {
      list.add(
        Card(
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(8.0)),
          ),
          shadowColor: Theme.of(context).shadowColor, // 阴影颜色
          elevation: 3, // 阴影高度
          borderOnForeground: true, // 是否在 child 前绘制 border，默认为 true
          margin: const EdgeInsets.fromLTRB(5, 5, 5, 25), // 外边距
          child: SizedBox(
              width: 345.w,
              // height: 180,
              child: Wrap(
                children: [
                  GestureDetector(
                    onTap: () async {
                      if (!Provider.of<GlobalData>(context, listen: false)
                          .isLogin) {
                        Get.to(const loginWeb())!.then((value) => {
                              getAppVersion(context),
                              context.read<GlobalData>().initLogin()
                            });
                        return;
                      } else {
                        var toPage;
                        switch (index) {
                          case 1:
                            _selfController.setshowingdevicetype(1);
                            Get.put(pageStatusController()).setPageStatus(1);
                            toPage = const ddsHome();
                            break;
                          case 2:
                            _selfController.setshowingdevicetype(2);
                            toPage = const FlutterBlueApp();
                            break;
                          case 0:
                            _selfController.setshowingdevicetype(0);
                            Get.put(pageStatusController()).setPageStatus(0);
                            toPage = const vrfHome();
                            break;
                          default:
                        }

                        // Get.to(toPage)!.then((value) => onBack());

                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => toPage),
                        );

                        //          var mockDate = wukong_mockDate;
                        // Get.put(deviceConfigController())
                        //     .saveTheConfig(mockDate);
                        // var dataBack = await Get.to(RegisterFormGetx());
                        // print(dataBack);

                        // await Navigator.of(context).push(
                        //   CupertinoPageRoute(
                        //     builder: (context) => toPage,
                        //   ),
                        // );
                        // onBack();
                        // if (index == 1) {
                        //   var mockDate = wukong_mockDate;
                        //   Get.put(deviceConfigController())
                        //       .saveTheConfig(mockDate);
                        //   var dataBack = await Get.to(RegisterFormGetx());
                        //   print(dataBack);
                        // } else {
                        //   Get.to(toPage)!.then((value) => onBack());
                        // }
                      }
                    },
                    child: Container(
                        width: 185.w,
                        // height: 180,
                        alignment: Alignment.topLeft,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 20, 10, 20),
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
                                      fontFamily: 'APPLE MID',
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
                                        fontFamily: 'APPLE MID',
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
                                        fontSize:
                                            languageCode == "en" ? 10 : 14.0,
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
                                        width: 1,
                                        color:
                                            const Color.fromARGB(40, 0, 0, 0)),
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
                                                      fontFamily:
                                                          'PingFangSC-Regular',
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
                      width: 110.w,
                      height: 140,
                      child: Stack(children: [
                        Positioned(
                            left: 0,
                            top: 0,
                            child: SizedBox(
                              width: 110.w,
                              height: 140,
                              child: Center(
                                child: Image.asset(
                                  'images/public/${deviceType[index]}.png',
                                  height:
                                      deviceType[index] != 'WUKONG' ? 65 : 50,
                                ),
                              ),
                            )),
                        Positioned(
                            left: 45.w,
                            bottom: 10,
                            child: Container(
                              width: 40.w,
                              height: 0,
                              decoration: const BoxDecoration(
                                color: Color.fromARGB(255, 249, 249, 249),
                                boxShadow: [
                                  BoxShadow(
                                    color: Color.fromRGBO(
                                        154, 154, 154, 0.58), // 阴影的颜色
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
    // 获取当前的语言
    Locale currentLocale = context.locale;

    // 获取语言代码和国家代码
    String languageCode = currentLocale.languageCode ?? "";
    deviceType = ['VRF', 'DDS', 'WUKONG'];
    return SizedBox(
        width: 345.w,
        height: 560.h - 350 - (Platform.isAndroid ? 0.w : 20.w),
        child: Scrollbar(
            child: SingleChildScrollView(
                child: Column(
          children: _deviceTypePage(context, languageCode),
        ))));
  }
}
