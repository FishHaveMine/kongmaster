import 'dart:convert';

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_nfc_kit/flutter_nfc_kit.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:kong/GetxController/pageStatus.dart';
import 'package:kong/nfc_manager/src/nfc_manager/nfc_manager.dart';
import 'package:kong/views/page/NFC/nfcConfig/nfcConfigForm.dart';
import 'package:kong/views/page/NFC/page/connect/connect.dart';
import 'package:kong/views/page/NFC/page/ddssettting/index.dart';
import 'package:wifi_iot/wifi_iot.dart';

class nfcIndexView extends StatefulWidget {
  const nfcIndexView({super.key});

  @override
  State<nfcIndexView> createState() => _nfcIndexViewState();
}

class _nfcIndexViewState extends State<nfcIndexView> {
  final _pageStatus = Get.put(pageStatusController());
  int _status = 0;

  Future<String?> getWiFiAPState() async {
    String? ssid = '';
    bool isEnabled = await WiFiForIoTPlugin.isEnabled();

    bool isConnected = await WiFiForIoTPlugin.isConnected();
    if (isEnabled && isConnected) {
      ssid = await WiFiForIoTPlugin.getSSID();
    }
    return ssid!;
  }

  bool _nfcSupported = false;
  bool _nfcEnabled = false;

  @override
  void initState() {
    super.initState();
    clearNFC();
    setState(() {
      _status = 0;
    });
  }

  clearNFC() async {
    try {
      await FlutterNfcKit.finish();
      // iOS only: show alert/error message on finish
      await FlutterNfcKit.finish(iosAlertMessage: "Success");
      // or
      await FlutterNfcKit.finish(iosErrorMessage: "Failed");
    } catch (e) {
      print('释放NFC资源失败：${e}');
    }
  }

  var mockJson = {
    "sn": "CCMDDSEE0EFE0FB27D160F11B53E6E",
    "eth": {
      "ip": [192, 168, 100, 185],
      "netmask": [255, 255, 255, 0],
      "gw": [192, 168, 100, 1],
      "mac": [192, 73, 239, 232, 129, 3],
      "dhcp": 0
    },
    "wifi": {
      "on": 0,
      "mo": 0,
      "ap": {
        "ssid": "dds_c049efe88103",
        "password": "12345678",
        "am": 4,
        "mac": [192, 73, 239, 232, 129, 1]
      },
      "sta": {
        "ssid": "kong_wifi",
        "password": "12345678",
        "mac": [192, 73, 239, 232, 129, 0]
      }
    },
    "bacnet": {
      "devName": "kong_dds",
      "devInstance": 43210,
      "bbmdEnable": 0,
      "bbmdPort": 48562,
      "bbmdTTL": 300,
      "bbmdIP": [192, 168, 100, 66]
    },
    "system": {"pincode": "123AB@ab"},
    "modbus": {
      "baud": 9600,
      "parity": 0,
      "stopbit": 1,
      "reqDelay": 10,
      "respTimeout": 100
    },
    "kongbus": {
      "baud": 9600,
      "parity": 0,
      "stopbit": 1,
      "reqDelay": 10,
      "respTimeout": 100
    },
    "uptime": "202304171041498"
  };

  toMockJson() async {
    var dataBack = await Get.to(nfcConfigEditForm(
      JsonString: json.encode(mockJson),
      isOnLine: true,
    ));
    print(dataBack);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
            left: 0.h,
            top: 0.h,
            child: Container(
              width: 365.w,
              height: 575.h - 56 - 30,
              padding: const EdgeInsets.fromLTRB(0, 20, 0, 0),
              margin: const EdgeInsets.all(0),
              decoration: BoxDecoration(
                color: Theme.of(context).backgroundColor,
                //设置四周圆角 角度
                borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(0.0),
                    topRight: Radius.circular(0.0)),
                //设置四周边框
                border: Border.all(width: 1, color: Colors.transparent),
              ),
              alignment: Alignment.topLeft,
              child: Scrollbar(
                child: Container(
                  width: 365.w,
                  padding: EdgeInsets.fromLTRB(11.w, 0, 11.w, 0),
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.all(15),
                    child: Column(
                        textDirection: TextDirection.ltr,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: _status!! == 0
                            ? [
                                Container(
                                  child: Text("DDS_indexTitle1",
                                          style: getMainTitleStyle(context))
                                      .tr(),
                                ),
                                const Padding(
                                    padding:
                                        EdgeInsets.only(top: 0, bottom: 18)),
                                SizedBox(
                                    width: double
                                        .infinity, // 宽度值必须设置为double.infinity
                                    child: Container(
                                        padding: const EdgeInsets.fromLTRB(
                                            11, 0, 11, 0),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          //设置四周圆角 角度
                                          borderRadius: const BorderRadius.all(
                                              Radius.circular(4.0)),
                                          //设置四周边框
                                          border: Border.all(
                                              width: 1,
                                              color: Colors.transparent),
                                        ),
                                        child: ListTile(
                                          onTap: () {
                                            // toMockJson();
                                            Navigator.push(
                                              context,
                                              CupertinoPageRoute(
                                                builder: (context) =>
                                                    NFCConnectPage(
                                                        isAutoComply: false),
                                                settings: const RouteSettings(
                                                    name: 'NFCConnectPage'),
                                              ),
                                            );
                                          },
                                          title: Row(
                                            children: [
                                              Container(
                                                width: 32,
                                                height: 32,
                                                // padding: const EdgeInsets.all(7),
                                                margin:
                                                    const EdgeInsets.fromLTRB(
                                                        0, 0, 10, 0),
                                                decoration: BoxDecoration(
                                                  color: Theme.of(context)
                                                      .colorScheme
                                                      .secondary,
                                                  //设置四周圆角 角度
                                                  borderRadius:
                                                      const BorderRadius.all(
                                                          Radius.circular(5.0)),
                                                  //设置四周边框
                                                  border: Border.all(
                                                      width: 1,
                                                      color:
                                                          Colors.transparent),
                                                ),
                                                child: const Icon(
                                                    Icons.settings,
                                                    color: Colors.white),
                                              ),
                                              Text("DDS_indexBtn1",
                                                      style: getTitleStyle(
                                                          context))
                                                  .tr()
                                            ],
                                          ),
                                          trailing: const Icon(
                                              Icons.keyboard_arrow_right,
                                              size: 18,
                                              color:
                                                  Color.fromRGBO(0, 0, 0, 1)),
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                  horizontal: 0.0),
                                        ))),
                                const Padding(
                                    padding:
                                        EdgeInsets.only(top: 0, bottom: 40)),
                                Container(
                                  child: Text("DDS_indexTitle3",
                                          style: getMainTitleStyle(context))
                                      .tr(),
                                ),
                                const Padding(
                                    padding:
                                        EdgeInsets.only(top: 0, bottom: 18)),
                                SizedBox(
                                    width: double
                                        .infinity, // 宽度值必须设置为double.infinity
                                    child: Container(
                                        padding: const EdgeInsets.fromLTRB(
                                            11, 0, 11, 0),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          //设置四周圆角 角度
                                          borderRadius: const BorderRadius.all(
                                              Radius.circular(4.0)),
                                          //设置四周边框
                                          border: Border.all(
                                              width: 1,
                                              color: Colors.transparent),
                                        ),
                                        child: ListTile(
                                          onTap: () async {
                                            var Setting = {};
                                            try {
                                              WiFiForIoTPlugin.forceWifiUsage(
                                                  true);
                                            } catch (e) {
                                              print(e);
                                            }
                                            Setting['httpAddress'] =
                                                '192.168.4.1';
                                            Setting['mock'] = false;
                                            Get.offAll(ddssettting(
                                              Setting: json.encode(Setting),
                                            ));
                                            //添加判断是否已经连接WiFi
                                            // String? wifiAPState =
                                            //     await getWiFiAPState();
                                            // if (wifiAPState == '') {
                                            //   Navigator.push(
                                            //     context,
                                            //     MaterialPageRoute(
                                            //       builder: (context) =>
                                            //           NFCConnectPage(
                                            //               isAutoComply: true),
                                            //       settings: const RouteSettings(
                                            //           name: 'NFCConnectPage'),
                                            //     ),
                                            //   );
                                            // } else {
                                            //   var Setting = {};
                                            //   try {
                                            //     WiFiForIoTPlugin.forceWifiUsage(
                                            //         true);
                                            //   } catch (e) {
                                            //     print(e);
                                            //   }
                                            //   Setting['httpAddress'] =
                                            //       '192.168.4.1';
                                            //   Setting['mock'] = false;
                                            //   Get.offAll(ddssettting(
                                            //     Setting: json.encode(Setting),
                                            //   ));
                                            // }
                                          },
                                          title: Row(
                                            children: [
                                              Container(
                                                width: 32,
                                                height: 32,
                                                // padding: const EdgeInsets.all(7),
                                                margin:
                                                    const EdgeInsets.fromLTRB(
                                                        0, 0, 10, 0),
                                                decoration: BoxDecoration(
                                                  color: Theme.of(context)
                                                      .colorScheme
                                                      .secondary,
                                                  //设置四周圆角 角度
                                                  borderRadius:
                                                      const BorderRadius.all(
                                                          Radius.circular(5.0)),
                                                  //设置四周边框
                                                  border: Border.all(
                                                      width: 1,
                                                      color:
                                                          Colors.transparent),
                                                ),
                                                child: const Icon(Icons.wifi,
                                                    color: Colors.white),
                                              ),
                                              Text("DDS_indexBtn2",
                                                      style: getTitleStyle(
                                                          context))
                                                  .tr()
                                            ],
                                          ),
                                          trailing: const Icon(
                                              Icons.keyboard_arrow_right,
                                              size: 18,
                                              color:
                                                  Color.fromRGBO(0, 0, 0, 1)),
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                  horizontal: 0.0),
                                        ))),
                                const Padding(
                                    padding:
                                        EdgeInsets.only(top: 0, bottom: 8)),
                                SizedBox(
                                    width: double
                                        .infinity, // 宽度值必须设置为double.infinity
                                    child: Container(
                                        padding: const EdgeInsets.fromLTRB(
                                            11, 0, 11, 0),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          //设置四周圆角 角度
                                          borderRadius: const BorderRadius.all(
                                              Radius.circular(4.0)),
                                          //设置四周边框
                                          border: Border.all(
                                              width: 1,
                                              color: Colors.transparent),
                                        ),
                                        child: ListTile(
                                          onTap: () async {
                                            var dataBack = await Get.to(
                                                ddssettting(
                                                    Setting: json.encode(
                                                        {'mock': true})));
                                          },
                                          title: Row(
                                            children: [
                                              Container(
                                                width: 32,
                                                height: 32,
                                                // padding: const EdgeInsets.all(7),
                                                margin:
                                                    const EdgeInsets.fromLTRB(
                                                        0, 0, 10, 0),
                                                decoration: BoxDecoration(
                                                  color: Theme.of(context)
                                                      .colorScheme
                                                      .secondary,
                                                  //设置四周圆角 角度
                                                  borderRadius:
                                                      const BorderRadius.all(
                                                          Radius.circular(5.0)),
                                                  //设置四周边框
                                                  border: Border.all(
                                                      width: 1,
                                                      color:
                                                          Colors.transparent),
                                                ),
                                                child: const Icon(
                                                    Icons.tune_sharp,
                                                    color: Colors.white),
                                              ),
                                              Text("DDS_indexBtn4",
                                                      style: getTitleStyle(
                                                          context))
                                                  .tr()
                                            ],
                                          ),
                                          trailing: const Icon(
                                              Icons.keyboard_arrow_right,
                                              size: 18,
                                              color:
                                                  Color.fromRGBO(0, 0, 0, 1)),
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                  horizontal: 0.0),
                                        ))),
                                const Padding(
                                    padding:
                                        EdgeInsets.only(top: 0, bottom: 40)),
                                Text("DDS_indexTitle2",
                                        style: getMainTitleStyle(context))
                                    .tr(),
                                const Padding(
                                    padding:
                                        EdgeInsets.only(top: 0, bottom: 15)),
                                SizedBox(
                                    width: double
                                        .infinity, // 宽度值必须设置为double.infinity
                                    child: Container(
                                        padding: const EdgeInsets.fromLTRB(
                                            11, 0, 11, 0),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          //设置四周圆角 角度
                                          borderRadius: const BorderRadius.all(
                                              Radius.circular(4.0)),
                                          //设置四周边框
                                          border: Border.all(
                                              width: 1,
                                              color: Colors.transparent),
                                        ),
                                        child: ListTile(
                                          onTap: () {
                                            Navigator.of(context)
                                                .pushNamed('/nfcConfigList');
                                          },
                                          title: Row(
                                            children: [
                                              Container(
                                                width: 32,
                                                height: 32,
                                                // padding: const EdgeInsets.all(7),
                                                margin:
                                                    const EdgeInsets.fromLTRB(
                                                        0, 0, 10, 0),
                                                decoration: BoxDecoration(
                                                  color: Theme.of(context)
                                                      .colorScheme
                                                      .secondary,
                                                  //设置四周圆角 角度
                                                  borderRadius:
                                                      const BorderRadius.all(
                                                          Radius.circular(5.0)),
                                                  //设置四周边框
                                                  border: Border.all(
                                                      width: 1,
                                                      color:
                                                          Colors.transparent),
                                                ),
                                                child: const Icon(
                                                    Icons.rss_feed,
                                                    color: Colors.white),
                                              ),
                                              Text("DDS_indexBtn3",
                                                      style: getTitleStyle(
                                                          context))
                                                  .tr()
                                            ],
                                          ),
                                          trailing: const Icon(
                                              Icons.keyboard_arrow_right,
                                              size: 18,
                                              color:
                                                  Color.fromRGBO(0, 0, 0, 1)),
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                  horizontal: 0.0),
                                        ))),
                              ]
                            : [
                                Container(
                                  child: Text("DDS_indexTitle1",
                                          style: getMainTitleStyle(context))
                                      .tr(),
                                ),
                                const Padding(
                                    padding:
                                        EdgeInsets.only(top: 0, bottom: 18)),
                                SizedBox(
                                    width: double
                                        .infinity, // 宽度值必须设置为double.infinity
                                    child: Container(
                                        padding: const EdgeInsets.fromLTRB(
                                            11, 0, 11, 0),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          //设置四周圆角 角度
                                          borderRadius: const BorderRadius.all(
                                              Radius.circular(4.0)),
                                          //设置四周边框
                                          border: Border.all(
                                              width: 1,
                                              color: Colors.transparent),
                                        ),
                                        child: ListTile(
                                          onTap: () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) =>
                                                    NFCConnectPage(
                                                        isAutoComply: false),
                                                settings: const RouteSettings(
                                                    name: 'NFCConnectPage'),
                                              ),
                                            );
                                          },
                                          title: Row(
                                            children: [
                                              Container(
                                                width: 32,
                                                height: 32,
                                                // padding: const EdgeInsets.all(7),
                                                margin:
                                                    const EdgeInsets.fromLTRB(
                                                        0, 0, 10, 0),
                                                decoration: BoxDecoration(
                                                  color: Theme.of(context)
                                                      .colorScheme
                                                      .secondary,
                                                  //设置四周圆角 角度
                                                  borderRadius:
                                                      const BorderRadius.all(
                                                          Radius.circular(5.0)),
                                                  //设置四周边框
                                                  border: Border.all(
                                                      width: 1,
                                                      color:
                                                          Colors.transparent),
                                                ),
                                                child: const Icon(
                                                    Icons.settings,
                                                    color: Colors.white),
                                              ),
                                              Text("DDS_indexBtn1",
                                                      style: getTitleStyle(
                                                          context))
                                                  .tr()
                                            ],
                                          ),
                                          trailing: const Icon(
                                              Icons.keyboard_arrow_right,
                                              size: 18,
                                              color:
                                                  Color.fromRGBO(0, 0, 0, 1)),
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                  horizontal: 0.0),
                                        ))),
                              ]),
                  ),
                ),
              ),
            ))
      ],
    );
  }
}

TextStyle getMainTitleStyle(context) {
//   font-size: 16px;
// color: #666666;rgba(102,102,102,1)
// letter-spacing: 0;
// text-align: center;
// line-height: 16px;
// font-weight: 500;
  TextStyle titleStyle = TextStyle(
      // 文字颜色
      color: Color.fromRGBO(102, 102, 102, 1),
      fontFamily: 'APPLE MID',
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

TextStyle getTitleStyle(context) {
  TextStyle titleStyle = TextStyle(
      // 文字颜色
      color: Color.fromRGBO(51, 51, 51, 1),
      fontFamily: 'APPLE MID',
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
