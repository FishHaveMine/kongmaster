/*
 * “配置”页布局
 */
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:kong/views/page/VRF/page/configSetting/commonPage.dart';
import 'package:kong/views/page/VRF/page/configShowing/scenceShow.dart';
import 'package:kong/views/page/VRF/share.dart';
import 'package:kong/views/page/VRF/unit/udpUnit.dart';

import 'deviceShow.dart';

class showingIndex extends StatefulWidget {
  showingIndex({super.key});

  @override
  State<showingIndex> createState() => _showingIndexState();
}

class _showingIndexState extends State<showingIndex>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int activeIndex = 0;

  List<Widget> tabView = [const scenceShow(), const deviceShow()];

  Timer? t;
  Map environment = {};
  _initTime() {
    t = Timer.periodic(const Duration(seconds: 30), (timer) {
      _initStatus();
    });
  }

  int errorTime = 0;
  _initStatus() async {
    try {
      var back = await udpService?.post({
        "op": "get_device_status",
        "data": {},
      });
      List data = back['data']['deviceList'];
      for (var element in data) {
        if (element['pm25'] != null && element['co2'] != null) {
          environment = element;
        }
      }
      errorTime = 0;
      setState(() {
        environment;
      });
    } catch (e) {
      print(e);
      errorTime++;
      if(errorTime < 6) {
        _initStatus();
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: tabView.length, vsync: this);
    _tabController.addListener(_handelTabSelection);
    _initTime();
    _initStatus();
  }

  void _handelTabSelection() {
    if (_tabController.indexIsChanging) {
      setState(() {
        activeIndex = _tabController.index;
      });
    }
  }

  @override
  void dispose() {
    try {
      t!.cancel();
    } catch (e) {}
    _tabController.removeListener(_handelTabSelection);
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    MediaQueryData mediaQueryData = MediaQuery.of(context);

    // Get screen height in logical pixels
    double screenHeight = mediaQueryData.size.height;

    // Get height of app bar
    double appBarHeight = AppBar().preferredSize.height;

    // Calculate remaining height for page content
    double contentHeight = screenHeight - appBarHeight;
    return GetBuilder<vrfsetttingController>(
        builder: (_) => Column(children: [
              Container(
                  width: 375.w - 17 * 2,
                  padding: EdgeInsets.fromLTRB(0, 24, 0, 0),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      headerItem(
                        title: environment['pm25'] != null
                            ? environment['pm25'].toString()
                            : '--',
                        titleValue: 'PM2.5',
                      ),
                      headerItem(
                        title: environment['co2'] != null
                            ? environment['co2'].toString()
                            : '--',
                        titleValue: 'CO2',
                      ),
                      headerItem(
                        title: environment['tvoc'] != null
                            ? environment['tvoc'].toString()
                            : '--',
                        titleValue: 'VOC',
                      ),
                      headerItem(
                        title: environment['hcho'] != null
                            ? environment['hcho'].toString()
                            : '--',
                        titleValue: '甲醛',
                      )
                    ],
                  )),
              Container(
                  width: 375.w - 17 * 2,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                  ),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(35.w, 24, 35.w, 16),
                    child: Center(
                      child: Container(
                        width: 270.w,
                        // height: 30,
                        decoration: const BoxDecoration(
                          color: Color.fromRGBO(230, 230, 230, 1),
                          borderRadius: BorderRadius.all(Radius.circular(3)),
                        ),
                        child: TabBar(
                          indicatorPadding: const EdgeInsets.all(0),
                          controller: _tabController,
                          indicator: BoxDecoration(
                            border: Border.all(
                                width: 2,
                                color: const Color.fromRGBO(230, 230, 230, 1)),
                            borderRadius:
                                const BorderRadius.all(Radius.circular(3)),
                            color: Colors.white,
                          ),
                          labelColor: const Color.fromRGBO(18, 80, 123, 1),
                          unselectedLabelColor:
                              const Color.fromRGBO(13, 13, 13, 0.75),
                          isScrollable: false,
                          tabs: const [
                            Tab(
                              child: SizedBox(
                                height: 30,
                                child: Center(child: Text("场景")),
                              ),
                            ),
                            Tab(
                              child: SizedBox(
                                height: 30,
                                child: Center(child: Text("设备控制")),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )),
              Expanded(
                  child: Container(
                      width: double.infinity,
                      color: const Color.fromRGBO(243, 243, 243, 1),
                      child: tabView[activeIndex])),
            ]));
    ;
  }
}

class headerItem extends StatelessWidget {
  String title;
  String titleValue;
  headerItem({
    super.key,
    required this.title,
    required this.titleValue,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 320.w / 4,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
          ),
          const Padding(padding: EdgeInsets.all(2)),
          Text(titleValue,
              style: const TextStyle(
                  fontSize: 14,
                  color: Color.fromRGBO(0, 0, 0, 0.5),
                  fontWeight: FontWeight.w400))
        ],
      ),
    );
  }
}
