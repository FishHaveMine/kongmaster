/*
 * @Author: FishHaveMine 751174479@qq.com
 * @Date: 2022-09-02 09:20:12
 * @LastEditors: FishHaveMine 751174479@qq.com
 * @LastEditTime: 2023-05-31 16:45:13
 * @FilePath: /kong_matser/lib/router/index.dart
 * @Description: 这是默认设置,请设置`customMade`, 打开koroFileHeader查看配置 进行设置: https://github.com/OBKoro1/koro1FileHeader/wiki/%E9%85%8D%E7%BD%AE
 */
import 'package:flutter/material.dart';
import 'package:kong/views/login.dart';
import 'package:kong/views/page/File/index.dart';
import 'package:kong/views/page/NFC/page/ddssettting/index.dart';
import '../views/page/NFC/ddsHome.dart';
import '../views/page/NFC/page/connect/connect.dart';
import '../views/page/VRF/index.dart';
import '../views/wukongHome.dart';
import '../views/page/UserCenter/userCenter.dart';

final routesBase = {
  '/home': (context, {arguments}) => FlutterBlueApp(),
  '/login': (context, {arguments}) => loginWeb(),
  '/ddsHome': (context, {arguments}) => ddsHome(),
  '/vrfIndexView': (context, {arguments}) => vrfHome(),
  '/nfcConfigList': (context, {arguments}) => nfcConfigList(),
  // '/NFCConnectPage': (context, {arguments}) => NFCConnectPage(),  //NFC连接页

  '/user': (context, {arguments}) => userPage(),
  // '/deviceConfig': (context, {arguments}) => RegisterFormGetx(),
};

var onGenerateRoute = (RouteSettings settings) {
  //String? 表示name为可空类型
  final String? name = settings.name;
  //Function? 表示pageContentBuilder为可空类型
  final Function? pageContentBuilder = routesBase[name];
  if (pageContentBuilder != null) {
    if (settings.arguments != null) {
      final Route route = MaterialPageRoute(
          builder: (context) =>
              pageContentBuilder(context, arguments: settings.arguments));
      return route;
    } else {
      final Route route =
          MaterialPageRoute(builder: (context) => pageContentBuilder(context));
      return route;
    }
  }
};
