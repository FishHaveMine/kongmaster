import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_nfc_kit/flutter_nfc_kit.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:kong/GetxController/pageStatus.dart';
import 'package:kong/nfc_manager/src/nfc_manager/nfc_manager.dart';
import 'package:kong/unit/confirm.dart';
import 'package:kong/views/page/NFC/nfcConfig/nfcConfigForm.dart';
import 'package:kong/views/page/NFC/page/connect/connect.dart';
import 'package:kong/views/page/NFC/page/ddssettting/index.dart';
import 'package:wifi_iot/wifi_iot.dart';

import 'page/index.dart';
import 'unit/udpUnit.dart';

class vrfIndexView extends StatefulWidget {
  const vrfIndexView({super.key});

  @override
  State<vrfIndexView> createState() => _vrfIndexViewState();
}

class _vrfIndexViewState extends State<vrfIndexView> {
  final _pageStatus = Get.put(pageStatusController());
  int _status = 0;

  RawDatagramSocket? socket;
  // ignore: non_constant_identifier_names
  List IPToken = [];
  Timer? t;
  clearSocket() {
    if (socket != null) {
      socket!.close();
      socket = null;
    }
    ipAddress = '';
    seq = 0;
    token = '';
    IPToken = [];
  }

  initUDP(context) async {
    // clearSocket();
    SmartDialog.showLoading(msg: "初始化网络服务中....");
    try {
      final RawDatagramSocket socketSet =
          await RawDatagramSocket.bind(InternetAddress.anyIPv4, 8000);
      socket = socketSet;
      setState(() {
        socket;
      });
      socketSet.broadcastEnabled = true;
      socketSet.readEventsEnabled = true; // 允许读取事件
      socketSet.writeEventsEnabled = true; // 允许写入事件次接收相同的广播数据包
      SmartDialog.dismiss();
      socketSet.listen((RawSocketEvent event) {
        Datagram? datagram = socketSet.receive();
        if (datagram != null) {
          String message = String.fromCharCodes(datagram.data).trim();
          if (message != '') {
            try {
              var backJson = jsonDecode(message);
              if (backJson['isAck'] == '1' &&
                  (backJson['errorCode'] != null &&
                      backJson['errorCode'] != '0')) {
                SmartDialog.show(
                    builder: (_) {
                      return Container(
                        height: 80,
                        width: 180,
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: const Color.fromRGBO(0, 0, 0, 0.6),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          backJson['errorMsg'],
                          style: const TextStyle(color: Colors.white),
                        ),
                      );
                    },
                    displayTime: const Duration(seconds: 5),
                    animationType: SmartAnimationType.fade);
              }
              if (backJson['seq'] == seq) {
                seq++;
              }
              if (backJson['op'] == 'gettoken') {
                bool hasHost = IPToken.where(
                        (element) => element['host'] == datagram.address.host)
                    .isEmpty;
                if (hasHost) {
                  IPToken.add({
                    'host': datagram.address.host,
                    'token': backJson['token']
                  });
                  setState(() {
                    IPToken;
                  });
                }
                // Get.to(vrfsettting());
              }
            } catch (e) {}
          } else {}
        }
      });
    } catch (e) {
      SmartDialog.dismiss();
      bool isback = await divConfirmDialog(context,
          confirmDescription: '初始化网络服务失败，是否重新启动？');
      if (isback) {
        initUDP(context);
      }
    }
  }

  searhS0() {
    ipAddress = '';
    seq = Random().nextInt(100) + 50;
    token = '';
    IPToken = [];
    SmartDialog.showLoading(msg: "搜索网络内VRF设备中....");
    t = Timer(const Duration(seconds: 5), () {
      SmartDialog.dismiss();
      if (IPToken.isEmpty) {
        divConfirmDialog(context, confirmDescription: '在当前网络下暂未发现VRF设备，是否重新扫描？')
            .then((value) => {
                  if (value) {searhS0()}
                });
      } else {
        if (IPToken.length > 1) {
          showDialog(
              context: context,
              builder: (BuildContext context) {
                return Center(
                    child: Container(
                        padding: const EdgeInsets.all(15),
                        width: 320,
                        height: 220,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          //设置四周圆角 角度
                          borderRadius: BorderRadius.all(Radius.circular(10.0)),
                          //设置四周边框
                        ),
                        child: Column(
                          children: [
                            Text('请选择需要配置的设备:',
                                style: getMainTitleStyle(context)),
                            Expanded(
                                child: ListView.builder(
                              itemCount: IPToken.length,
                              itemBuilder: (BuildContext context, int index) {
                                return TextButton(
                                  onPressed: () async {
                                    ipAddress = IPToken[index]['host'];
                                    udpService = UdpService(
                                        address: InternetAddress(
                                            IPToken[index]['host']),
                                        port: 8101);
                                    Get.to(const vrfsettting());
                                  },
                                  child: Text(IPToken[index]['host']),
                                );
                              },
                            ))
                          ],
                        )));
              });
        } else {
          ipAddress = IPToken[0]['host'];
          udpService = UdpService(
              address: InternetAddress(IPToken[0]['host']), port: 8101);
          Get.to(const vrfsettting());
        }
      }
    });
    String message = jsonEncode({
      "op": "gettoken",
      "seq": seq,
      "isAck": 0,
      "data": {},
      "token": "",
      "sign": ""
    });
    socket!
        .send(utf8.encode(message), InternetAddress('255.255.255.255'), 8101);

    var value = 0;
    Future.doWhile(() async {
      value++;
      await Future.delayed(const Duration(milliseconds: 450));
      message = jsonEncode({
        "op": "gettoken",
        "seq": Random().nextInt(100) + 50,
        "isAck": 0,
        "data": {},
        "token": "",
        "sign": ""
      });
      socket!
          .send(utf8.encode(message), InternetAddress('255.255.255.255'), 8101);
      if (value == 10) {
        return false;
      }
      return true;
    });
  }

  @override
  void initState() {
    super.initState();
    setState(() {
      _status = _pageStatus.getPageStatus();
    });
    initUDP(context);
  }

  @override
  void dispose() {
    super.dispose();
    clearSocket();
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
                        children: [
                          Container(
                            child: Text("DDS_indexTitle1",
                                    style: getMainTitleStyle(context))
                                .tr(),
                          ),
                          const Padding(
                              padding: EdgeInsets.only(top: 0, bottom: 18)),
                          SizedBox(
                              width: double.infinity, // 宽度值必须设置为double.infinity
                              child: Container(
                                  padding:
                                      const EdgeInsets.fromLTRB(11, 0, 11, 0),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    //设置四周圆角 角度
                                    borderRadius: const BorderRadius.all(
                                        Radius.circular(4.0)),
                                    //设置四周边框
                                    border: Border.all(
                                        width: 1, color: Colors.transparent),
                                  ),
                                  child: ListTile(
                                    onTap: () {
                                      // toMockJson();
                                      Navigator.push(
                                        context,
                                        CupertinoPageRoute(
                                          builder: (context) => NFCConnectPage(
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
                                          margin: const EdgeInsets.fromLTRB(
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
                                                color: Colors.transparent),
                                          ),
                                          child: const Icon(Icons.settings,
                                              color: Colors.white),
                                        ),
                                        Text("DDS_indexBtn1",
                                                style: getTitleStyle(context))
                                            .tr()
                                      ],
                                    ),
                                    trailing: const Icon(
                                        Icons.keyboard_arrow_right,
                                        size: 18,
                                        color: Color.fromRGBO(0, 0, 0, 1)),
                                    contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 0.0),
                                  ))),
                          const Padding(
                              padding: EdgeInsets.only(top: 0, bottom: 40)),
                          Container(
                            child: Text("DDS_indexTitle3",
                                    style: getMainTitleStyle(context))
                                .tr(),
                          ),
                          const Padding(
                              padding: EdgeInsets.only(top: 0, bottom: 18)),
                          SizedBox(
                              width: double.infinity, // 宽度值必须设置为double.infinity
                              child: Container(
                                  padding:
                                      const EdgeInsets.fromLTRB(11, 0, 11, 0),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    //设置四周圆角 角度
                                    borderRadius: const BorderRadius.all(
                                        Radius.circular(4.0)),
                                    //设置四周边框
                                    border: Border.all(
                                        width: 1, color: Colors.transparent),
                                  ),
                                  child: ListTile(
                                    onTap: () async {
                                      if (socket == null) {
                                        initUDP(context);
                                      } else {
                                        searhS0();
                                      }
                                    },
                                    title: Row(
                                      children: [
                                        Container(
                                          width: 32,
                                          height: 32,
                                          // padding: const EdgeInsets.all(7),
                                          margin: const EdgeInsets.fromLTRB(
                                              0, 0, 10, 0),
                                          decoration: BoxDecoration(
                                            color: socket == null
                                                ? Colors.grey
                                                : Theme.of(context)
                                                    .colorScheme
                                                    .secondary,
                                            //设置四周圆角 角度
                                            borderRadius:
                                                const BorderRadius.all(
                                                    Radius.circular(5.0)),
                                            //设置四周边框
                                            border: Border.all(
                                                width: 1,
                                                color: Colors.transparent),
                                          ),
                                          child: const Icon(Icons.wifi,
                                              color: Colors.white),
                                        ),
                                        Text("DDS_indexBtn2",
                                                style: getTitleStyle(context))
                                            .tr()
                                      ],
                                    ),
                                    trailing: const Icon(
                                        Icons.keyboard_arrow_right,
                                        size: 18,
                                        color: Color.fromRGBO(0, 0, 0, 1)),
                                    contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 0.0),
                                  ))),
                          const Padding(
                              padding: EdgeInsets.only(top: 0, bottom: 40)),
                          Text("DDS_indexTitle2",
                                  style: getMainTitleStyle(context))
                              .tr(),
                          const Padding(
                              padding: EdgeInsets.only(top: 0, bottom: 15)),
                          SizedBox(
                              width: double.infinity, // 宽度值必须设置为double.infinity
                              child: Container(
                                  padding:
                                      const EdgeInsets.fromLTRB(11, 0, 11, 0),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    //设置四周圆角 角度
                                    borderRadius: const BorderRadius.all(
                                        Radius.circular(4.0)),
                                    //设置四周边框
                                    border: Border.all(
                                        width: 1, color: Colors.transparent),
                                  ),
                                  child: ListTile(
                                    onTap: () async {
                                      Navigator.of(context)
                                          .pushNamed('/nfcConfigList');
                                    },
                                    title: Row(
                                      children: [
                                        Container(
                                          width: 32,
                                          height: 32,
                                          // padding: const EdgeInsets.all(7),
                                          margin: const EdgeInsets.fromLTRB(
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
                                                color: Colors.transparent),
                                          ),
                                          child: const Icon(Icons.rss_feed,
                                              color: Colors.white),
                                        ),
                                        Text("DDS_indexBtn3",
                                                style: getTitleStyle(context))
                                            .tr()
                                      ],
                                    ),
                                    trailing: const Icon(
                                        Icons.keyboard_arrow_right,
                                        size: 18,
                                        color: Color.fromRGBO(0, 0, 0, 1)),
                                    contentPadding: const EdgeInsets.symmetric(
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
      color: const Color.fromRGBO(102, 102, 102, 1),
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
      color: const Color.fromRGBO(51, 51, 51, 1),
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
