// Copyright 2018 The Flutter team. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import './globalData.dart';

import './router/index.dart';

import './views/home.dart';
import './views/deviceList.dart';
import './views/userCenter.dart';
import './views/themes/index.dart';

import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider( create: (_) => GlobalData()),
      ],
      child: Consumer<GlobalData>(
      builder: (context, darkModeProvider, _) {
        return MyAppRe();
      },
    ));
  }
}
class MyAppRe extends StatefulWidget {
  const MyAppRe({super.key});

  @override
  MyAppState createState() => MyAppState();
}

class _AppSetting {
  _AppSetting();
  late Null Function(Locale locale) changeLocale;
  late Locale _locale;
}

class MyAppState extends State<MyAppRe> {
  static _AppSetting setting = _AppSetting();

  @override
  void initState() {
    super.initState();
    setting._locale = Locale('zh');
    setting.changeLocale = (Locale locale) {
      setState(() {
        setting._locale = locale;
      });
    };
  }

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      navigatorObservers: [FlutterSmartDialog.observer],
      builder: FlutterSmartDialog.init(),
      theme:  Themes.white,
      darkTheme: ThemeData.dark(),
      themeMode: ThemeMode.light,
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) {
        ///根据语言环境来获取 taskTitle
        return AppLocalizations.of(context).helloWorld;
      },
      home: const FirstPage(),
      routes: routesBase,
      onGenerateRoute: onGenerateRoute,
      onUnknownRoute: (setting) {
        return MaterialPageRoute(builder: (_) => FirstPage());
      },
      locale: setting._locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      localeResolutionCallback: (
        Locale? locale,
        Iterable<Locale> supportedLocales,
      ) {
        return locale;
      },
    );
  }
}

class FirstPage extends StatefulWidget {
  const FirstPage({super.key});

  @override
  State<FirstPage> createState() => _FirstPageState();
}

class _FirstPageState extends State<FirstPage> {
  int _currentIndex = 0;
  List _HomePage = [
    HomePage(),
    deviceListPage(),
    UserPage(),
  ];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar:
        AppBar(title: Text(AppLocalizations.of(context)!.appTitle), actions: [
        Padding(
            padding: EdgeInsets.fromLTRB(0, 0, 15, 0),
            child: IconButton(
              onPressed: () {
                print('onPressed');
                changeLocale(context);
              },
              iconSize: 24,
              icon: Icon(Icons.language),
            ))
      ]),
      body: this._HomePage[this._currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: this._currentIndex,
        onTap: (int Index) {
          setState(() {
            this._currentIndex = Index;
          });
        },
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: AppLocalizations.of(context)!.bottomNavigationTitle1),
          BottomNavigationBarItem(icon: Icon(Icons.dns), label: AppLocalizations.of(context)!.bottomNavigationTitle2),
          BottomNavigationBarItem(icon: Icon(Icons.portrait), label: AppLocalizations.of(context)!.bottomNavigationTitle3)
        ],
      ),
    );
    ;
  }
}

void changeLocale(context) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext context) {
      return new SimpleDialog(
        title: new Text("请选择语言"),
        children: <Widget>[
          SimpleDialogOption(
            onPressed: () {
              switchLanguage(0);
              Navigator.of(context).pop();
            },
            child: const Text("中文"),
          ),
          SimpleDialogOption(
            onPressed: () {
              switchLanguage(1);
              Navigator.of(context).pop();
            },
            child: const Text("英语"),
          ),
        ],
      );
    },
  );
}

void switchLanguage(int index) {
  switch (index) {
    case 0:
      MyAppState.setting.changeLocale(Locale('zh'));
      break;
    case 1:
      MyAppState.setting.changeLocale(Locale('en'));
      break;
  }
}
