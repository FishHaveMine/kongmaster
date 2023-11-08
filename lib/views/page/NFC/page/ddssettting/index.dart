/*
 * @Author: FishHaveMine 751174479@qq.com
 * @Date: 2023-04-19 10:58:29
 * @LastEditors: FishHaveMine 751174479@qq.com
 * @LastEditTime: 2023-10-26 16:31:32
 * @FilePath: /kong_matser/lib/views/page/NFC/page/DDSSettting/index.dart
 * @Description: DDS配置页面
 */
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:kong/GetxController/index.dart';
import 'package:kong/unit/confirm.dart';
import 'package:kong/views/ddsHome.dart';
import 'package:kong/views/page/File/index.dart';
import 'package:kong/views/page/NFC/page/connect/com/resultConfirm.dart';
import 'package:kong/views/page/NFC/page/ddssettting/inddexModel.dart';
import 'package:kong/views/page/NFC/page/ddssettting/share.dart';
import 'package:kong/views/public/kongButton.dart';
import 'package:path_provider/path_provider.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:wifi_iot/wifi_iot.dart';

import 'page/dde_configIndex.dart';
import 'page/dds_debug.dart';
import 'page/dds_monitor.dart';

class ddssettting extends StatefulWidget {
  ddssettting({super.key, required this.Setting});
  String Setting;
  @override
  State<ddssettting> createState() => _ddssetttingState();
}

class _ddssetttingState extends State<ddssettting>
    with SingleTickerProviderStateMixin {
  deviceConfigController workersController = Get.put(deviceConfigController());

  late final WebViewController _controller;
  bool isJsLoadComply = false;
  late TabController _tabController;
  int tabActiveIndex = 0;
  TextStyle activeTextStyle = const TextStyle(
      color: Color.fromRGBO(18, 80, 123, 1),
      fontSize: 16,
      fontWeight: FontWeight.w500);
  TextStyle unActiveTextStyle = const TextStyle(
      color: Color.fromRGBO(13, 13, 13, 0.75),
      fontSize: 16,
      fontWeight: FontWeight.w400);

  var configBase = null; // 对应的DDC配置JSON

  List<Widget> page = [];
  List<String> pageName = [tr('configType1'), tr('configType2')];

  final iscomplyController _iscomplycontroller = Get.put(iscomplyController());
  // bool iscomply = true; //是否需要部署BIN数组
  // bool isToMonitor = false; //是否调试完成，自动进入监控页面

  late StreamController streamController;
  bool isMock = false;
  /**
   * 配置页操作对象
   */
  var netConfig;
  StepperType stepperType = StepperType.horizontal;
  var KeyID = "";

  @override
  void dispose() {
    deviceToken = '';
    isMock = false;
    isMockConfig = false;

    _tabController.dispose();
    super.dispose();
  }

  Future<void> _handTabSelection(val) async {
    if (_iscomplycontroller.iscomply.value) {
      setState(() {
        tabActiveIndex = val;
      });
      _tabController.animateTo(val);
    } else {
      late AwesomeDialog tip;
      tip = AwesomeDialog(
        context: context,
        animType: AnimType.SCALE,
        dialogType: DialogType.NO_HEADER,
        // title: '请先完成设备部署',
        // desc: '完成设备部署后,可以进入调试页面',
        body: Padding(
          padding: EdgeInsets.all(10),
          child: Column(
            children: [
              Image.asset(
                'images/AwesomeDialogInfo.png',
                width: 120,
              ),
              const Text(
                '请先完成设备部署',
                style: TextStyle(
                    color: Color.fromRGBO(38, 38, 38, 1),
                    fontSize: 16,
                    fontWeight: FontWeight.w500),
              ),
              const SizedBox(
                height: 12,
              ),
              const Text(
                '完成设备部署后,可以进入调试页面',
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: Color.fromRGBO(15, 17, 28, 0.5),
                    fontSize: 16,
                    fontWeight: FontWeight.w400),
              ),
              const SizedBox(
                height: 24,
              ),
            ],
          ),
        ),
        btnOk: Container(
          height: 48,
          decoration: BoxDecoration(
              color: const Color.fromRGBO(18, 80, 123, 1),
              borderRadius: BorderRadius.circular(8)),
          child: TextButton(
            onPressed: () {
              tip.dismiss();
            },
            child: const Text(
              '我知道了',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w500),
            ),
          ),
        ),
        btnOkOnPress: () {},
      );
      tip.show();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.inactive: // 处于这种状态的应用程序应该假设它们可能在任何时候暂停。
        break;
      case AppLifecycleState.resumed: //从后台切换前台，界面可见
        try {
          WiFiForIoTPlugin.forceWifiUsage(true);
        } catch (e) {
          print(e);
        }
        break;
      case AppLifecycleState.paused: // 界面不可见，后台
        break;
      case AppLifecycleState.detached: // APP结束时调用
        break;
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _initWebView();
    _tabController = TabController(length: 2, vsync: this);

    try {
      WiFiForIoTPlugin.forceWifiUsage(true);
    } catch (e) {
      print(e);
    }

    KeyID = DateTime.now().toString();
    try {
      netConfig = json.decode(widget.Setting);
      if (netConfig['mock'] != null) {
        isMockConfig = netConfig['mock'];
        setState(() {
          isMock = netConfig['mock'];
        });
      }
    } catch (e) {
      print(e);
    }
    initToDDs(context);
  }

  _initWebView() async {
    SmartDialog.showLoading(msg: tr("loadingWebView"));
    String jsResult = await rootBundle.loadString("assets/index.html");
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..addJavaScriptChannel('Report', onMessageReceived: (message) {})
      ..loadHtmlString(jsResult);
    setState(() {
      SmartDialog.dismiss();
      isJsLoadComply = true;
    });
  }

  /** 加载dds配置 */
  Future<void> initToDDs(context) async {
    try {
      WiFiForIoTPlugin.forceWifiUsage(true);
    } catch (e) {
      print(e);
    }
    if (isMock) {
      await _inifFlow(context);
      //模拟配置
      setState(() {
        configBase = {
          "productAddList":
              mainModelv != null ? [json.decode(json.encode(mainModelv))] : [],
          "devices": [],
          "iscomply": false
        };
        _iscomplycontroller.switchisToMonitor(false);
        _iscomplycontroller.switchiscomply(false);
      });
    } else {
      await _inifFlow(context);
      initHttps(
          context,
          netConfig != null
              ? 'https://${netConfig['httpAddress']}/'
              : 'https://192.168.4.1/');
      bool isLogin = await toLoginDDS(context);
      if (isLogin) {
        var DDS_Configuration = await toGetDeviceConfig();
        try {
          setState(() {
            configBase = json.decode(DDS_Configuration.data);
            _iscomplycontroller
                .switchisToMonitor(configBase['iscomply'] ?? false);
            _iscomplycontroller.switchiscomply(false);
          });
        } catch (e) {
          _iscomplycontroller.switchiscomply(false);
          setState(() {
            configBase = null;
            _iscomplycontroller.switchisToMonitor(false);
          });
        }
      }
    }
  }

/**读取文件 */
  _readFile(FileName) async {
    print('读取APP内存文件：${FileName}');
    var documentsDirectory = await getApplicationDocumentsDirectory();
    String path =
        '${documentsDirectory.path}${Platform.pathSeparator}NFCCONFIGDDSBase${Platform.pathSeparator}${FileName}';
    ;
    var send;
    var file = File(path);
    if (file.existsSync()) {
      String Code = '';
      List lines = await file.readAsLines();
      lines.forEach((element) {
        Code = Code + element;
      });
      try {
        send = Code;
      } catch (e) {
        print('读取APP内存文件：${FileName} 失败${e}');
      }
      return send;
    } else {
      return null;
    }
  }

  _inifFlow(context) async {
    /** 加载dds配置 */
    String productList = await _readFile('Product_Model.json');

    print('productList:${productList.runtimeType}: ${productList}');
    if (productList == null) {
      productList =
          await rootBundle.loadString("assets/nfcJson/Product_Model.json");
      ;
    }
    Product_ModelBase = json.decode(productList);
    Product_Model = [];
    if (Product_ModelBase['productList'] != null) {
      Product_ModelBase['productList'].forEach((item) => {
            if (item['modelname'] == 'mainModelv1')
              {
                mainModelv = {
                  'modelLabel': item['modelname'],
                  'modelname': item['modelname'],
                  'description': '模块1',
                  'address': 0,
                  'property': item['property'],
                  "tag": item['tag'],
                }
              },
            item['value'] = item['name'],
            item['text'] = item['name'],
            Product_Model.add(item)
          });
    }

    await initAllFlowList(context);
  }

  _finish() {
    /**
     * 完成编辑
     */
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
    double contentHeight =  MediaQuery.of(context).size.height -
                                  appBarHeight -
                                  MediaQuery.of(context).padding.top -
                                  MediaQuery.of(context).padding.bottom;

    return GetBuilder<iscomplyController>(
        builder: (_) => WillPopScope(
            onWillPop: () async {
              bool isback = await divConfirmDialog(context,
                  confirmDescription: tr('leaveTip'));
              if (isback) {
                WiFiForIoTPlugin.disconnect();
                Get.off(const ddsHome());
              }
              //拦截
              return false;
            },
            child: Scaffold(
                resizeToAvoidBottomInset: false,
                // key: ValueKey(_.test.value),
                appBar: AppBar(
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
                    title: _.isToMonitor.value
                        ? const Text("monitorAppBar").tr()
                        : Text(pageName[0]),
                    centerTitle: true,
                    actions: [
                      if (!_.isToMonitor.value)
                        TextButton(
                            onPressed: () async {
                              var dataBack = await Get.to(
                                  nfcConfigList(isSelectImport: true));
                              try {
                                if (dataBack != null) {
                                  var check = json.decode(dataBack);
                                  if (check['productAddList'] != null &&
                                      check['devices'] != null) {
                                    setState(() {
                                      configBase = check;
                                      KeyID = DateTime.now().toString();
                                    });
                                  }
                                }
                              } catch (e) {
                                SmartDialog.showToast(tr("configHanderError"));
                              }
                            },
                            child: const Text(
                              'import',
                              style: TextStyle(color: Colors.white),
                            ).tr()),
                      if (_.isToMonitor.value)
                        TextButton(
                            onPressed: () async {
                              setState(() {
                                tabActiveIndex = 0;
                              });
                              _tabController.animateTo(0);
                              _iscomplycontroller.switchisToMonitor(false);
                            },
                            child: const Text(
                              'backToSetting',
                              style: TextStyle(color: Colors.white),
                            ).tr()),
                    ]),
                floatingActionButton: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: const []),
                body: Scaffold(
                    resizeToAvoidBottomInset: false,
                    floatingActionButton: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: const [],
                    ),
                    body: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (configBase == null)
                            SafeArea(
                                child: Container(
                              width: 375.w,
                              height: contentHeight,
                              decoration: BoxDecoration(
                                color: const Color.fromRGBO(243, 243, 243, 1),
                                border: Border.all(
                                    color: Colors.transparent, width: 0),
                                borderRadius: const BorderRadius.all(
                                  Radius.circular(8.0),
                                ),
                              ),
                              padding: const EdgeInsets.all(17),
                              child: Center(
                                child: TextButton(
                                    child: const Text("reload").tr(),
                                    onPressed: () {
                                      initToDDs(context);
                                    }),
                              ),
                            )),
                          if (_.isToMonitor.value && configBase != null)
                            SafeArea(
                                child:Container(
                                width: 375.w,
                                height: contentHeight,
                                decoration: BoxDecoration(
                                  color: const Color.fromRGBO(243, 243, 243, 1),
                                  border: Border.all(
                                      color: Colors.transparent, width: 0),
                                  borderRadius: const BorderRadius.all(
                                    Radius.circular(8.0),
                                  ),
                                ),
                                padding: const EdgeInsets.all(17),
                                child: dds_monitor(
                                  configBase: configBase,
                                ))),
                          if (!_.isToMonitor.value && configBase != null)
                            Container(
                              width: 375.w,
                              height: contentHeight - 78,
                              decoration: BoxDecoration(
                                color: const Color.fromRGBO(243, 243, 243, 1),
                                border: Border.all(
                                    color: Colors.transparent, width: 0),
                                borderRadius: const BorderRadius.all(
                                  Radius.circular(8.0),
                                ),
                              ),
                              padding: const EdgeInsets.all(17),
                              child: Stack(
                                children: [
                                  Container(
                                      width: 375.w,
                                      height: 50,
                                      decoration: BoxDecoration(
                                        color: const Color.fromRGBO(
                                            230, 230, 230, 1),
                                        border: Border.all(
                                            color: Colors.transparent,
                                            width: 0),
                                        borderRadius: const BorderRadius.only(
                                            topLeft: Radius.circular(8.0),
                                            topRight: Radius.circular(8.0)),
                                      ),
                                      child: Flex(
                                        direction: Axis.horizontal,
                                        children: [
                                          Expanded(
                                              flex: 6,
                                              child: GestureDetector(
                                                onTap: () {
                                                  _handTabSelection(0);
                                                },
                                                child: Container(
                                                  height: 50,
                                                  decoration: BoxDecoration(
                                                    color: tabActiveIndex == 0
                                                        ? Colors.white
                                                        : const Color.fromRGBO(
                                                            230, 230, 230, 1),
                                                    border: Border.all(
                                                        color: tabActiveIndex ==
                                                                0
                                                            ? Colors.white
                                                            : const Color
                                                                    .fromRGBO(
                                                                230,
                                                                230,
                                                                230,
                                                                1),
                                                        width: 0),
                                                    borderRadius:
                                                        const BorderRadius.only(
                                                            topLeft:
                                                                Radius.circular(
                                                                    8.0),
                                                            topRight:
                                                                Radius.circular(
                                                                    2.0)),
                                                  ),
                                                  child: Center(
                                                    child: Container(
                                                      child: Text('配置',
                                                          style: tabActiveIndex ==
                                                                  0
                                                              ? activeTextStyle
                                                              : unActiveTextStyle),
                                                    ),
                                                  ),
                                                ),
                                              )),
                                          const SizedBox(
                                            width: 0,
                                            height: 50,
                                          ),
                                          tabActiveIndex == 0
                                              ? Transform(
                                                  alignment: Alignment.center,
                                                  transform:
                                                      Matrix4.rotationY(pi),
                                                  child: Center(
                                                    child: Triangle(),
                                                  ),
                                                )
                                              : Center(
                                                  child: Triangle(),
                                                ),
                                          const SizedBox(
                                            width: 0,
                                            height: 50,
                                          ),
                                          Expanded(
                                            flex: 6,
                                            child: GestureDetector(
                                                onTap: () {
                                                  _handTabSelection(1);
                                                },
                                                child: Container(
                                                  height: 50,
                                                  decoration: BoxDecoration(
                                                    color: tabActiveIndex == 1
                                                        ? Colors.white
                                                        : const Color.fromRGBO(
                                                            230, 230, 230, 1),
                                                    border: Border.all(
                                                        color: tabActiveIndex ==
                                                                1
                                                            ? Colors.white
                                                            : const Color
                                                                    .fromRGBO(
                                                                230,
                                                                230,
                                                                230,
                                                                1),
                                                        width: 0),
                                                    borderRadius:
                                                        const BorderRadius.only(
                                                            topRight:
                                                                Radius.circular(
                                                                    8.0),
                                                            topLeft:
                                                                Radius.circular(
                                                                    2.0)),
                                                  ),
                                                  child: Center(
                                                    child: Container(
                                                      child: Text('调试',
                                                          style: tabActiveIndex ==
                                                                  1
                                                              ? activeTextStyle
                                                              : unActiveTextStyle),
                                                    ),
                                                  ),
                                                )),
                                          ),
                                        ],
                                      )),
                                  Positioned(
                                      left: 0,
                                      top: 49,
                                      child: Column(
                                        children: [
                                          if (isJsLoadComply)
                                            Container(
                                              width: 375.w - 17 * 2,
                                              height:
                                                  contentHeight - 100 - 80 - 45,
                                              decoration: BoxDecoration(
                                                  // color: Colors.white,
                                                  border: null,
                                                  borderRadius:
                                                      BorderRadius.only(
                                                    topRight: tabActiveIndex ==
                                                            0
                                                        ? const Radius.circular(
                                                            8.0)
                                                        : const Radius.circular(
                                                            0),
                                                    topLeft: tabActiveIndex == 1
                                                        ? const Radius.circular(
                                                            8.0)
                                                        : const Radius.circular(
                                                            0),
                                                    bottomRight:
                                                        const Radius.circular(
                                                            8.0),
                                                    bottomLeft:
                                                        const Radius.circular(
                                                            8.0),
                                                  )),
                                              child: SizedBox(
                                                  width: double.infinity,
                                                  height: double.infinity,
                                                  child: TabBarView(
                                                    physics:
                                                        const NeverScrollableScrollPhysics(),
                                                    controller: _tabController,
                                                    children: [
                                                      Container(
                                                          width:
                                                              double.infinity,
                                                          child: configIndex(
                                                              configBase:
                                                                  configBase)),
                                                      Container(
                                                          width:
                                                              double.infinity,
                                                          child: dds_debug(
                                                              configBase:
                                                                  configBase)),
                                                    ],
                                                  )),
                                            ),
                                        ],
                                      ))
                                ],
                              ),
                            ),
                          if (!_.isToMonitor.value && configBase != null)
                            Container(
                                width: 375.w,
                                height: 48 + 30,
                                padding: const EdgeInsets.all(15),
                                decoration: BoxDecoration(
                                    color:
                                        const Color.fromRGBO(243, 243, 243, 1),
                                    // color: Colors.white,
                                    border: null,
                                    borderRadius: BorderRadius.only(
                                      topRight: tabActiveIndex == 0
                                          ? const Radius.circular(8.0)
                                          : const Radius.circular(0),
                                      topLeft: tabActiveIndex == 1
                                          ? const Radius.circular(8.0)
                                          : const Radius.circular(0),
                                      bottomRight: const Radius.circular(8.0),
                                      bottomLeft: const Radius.circular(8.0),
                                    )),
                                child: Flex(
                                  direction: Axis.horizontal,
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    if (tabActiveIndex == 0)
                                      kongButton(
                                        buttonSize: Size(167.w, 48),
                                        label: '保存到本地',
                                        onPress: () {
                                          postConfigToTheDevice(
                                              context, configBase);
                                        },
                                        isSubmit: false,
                                      ),
                                    if (tabActiveIndex == 0)
                                      kongButton(
                                        buttonSize: Size(167.w, 48),
                                        label: '部署',
                                        onPress: () {
                                          finishConfig(
                                              context, configBase, _controller,
                                              () {
                                            _iscomplycontroller
                                                .switchiscomply(true);
                                          }, false);
                                        },
                                        isSubmit: true,
                                      ),
                                    if (tabActiveIndex == 1)
                                      kongButton(
                                        buttonSize: Size(375.w - 30, 48),
                                        label: '完成调试',
                                        onPress: () {
                                          finishConfig(
                                              context, configBase, _controller,
                                              () {
                                            // setState(() {
                                            //   _.iscomply.value = true;
                                            // });
                                            _iscomplycontroller
                                                .switchisToMonitor(true);
                                          }, true);
                                        },
                                        isSubmit: true,
                                      ),
                                  ],
                                )),
                        ])))));
  }
}

class TrianglePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final path = Path();
    path.moveTo(0, size.height);
    path.lineTo(size.width, size.height);
    path.lineTo(size.width, 0);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(CustomPainter old) => false;
}

class Triangle extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: TrianglePainter(),
      size: const Size(40, 50),
    );
  }
}
