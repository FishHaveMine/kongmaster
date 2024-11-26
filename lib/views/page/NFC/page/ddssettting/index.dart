/*
 * @Author: FishHaveMine 751174479@qq.com
 * @Date: 2023-04-19 10:58:29
 * @LastEditors: hanlf2 751174479@qq.com
 * @LastEditTime: 2024-11-25 18:05:16
 * @FilePath: /kong_matser/lib/views/page/NFC/page/DDSSettting/index.dart
 * @Description: DDS配置页面
 */
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:kong/GetxController/index.dart';
import 'package:kong/unit/confirm.dart';
import 'package:kong/views/page/NFC/ddsHome.dart';
import 'package:kong/views/page/File/index.dart';
import 'package:kong/views/page/File/nfcConfigLocalListModel.dart';
import 'package:kong/views/page/NFC/page/connect/com/resultConfirm.dart';
import 'package:kong/views/page/NFC/page/ddssettting/inddexModel.dart';
import 'package:kong/views/page/NFC/page/ddssettting/share.dart';
import 'package:kong/views/public/kongButton.dart';
import 'package:kong/views/welcomeHome.dart';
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
      fontFamily: 'APPLE MID',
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

    try {
      WiFiForIoTPlugin.forceWifiUsage(false);
    } catch (e) {
      print(e);
    }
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
          padding: const EdgeInsets.all(10),
          child: Column(
            children: [
              Image.asset(
                'images/AwesomeDialogInfo.png',
                width: 120,
              ),
              const Text(
                'ddssettting.dialogtitle',
                style: TextStyle(
                    color: Color.fromRGBO(38, 38, 38, 1),
                    fontSize: 16,
                    fontWeight: FontWeight.w500),
              ).tr(),
              const SizedBox(
                height: 12,
              ),
              const Text(
                'ddssettting.dialogcontent',
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: Color.fromRGBO(15, 17, 28, 0.5),
                    fontSize: 16,
                    fontWeight: FontWeight.w400),
              ).tr(),
              const SizedBox(
                height: 24,
              ),
            ],
          ),
        ),
        btnOk: Column(children: [
          Container(
            width: double.infinity,
            height: 48,
            decoration: BoxDecoration(
                color: const Color.fromRGBO(18, 80, 123, 1),
                borderRadius: BorderRadius.circular(8)),
            child: TextButton(
              onPressed: () {
                tip.dismiss();
              },
              child: const Text(
                'ddssettting.iknow',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w500),
              ).tr(),
            ),
          ),
          const SizedBox(
            height: 14,
          ),
        ]),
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
        isMock = netConfig['mock'];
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

  resetConfig() async {
    KeyID = DateTime.now().toString();
    await getAbout();
    setState(() {
      configBase = {
        "productAddList":
            mainModelv != null ? [json.decode(json.encode(mainModelv))] : [],
        "devices": [],
        "ispostBin": false, //是否部署过
        "iscomply": false //是否完成调试
      };
      KeyID;
      _iscomplycontroller.switchisToMonitor(false);
      _iscomplycontroller.switchiscomply(false);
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
          "ispostBin": false, //是否部署过
          "iscomply": false //是否完成调试
        };
        _iscomplycontroller.switchisToMonitor(false);
        _iscomplycontroller.switchiscomply(false);
        KeyID = DateTime.now().toString();
      });
    } else {
      await _inifFlow(context);
      initHttps(netConfig != null
          ? 'https://${netConfig['httpAddress']}/'
          : 'https://192.168.4.1/');
      bool isLogin = await toLoginDDS(context);
      if (isLogin) {
        await getAbout();

        var DDS_Configuration = await toGetDeviceConfig();
        try {
          setState(() {
            configBase = json.decode(DDS_Configuration);
            _iscomplycontroller
                .switchisToMonitor(configBase['iscomply'] ?? false);
            _iscomplycontroller
                .switchiscomply(configBase['ispostBin'] ?? false);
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
    try {
      String productList = await _readFile('Product_Model.json');

      if (productList == null) {
        productList =
            await rootBundle.loadString("assets/nfcJson/Product_Model.json");
        ;
      }
      Product_ModelBase = json.decode(productList);
      Product_Model = [];
      if (Product_ModelBase['productList'] != null) {
        Product_ModelBase['productList'].forEach((item) => {
              if (item['modelname'] == mainMode)
                {
                  mainModelv = {
                    'modelLabel': item['modelname'],
                    'modelname': item['modelname'],
                    'description': tr('ddssettting.mainModedescription'),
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
    } catch (e) {
      divTipConfirmDialog(context,
          confirmDescription: tr('ddssettting.getProduct_Modelerror'));
      // AwesomeDialog(
      //   context: context,
      //   animType: AnimType.SCALE,
      //   dialogType: DialogType.INFO,
      //   dismissOnTouchOutside: false,
      //   body:  Padding(
      //     padding: const EdgeInsets.all(15),
      //     child: Center(
      //       child: Column(
      //         children: const [
      //           Text('官方配置加载异常'),
      //           Text('请连接网络后重新获取再配置')
      //         ],
      //       ),
      //     ),
      //   ),
      //   title: '',
      //   desc: '',
      //   btnOkText: '确认',
      //   btnOkOnPress: () async => {Get.off(const welcomePgae())},
      // ).show();
    }
  }

  _finish() {
    /**
     * 完成编辑
     */
  }

  _importFile() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['text', 'json'],
      );
      if (result != null) {
        File file = File(result.files.single.path!);
        Directory cacheDir = await getTemporaryDirectory();
        Uint8List li = file.readAsBytesSync();
        String data = String.fromCharCodes(li);
        List<int> bin_ex = [];
        var bin_exObject = json.decode(data);
        print(bin_exObject);
        bool isback = await divConfirmDialog(context,
            confirmDescription: tr('ddssettting.sendbinconfirmDescription'));
        if (isback) {
          var backPost = await toPostBin(bin_ex);
          if (backPost != null) {
            await divTipConfirmDialog(context, confirmDescription: tr('sendbinsuccess'));
          } else {
            print('下发bin数组 失败: ${postErrorTime}');
            await Future.delayed(const Duration(seconds: 1));
            await divTipConfirmDialog(context,
                confirmDescription: tr('sendbinerror'));
          }
        }
      } else {
        return null;
      }
    } catch (e) {}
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
    double contentHeight = MediaQuery.of(context).size.height -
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
                key: ValueKey('body$KeyID'),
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
                    leading: IconButton(
                      icon: Icon(
                        Platform.isAndroid
                            ? Icons.arrow_back
                            : Icons.arrow_back_ios,
                      ),
                      onPressed: () async {
                        bool isback = await divConfirmDialog(context,
                            confirmDescription: tr('leaveTip'));
                        if (isback) {
                          WiFiForIoTPlugin.disconnect();
                          Get.off(const ddsHome());
                        }
                      },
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
                                  print(dataBack.runtimeType);
                                  var check = dataBack.runtimeType == String
                                      ? json.decode(dataBack)
                                      : dataBack;
                                      print("check: ${check.runtimeType}");
                                  if (check['productAddList'] != null &&
                                      check['devices'] != null) {
                                    setState(() {
                                      configBase = check;
                                      KeyID = DateTime.now().toString();
                                    });
                                    SmartDialog.showToast(
                                        tr("configHanderSuccess"));
                                  }
                                }
                              } catch (e) {
                                print(e);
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
                floatingActionButton:
                    Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                  // FloatingActionButton(
                  //     child: const Icon(Icons.file_open),
                  //     onPressed: () {
                  //       _importFile();
                  //     }),
                  // SizedBox(
                  //   height: 15,
                  // ),
                  FloatingActionButton(
                      child: const Icon(Icons.reset_tv_sharp),
                      onPressed: () async {
                        bool isback = await divConfirmDialog(context,
                            confirmDescription: tr('ddssettting.cleanconfig'));
                        if (isback) {
                          resetConfig();
                        }
                        // AwesomeDialog(
                        //   context: context,
                        //   animType: AnimType.SCALE,
                        //   dialogType: DialogType.INFO,
                        //   dismissOnTouchOutside: false,
                        //   body: const Padding(
                        //     padding: EdgeInsets.all(15),
                        //     child: Center(
                        //       child: Text('是否清空存在配置内容'),
                        //     ),
                        //   ),
                        //   title: '',
                        //   desc: '',
                        //   btnCancelText: '取消',
                        //   btnOkText: '确认',
                        //   btnOkOnPress: () => {resetConfig()},
                        //   btnCancelOnPress: () => {},
                        // ).show();
                      }),
                  // ignore: prefer_const_constructors
                  SizedBox(
                    height: 15,
                  ),
                  FloatingActionButton(
                      child: const Icon(Icons.av_timer),
                      onPressed: () {
                        setDeviceTime();
                      }),
                  // ignore: prefer_const_constructors
                  SizedBox(
                    height: 80,
                  )
                ]),
                body: Scaffold(
                    key: ValueKey('Scaffoldbody$KeyID'),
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
                                child: Container(
                                    width: 375.w,
                                    height: contentHeight,
                                    decoration: BoxDecoration(
                                      color: const Color.fromRGBO(
                                          243, 243, 243, 1),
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
                              key: ValueKey('boisToMonitordy1_$KeyID'),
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
                              padding: const EdgeInsets.fromLTRB(17, 17, 17, 0),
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
                                                      child: Text(tr('config'),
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
                                                      child: Text(
                                                          tr('menu_debug'),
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
                                                  contentHeight - 50 - 78 - 17,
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
                                                              key: ValueKey(
                                                                  'boisPositioned${tabActiveIndex}+$KeyID'),
                                                              configBase:
                                                                  configBase)),
                                                      Container(
                                                          width:
                                                              double.infinity,
                                                          child: dds_debug(
                                                              key: ValueKey(
                                                                  'boisPositioned${tabActiveIndex}+$KeyID'),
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
                                key: ValueKey('boisToMonitordy2_$KeyID'),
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
                                        label: tr('createLocalConfigBtn'),
                                        onPress: () async {
                                          bool isback = await divConfirmDialog(
                                              context,
                                              confirmTitle: "",
                                              confirmDescription:
                                                  tr("createLocalConfigTip"));
                                          if (isback) {
                                            var text = await SendCommentPage
                                                .show2<String>(context);
                                            String fileName = text!;
                                            createFile(fileName,
                                                json.encode(configBase));
                                          }
                                        },
                                        isSubmit: false,
                                      ),
                                    if (tabActiveIndex == 0)
                                      kongButton(
                                        buttonSize: Size(167.w, 48),
                                        label: tr('deploy'),
                                        onPress: () {
                                          if (isMock) {
                                            finishConfig(context, configBase,
                                                _controller, () {
                                              _iscomplycontroller
                                                  .switchiscomply(true);
                                            }, false);
                                            return;
                                          }

                                          try {
                                            /**
                                           * 1.判断设备是否为空
                                           * 2.判断设备是否都配置完成
                                           * 
                                           * 部署判断条件通过后  修改 ispostBin属性，进行缓存，下次进入配置页面后如果没有修改内容可以直接跳转到“调试页”
                                           */
                                            bool isDevicesFinish = true;
                                            if (configBase['devices'] != null) {
                                              for (var element
                                                  in configBase['devices']) {
                                                if (!element['isCompleted']) {
                                                  isDevicesFinish = false;
                                                }
                                              }
                                            } else {
                                              isDevicesFinish = false;
                                              divTipConfirmDialog(context,
                                                  confirmDescription: tr('ddssettting.devicesaddtip'));
                                              // AwesomeDialog(
                                              //   context: context,
                                              //   animType: AnimType.SCALE,
                                              //   dialogType: DialogType.INFO,
                                              //   dismissOnTouchOutside: false,
                                              //   body: const Padding(
                                              //     padding: EdgeInsets.all(15),
                                              //     child: Center(
                                              //       child: Text('请添加设备'),
                                              //     ),
                                              //   ),
                                              //   title: '',
                                              //   desc: '',
                                              //   btnOkOnPress: () => {},
                                              // ).show();
                                              return;
                                            }
                                            if (isDevicesFinish) {
                                              configBase['ispostBin'] = true;
                                              finishConfig(context, configBase,
                                                  _controller, () {
                                                _iscomplycontroller
                                                    .switchiscomply(true);
                                              }, false);
                                            } else {
                                              divTipConfirmDialog(context,
                                                  confirmDescription:
                                                      tr('ddssettting.ispostBintip'));
                                              // AwesomeDialog(
                                              //   context: context,
                                              //   animType: AnimType.SCALE,
                                              //   dialogType: DialogType.INFO,
                                              //   dismissOnTouchOutside: false,
                                              //   body: const Padding(
                                              //     padding: EdgeInsets.all(15),
                                              //     child: Center(
                                              //       child: Text('请完成设备配置'),
                                              //     ),
                                              //   ),
                                              //   title: '',
                                              //   desc: '',
                                              //   btnOkOnPress: () => {},
                                              // ).show();
                                            }
                                          } catch (e) {
                                            divTipConfirmDialog(context,
                                                confirmDescription: '$e');
                                            // AwesomeDialog(
                                            //   context: context,
                                            //   animType: AnimType.SCALE,
                                            //   dialogType: DialogType.ERROR,
                                            //   dismissOnTouchOutside: false,
                                            //   body: Padding(
                                            //     padding:
                                            //         const EdgeInsets.all(15),
                                            //     child: Center(
                                            //       child: Text('$e'),
                                            //     ),
                                            //   ),
                                            //   title: '',
                                            //   desc: '',
                                            //   btnOkOnPress: () => {},
                                            // ).show();
                                          }
                                        },
                                        isSubmit: true,
                                      ),
                                    if (tabActiveIndex == 1)
                                      kongButton(
                                        buttonSize: Size(375.w - 30, 48),
                                        label: tr('ddssettting.finish'),
                                        onPress: () {
                                          configBase['iscomply'] = true;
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
