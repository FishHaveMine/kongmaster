// ignore_for_file: unnecessary_new

import 'dart:convert';
import 'dart:io';

import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_nfc_kit/flutter_nfc_kit.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:kong/GetxController/pageStatus.dart';
import 'package:kong/unit/confirm.dart';
import 'package:kong/views/ddsHome.dart';
import 'package:wifi_iot/wifi_iot.dart';

import '../../nfcConfig/nfcConfigForm.dart';
import 'com/sending.dart';
import 'connectModel.dart';
import 'testIOSNFC.dart';

// ignore: must_be_immutable
class NFCConnectPage extends StatefulWidget {
  NFCConnectPage({super.key, required this.isAutoComply});
  bool isAutoComply;
  @override
  State<NFCConnectPage> createState() => NFCConnectPageState();
}

class NFCConnectPageState extends State<NFCConnectPage> {
  final _pageStatus = Get.put(pageStatusController());
  int _status = 0; // _status：0 = DDS  、 1 = 温度传感器

  static RxInt connectStatus = 0
      .obs; // 连接状态： 0 ：未开始  1:开始连接/连接中  2：等待写入  3:等待设备重启 / 扫描WiFi  4:wifi 模块未开启
  //IOS状态： 5：温控器\IO 第一次读取配置后写入失败    6：温控器\IO 写入配置后，upflag没有更新或者读取失败    7：温控器\IO 配置读取到实时值后，修改配置重新下发
  static RxInt present = 0.obs; //进度条百分比： 0~100
  var KeyID = DateTime.now().toString();

  static RxBool isInIos = false.obs; //分离IOS操作流程

  Future<void> initNFC(context, next) async {
    if (Platform.isAndroid) {
      // Android系统
      var availability = await FlutterNfcKit.nfcAvailability;
      if (availability == NFCAvailability.available) {
        next();
      } else {
        bool isback = await divConfirmDialog(context,
            confirmTitle: '提示', confirmDescription: '该页面需要开启手机NFC功能');
        if (isback) {
        } else {
          try {
            WiFiForIoTPlugin.disconnect();
            reset();
            Navigator.pop(context);
          } catch (e) {}
        }
      }
    } else if (Platform.isIOS) {
      // iOS系统
      isInIos.value = true;
      next();
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    initNFC(context, () {
      setState(() {
        _status = _pageStatus.getPageStatus();
      });
      reset();
      startConnect(context);
    });
  }

  @override
  Future<void> dispose() async {
    // TODO: implement dispose
    super.dispose();
    print('释放NFC资源');
    reset();
    try {
      ErrorTime = 100; //直接退出循环
      await future.cancel(); // 取消执行
    } catch (e) {}

    try {
      scanTime = 100;
    } catch (e) {}
  }

  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.inactive: // 处于这种状态的应用程序应该假设它们可能在任何时候暂停。
        break;
      case AppLifecycleState.resumed: //从后台切换前台，界面可见

        break;
      case AppLifecycleState.paused: // 界面不可见，后台
        break;
      case AppLifecycleState.detached: // APP结束时调用
        break;
    }
  }

  void setPresent(value) {
    if (value >= 100) {
      present.value = 100;
    } else {
      present.value = value;
    }
  }

  // 开始连接 -- 开始读取
  Future<void> startConnect(context) async {
    print('开始连接 -- 开始读取');

    // var mock  ={"model":"MK0011-P1-FM","sn":"004200395718544332382039","ver":"V1_20231020170500","upflag":2,"uptime":"202310201710921","slaveAddr":1,"TR":0,"kongbus":{"bd":9600,"py":0,"sb":1,"rD":10,"rT":100},"ai":0.00,"ao":0.00,"forceEn":0,"forceTime":0,"pid":{"enable":0,"kp":1.00,"ki":0.00,"kd":0.00,"UL":10.00,"LL":0.00,"DB":0.00,"intv":10,"mode":1}};
    // var dataBack = await Get.to(nfcConfigEditForm(JsonString: jsonEncode(mock)));
    // print(dataBack);
    // return;

    sendingPresent.changePresent(0);
    connectStatus.value = 1;
    ErrorTime = 0;
    if (Platform.isAndroid) {
      try {
        var tag = await FlutterNfcKit.poll(
            timeout: Duration(seconds: 120),
            iosMultipleTagMessage: "Multiple tags found!",
            iosAlertMessage: "Scan your tag");
            print('开启扫描标签 120秒超时');
      } catch (e) {
        print('FlutterNfcKit.poll error ${e}');
        connectStatus.value = 0;
        return;
      }
      toConfigEdit(context, widget.isAutoComply);
    } else {
      initiosStatus();
      iosOnlyReadSensorios(context, widget.isAutoComply);
    }
  }

  void startWriter(context) {
    sendingPresent.changePresent(0);
    connectStatus.value = 1;
    // toPass(context, () => toWriteTheJSON(dataBack, context));
  }

  static reset({status = 0}) async {
    if (kDebugMode) {
      print('connect reset');
    }
    // WiFiForIoTPlugin.disconnect();
    wifiCanScarn = false;
    present.value = 0;
    connectStatus.value = status;
    sendingPresent.reset();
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
    double contentHeight = screenHeight - appBarHeight;
    return Obx(() => WillPopScope(
          onWillPop: () async {
            bool isback = await divConfirmDialog(context,
                confirmDescription: tr('nfcouttip'));
            if (isback) {
              try {
                await FlutterNfcKit.finish();
              } catch (e) {
                print('释放NFC资源失败：${e}');
              }
              try {
              // 手动退出，关闭WiFi连接
              WiFiForIoTPlugin.disconnect();
              } catch (e) {
                print('释放NFC资源失败：${e}');
              }
              try {
                reset();
              } catch (e) {
                print('释放NFC资源失败：${e}');
              }
              // Get.off(const ddsHome());
            }
            //拦截
            return isback;
          },
          child: Scaffold(
              key: ValueKey(KeyID + connectStatus.value.toString()),
              appBar: AppBar(
                  title: const Text('self.connect').tr(),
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
                  actions: []),
              body: Container(
                  color: Colors.black,
                  height: contentHeight,
                  child: Stack(
                    children: [
                      Positioned(
                        left: 0.h,
                        top: 0.h,
                        child: Container(
                          width: 375.w,
                          height: 30.h,
                          color: Theme.of(context).appBarTheme.backgroundColor,
                        ),
                      ),
                      Positioned(
                        left: 0.h,
                        top: 0.h,
                        child: Container(
                            width: 375.w,
                            height: contentHeight,
                            padding: const EdgeInsets.fromLTRB(0, 0, 0, 0),
                            margin: const EdgeInsets.all(0),
                            decoration: new BoxDecoration(
                              color: Colors.white,
                              //设置四周圆角 角度
                              borderRadius: const BorderRadius.only(
                                  topLeft: Radius.circular(10.0),
                                  topRight: Radius.circular(10.0)),
                              //设置四周边框
                              border: new Border.all(
                                  width: 1, color: Colors.transparent),
                            ),
                            alignment: Alignment.topLeft,
                            child: !isInIos.value
                                ? Container(
                                    margin: const EdgeInsets.all(15),
                                    width: 375.w,
                                    child: Column(
                                      children: [
                                        if (connectStatus.value != 1)
                                          Container(
                                            width: 345.w,
                                            height: 560.h - 56 - 80 - 48 - 15,
                                            margin: const EdgeInsets.fromLTRB(
                                                0, 15, 0, 15),
                                            child: Center(
                                              child: Column(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  Container(
                                                    width: 200,
                                                    height: 252,
                                                    decoration:
                                                        const BoxDecoration(
                                                      image: DecorationImage(
                                                          image: AssetImage(
                                                              'images/connect_BG.png'),
                                                          fit: BoxFit.cover),
                                                    ),
                                                    child: Stack(children: [
                                                      Positioned(
                                                        left: 42.5,
                                                        bottom: 25,
                                                        child: Image.asset(
                                                          'images/connect_dds.png',
                                                          width: 115,
                                                        ),
                                                      ),

                                                      //发现时显示圆弧
                                                      if (connectStatus.value !=
                                                          0)
                                                        const Positioned(
                                                          left: 60,
                                                          bottom: 45,
                                                          child: finding(),
                                                        ),

                                                      Positioned(
                                                        left: 20,
                                                        bottom: 40,
                                                        child: Image.asset(
                                                          'images/connect_phone.png',
                                                          width: 160,
                                                        ),
                                                      ),
                                                    ]),
                                                  ),
                                                  if (connectStatus.value !=
                                                          3 &&
                                                      connectStatus.value != 4)
                                                    Padding(
                                                      padding:
                                                          EdgeInsets.all(20.h),
                                                      child: Text(connectStatus
                                                                  .value ==
                                                              2
                                                          ? tr('connectStatus2')
                                                          : connectStatus
                                                                      .value ==
                                                                  3
                                                              ? tr(
                                                                  'connectStatus3')
                                                              : tr(
                                                                  'connectStatus1')),
                                                    ),
                                                  if (connectStatus.value == 3)
                                                    Padding(
                                                      padding:
                                                          EdgeInsets.all(20.h),
                                                      child: DefaultTextStyle(
                                                        style: const TextStyle(
                                                          color: Colors.black,
                                                          fontSize: 14.0,
                                                        ),
                                                        child: AnimatedTextKit(
                                                          totalRepeatCount: 30,
                                                          animatedTexts: [
                                                            WavyAnimatedText(tr(
                                                                'connectStatus3'))
                                                          ],
                                                          isRepeatingAnimation:
                                                              true,
                                                          onTap: () {
                                                            print("Tap Event");
                                                          },
                                                        ),
                                                      ),
                                                    )
                                                ],
                                              ),
                                            ),
                                          ),
                                        if (connectStatus.value == 0)
                                          SizedBox(
                                            width: double
                                                .infinity, // 宽度值必须设置为double.infinity
                                            height: 48,
                                            child: ElevatedButton(
                                                style: ButtonStyle(
                                                    //定义文本的样式 这里设置的文本颜色，但是是不会起作用的
                                                    textStyle:
                                                        MaterialStateProperty
                                                            .all(
                                                                const TextStyle(
                                                                    fontSize:
                                                                        16)),
                                                    // 设置按钮圆角大小
                                                    shape: MaterialStateProperty.all(
                                                        const RoundedRectangleBorder(
                                                            borderRadius:
                                                                BorderRadius.all(
                                                                    Radius.circular(
                                                                        8))))),
                                                onPressed: () async {
                                                  print('连接超时，重新释放资源');
                                                  try {
                                                    await FlutterNfcKit
                                                        .finish();
                                                  } catch (e) {
                                                    print('释放NFC资源失败：${e}');
                                                  }

                                                  print('开始扫描标签');
                                                  //开始扫描
                                                  initNFC(context, () => {
                                                    startConnect(context)
                                                  });
                                                },
                                                child:
                                                    const Text("nfcscan").tr()),
                                          ),
                                        if (connectStatus.value == 2)
                                          SizedBox(
                                            width: double
                                                .infinity, // 宽度值必须设置为double.infinity
                                            height: 48,
                                            child: ElevatedButton(
                                                style: ButtonStyle(
                                                    //定义文本的样式 这里设置的文本颜色，但是是不会起作用的
                                                    textStyle:
                                                        MaterialStateProperty
                                                            .all(
                                                                const TextStyle(
                                                                    fontSize:
                                                                        16)),
                                                    // 设置按钮圆角大小
                                                    shape: MaterialStateProperty.all(
                                                        const RoundedRectangleBorder(
                                                            borderRadius:
                                                                BorderRadius.all(
                                                                    Radius.circular(
                                                                        8))))),
                                                onPressed: () {
                                                  //开始扫描
                                                  initNFC(context, () {
                                                    startWriter(context);
                                                  });
                                                },
                                                child: const Text("nfcwrite")
                                                    .tr()),
                                          ),
                                        if (connectStatus.value == 4)
                                          SizedBox(
                                            width: double
                                                .infinity, // 宽度值必须设置为double.infinity
                                            height: 48,
                                            child: ElevatedButton(
                                                style: ButtonStyle(
                                                    //定义文本的样式 这里设置的文本颜色，但是是不会起作用的
                                                    textStyle:
                                                        MaterialStateProperty
                                                            .all(
                                                                const TextStyle(
                                                                    fontSize:
                                                                        16)),
                                                    // 设置按钮圆角大小
                                                    shape: MaterialStateProperty.all(
                                                        const RoundedRectangleBorder(
                                                            borderRadius:
                                                                BorderRadius.all(
                                                                    Radius.circular(
                                                                        8))))),
                                                onPressed: () {
                                                  //开始扫描
                                                  initNFC(context, () {
                                                    startListeningToScannedResults(
                                                        context,
                                                        json.decode(dataBack));
                                                  });
                                                },
                                                child:
                                                    const Text("conntectTip2")
                                                        .tr()),
                                          ),
                                        if (connectStatus.value == 1)
                                          sendingPresent(),
                                      ],
                                    ))
                                : Container(
                                    margin: const EdgeInsets.all(15),
                                    width: 375.w,
                                    child: Column(
                                      children: [
                                        Container(
                                          width: 345.w,
                                          height: contentHeight - 65,
                                          margin: const EdgeInsets.fromLTRB(
                                              0, 15, 0, 15),
                                          child: Center(
                                            child: Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Container(
                                                  width: 200,
                                                  height: 252,
                                                  decoration:
                                                      const BoxDecoration(
                                                    image: DecorationImage(
                                                        image: AssetImage(
                                                            'images/connect_BG.png'),
                                                        fit: BoxFit.cover),
                                                  ),
                                                  child: Stack(children: [
                                                    Positioned(
                                                      left: 42.5,
                                                      bottom: 45,
                                                      child: Image.asset(
                                                        'images/connect_dds.png',
                                                        width: 115,
                                                      ),
                                                    ),

                                                    //发现时显示圆弧
                                                    if (connectStatus.value !=
                                                        0)
                                                      const Positioned(
                                                        left: 60,
                                                        bottom: 45,
                                                        child: finding(),
                                                      ),

                                                    Positioned(
                                                      left: 20,
                                                      bottom: 40,
                                                      child: Image.asset(
                                                        'images/connect_phone.png',
                                                        width: 160,
                                                      ),
                                                    ),
                                                  ]),
                                                ),
                                                Padding(
                                                  padding: EdgeInsets.all(20.h),
                                                  child: Text(connectStatus
                                                              .value ==
                                                          2
                                                      ? tr('connectStatus2')
                                                      : connectStatus.value == 3
                                                          ? tr('connectStatus3')
                                                          : tr(
                                                              'connectStatus1')),
                                                ),
                                                if (connectStatus.value == 1 ||
                                                    connectStatus.value == 0)
                                                  SizedBox(
                                                    width: double
                                                        .infinity, // 宽度值必须设置为double.infinity
                                                    height: 48,
                                                    child: ElevatedButton(
                                                        style: ButtonStyle(
                                                            //定义文本的样式 这里设置的文本颜色，但是是不会起作用的
                                                            textStyle:
                                                                MaterialStateProperty.all(
                                                                    const TextStyle(
                                                                        fontSize:
                                                                            16)),
                                                            // 设置按钮圆角大小
                                                            shape: MaterialStateProperty.all(
                                                                const RoundedRectangleBorder(
                                                                    borderRadius:
                                                                        BorderRadius.all(Radius.circular(
                                                                            8))))),
                                                        onPressed: () {
                                                          initiosStatus();
                                                          iosOnlyReadSensorios(context, widget.isAutoComply);
                                                        },
                                                        child: const Text(
                                                                "nfcscan")
                                                            .tr()),
                                                  ),
                                                if (connectStatus.value == 5 ||
                                                    connectStatus.value == 7)
                                                  SizedBox(
                                                    width: double
                                                        .infinity, // 宽度值必须设置为double.infinity
                                                    height: 48,
                                                    child: ElevatedButton(
                                                        style: ButtonStyle(
                                                            //定义文本的样式 这里设置的文本颜色，但是是不会起作用的
                                                            textStyle:
                                                                MaterialStateProperty.all(
                                                                    const TextStyle(
                                                                        fontSize:
                                                                            16)),
                                                            // 设置按钮圆角大小
                                                            shape: MaterialStateProperty.all(
                                                                const RoundedRectangleBorder(
                                                                    borderRadius:
                                                                        BorderRadius.all(Radius.circular(
                                                                            8))))),
                                                        onPressed: () async {
                                                          try {
                                                            await FlutterNfcKit
                                                                .finish();
                                                          } catch (e) {}
                                                          // var tag = await FlutterNfcKit.poll(
                                                          //     timeout: Duration(
                                                          //         seconds: 120),
                                                          //     iosMultipleTagMessage:
                                                          //         "请将手机靠近设备",
                                                          //     iosAlertMessage:
                                                          //         "开始写入配置");
                                                          // tryToWirteJson(
                                                          //     context);
                                                        },
                                                        child:
                                                            const Text("重新写入")
                                                                .tr()),
                                                  ),
                                                if (connectStatus.value == 6)
                                                  SizedBox(
                                                    width: double
                                                        .infinity, // 宽度值必须设置为double.infinity
                                                    height: 48,
                                                    child: ElevatedButton(
                                                        style: ButtonStyle(
                                                            //定义文本的样式 这里设置的文本颜色，但是是不会起作用的
                                                            textStyle:
                                                                MaterialStateProperty.all(
                                                                    const TextStyle(
                                                                        fontSize:
                                                                            16)),
                                                            // 设置按钮圆角大小
                                                            shape: MaterialStateProperty.all(
                                                                const RoundedRectangleBorder(
                                                                    borderRadius:
                                                                        BorderRadius.all(Radius.circular(
                                                                            8))))),
                                                        onPressed: () async {
                                                          try {
                                                            await FlutterNfcKit.finish();
                                                          } catch (e) {}
                                                          // await Future.delayed(const Duration(seconds: 1), () {});
                                                          // await FlutterNfcKit.poll(
                                                          //     timeout: const Duration(
                                                          //         seconds: 120),
                                                          //     iosMultipleTagMessage:
                                                          //         "请将手机靠近设备",
                                                          //     iosAlertMessage:
                                                          //         "获取实时数据");
                                                          // // ignore: use_build_context_synchronously
                                                          // tryToCheckJsonIsUpdata(context);
                                                        },
                                                        child:
                                                            const Text("获取实时数据")
                                                                .tr()),
                                                  )
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ))),
                      )
                    ],
                  ))),
        ));
  }
}

// ignore: camel_case_types
class finding extends StatefulWidget {
  const finding({super.key});

  @override
  State<finding> createState() => _findingState();
}

// ignore: camel_case_types
class _findingState extends State<finding> with SingleTickerProviderStateMixin {
  late AnimationController controller;
  late Animation<double> animation;

  @override
  void initState() {
    super.initState();
    // 创建动画周期为1秒的AnimationController对象
    controller = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 3000));

    final CurvedAnimation curve =
        CurvedAnimation(parent: controller, curve: Curves.elasticOut);

    animation = Tween<double>(
      begin: 1,
      end: 1.05,
    ).animate(controller)
      ..addListener(() {
        setState(() {});
      })
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          controller.reverse();
        } else if (status == AnimationStatus.dismissed) {
          controller.forward();
        }
      });
    controller.forward();
  }

  @override
  void dispose() {
    // 释放资源
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      //设置动画的旋转中心
      alignment: Alignment.center,
      //动画控制器
      scale: controller,
      //将要执行动画的子view
      child: Image.asset(
        'images/connectfinding.png',
        width: 115,
      ),
    );
  }
}
