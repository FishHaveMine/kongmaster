// /*
//  * @Author: FishHaveMine 751174479@qq.com
//  * @Date: 2023-09-26 09:44:41
//  * @LastEditors: FishHaveMine 751174479@qq.com
//  * @LastEditTime: 2024-01-15 17:11:29
//  * @FilePath: /kong_matser/lib/views/wukongHome.dart
//  * @Description: 这是默认设置,请设置`customMade`, 打开koroFileHeader查看配置 进行设置: https://github.com/OBKoro1/koro1FileHeader/wiki/%E9%85%8D%E7%BD%AE
//  */
// // Copyright 2019 The Flutter team. All rights reserved.
// // Use of this source code is governed by a BSD-style license that can be
// // found in the LICENSE file.
// import 'dart:io';
// import 'package:easy_localization/easy_localization.dart' hide TextDirection;
// import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:kong/views/page/Bluetooth/deviceScreen.dart';
// import '../widgets.dart';
// import 'package:flutter_blue_plus/flutter_blue_plus.dart';
// import 'welcomeHome.dart';
// // ignore: camel_case_types
// class homeController extends GetxController {
//   var activeItem = "";
//   void changeTab(index) {
//     activeItem = index;
//     update();
//   }
// }
// // -------------------  页面构建  -------------------
// class HomePage extends StatelessWidget {
//   // ignore: prefer_typing_uninitialized_variables
//   final arguments;
//   const HomePage({super.key, this.arguments});
//   @override
//   Widget build(BuildContext context) {
//     return WillPopScope(
//         onWillPop: () async {
//           Get.offAll(const welcomePgae());
//           return true;
//         },
//         child: Scaffold(
//             appBar: AppBar( flexibleSpace: Container(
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
//                 title: const Text('appTitle').tr(),
//                 centerTitle: true,
//                 actions: const []),
//             body: GetBuilder<homeController>(
//                 init: homeController(),
//                 builder: (controller) {
//                   return Flex(
//                     direction: Axis.vertical,
//                     mainAxisAlignment: MainAxisAlignment.start,
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     verticalDirection: VerticalDirection.down,
//                     textDirection: TextDirection.rtl,
//                     children: [
//                       const FlutterBlueApp(),
//                       Expanded(
//                           child: Card(
//                         elevation: 10,
//                         margin: const EdgeInsets.fromLTRB(15, 10, 15, 15),
//                         child: RefreshIndicator(
//                           onRefresh: () => scanLoading(),
//                           child: SingleChildScrollView(
//                             child: Column(
//                               children: <Widget>[
//                                 StreamBuilder<List<BluetoothDevice>>(
//                                   stream: Stream.periodic(
//                                           const Duration(seconds: 2))
//                                       .asyncMap((_) => FlutterBluePlus
//                                           .instance.),
//                                   initialData: const [],
//                                   builder: (c, snapshot) => Column(
//                                     children: [
//                                       ListTile(
//                                           title: Text('已连接设备',
//                                               style: TextStyle(
//                                                   color: Theme.of(context)
//                                                       .colorScheme
//                                                       .secondary,
//                                                   fontWeight:
//                                                       FontWeight.w800))),
//                                       ...snapshot.data!
//                                           .map((d) => ListTile(
//                                                 title: Text(d.name),
//                                                 subtitle: Text(d.id.toString()),
//                                                 trailing: StreamBuilder<
//                                                     BluetoothDeviceState>(
//                                                   stream: d.state,
//                                                   initialData:
//                                                       BluetoothDeviceState
//                                                           .disconnected,
//                                                   builder: (c, snapshot) {
//                                                     if (snapshot.data ==
//                                                         BluetoothDeviceState
//                                                             .connected) {
//                                                       return ElevatedButton(
//                                                         child:
//                                                             const Text('OPEN'),
//                                                         onPressed: () =>
//                                                             // loadTheDeviceServe(
//                                                             //     d, context)
//                                                             Navigator.of(
//                                                                     context)
//                                                                 .push(MaterialPageRoute(
//                                                                     builder: (context) =>
//                                                                         DeviceScreen(
//                                                                             device:
//                                                                                 d))),
//                                                       );
//                                                     }
//                                                     return Text(snapshot.data
//                                                         .toString());
//                                                   },
//                                                 ),
//                                               ))
//                                           .toList()
//                                     ],
//                                   ),
//                                 ),
//                                 ListTile(
//                                     title: Text('扫描设备',
//                                         style: TextStyle(
//                                             color: Theme.of(context)
//                                                 .colorScheme
//                                                 .secondary,
//                                             fontWeight: FontWeight.w800))),
//                                 StreamBuilder<List<ScanResult>>(
//                                   stream: FlutterBluePlus.instance.scanResults,
//                                   initialData: const [],
//                                   builder: (c, snapshot) => Column(
//                                     children:
//                                         createDevice(snapshot.data, context)
//                                             .toList(),
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ),
//                       )),
//                     ],
//                   );
//                 })));
//   }
// }
// // ignore: non_constant_identifier_names
// List<Widget> createDevice(ListData, context) {
//   List<Widget> back = [];
//   for (var element in ListData) {
//     if (element.device.name.isNotEmpty &&
//         element.device.name.toLowerCase().contains('wu')) {
//       var r = element;
//       back.add(ScanResultTile(
//         result: r,
//         onTap: () => toConnectDevice(r),
//       ));
//     }
//   }
//   return back;
// }
// toConnectDevice(item) {
//   print('--------- toConnectDevice --------');
//   try {
//     var reusult = item.device.connect();
//   } catch (e) {
//     print('--------- toConnectDevice error --------');
//     print(e);
//     SmartDialog.showToast("连接失败");
//   }
// }
// // ignore: camel_case_types
// class deviceList extends StatelessWidget {
//   const deviceList({super.key});
//   @override
//   Widget build(BuildContext context) {
//     return Container();
//   }
// }
// // -------------------  蓝牙配置模块  -------------------
// class FlutterBlueApp extends StatelessWidget {
//   const FlutterBlueApp({Key? key}) : super(key: key);
//   @override
//   Widget build(BuildContext context) {
//     return SizedBox(
//       height: 50,
//       child: StreamBuilder<BluetoothState>(
//           stream: FlutterBluePlus.instance.state,
//           initialData: BluetoothState.unknown,
//           builder: (c, snapshot) {
//             final state = snapshot.data;
//             if (state == BluetoothState.on) {
//               return const BluetoothOnScreen();
//             }
//             return BluetoothOffScreen(state: state);
//           }),
//     );
//   }
// }
// class BluetoothOnScreen extends StatelessWidget {
//   const BluetoothOnScreen({Key? key, this.state}) : super(key: key);
//   final BluetoothState? state;
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Center(
//         child: Row(
//           mainAxisAlignment: MainAxisAlignment.end,
//           children: <Widget>[
//             Padding(
//                 padding: const EdgeInsets.fromLTRB(0, 0, 15, 0),
//                 child: StreamBuilder<bool>(
//                     stream: FlutterBluePlus.instance.isScanning,
//                     initialData: false,
//                     builder: (c, snapshot) {
//                       if (snapshot.data!) {
//                         return ElevatedButton(
//                           child: const Text('停止扫描'),
//                           onPressed: () => FlutterBluePlus.instance.stopScan(),
//                         );
//                       } else {
//                         return ElevatedButton(
//                             child: const Text('开启扫描'),
//                             onPressed: () => scanLoading());
//                       }
//                     })),
//             Padding(
//                 padding: const EdgeInsets.fromLTRB(0, 0, 15, 0),
//                 child: ElevatedButton(
//                   onPressed: Platform.isAndroid
//                       ? () => FlutterBluePlus.instance.turnOff()
//                       : null,
//                   child: const Text('关闭蓝牙'),
//                 ))
//           ],
//         ),
//       ),
//     );
//   }
// }
// Future<void> scanLoading() async {
//   FlutterBluePlus.instance.startScan(timeout: const Duration(seconds: 60));
//   SmartDialog.showLoading(msg: "扫描中..");
//   await Future.delayed(const Duration(seconds: 3));
//   SmartDialog.dismiss();
// }
// class BluetoothOffScreen extends StatelessWidget {
//   const BluetoothOffScreen({Key? key, this.state}) : super(key: key);
//   final BluetoothState? state;
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Align(
//         alignment: Alignment.centerRight,
//         child: Container(
//           padding: const EdgeInsets.fromLTRB(15, 0, 15, 0),
//           child: ElevatedButton(
//             onPressed: Platform.isAndroid
//                 ? () => FlutterBluePlus.instance.turnOn()
//                 : null,
//             child: const Text('开启蓝牙'),
//           ),
//         ),
//       ),
//     );
//   }
// }
