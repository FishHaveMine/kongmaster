import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:kong/unit/style.dart';
import 'package:kong/views/page/VRF/share.dart';
import 'package:kong/views/page/VRF/unit/udpUnit.dart';

class deviceShow extends StatefulWidget {
  const deviceShow({super.key});

  @override
  State<deviceShow> createState() => _deviceShowState();
}

class _deviceShowState extends State<deviceShow> {
  final vrfsetttingController _vrfsetttingController =
      Get.put(vrfsetttingController());

  List devices = [];
  List<int> evenNumbers = [];
  List<int> oddNumbers = [];

  Timer? t;
  _initTime() {
    t = Timer.periodic(const Duration(seconds: 30), (timer) {
      _initStatus();
    });
  }

  Map environment = {};
  int errorStatusTime = 0;
  _initStatus() async {
    try {
      var back = await udpService?.post({
        "op": "get_device_status",
        "data": {},
      });
      List data = back['data']['deviceList'];
      for (var element in data) {
        if (element['pm25'] == null && element['co2'] == null) {
          environment[element['idx']] = element;
        }
      }
      print(environment);
      setState(() {
        environment;
      });
      errorStatusTime = 0;
    } catch (e) {
      print(e);
      errorStatusTime++;
      if (errorStatusTime < 6) {
        _initStatus();
      }
    }
  }

  int errorTime = 0;
  _initList() async {
    print('_ddsDevicePagestate _initList');
    evenNumbers = [];
    oddNumbers = [];
    if (_vrfsetttingController.devices.isEmpty &&
        !_vrfsetttingController.devices_Loaded.value) {
      SmartDialog.showLoading(msg: "请求设备数据中....");
      try {
        var back = await udpService?.post({
          "op": "get_config_deviceList",
          "data": {},
        });
        _vrfsetttingController.setDevices(back['data']['deviceList']);

        devices = jsonDecode(jsonEncode(_vrfsetttingController.devices
            .where((e) => e['type'] != 'Sensor' && e['type'] != '--')
            .toList()));
        for (int i = 0; i < devices.length; i++) {
          if (i % 2 == 0) {
            evenNumbers.add(i);
          } else {
            oddNumbers.add(i);
          }
        }
        setState(() {
          devices;
          evenNumbers;
          oddNumbers;
        });

        errorTime = 0;
        SmartDialog.dismiss();
      } catch (e) {
        print(e);
        if (errorTime < 6) {
          errorTime++;
          _initList();
          return;
        } else {
          SmartDialog.dismiss();
        }
      }
    } else {
      devices = jsonDecode(jsonEncode(_vrfsetttingController.devices
          .where((e) => e['type'] != 'Sensor' && e['type'] != '--')
          .toList()));
      for (int i = 0; i < devices.length; i++) {
        if (i % 2 == 0) {
          evenNumbers.add(i);
        } else {
          oddNumbers.add(i);
        }
      }
      setState(() {
        devices;
        evenNumbers;
        oddNumbers;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _initList();
    _initTime();
    _initStatus();
  }

  @override
  Widget build(BuildContext context) {
    double appBarHeight = AppBar().preferredSize.height;

    // Calculate remaining height for page content
    double contentHeight = MediaQuery.of(context).size.height -
        appBarHeight -
        MediaQuery.of(context).padding.top -
        MediaQuery.of(context).padding.bottom;
    return Container(
      width: 270.w,
      padding: const EdgeInsets.all(8),
      color: Colors.white,
      height: contentHeight,
      child: ListView.builder(
        // gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        //   crossAxisCount: 2,
        // ),
        itemCount: devices.length ~/ 2,
        itemBuilder: (BuildContext context, int index) {
          return Row(
            children: [
              deviceItem(
                  Item: devices[evenNumbers[index]],
                  status:
                      environment[devices[evenNumbers[index]]['idx']] ?? {}),
              deviceItem(
                  Item: devices[oddNumbers[index]],
                  status: environment[devices[evenNumbers[index]]['idx']] ?? {})
            ],
          );
        },
      ),
    );
  }
}

class deviceItem extends StatelessWidget {
  var Item = {};
  var status = {};
  deviceItem({super.key, required this.Item, required this.status});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: (270.w / 2) + 8,
      margin: const EdgeInsets.all(8),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
          color: Colors.white,
          //设置四周圆角 角度
          borderRadius: const BorderRadius.all(Radius.circular(10.0)),
          //设置四周边框
          border: Border.all(width: 1, color: Colors.transparent),
          boxShadow: [
            BoxShadow(
              color: Theme.of(context).shadowColor,
              offset: const Offset(0, 0), // 阴影与容器的距离
              blurRadius: 5.0, // 高斯的标准偏差与盒子的形状卷积。
              spreadRadius: 1.0, // 在应用模糊之前，框应该膨胀的量。
            ),
          ]),
      child: Column(
        children: [
          Container(
              padding: const EdgeInsets.fromLTRB(0, 0, 0, 8),
              height: 40,
              child: Row(
                children: [
                  Image.asset(
                    Item['type'] == 'Light'
                        ? 'images/icon/ic_light@3x.png'
                        : 'images/icon/ic_ac@3x.png',
                    width: 32,
                    height: 32,
                  ),
                  const SizedBox(
                    width: 4,
                    height: double.infinity,
                  ),
                  Text(
                    Item['n'],
                    style: deviceTitle(context),
                  )
                ],
              )),
          const Divider(height: 1, color: Color.fromARGB(46, 0, 0, 0)),
          SizedBox(
              height: 64,
              child: SizedBox(
                child: Row(
                  children: [
                    if(Item['type'] == 'Light')Expanded(
                      child: SizedBox(
                          height: 64,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                status['totalEnergy'] != null ? status['totalEnergy'].toString() : '--',
                                style: deviceTitle(context),
                              ),
                               Text(
                                status['power'] != null ? status['power'].toString() : '--',
                                style: deviceTitle(context),
                              )
                            ],
                          )),
                    ),
                    if(Item['type'] == 'AC')Expanded(
                      child: SizedBox(
                          height: 64,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                status['temp'] != null ? '${status['temp']}°C' : '--',
                                style: deviceTitle(context),
                              )
                            ],
                          )),
                    ),
                    Container(
                      child: Center(
                        child: SizedBox(
                          width: 32,
                          height: 32,
                          child: Image.asset(
                            'images/icon/ic_on@3x.png',
                            width: 32,
                          ),
                        ),
                      ),
                    )
                  ],
                ),
              ))
        ],
      ),
    );
  }
}
