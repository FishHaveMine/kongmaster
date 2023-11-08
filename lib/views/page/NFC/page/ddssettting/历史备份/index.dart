// /*
//  * @Author: FishHaveMine 751174479@qq.com
//  * @Date: 2023-04-19 10:58:29
//  * @LastEditors: FishHaveMine 751174479@qq.com
//  * @LastEditTime: 2023-09-05 14:28:03
//  * @FilePath: /kong_matser/lib/views/page/NFC/page/DDSSettting/index.dart
//  * @Description: DDS配置页面
//  */
// import 'dart:async';
// import 'dart:convert';
// import 'dart:io';

// import 'package:easy_localization/easy_localization.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
// import 'package:get/get.dart';
// import 'package:kong/GetxController/index.dart';
// import 'package:kong/unit/confirm.dart';
// import 'package:kong/views/ddsHome.dart';
// import 'package:kong/views/page/File/index.dart';
// import 'package:kong/views/page/NFC/page/ddssettting/InheritedTestModel.dart';
// import 'package:kong/views/page/NFC/page/ddssettting/inddexModel.dart';
// import 'package:kong/views/page/NFC/page/ddssettting/page/dds_monitor.dart';
// import 'package:path_provider/path_provider.dart';
// import 'package:wifi_iot/wifi_iot.dart';

// import 'page/dds_device.dart';
// import 'page/dds_model.dart';

// class ddssettting extends StatefulWidget {
//   ddssettting({super.key, required this.Setting});
//   String Setting;
//   @override
//   State<ddssettting> createState() => _ddssetttingState();
// }

// class _ddssetttingState extends State<ddssettting> with WidgetsBindingObserver {
//   deviceConfigController workersController = Get.put(deviceConfigController());

//   late InheritedTestModel _inheritedTestModel;
//   var configBase; // 对应的DDC配置JSON

//   List<Widget> page = [];
//   List<String> pageName = [tr('configType1'), tr('configType2')];
//   bool iscomply = false; //是否已经完成配置，初始化自动跳转配置页
//   late StreamController streamController;
//   bool isMock = false;
//   /**
//    * 配置页操作对象
//    */
//   var netConfig;
//   StepperType stepperType = StepperType.horizontal;
//   var KeyID = "";

//   @override
//   void dispose() {
//     WidgetsBinding.instance.removeObserver(this);
//     deviceToken = '';
//     isMock = false;
//     isMockConfig = false;
//     super.dispose();
//   }

//   @override
//   void didChangeAppLifecycleState(AppLifecycleState state) {
//     switch (state) {
//       case AppLifecycleState.inactive: // 处于这种状态的应用程序应该假设它们可能在任何时候暂停。
//         break;
//       case AppLifecycleState.resumed: //从后台切换前台，界面可见
//         try {
//           WiFiForIoTPlugin.forceWifiUsage(true);
//         } catch (e) {
//           print(e);
//         }
//         break;
//       case AppLifecycleState.paused: // 界面不可见，后台
//         break;
//       case AppLifecycleState.detached: // APP结束时调用
//         break;
//     }
//   }

//   @override
//   void initState() {
//     // TODO: implement initState
//     super.initState();
//     try {
//       WiFiForIoTPlugin.forceWifiUsage(true);
//     } catch (e) {
//       print(e);
//     }
//     _inheritedTestModel = new InheritedTestModel(0);
//     KeyID = DateTime.now().toString();
//     WidgetsBinding.instance.addObserver(this);
//     try {
//       netConfig = json.decode(widget.Setting);
//       if (netConfig['mock'] != null) {
//         isMockConfig = netConfig['mock'];
//         setState(() {
//           isMock = netConfig['mock'];
//         });
//       }
//     } catch (e) {
//       print(e);
//     }
//     initToDDs(context);
//   }

//   /** 加载dds配置 */
//   Future<void> initToDDs(context) async {
//     try {
//       WiFiForIoTPlugin.forceWifiUsage(true);
//     } catch (e) {
//       print(e);
//     }
//     if (isMock) {
//       await _inifFlow();
//       //模拟配置
//       setState(() {
//         configBase = {
//           "productAddList":
//               mainModelv != null ? [json.decode(json.encode(mainModelv))] : [],
//           "devices": [],
//           "iscomply": false
//         };
//         iscomply = false;
//       });
//     } else {
//       await _inifFlow();
//       initHttps(
//           context,
//           netConfig != null
//               ? 'https://${netConfig['httpAddress']}/'
//               : 'https://192.168.4.1/');
//       bool isLogin = await toLoginDDS(context);
//       if (isLogin) {
//         var DDS_Configuration = await toGetDeviceConfig();
//         try {
//           setState(() {
//             configBase = json.decode(DDS_Configuration.data);
//             iscomply = configBase['iscomply'] ?? false;
//           });
//         } catch (e) {
//           setState(() {
//             configBase = {
//               "productAddList": mainModelv != null
//                   ? [json.decode(json.encode(mainModelv))]
//                   : [],
//               "devices": [],
//               "iscomply": false
//             };
//             iscomply = configBase['iscomply'] ?? false;
//           });
//         }
//       }
//     }
//   }

// /**读取文件 */
//   _readFile(FileName) async {
//     print('读取APP内存文件：${FileName}');
//     var documentsDirectory = await getApplicationDocumentsDirectory();
//     String path =
//         '${documentsDirectory.path}${Platform.pathSeparator}NFCCONFIGDDSBase${Platform.pathSeparator}${FileName}';
//     ;
//     var send;
//     var file = File(path);
//     if (file.existsSync()) {
//       String Code = '';
//       List lines = await file.readAsLines();
//       lines.forEach((element) {
//         Code = Code + element;
//       });
//       try {
//         send = Code;
//       } catch (e) {
//         print('读取APP内存文件：${FileName} 失败${e}');
//       }
//       return send;
//     } else {
//       return null;
//     }
//   }

//   _inifFlow() async {
//     /** 加载dds配置 */
//     var productList = await _readFile('Product_Model.json');
//     if (productList == null) {
//       productList =
//           await rootBundle.loadString("assets/nfcJson/Product_Model.json");
//       ;
//     }
//     print('productList:${productList}');
//     Product_ModelBase = json.decode(productList);
//     Product_Model = [];
//     if (Product_ModelBase['productList'] != null) {
//       Product_ModelBase['productList'].forEach((item) => {
//             if (item['modelname'] == 'mainModelv1')
//               {
//                 mainModelv = {
//                   'modelLabel': item['modelname'],
//                   'modelname': item['modelname'],
//                   'description': '模块1',
//                   'address': 0,
//                   'property': item['property'],
//                   "tag": item['tag'],
//                 }
//               },
//             item['value'] = item['name'],
//             item['text'] = item['name'],
//             Product_Model.add(item)
//           });
//     }

//     await initAllFlowList();
//   }

//   _incrementCount() {
//     setState(() {
//       _inheritedTestModel =
//           new InheritedTestModel(_inheritedTestModel.step + 1);
//     });
//   }

//   _reduceCount() {
//     setState(() {
//       _inheritedTestModel =
//           new InheritedTestModel(_inheritedTestModel.step - 1);
//     });
//   }

//   _setStep(value) {
//     setState(() {
//       _inheritedTestModel = new InheritedTestModel(value);
//     });
//   }

//   _finish() {
//     /**
//      * 完成编辑
//      */
//   }

//   @override
//   Widget build(BuildContext context) {
//     return WillPopScope(
//         onWillPop: () async {
//           bool isback = await divConfirmDialog(context,
//               confirmDescription: tr('leaveTip'));
//           if (isback) {
//             WiFiForIoTPlugin.disconnect();
//             Get.off(const ddsHome());
//           }
//           //拦截
//           return false;
//         },
//         child: InheritedContext(
//             inheritedTestModel: _inheritedTestModel,
//             increment: _incrementCount,
//             reduce: _reduceCount,
//             setStep: _setStep,
//             finish: _finish,
//             child: Scaffold(
//                 key: ValueKey(KeyID),
//                 appBar: AppBar(
//                     flexibleSpace: Container(
//                       decoration: const BoxDecoration(
//                         gradient: LinearGradient(
//                           begin: Alignment.topCenter,
//                           end: Alignment.bottomCenter,
//                           colors: [
//                             Color.fromRGBO(29, 94, 141, 1),
//                             Color.fromRGBO(31, 100, 144, 1),
//                           ],
//                         ),
//                       ),
//                     ),
//                     title: iscomply
//                         ? const Text("monitorAppBar").tr()
//                         : Text(pageName[_inheritedTestModel.step]),
//                     centerTitle: true,
//                     actions: [
//                       if (!iscomply)
//                         TextButton(
//                             onPressed: () async {
//                               var dataBack = await Get.to(
//                                   nfcConfigList(isSelectImport: true));
//                               try {
//                                 if (dataBack != null) {
//                                   var check = json.decode(dataBack);
//                                   if (check['productAddList'] != null &&
//                                       check['devices'] != null) {
//                                     setState(() {
//                                       configBase = check;
//                                       KeyID = DateTime.now().toString();
//                                     });
//                                   }
//                                 }
//                               } catch (e) {
//                                 SmartDialog.showToast(tr("configHanderError"));
//                               }
//                             },
//                             child: const Text(
//                               'import',
//                               style: TextStyle(color: Colors.white),
//                             ).tr()),
//                       if (iscomply)
//                         TextButton(
//                             onPressed: () async {
//                               setState(() {
//                                 iscomply = false;
//                               });
//                             },
//                             child: const Text(
//                               'backToSetting',
//                               style: TextStyle(color: Colors.white),
//                             ).tr()),
//                     ]),
//                 floatingActionButton:
//                     Column(mainAxisAlignment: MainAxisAlignment.end, children: [
//                   if (!iscomply)
//                     FloatingActionButton(
//                       heroTag: 'readeDDS',
//                       tooltip: tr('getDDSConfig'),
//                       onPressed: () async {
//                         bool isback = await divConfirmDialog(context,
//                             confirmDescription: tr('reloadConfig'));
//                         if (isback) {
//                           if (isMock) {
//                             //模拟配置
//                             setState(() {
//                               configBase = {
//                                 "productAddList": mainModelv
//                                     ? [json.decode(json.encode(mainModelv))]
//                                     : [],
//                                 "devices": []
//                               };
//                               KeyID = DateTime.now().toString();
//                             });
//                           } else {
//                             var DDS_Configuration = await toGetDeviceConfig();
//                             try {
//                               setState(() {
//                                 configBase =
//                                     json.decode(DDS_Configuration.data);
//                                 KeyID = DateTime.now().toString();
//                               });
//                             } catch (e) {
//                               setState(() {
//                                 configBase = {
//                                   "productAddList": mainModelv
//                                       ? [json.decode(json.encode(mainModelv))]
//                                       : [],
//                                   "devices": [],
//                                   "iscomply": false
//                                 };
//                                 iscomply = configBase['iscomply'] ?? false;
//                                 KeyID = DateTime.now().toString();
//                               });
//                             }
//                           }
//                         }
//                       },
//                       child: const Icon(Icons.add_to_home_screen),
//                     ),
//                   const SizedBox(
//                     width: 20,
//                     height: 20,
//                   ),
//                   if (!iscomply)
//                     FloatingActionButton(
//                       heroTag: 'updataDDs',
//                       tooltip: tr('saveDDSConfig'),
//                       onPressed: () async {
//                         bool isback = await divConfirmDialog(context,
//                             confirmDescription: tr('uploadConfig'));
//                         if (isback) {
//                           postConfigToTheDevice(context, configBase);
//                         }
//                       },
//                       child: const Icon(Icons.send_to_mobile),
//                     ),
//                   const SizedBox(
//                     width: 20,
//                     height: 120,
//                   ),
//                 ]),
//                 body: Scaffold(
//                     floatingActionButton: Column(
//                       mainAxisAlignment: MainAxisAlignment.end,
//                       children: [],
//                     ),
//                     body: !iscomply
//                         ? Container(
//                             width: 375.w,
//                             height: 575.h - 56 - 30,
//                             padding: const EdgeInsets.all(15),
//                             color: Theme.of(context).backgroundColor,
//                             child: configBase != null
//                                 ? SingleChildScrollView(
//                                     child: _inheritedTestModel.step == 0
//                                         ? ddsModel(configBase: configBase)
//                                         : ddsDevice(configBase: configBase),
//                                   )
//                                 : Center(
//                                     child: TextButton(
//                                         child: const Text("reload").tr(),
//                                         onPressed: () {
//                                           initToDDs(context);
//                                         }),
//                                   ))
//                         : Container(
//                             width: 375.w,
//                             height: 575.h - 56 - 30,
//                             padding: const EdgeInsets.all(15),
//                             color: Theme.of(context).backgroundColor,
//                             child: dds_monitor(
//                               configBase: configBase,
//                             ))))));
//   }
// }
