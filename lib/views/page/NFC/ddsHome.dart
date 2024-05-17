// ignore_for_file: unnecessary_this
/*
 * @Author: FishHaveMine 751174479@qq.com
 * @Date: 2023-04-04 16:42:23
 * @LastEditors: FishHaveMine 751174479@qq.com
 * @LastEditTime: 2023-11-02 15:35:18
 * @FilePath: /kong_matser/lib/views/ddsHome.dart
 * @Description: 这是默认设置,请设置`customMade`, 打开koroFileHeader查看配置 进行设置: https://github.com/OBKoro1/koro1FileHeader/wiki/%E9%85%8D%E7%BD%AE
 */
import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/route_manager.dart';
import 'package:kong/views/login.dart';
import 'package:kong/views/page/NFC/index.dart';
import 'package:kong/views/public/myIcons.dart';
import 'package:kong/views/page/UserCenter/userCenter.dart';
import 'package:provider/provider.dart';
import '../../../globalData.dart';
import '../../welcomeHome.dart';

class ddsHome extends StatefulWidget {
  const ddsHome({super.key});
  @override
  State<ddsHome> createState() => _ddsHomeState();
}

class _ddsHomeState extends State<ddsHome> {
  int _currentIndex = 0;
  final List _HomePage = [
    // RegisterFormGetx(),
    // doTestMyApp(),
    // StepperDemo(),
    const nfcIndexView(),
    // deviceListPage(),
    // FlutterJsHomeScreen(),
    userPage()
  ];
  @override
  Widget build(BuildContext context) {
    return WillPopScope(
        onWillPop: () async {
          Get.offAll(const welcomePgae());
          return true;
        },
        child: Scaffold(
          appBar: PreferredSize(
              preferredSize: Size(375.w, 56),
              child: Offstage(
                offstage: _currentIndex == 1 ? true : false,
                child: AppBar(
                    title: const Text('appTitle').tr(),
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
                      icon:  Icon(Platform.isAndroid ? Icons.arrow_back : Icons.arrow_back_ios,),
                      onPressed: () {
                        Get.offAll(const welcomePgae());
                      },
                    ),
                    centerTitle: true,
                    actions: const []),
              )),
          body: this._HomePage[this._currentIndex],
          bottomNavigationBar: BottomNavigationBar(
            selectedItemColor: Theme.of(context).colorScheme.secondary,
            currentIndex: this._currentIndex,
            // ignore: non_constant_identifier_names
            onTap: (int Index) async {
              if (Index == 1) {
                if (!Provider.of<GlobalData>(context, listen: false).isLogin) {
                  Get.off(const loginWeb());
                  return;
                }
              }
              setState(() {
                this._currentIndex = Index;
              });
            },
            items: [
              // BottomNavigationBarItem(
              //     icon: Icon(Icons.bluetooth), label: tr('bottomNavigationTitle1')),
              BottomNavigationBarItem(
                  icon: const Padding(
                      padding: EdgeInsets.fromLTRB(0, 5, 10, 5),
                      child: Icon(MyIcons.icon_lianjie, size: 16)),
                  label: tr('bottomNavigationTitle2')),
              BottomNavigationBarItem(
                  icon: const Padding(
                      padding: EdgeInsets.fromLTRB(0, 5, 0, 5),
                      child: Icon(MyIcons.icon_wode, size: 16)),
                  label: tr('bottomNavigationTitle3'))
            ],
          ),
        ));
    ;
  }
}
