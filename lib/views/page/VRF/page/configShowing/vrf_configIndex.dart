/*
 * “配置”页布局
 */
import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_swiper_view/flutter_swiper_view.dart';
import 'package:get/get.dart';
import 'package:kong/views/page/VRF/page/configShowing/scenceShow.dart';
import 'package:kong/views/page/VRF/share.dart';
import 'package:kong/views/page/VRF/unit/udpUnit.dart';

import 'deviceCon.dart';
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
  final vrfsetttingController _vrfsetttingController =
      Get.put(vrfsetttingController());
  List<Widget> tabView = [const scenceShow(), const deviceShow()];
  List devicesIdx = [];

  Timer? t;
  Map environment = {};
  _initTime() {
    _initStatus();
    t = Timer.periodic(const Duration(seconds: 5), (timer) {
      _initStatus();
    });
  }

  List showEnvironment = [
    'humidity',
    'temperature',
    'pm25',
    'co2',
    'tvoc',
    'hcho',
    'pm10'
  ];
  int errorTime = 0;
  _initStatus() async {
    try {
      print('_initStatus devicesIdx: $devicesIdx');
      var back = await udpService?.post({
        "op": "get_device_status",
        "data": {"deviceList": devicesIdx},
      });
      List data = back['data']['deviceList'];
      for (var element in data) {
        if (element['idx'] == devicesIdx[0]) {
          environment = element;
        }
      }
      showEnvironment = showEnvironment
          .where((element) => environment.containsKey(element))
          .toList();
      errorTime = 0;
      setState(() {
        environment;
        showEnvironment;
      });
      print(showEnvironment);
    } catch (e) {
      // print(e);
      // errorTime++;
      // if (errorTime < 30) {
      //   _initStatus();
      // }
    }
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: tabView.length, vsync: this);
    _tabController.addListener(_handelTabSelection);
    if (_vrfsetttingController.devices.isNotEmpty) {
      for (var element in _vrfsetttingController.devices) {
        if (element['type'] == 'Sensor') {
          devicesIdx.add(element['idx']);
        }
      }
    }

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
    double contentHeight = screenHeight - appBarHeight;
    return GetBuilder<vrfsetttingController>(
        builder: (_) => Column(children: [
              ConstrainedBox(
                  constraints:
                      BoxConstraints.loose(Size(375.w - 17 * 2, 105.0)),
                  child: Container(
                    decoration: const BoxDecoration(
                      color: Colors.white,
                    ),
                    child: Center(
                      child: Swiper(
                        autoplay: true,
                        outer: false,
                        control: const SwiperControl(
                            size: 0, color: Color.fromRGBO(18, 80, 123, 1)),
                        itemBuilder: (c, index) {
                          return Wrap(
                            alignment: WrapAlignment.center,
                            runSpacing: 0,
                            children: showEnvironment
                                .sublist(
                                    index * 4,
                                    (index * 4 + 4) > showEnvironment.length
                                        ? showEnvironment.length
                                        : (index * 4 + 4))
                                .map((i) {
                              return headerItem(
                                title: environment[i] != null
                                    ? environment[i].toString()
                                    : '--',
                                titleValue: i,
                                length: showEnvironment.length,
                              );
                            }).toList(),
                          );
                        },
                        pagination: const SwiperPagination(
                          margin: EdgeInsets.fromLTRB(0, 25, 0, 0),
                        ),
                        itemCount: showEnvironment.length > 4 ? 2 : 1,
                      ),
                    ),
                  )),
              // Container(
              //     width: 375.w - 17 * 2,
              //     padding: const EdgeInsets.fromLTRB(0, 24, 0, 0),
              //     decoration: const BoxDecoration(
              //       color: Colors.white,
              //     ),
              //     child: Row(
              //       mainAxisAlignment: MainAxisAlignment.center,
              //       crossAxisAlignment: CrossAxisAlignment.center,
              //       children: [
              //         if (environment.containsKey('humidity'))
              //           headerItem(
              //             title: environment['humidity'] != null
              //                 ? environment['humidity'].toString()
              //                 : '--',
              //             titleValue: 'humidity',
              //             length: showEnvironment.length,
              //           ),
              //         if (environment.containsKey('temperature'))
              //           headerItem(
              //             title: environment['temperature'] != null
              //                 ? environment['temperature'].toString()
              //                 : '--',
              //             titleValue: 'temperature',
              //             length: showEnvironment.length,
              //           ),
              //         if (environment.containsKey('pm25'))
              //           headerItem(
              //             title: environment['pm25'] != null
              //                 ? environment['pm25'].toString()
              //                 : '--',
              //             titleValue: 'pm25',
              //             length: showEnvironment.length,
              //           ),
              //         if (environment.containsKey('co2'))
              //           headerItem(
              //             title: environment['co2'] != null
              //                 ? environment['co2'].toString()
              //                 : '--',
              //             titleValue: 'co2',
              //             length: showEnvironment.length,
              //           ),
              //         if (environment.containsKey('tvoc'))
              //           headerItem(
              //             title: environment['tvoc'] != null
              //                 ? environment['tvoc'].toString()
              //                 : '--',
              //             titleValue: 'tvoc',
              //             length: showEnvironment.length,
              //           ),
              //         if (environment.containsKey('hcho'))
              //           headerItem(
              //             title: environment['hcho'] != null
              //                 ? environment['hcho'].toString()
              //                 : '--',
              //             titleValue: 'hcho',
              //             length: showEnvironment.length,
              //           )
              //       ],
              //     )),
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
                          tabs: [
                            Tab(
                              child: SizedBox(
                                height: 30,
                                child: Center(
                                    child: const Text("name.scene").tr()),
                              ),
                            ),
                            Tab(
                              child: SizedBox(
                                height: 30,
                                child: Center(
                                    child: const Text("name.deviceCon").tr()),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )),
              // Container(
              //     width: double.infinity,
              //     height: activeIndex == 0
              //         ? contentHeight - 315
              //         : contentHeight - 315 - 26 - 9 - 30,
              //     color: const Color.fromRGBO(243, 243, 243, 1),
              //     child:SingleChildScrollView(
              //       child:  ,
              //     )),
              Expanded(
                  child: Container(
                      width: double.infinity,
                      color: const Color.fromRGBO(243, 243, 243, 1),
                      child: tabView[activeIndex])),
              if (activeIndex == 1)
                Container(
                    width: 375.w,
                    height: 48 + 30,
                    padding: const EdgeInsets.all(15),
                    decoration: const BoxDecoration(
                        color: Color.fromRGBO(243, 243, 243, 1),
                        // color: Colors.white,
                        border: null,
                        borderRadius: BorderRadius.only(
                          topRight: Radius.circular(8.0),
                          topLeft: Radius.circular(8.0),
                          bottomRight: Radius.circular(8.0),
                          bottomLeft: Radius.circular(8.0),
                        )),
                    child: Flex(
                      direction: Axis.horizontal,
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(0, 0, 0, 0),
                          child: Center(
                            child: TextButton(
                                style: ButtonStyle(
                                  minimumSize: MaterialStateProperty.all<Size>(
                                      Size(167.w, 48)),
                                  backgroundColor:
                                      MaterialStateProperty.all<Color>(
                                          const Color.fromRGBO(18, 80, 123, 1)),
                                  shape: MaterialStateProperty.all<
                                      RoundedRectangleBorder>(
                                    RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                      side: const BorderSide(
                                          color:
                                              Color.fromRGBO(18, 80, 123, 1)),
                                    ),
                                  ),
                                ),
                                onPressed: () async {
                                  Get.to(const deviceCon());
                                },
                                child: Row(
                                  children: [
                                    Container(
                                      decoration: BoxDecoration(
                                        color: const Color.fromRGBO(
                                            18, 80, 123, 1),
                                        //设置四周圆角 角度
                                        borderRadius: const BorderRadius.all(
                                            Radius.circular(24.0)),
                                        //设置四周边框
                                        border: Border.all(
                                            width: 1, color: Colors.white),
                                      ),
                                      child: Image.asset(
                                        'images/icon/ic_con@3x.png',
                                        width: 24,
                                      ),
                                    ),
                                    const Padding(padding: EdgeInsets.all(4)),
                                    const Text(
                                      'conAll',
                                      style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w500,
                                          color: Colors.white),
                                    ).tr()
                                  ],
                                )),
                          ),
                        )
                      ],
                    ))
            ]));
    ;
  }
}

class headerItem extends StatelessWidget {
  String title;
  String titleValue;
  int length;
  headerItem({
    super.key,
    required this.title,
    required this.titleValue,
    required this.length,
  });

  Map unit = {
    "humidity": "%",
    "temperature": "℃",
    "pm25": "µm",
    "co2": "ppm",
    "tvoc": "g/l",
    "hcho": "mg/m²",
  };

  @override
  Widget build(BuildContext context) {
    // 获取当前的语言
    Locale currentLocale = context.locale;

    // 获取语言代码和国家代码
    String languageCode = currentLocale.languageCode;
    return Container(
      padding: const EdgeInsets.fromLTRB(0, 24, 0, 0),
      width: 320.w / 4,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '$title',
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
          ),
          const Padding(padding: EdgeInsets.all(2)),
          Text(tr(titleValue).toUpperCase(),
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: languageCode == "en" ? 12 : 14,
                  color: const Color.fromRGBO(0, 0, 0, 0.5),
                  fontWeight: FontWeight.w400))
        ],
      ),
    );
  }
}
