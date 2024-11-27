/*
 * @Author: hanlifeng 
 * @Date: 2024-05-Tu 03:54:24 
 * @Last Modified by:   hanlifeng 
 * @Last Modified time: 2024-05-Tu 03:54:24 
 * 
 * 展示-设备控制页面：
 *  1.定时获取设备的状态并显示、空调的模式、高级、灯的功率等；
 *  2.在线的设备快速开关；
 *  3.在线的空调快速控制；
 */

import 'dart:async';
import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:kong/unit/confirm.dart';
import 'package:kong/unit/style.dart';
import 'package:kong/views/page/VRF/share.dart';
import 'package:kong/views/page/VRF/unit/deviceCon.dart';
import 'package:kong/views/page/VRF/unit/udpUnit.dart';
import 'package:kong/views/public/myIcons.dart';
import 'package:kong/views/public/toggleSwitch.dart';

class deviceShow extends StatefulWidget {
  const deviceShow({super.key});

  @override
  State<deviceShow> createState() => _deviceShowState();
}

class _deviceShowState extends State<deviceShow> {
  final vrfsetttingController _vrfsetttingController =
      Get.put(vrfsetttingController());

  List devices = [];
  List devicesIdx = [];
  List<int> evenNumbers = [];
  List<int> oddNumbers = [];
  String keyID = '';
  Timer? t;
  _initTime() {
    _initStatus();
    t = Timer.periodic(const Duration(seconds: 5), (timer) {
      _initStatus();
    });
  }

  Map environment = {};
  int errorStatusTime = 0;
  _initStatus() async {
    try {
      print("_isMethodExecuted: $_isMethodExecuted");
      if (_isMethodExecuted) {
        var back = await udpService?.post({
          "op": "get_device_status",
          "data": {"deviceList": devicesIdx},
        });
        List data = back['data']['deviceList'];
        for (var element in data) {
          if (element['pm25'] == null && element['co2'] == null) {
            environment[element['idx']] = element;
          }
        }
        setState(() {
          keyID = DateTime.now().toString();
          environment;
        });
        errorStatusTime = 0;
      }
    } catch (e) {
      // print(e);
      // errorStatusTime++;
      // if (errorStatusTime < 6) {
      //   _initStatus();
      // }
    }
  }

  int errorTime = 0;
  _setDeviceList() {
    devicesIdx = [];
    devices = jsonDecode(jsonEncode(_vrfsetttingController.devices
        .where((e) => e['type'] != 'Sensor' && e['type'] != '--')
        .toList()));
    for (int i = 0; i < devices.length; i++) {
      devicesIdx.add(devices[i]['idx']);
      if (i % 2 == 0) {
        evenNumbers.add(i);
      } else {
        oddNumbers.add(i);
      }
    }

    print('devicesIdx: $devicesIdx');

    setState(() {
      devices;
      devicesIdx;
      evenNumbers;
      oddNumbers;
    });

    errorTime = 0;
    SmartDialog.dismiss();
  }

  _initList() async {
    print('_ddsDevicePagestate _initList');
    evenNumbers = [];
    oddNumbers = [];
    devicesIdx = [];
    if (_vrfsetttingController.devices.isEmpty &&
        !_vrfsetttingController.devices_Loaded.value) {
      SmartDialog.showLoading(msg: tr("vrfsettting.getdate"));
      try {
        var back = await udpService?.post({
          "op": "get_config_deviceList",
          "data": {},
        });
        _vrfsetttingController.setDevices(back['data']['deviceList']);
        _setDeviceList();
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
      _setDeviceList();
    }
  }

  bool _isMethodExecuted = true; // 用于标记方法是否已执行

  // 方法：设置 5 秒内只执行一次
  void _performAction(restart) {
    setState(() {
      _isMethodExecuted = restart;
    });
  }

  _cleanClock(restart) {
    print("_cleanClock: $restart");
    try {
      t?.cancel();
    } catch (e) {}
    if (restart) {
      _initTime();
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
  void dispose() {
    try {
      t!.cancel();
    } catch (e) {}
    super.dispose();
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
      height: 600,
      child: ListView.builder(
        // gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        //   crossAxisCount: 2,
        // ),
        itemCount: (devices.length ~/ 2) + 1,
        itemBuilder: (BuildContext context, int index) {
          return Row(
            children: [
              if (evenNumbers.length > index)
                deviceItem(
                    key: ValueKey('evenNumbers${keyID}_${index}'),
                    dItem: devices[evenNumbers[index]],
                    dstatus:
                        environment[devices[evenNumbers[index]]['idx']] ?? {},
                    changeStatus: () {
                      _initStatus();
                    },
                    switechUpdate: (isstop) {
                      _performAction(isstop);
                    }),
              if (oddNumbers.length > index)
                deviceItem(
                    key: ValueKey('oddNumbers${keyID}_${index}'),
                    dItem: devices[oddNumbers[index]],
                    dstatus:
                        environment[devices[oddNumbers[index]]['idx']] ?? {},
                    changeStatus: () {
                      _initStatus();
                    },
                    switechUpdate: (isstop) {
                      _performAction(isstop);
                    })
            ],
          );
        },
      ),
    );
  }
}

class deviceItem extends StatefulWidget {
  var dItem = {};
  var dstatus = {};
  Function changeStatus;
  Function switechUpdate;
  deviceItem(
      {super.key,
      required this.dItem,
      required this.dstatus,
      required this.changeStatus,
      required this.switechUpdate});

  @override
  State<deviceItem> createState() => _deviceItemState();
}

class _deviceItemState extends State<deviceItem> {
  // ignore: non_constant_identifier_names
  var Item = {};
  var status = {};
  // ignore: non_constant_identifier_names
  bool IsTapIng = false;
  bool conable = false;
  bool isOn = false;

  List iconImage = [
    'images/icon/ic_onClick@3x.png',
    'images/icon/ic_onClick@3x.png'
  ];

  //空调模式图片
  Map IconImageMap = {
    5: 'auto',
    2: 'cold',
    3: 'heat',
    1: 'fan',
    6: 'dehumidify',
  };

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    Item = widget.dItem;
    status = widget.dstatus;
    conable = status['online'] != null && status['online'].toString() == "1";
    isOn = status['onoff'] != null && status['onoff'].toString() == "1";
    if (conable) {
      if (status['onoff'].toString() == "1") {
        iconImage = [
          'images/icon/ic_onClick@3x.png',
          'images/icon/ic_onClick@3x.png'
        ];
      } else {
        iconImage = ['images/icon/ic_off@3x.png', 'images/icon/ic_off@3x.png'];
      }
    } else {
      iconImage = ['images/icon/ic_off@3x.png', 'images/icon/ic_off@3x.png'];
    }
    setState(() {
      Item;
      status;
      iconImage;
      conable;
      isOn;
    });
  }

  int errorStatusTime = 0;
  _changeDeviceStatus(onoff, context) async {
    try {
      SmartDialog.showLoading(msg: tr('con_sending'));
      var back = await udpService?.post({
        "op": "device_control",
        "data": {
          "deviceList": [
            {'idx': Item['idx'], 'onoff': onoff}
          ]
        },
      });
      SmartDialog.dismiss();
      SmartDialog.show(
          builder: (_) {
            return Container(
              height: 80,
              width: 180,
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: const Color.fromRGBO(0, 0, 0, 0.6),
                borderRadius: BorderRadius.circular(10),
              ),
              alignment: Alignment.center,
              child: Text(
                tr('con_success'),
                style: const TextStyle(color: Colors.white),
              ),
            );
          },
          displayTime: const Duration(seconds: 2),
          animationType: SmartAnimationType.fade);
      errorStatusTime = 0;
    } catch (e) {
      errorStatusTime++;
      if (errorStatusTime < 6) {
        _changeDeviceStatus(onoff, context);
      } else {
        SmartDialog.dismiss();
        SmartDialog.show(
            builder: (_) {
              return Container(
                height: 80,
                width: 180,
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: const Color.fromRGBO(0, 0, 0, 0.6),
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: Text(
                  tr('con_error'),
                  style: const TextStyle(color: Colors.white),
                ),
              );
            },
            displayTime: const Duration(seconds: 2),
            animationType: SmartAnimationType.fade);
      }
    }
  }

  _sendAcStatus(item, context) async {
    print({'idx': Item['idx'], ...item});
    try {
      SmartDialog.showLoading(msg: tr('con_sending'));
      var back = await udpService?.post({
        "op": "device_control",
        "data": {
          "deviceList": [
            {'idx': Item['idx'], ...item}
          ]
        },
      });
      SmartDialog.dismiss();
      SmartDialog.show(
          builder: (_) {
            return Container(
              height: 80,
              width: 180,
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: const Color.fromRGBO(0, 0, 0, 0.6),
                borderRadius: BorderRadius.circular(10),
              ),
              alignment: Alignment.center,
              child: Text(
                tr('con_success'),
                style: const TextStyle(color: Colors.white),
              ),
            );
          },
          displayTime: const Duration(seconds: 2),
          animationType: SmartAnimationType.fade);
      errorStatusTime = 0;
    } catch (e) {
      errorStatusTime++;
      if (errorStatusTime < 6) {
        _sendAcStatus(item, context);
      } else {
        SmartDialog.dismiss();
        SmartDialog.show(
            builder: (_) {
              return Container(
                height: 80,
                width: 180,
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: const Color.fromRGBO(0, 0, 0, 0.6),
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: Text(
                  tr('con_error'),
                  style: const TextStyle(color: Colors.white),
                ),
              );
            },
            displayTime: const Duration(seconds: 2),
            animationType: SmartAnimationType.fade);
      }
    }
  }

  _setAcStatus() async {
    var _formKey = GlobalKey<FormState>();
    var editItem = jsonDecode(jsonEncode(status));
    bool? back = await showModalBottomSheet(
      context: context,
      backgroundColor: const Color.fromARGB(0, 107, 107, 107),
      isScrollControlled: true,
      builder: (BuildContext context) {
        return Container(
          width: double.infinity,
          height: MediaQuery.of(context).size.height * 0.75,
          clipBehavior: Clip.antiAlias,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20.0),
              topRight: Radius.circular(20.0),
            ),
          ),
          child: Column(
            children: [
              SizedBox(
                height: 50,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const SizedBox(
                      width: 68,
                      child: Text(''),
                    ),
                    Center(
                      child: Text(
                        Item['n'],
                        style: getBottomSheetTitleStyle(context),
                      ),
                    ),
                    const SizedBox(
                      width: 68,
                      child: Text(''),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1.0, color: Color.fromARGB(46, 0, 0, 0)),
              Expanded(
                  child: SizedBox(
                      width: double.infinity,
                      height: double.infinity,
                      child: SingleChildScrollView(
                          child: Container(
                        key: const ValueKey('devicesAddList'),
                        padding: const EdgeInsets.all(25.0),
                        child: Form(
                          key: _formKey,
                          autovalidateMode: AutovalidateMode.onUserInteraction,
                          child: acConForm(
                            acStatus: editItem,
                          ),
                        ),
                      )))),
              Padding(
                  padding: const EdgeInsets.all(15),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SizedBox(
                          width: 155.w, // 宽度值必须设置为double.infinity
                          height: 48,
                          child: ElevatedButton(
                              style: ButtonStyle(
                                  backgroundColor:
                                      MaterialStateProperty.all(Colors.white),
                                  side: MaterialStateProperty.all(BorderSide(
                                      width: 1,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .secondary)),
                                  //定义文本的样式 这里设置的文本颜色，但是是不会起作用的
                                  textStyle: MaterialStateProperty.all(
                                      const TextStyle(
                                          fontSize: 16,
                                          color: Color(0xFF12507B))),
                                  foregroundColor: MaterialStateProperty.all(
                                      Theme.of(context).colorScheme.secondary),
                                  // 设置按钮圆角大小
                                  shape: MaterialStateProperty.all(
                                      const RoundedRectangleBorder(
                                          borderRadius: BorderRadius.all(
                                              Radius.circular(8))))),
                              onPressed: () {
                                Navigator.of(context).pop(false);
                              },
                              child: Text(tr('cancel').toUpperCase()))),
                      SizedBox(
                          width: 155.w, // 宽度值必须设置为double.infinity
                          height: 48,
                          child: ElevatedButton(
                              style: ButtonStyle(
                                  backgroundColor: MaterialStateProperty.all(
                                      Theme.of(context).colorScheme.secondary),
                                  //定义文本的样式 这里设置的文本颜色，但是是不会起作用的
                                  textStyle: MaterialStateProperty.all(
                                      const TextStyle(fontSize: 14)),
                                  // 设置按钮圆角大小
                                  shape: MaterialStateProperty.all(
                                      const RoundedRectangleBorder(
                                          borderRadius: BorderRadius.all(
                                              Radius.circular(8))))),
                              onPressed: () {
                                if (_formKey.currentState!.validate()) {
                                  var sending = {
                                    "onoff": editItem['onoff'],
                                    "mode": editItem['mode'],
                                    "temp": editItem['temp'],
                                    "fan": editItem['fan'],
                                    "swing": editItem['swing']
                                  };
                                  errorStatusTime = 0;
                                  _sendAcStatus(sending, context);
                                  Navigator.of(context).pop(true);
                                }
                              },
                              child: Text(tr('conSend').toUpperCase())))
                    ],
                  ))
            ],
          ),
        );
      },
    );
  }

  _setLightStatus() async {
    var _formKey = GlobalKey<FormState>();
    var editItem = jsonDecode(jsonEncode(status));
    bool? back = await showModalBottomSheet(
      context: context,
      backgroundColor: const Color.fromARGB(0, 107, 107, 107),
      isScrollControlled: true,
      builder: (BuildContext context) {
        return Container(
          width: double.infinity,
          height: 400,
          clipBehavior: Clip.antiAlias,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20.0),
              topRight: Radius.circular(20.0),
            ),
          ),
          child: Column(
            children: [
              SizedBox(
                height: 50,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const SizedBox(
                      width: 68,
                      child: Text(''),
                    ),
                    Center(
                      child: Text(
                        Item['n'],
                        style: getBottomSheetTitleStyle(context),
                      ),
                    ),
                    const SizedBox(
                      width: 68,
                      child: Text(''),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1.0, color: Color.fromARGB(46, 0, 0, 0)),
              Expanded(
                  child: SizedBox(
                      width: double.infinity,
                      height: double.infinity,
                      child: SingleChildScrollView(
                          child: Container(
                        key: const ValueKey('devicesAddList'),
                        padding: const EdgeInsets.all(25.0),
                        child: Form(
                          key: _formKey,
                          autovalidateMode: AutovalidateMode.onUserInteraction,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                  padding:
                                      const EdgeInsets.fromLTRB(0, 0, 0, 20),
                                  child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(tr('device_onoff'),
                                            style: deviceCardTitle(context)),
                                        const SizedBox(
                                          height: 16,
                                        ),
                                        ToggleSwitch(
                                            initialLabelIndex:
                                                editItem['onoff'] ?? 0,
                                            onToggle: (val) {
                                              editItem['onoff'] = val;
                                            },
                                            activeBgColor: Theme.of(context)
                                                .colorScheme
                                                .secondary,
                                            activeTextColor: Colors.white,
                                            icons: const [],
                                            inactiveBgColor: Theme.of(context)
                                                .unselectedWidgetColor,
                                            inactiveTextColor: Colors.white,
                                            labels: const ["关", "开"])
                                      ])),
                              Padding(
                                  padding:
                                      const EdgeInsets.fromLTRB(0, 0, 0, 20),
                                  child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(tr('vrfsettting.totalEnergy'),
                                            style: deviceCardTitle(context)),
                                        const SizedBox(
                                          height: 16,
                                        ),
                                        Row(
                                          children: [
                                            Text(
                                              status['totalEnergy'] != null
                                                  ? '${status['totalEnergy']} '
                                                  : '--',
                                              style: deviceDescriptionSheet(
                                                  context),
                                            ),
                                            Text(
                                              status['totalEnergy'] != null
                                                  ? 'kWh'
                                                  : '',
                                              style: deviceDescriptionSheetUnit(
                                                  context),
                                            )
                                          ],
                                        )
                                      ])),
                              Padding(
                                  padding:
                                      const EdgeInsets.fromLTRB(0, 0, 0, 20),
                                  child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(tr('vrfsettting.power'),
                                            style: deviceCardTitle(context)),
                                        const SizedBox(
                                          height: 16,
                                        ),
                                        Row(
                                          children: [
                                            Text(
                                              status['power'] != null
                                                  ? '${status['power']} '
                                                  : '--',
                                              style: deviceDescriptionSheet(
                                                  context),
                                            ),
                                            Text(
                                              status['power'] != null
                                                  ? 'W'
                                                  : '',
                                              style: deviceDescriptionSheetUnit(
                                                  context),
                                            )
                                          ],
                                        )
                                      ])),
                            ],
                          ),
                        ),
                      )))),
              Padding(
                  padding: const EdgeInsets.all(15),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SizedBox(
                          width: 155.w, // 宽度值必须设置为double.infinity
                          height: 48,
                          child: ElevatedButton(
                              style: ButtonStyle(
                                  backgroundColor:
                                      MaterialStateProperty.all(Colors.white),
                                  side: MaterialStateProperty.all(BorderSide(
                                      width: 1,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .secondary)),
                                  //定义文本的样式 这里设置的文本颜色，但是是不会起作用的
                                  textStyle: MaterialStateProperty.all(
                                      const TextStyle(
                                          fontSize: 16,
                                          color: Color(0xFF12507B))),
                                  foregroundColor: MaterialStateProperty.all(
                                      Theme.of(context).colorScheme.secondary),
                                  // 设置按钮圆角大小
                                  shape: MaterialStateProperty.all(
                                      const RoundedRectangleBorder(
                                          borderRadius: BorderRadius.all(
                                              Radius.circular(8))))),
                              onPressed: () {
                                Navigator.of(context).pop(false);
                              },
                              child: Text(tr('cancel').toUpperCase()))),
                      SizedBox(
                          width: 155.w, // 宽度值必须设置为double.infinity
                          height: 48,
                          child: ElevatedButton(
                              style: ButtonStyle(
                                  backgroundColor: MaterialStateProperty.all(
                                      Theme.of(context).colorScheme.secondary),
                                  //定义文本的样式 这里设置的文本颜色，但是是不会起作用的
                                  textStyle: MaterialStateProperty.all(
                                      const TextStyle(fontSize: 14)),
                                  // 设置按钮圆角大小
                                  shape: MaterialStateProperty.all(
                                      const RoundedRectangleBorder(
                                          borderRadius: BorderRadius.all(
                                              Radius.circular(8))))),
                              onPressed: () {
                                if (_formKey.currentState!.validate()) {
                                  var sending = {
                                    "onoff": editItem['onoff'],
                                  };
                                  errorStatusTime = 0;
                                  _sendAcStatus(sending, context);
                                  Navigator.of(context).pop(true);
                                }
                              },
                              child: Text(tr('conSend').toUpperCase())))
                    ],
                  ))
            ],
          ),
        );
      },
    );
  }

  _showonoff() async {
    widget.switechUpdate(false);
    bool isChange = await divConfirmDialog(context,
        confirmDescription: tr("vrfsettting.showonoff",
            namedArgs: {"isOn": isOn ? tr("关闭") : tr("开启")}));

    if (isChange) {
      errorStatusTime = 0;
      // ignore: use_build_context_synchronously
      _changeDeviceStatus(isOn ? 0 : 1, context);
    }

    widget.switechUpdate(true);
  }

  _ERRORCHANGE(number) {
    if (number == null) {
      return "--";
    }
    try {
      // 定义范围和前缀列表
      List<Map<String, dynamic>> ranges = [
        {"start": 1, "end": 20, "prefix": "A"},
        {"start": 21, "end": 40, "prefix": "b"},
        {"start": 41, "end": 60, "prefix": "C"},
        {"start": 61, "end": 80, "prefix": "E"},
        {"start": 81, "end": 100, "prefix": "F"},
        {"start": 101, "end": 120, "prefix": "H"},
        {"start": 121, "end": 140, "prefix": "L"},
        {"start": 141, "end": 160, "prefix": "J"},
        {"start": 161, "end": 180, "prefix": "n"},
        {"start": 181, "end": 200, "prefix": "P"},
        {"start": 201, "end": 220, "prefix": "r"},
        {"start": 221, "end": 240, "prefix": "t"},
      ];

      // 扩展的字符集合
      List<String> suffixes = [
        "0",
        "1",
        "2",
        "3",
        "4",
        "5",
        "6",
        "7",
        "8",
        "9",
        "A",
        "B",
        "C",
        "D",
        "E",
        "F",
        "H",
        "L",
        "P",
        "U"
      ];

      for (var range in ranges) {
        if (number >= range["start"] && number <= range["end"]) {
          int index = number - range["start"];
          String prefix = range["prefix"];
          return "$prefix${suffixes[index]}";
        }
      }

      return "--";
    } catch (e) {
      return "--";
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
        onTap: () {
          if (Item['type'] == 'AC') {
            _setAcStatus();
          } else {
            _setLightStatus();
          }
        },
        child: Container(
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
                            ? conable
                                ? isOn
                                    ? 'images/icon/ic_light@3x.png'
                                    : 'images/icon/ic_lightoff@3x.png'
                                : 'images/icon/ic_lightoff@3x.png'
                            : conable
                                ? isOn
                                    ? 'images/icon/ic_ac@3x.png'
                                    : 'images/icon/ic_acoff@3x.png'
                                : 'images/icon/ic_acoff@3x.png',
                        width: 32,
                        height: 32,
                      ),
                      const SizedBox(
                        width: 4,
                        height: double.infinity,
                      ),
                      Expanded(
                          child: Text(
                        "${Item['n']}",
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                        style: deviceTitle(context),
                      ))
                    ],
                  )),
              const Divider(height: 1, color: Color.fromARGB(46, 0, 0, 0)),
              SizedBox(
                  height: 64,
                  child: SizedBox(
                    child: Row(
                      children: [
                        if (Item['type'] == 'Light')
                          Expanded(
                            child: SizedBox(
                                height: 64,
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Padding(padding: EdgeInsets.all(4)),
                                    Row(
                                      children: [
                                        SizedBox(
                                            height: 24,
                                            width: 24,
                                            child: Stack(children: [
                                              const Positioned(
                                                  left: 2,
                                                  top: 0,
                                                  child: Icon(MyIcons.kwhicon,
                                                      size: 22,
                                                      color: Colors.black)),
                                              Positioned(
                                                  left: 0,
                                                  top: 14,
                                                  child: SizedBox(
                                                      width: 24,
                                                      child: Center(
                                                        child: Text('kWh',
                                                            style:
                                                                deviceDescriptionBlackSmall(
                                                                    context)),
                                                      )))
                                            ])),
                                        const Padding(
                                            padding: EdgeInsets.all(4)),
                                        SizedBox(
                                          height: 24,
                                          child: Center(
                                            child: Text(
                                              status['totalEnergy'] != null &&
                                                      conable
                                                  ? '${status['totalEnergy']}'
                                                  : '--',
                                              style: deviceDescriptionBlack(
                                                  context),
                                            ),
                                          ),
                                        )
                                      ],
                                    ),
                                    const Padding(padding: EdgeInsets.all(4)),
                                    Row(
                                      children: [
                                        SizedBox(
                                            height: 24,
                                            width: 24,
                                            child: Stack(children: [
                                              const Positioned(
                                                  left: 0,
                                                  top: 3,
                                                  child: Icon(
                                                    MyIcons.wicon,
                                                    color: Colors.black,
                                                    size: 22,
                                                  )),
                                              Positioned(
                                                  left: 0,
                                                  top: 14,
                                                  child: SizedBox(
                                                      width: 24,
                                                      child: Center(
                                                        child: Text('W',
                                                            style:
                                                                deviceDescriptionBlackSmall(
                                                                    context)),
                                                      )))
                                            ])),
                                        const Padding(
                                            padding: EdgeInsets.all(4)),
                                        SizedBox(
                                          height: 24,
                                          child: Center(
                                            child: Text(
                                              status['power'] != null && conable
                                                  ? '${status['power']}'
                                                  : '--',
                                              style: deviceDescriptionBlack(
                                                  context),
                                            ),
                                          ),
                                        )
                                      ],
                                    ),
                                  ],
                                )),
                          ),
                        if (Item['type'] == 'AC')
                          Expanded(
                            child: Container(
                                padding: const EdgeInsets.fromLTRB(5, 0, 0, 0),
                                height: 64,
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Padding(padding: EdgeInsets.all(4)),
                                    Text(
                                      status['temp'] != null && conable
                                          ? '${status['temp']}°C'
                                          : '--',
                                      style: deviceTitle(context),
                                    ),
                                    const Padding(padding: EdgeInsets.all(2)),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: [
                                        if (IconImageMap[status['mode']] !=
                                                null &&
                                            conable)
                                          Image.asset(
                                            'images/icon/${IconImageMap[status['mode']]}@3x.png',
                                            width: 24,
                                          ),
                                        const Padding(
                                            padding: EdgeInsets.all(4)),
                                        if (status['error'] != null &&
                                            status['error'] > 0 &&
                                            conable)
                                          Text(
                                            '${_ERRORCHANGE(int.tryParse(status['error'].toString()))}',
                                            style:
                                                deviceDescriptionError(context),
                                          ),
                                      ],
                                    )
                                  ],
                                )),
                          ),
                        if (conable)
                          GestureDetector(
                            onTapDown: (d) {
                              setState(() {
                                IsTapIng = true;
                              });
                            },
                            onTapUp: (d) async {
                              setState(() {
                                IsTapIng = false;
                              });
                              if (conable) {
                                _showonoff();
                              }
                            },
                            child: Center(
                              child: SizedBox(
                                width: 40,
                                height: 35,
                                child: Center(
                                  child: Image.asset(
                                    IsTapIng ? iconImage[0] : iconImage[1],
                                    width: 35,
                                  ),
                                ),
                              ),
                            ),
                          )
                      ],
                    ),
                  ))
            ],
          ),
        ));
  }
}
