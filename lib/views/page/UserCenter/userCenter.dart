import 'dart:io';

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:kong/globalData.dart';
import 'package:kong/unit/confirm.dart';
import 'package:kong/unit/style.dart';
import 'package:kong/views/api/Api.dart';
import 'package:kong/views/api/custom_Interceptors.dart';
import 'package:kong/views/login.dart';
import 'package:kong/views/page/VRF/unit/udpUnit.dart';
import 'package:kong/views/public/bottomSelectSheet.dart';
import 'package:kong/views/resetPw.dart';
import 'package:kong/views/welcomeHome.dart';
import 'package:kong/views/wukongHome.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../NFC/ddsHome.dart';
import '../VRF/index.dart';
import 'aboutUs.dart';

// ignore: camel_case_types
class userPage extends StatefulWidget {
  bool showBack;
  userPage({super.key, this.showBack = false});

  @override
  State<userPage> createState() => _userPageState();
}

// ignore: camel_case_types
class _userPageState extends State<userPage> {
  // ignore: non_constant_identifier_names
  HttpUtil HttpUtildio = HttpUtil();
  RxBool isLogin = false.obs;
  // ignore: non_constant_identifier_names
  RxString UserName = "".obs;
  List userInfo = [];
  Map<String, String> laMap = {'zh_CN': '简体中文', 'en_US': 'En'};
  @override
  void initState() {
    super.initState();
    initUserInfo();
  }

  Future<void> initUserInfo() async {
    final prefs = await SharedPreferences.getInstance();
    isLogin.value = prefs.getString('token') != null;
    if (this.isLogin.value == false) {
      Get.off(const loginWeb());
    }
    UserName.value = (prefs.getString('kongLogName'))!;
  }

  Future<void> tolagout() async {
    final prefs = await SharedPreferences.getInstance();
    String? access_token = prefs.getString('token');
    bool isback = await divConfirmDialog(context,
        confirmTitle: '', confirmDescription: tr('layoutWarn'));
    if (isback) {
      SmartDialog.showLoading(msg: tr("layoutTip"));
      final prefs = await SharedPreferences.getInstance();
      try {
        final response = await HttpUtildio.post(Api.LOGINOUT,
            parameters: {token: access_token});
        await prefs.remove('token');
        await prefs.remove('otaToken');

        SmartDialog.dismiss();
        SmartDialog.showToast(tr('layoutTip'));
        // ignore: use_build_context_synchronously
        Get.off(const welcomePgae());
      } catch (e) {
        await prefs.remove('token');
        await prefs.remove('otaToken');

        SmartDialog.dismiss();
        SmartDialog.showToast(tr('layoutTip'));
        // ignore: use_build_context_synchronously
        Get.off(const welcomePgae());
      }
    }
  }

  String limitText(String text, int maxLength) {
    return text.length > maxLength
        ? '${text.substring(0, maxLength)}...'
        : text;
  }

  final publicController _selfController = Get.put(publicController());
  static List _devicetype = [
    tr('welcomeDeviceType1'),
    tr('welcomeDeviceType2'),
    tr('welcomeDeviceType3'),
  ];
  @override
  Widget build(BuildContext context) {
    _devicetype = [
      tr('welcomeDeviceType1'),
      tr('welcomeDeviceType2'),
      tr('welcomeDeviceType3'),
    ];
    // Get MediaQueryData object for current context
    MediaQueryData mediaQueryData = MediaQuery.of(context);

    // Get screen height in logical pixels
    double screenHeight = mediaQueryData.size.height;

    // Get height of app bar
    double appBarHeight = AppBar().preferredSize.height;

    // Calculate remaining height for page content
    double contentHeight = screenHeight - appBarHeight;
    return Scaffold(
        body: Stack(
      children: [
        Positioned(
          left: 0.h,
          top: 0.h,
          child: Container(
            width: 375.w,
            height: 260.h,
            decoration: const BoxDecoration(
              image: DecorationImage(
                  image: AssetImage('images/BG.png'), fit: BoxFit.cover),
            ),
          ),
        ),
        Positioned(
            left: 15.w,
            top: 60.h - 20,
            child: Container(
                width: 345.w,
                height: contentHeight - 102.h,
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
                        padding: const EdgeInsets.fromLTRB(0, 24, 0, 12),
                        child: Wrap(
                          children: [
                            Container(
                              width: 52.w,
                              height: 52.w,
                              decoration: const BoxDecoration(
                                  color: Colors.white,
                                  border: null,
                                  image: DecorationImage(
                                      image: AssetImage(
                                          'images/public/kongSmall.png'),
                                      fit: BoxFit.cover),
                                  shape: BoxShape.circle),
                            ),
                            Container(
                              width: 200.w,
                              height: 52.w,
                              child: Center(
                                child: Text("appTitle",
                                        style: getTitleStyle(context))
                                    .tr(),
                              ),
                            )
                          ],
                        ),
                      ),
                      Card(
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.all(Radius.circular(15.0)),
                        ),
                        shadowColor: Theme.of(context).shadowColor, // 阴影颜色
                        elevation: 3, // 阴影高度
                        borderOnForeground:
                            true, // 是否在 child 前绘制 border，默认为 true
                        margin: const EdgeInsets.fromLTRB(5, 5, 5, 5), // 外边距
                        child: Column(
                          children: [
                            ListTile(
                              onTap: () {
                                changeDeviceType(context);
                              },
                              horizontalTitleGap: 2,
                              leading: Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(10, 10, 0, 10),
                                child: Image.asset(
                                  'images/icon/switch.png',
                                  width: 18,
                                ),
                              ),
                              title: Text('switchdevice',
                                      style: getTipTitle(context))
                                  .tr(),
                              trailing: Wrap(
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                          limitText(
                                              _devicetype[(_selfController
                                                  .showingdevicetype.value)],
                                              12),
                                          style: getSelectConStyle(context))
                                      .tr(),
                                  const Icon(Icons.chevron_right,
                                      size: 24,
                                      color: Color.fromRGBO(153, 153, 153, 1))
                                  // const SizedBox(
                                  //   width: 24,
                                  // )
                                ],
                              ),
                            ),
                            ListTile(
                              onTap: () {
                                changeLocale(context);
                              },
                              horizontalTitleGap: 2,
                              leading: Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(10, 10, 0, 10),
                                child: Image.asset(
                                  'images/icon/la.png',
                                  width: 18,
                                ),
                              ),
                              title: Text('self.language',
                                      style: getTipTitle(context))
                                  .tr(),
                              trailing: Wrap(
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(laMap[context.locale.toString()]!,
                                      style: getSelectConStyle(context)),
                                  // const Icon(Icons.chevron_right)
                                  const SizedBox(
                                    width: 24,
                                  )
                                ],
                              ),
                            ),
                            ListTile(
                              horizontalTitleGap: 2,
                              leading: Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(10, 10, 0, 10),
                                child: Image.asset(
                                  'images/icon/Theme.png',
                                  width: 18,
                                ),
                              ),
                              title: Text('theme', style: getTipTitle(context))
                                  .tr(),
                              trailing: Wrap(
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text('浅色一',
                                      style: getSelectConStyle(context)),
                                  // Icon(Icons.chevron_right)
                                  const SizedBox(
                                    width: 24,
                                  )
                                ],
                              ),
                            ),
                            ListTile(
                              horizontalTitleGap: 2,
                              onTap: () {
                                Get.to(const resetPw());
                              },
                              leading: Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(10, 10, 0, 10),
                                child: Icon(
                                  Icons.password,
                                  color:
                                      Theme.of(context).toggleableActiveColor,
                                  size: 16,
                                ),
                              ),
                              title: Text('passwordReset',
                                      style: getTipTitle(context))
                                  .tr(),
                              trailing: Wrap(
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text('', style: getSelectConStyle(context)),
                                  const Icon(Icons.chevron_right,
                                      size: 24,
                                      color: Color.fromRGBO(153, 153, 153, 1))
                                ],
                              ),
                            ),
                            ListTile(
                              horizontalTitleGap: 2,
                              onTap: () {
                                Get.to(const aboutUs());
                              },
                              leading: Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(10, 10, 0, 10),
                                child: Image.asset(
                                  'images/icon/aboutUs.png',
                                  width: 18,
                                ),
                              ),
                              title:
                                  Text('aboutus', style: getTipTitle(context))
                                      .tr(),
                              trailing: Wrap(
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text('', style: getSelectConStyle(context)),
                                  const Icon(Icons.chevron_right,
                                      size: 24,
                                      color: Color.fromRGBO(153, 153, 153, 1))
                                ],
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
                              horizontalTitleGap: 2,
                              onTap: () {
                                tolagout();
                              },
                              leading: Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(10, 10, 0, 10),
                                child: Image.asset(
                                  'images/icon/layout.png',
                                  width: 18,
                                ),
                              ),
                              title:
                                  Text('layoutTip', style: getTipTitle(context))
                                      .tr(),
                              trailing: Wrap(
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text('', style: getSelectConStyle(context)),
                                  const Icon(Icons.chevron_right,
                                      size: 24,
                                      color: Color.fromRGBO(153, 153, 153, 1))
                                ],
                              ),
                            ),
                          ],
                        ),
                      )
                    ],
                  ),
                ))),
        if (widget.showBack)
          Positioned(
            left: 10,
            top: 56,
            child: IconButton(
              icon: Icon(
                Platform.isAndroid ? Icons.arrow_back : Icons.arrow_back_ios,
                color: Colors.white,
              ),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ),
      ],
    ));
  }
}

class MyClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    var path = Path();
    int cutHeight = 120;
    path.lineTo(0, size.height - cutHeight);
    path.quadraticBezierTo(
        size.width / 2, size.height, size.width, size.height - cutHeight);
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) {
    return false;
  }
}

//一个普通的背景
Container buildContainer(BuildContext context) {
  return Container(
    width: 375.w,
    height: 345.h,
    //背景装饰
    decoration: BoxDecoration(
      //线性渐变
      gradient: LinearGradient(
        //渐变使用到的颜色
        colors: [
          Theme.of(context).colorScheme.secondary,
          Theme.of(context).colorScheme.secondary
        ],
        //开始位置为右上角
        begin: Alignment.topRight,
        //结束位置为左下角
        end: Alignment.bottomLeft,
      ),
    ),
  );
}

Future<void> changeDeviceType(context) async {
  final publicController _selfController = Get.put(publicController());
  Future<sheetBack?> selectedIndex = await showCustomModalBottomSheet(
      isMultiple: false,
      context,
      [
        {
          'label': tr('welcomeDeviceType1'),
          'name': tr('welcomeDeviceType1'),
          'value': 0
        },
        {
          'label': tr('welcomeDeviceType2'),
          'name': tr('welcomeDeviceType2'),
          'value': 1
        },
        {
          'label': tr('welcomeDeviceType3'),
          'name': tr('welcomeDeviceType3'),
          'value': 2
        },
      ],
      baseValue: ['${(_selfController.showingdevicetype)}'],
      titleName: tr('switchdevice'));
  selectedIndex.then((value) => {
        if (value != null)
          {
            _selfController
                .setshowingdevicetype(int.parse(value.baseValue![0])),
            if (value.baseValue![0] == '1')
              {Get.off(const ddsHome())}
            else if (value.baseValue![0] == '2')
              {Get.off(const FlutterBlueApp())}
            else if (value.baseValue![0] == '0')
              {Get.off(const vrfHome())}
          }
      });
}

Future<void> changeLocale(context) async {
  // showDialog(
  //   context: context,
  //   barrierDismissible: false,
  //   builder: (BuildContext context) {
  //     return SimpleDialog(
  //       title: const Text("chooseLangage").tr(),
  //       children: <Widget>[
  //         SimpleDialogOption(
  //           onPressed: () {
  //             EasyLocalization.of(context)?.setLocale(switchLanguage(0));
  //             Navigator.of(context).pop();
  //           },
  //           child: const Text("cn").tr(),
  //         ),
  //         SimpleDialogOption(
  //           onPressed: () {
  //             EasyLocalization.of(context)?.setLocale(switchLanguage(1));
  //             Navigator.of(context).pop();
  //           },
  //           child: const Text("en").tr(),
  //         ),
  //       ],
  //     );
  //   },
  // );

  Future<sheetBack?> selectedIndex = await showCustomModalBottomSheet(
      isMultiple: false,
      context,
      [
        {'label': tr('self.cn'), 'name': tr('self.cn'), 'value': 1},
        {'label': tr('self.en'), 'name': tr('self.en'), 'value': 2},
      ],
      baseValue: ['1'],
      titleName: tr('chooseLangage'));
  selectedIndex.then((value) => {
        if (value != null)
          {
            if (value.baseValue![0] == '1')
              {EasyLocalization.of(context)?.setLocale(switchLanguage(0))}
            else if (value.baseValue![0] == '2')
              {EasyLocalization.of(context)?.setLocale(switchLanguage(1))}
          }
      });
}

Locale switchLanguage(int index) {
  switch (index) {
    case 0:
      return const Locale('zh', 'CN');
    case 1:
      return const Locale('en', 'US');
  }
  return const Locale('en', 'US');
}
