/*
 * @Author: FishHaveMine 751174479@qq.com
 * @Date: 2023-09-26 09:44:41
 * @LastEditors: hanlf2 751174479@qq.com
 * @LastEditTime: 2024-11-26 10:14:26
 * @FilePath: /kong_matser/lib/main.dart
 * @Description: 这是默认设置,请设置`customMade`, 打开koroFileHeader查看配置 进行设置: https://github.com/OBKoro1/koro1FileHeader/wiki/%E9%85%8D%E7%BD%AE
 */
// Copyright 2018 The Flutter team. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:kong/views/welcomeHome.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import './globalData.dart';
import './router/index.dart';
import 'views/api/MyHttpOverrides.dart';
import './views/themes/index.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';

Future<String> fetchAndSaveJsonData(lang) async {
  String url =
      "https://btri-dev.midea.com/api/mibp-basic-account/v1/i18n/kv/pair?source=kongmaster&lang=$lang"; // 替换为实际URL
  print(url);
  final response = await dio.get(url);

  if (response.statusCode == 200) {
    // 如果需要可以解析 JSON 数据
    var data = response.data["data"];
    // 获取保存文件的路径
    final directory = await getApplicationDocumentsDirectory();
    final filePath =
        '${directory.path}/${lang.toString().replaceAll("_", "-")}.json';
    final file = File(filePath);
    // 将数据写入文件
    await file.writeAsString(json.encode(data));
    print('数据已保存到: $filePath');
    return '${directory.path}';
  } else {
    print('请求失败，状态码：${response.statusCode}');
    return '';
  }
}

void main() async {
  HttpOverrides.global = MyHttpOverrides();
  // WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  // FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  // Show splash screen for 2 seconds
  runApp(
    SizedBox(
      child: Image.asset(
        'images/public/Splash.png',
        fit: BoxFit.cover,
      ),
    ),
  );
  bool conn = false;
  String en_US = "";
  String zh_CN = "";
  try {
    conn = await checkNet();
    if (conn) {
      try {
        zh_CN = await fetchAndSaveJsonData("zh_CN");
        en_US = await fetchAndSaveJsonData("en_US");
      } catch (e) {}

      await Future.delayed(const Duration(seconds: 2));
    }
  } catch (e) {}

  runApp(
    EasyLocalization(
        supportedLocales: const [Locale('zh', 'CN'), Locale('en', 'US')],
        // path:
        //     'http://192.168.100.165:3000/translations', // <-- change the path of the translation files
        path: !conn
            ? 'assets/translations'
            : en_US != ""
                ? en_US
                : 'assets/translations',
        fallbackLocale: const Locale('zh', 'CN'),
        child: MyApp()),
  );
}

class MyApp extends StatelessWidget {
  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 560),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MultiProvider(
            providers: [
              ChangeNotifierProvider(create: (_) => GlobalData()),
            ],
            child: Consumer<GlobalData>(
              builder: (context, darkModeProvider, _) {
                return const MyAppRe();
              },
            ));
        ;
      },
    );
  }
}

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

class MyAppRe extends StatefulWidget {
  const MyAppRe({super.key});
  @override
  MyAppState createState() => MyAppState();
}

class MyAppState extends State<MyAppRe> {
  String _appVersion = 'Unknown';
  String _buildNumber = 'Unknown';
  Future<void> _fetchAppVersion() async {
    final packageInfo = await PackageInfo.fromPlatform();
    setState(() {
      _appVersion = packageInfo.version; // 应用版本号
      _buildNumber = packageInfo.buildNumber; //可获取构建号
    });
    externalVersion = _appVersion;
    internalVersion = _buildNumber;
    print("_appVersion: $_appVersion  _buildNumber:$_buildNumber ");
  }

  @override
  void initState() {
    super.initState();
    _fetchAppVersion();
    // FlutterNativeSplash.remove();
    // loadTheBaseMsg(context);
  }

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      navigatorKey: navigatorKey,
      navigatorObservers: [FlutterSmartDialog.observer],
      builder: FlutterSmartDialog.init(),
      theme: Themes.white,
      darkTheme: ThemeData.dark(),
      themeMode: ThemeMode.light,
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) {
        ///根据语言环境来获取 taskTitle
        return tr('helloWorld');
      },
      home: const welcomePgae(),
      key: ValueKey(context.locale.toString()),
      routes: routesBase,
      onGenerateRoute: onGenerateRoute,
      onUnknownRoute: (setting) {
        return MaterialPageRoute(builder: (_) => const welcomePgae());
      },
      localizationsDelegates: context.localizationDelegates,
      supportedLocales: context.supportedLocales,
      locale: context.locale,
    );
  }
}
