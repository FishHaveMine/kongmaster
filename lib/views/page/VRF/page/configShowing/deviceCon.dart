import 'dart:async';
import 'dart:convert';
import 'dart:io';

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
import 'package:roundcheckbox/roundcheckbox.dart';

class deviceCon extends StatefulWidget {
  const deviceCon({super.key});

  @override
  State<deviceCon> createState() => _deviceConState();
}

class _deviceConState extends State<deviceCon> {
  final vrfsetttingController _vrfsetttingController =
      Get.put(vrfsetttingController());

  List devices = [];
  List devicesIdx = []; //选中的设备IDX

  List getStatusIdx = []; //选中的设备IDX
  bool controlAllAblet = false; //是否可群控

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
      var back = await udpService?.post({
        "op": "get_device_status",
        "data": {"deviceList": getStatusIdx},
      });
      List data = back['data']['deviceList'];
      for (var element in data) {
        // if (element['pm25'] == null && element['co2'] == null) {
        //   environment[element['idx']] = element;
        // }
        environment[element['idx']] = element;
      }
      setState(() {
        keyID = DateTime.now().toString();
        environment;
      });
      errorStatusTime = 0;
    } catch (e) {
      // print(e);
      // errorStatusTime++;
      // if (errorStatusTime < 6) {
      //   _initStatus();
      // }
    }
  }

  _selectDevice(idx) {
    if (devicesIdx.contains(idx)) {
      devicesIdx.remove(idx);
    } else {
      devicesIdx.add(idx);
    }
    bool isControlAllAblet = devices
        .where((element) => devicesIdx.contains(element['idx']))
        .any((element) => element['type'] != 'AC');
    setState(() {
      devicesIdx;
      controlAllAblet = !isControlAllAblet;
    });
  }

  int errorTime = 0;
  _setDeviceList() {
    getStatusIdx = [];
    devices = jsonDecode(jsonEncode(_vrfsetttingController.devices
        .where((e) => e['type'] != 'Sensor' && e['type'] != '--')
        .toList()));
    for (int i = 0; i < devices.length; i++) {
      getStatusIdx.add(devices[i]['idx']);
      if (i % 2 == 0) {
        evenNumbers.add(i);
      } else {
        oddNumbers.add(i);
      }
    }
    setState(() {
      devices;
      getStatusIdx;
      evenNumbers;
      oddNumbers;
    });
    errorTime = 0;
    SmartDialog.dismiss();
  }

  _initList() async {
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
        print(back);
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

  _changeDeviceOnOffStatus(onoff) async {
    try {
      SmartDialog.showLoading(msg: tr('con_sending'));
      var back = await udpService?.post({
        "op": "device_control",
        "data": {
          "deviceList": [
            {'idx': devicesIdx, 'onoff': onoff}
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
      print(e);
      errorStatusTime++;
      if (errorStatusTime < 6) {
        _changeDeviceOnOffStatus(onoff);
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
    try {
      SmartDialog.showLoading(msg: tr('con_sending'));
      List Sending = [];
      for (var element in devicesIdx) {
        Sending.add({'idx': element, ...item});
      }
      var back = await udpService?.post({
        "op": "device_control",
        "data": {"deviceList": Sending},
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
    if (devicesIdx.isEmpty) {
      return;
    }
    var _formKey = GlobalKey<FormState>();
    print("environment: $environment");
    print("devicesIdx: $devicesIdx");
    var editItem = devicesIdx.length == 1 && environment[devicesIdx[0]] != null
        ? jsonDecode(jsonEncode(environment[devicesIdx[0]]))
        : {};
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
                        tr("vrfsettting.devicesIdx",
                            namedArgs: {"val": "${devicesIdx.length}"}),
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
                                  _formKey.currentState?.save();
                                  print("editItem: $editItem");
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

  @override
  Widget build(BuildContext context) {
    double appBarHeight = AppBar().preferredSize.height;

    // Calculate remaining height for page content
    double contentHeight = MediaQuery.of(context).size.height -
        appBarHeight -
        MediaQuery.of(context).padding.top -
        MediaQuery.of(context).padding.bottom;
    return WillPopScope(
        onWillPop: () async {
          return true;
        },
        child: Scaffold(
            resizeToAvoidBottomInset: false,
            // key: ValueKey(_.test.value),
            appBar: AppBar(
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
                  icon: Icon(
                    Platform.isAndroid
                        ? Icons.arrow_back
                        : Icons.arrow_back_ios,
                  ),
                  onPressed: () async {
                    Get.back();
                  },
                ),
                title: const Text("conAll").tr(),
                centerTitle: true,
                actions: const []),
            body: Scaffold(
                resizeToAvoidBottomInset: false,
                floatingActionButton: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: const [],
                ),
                body: Container(
                  // padding: EdgeInsets.fromLTRB(35.w, 0, 35.w, 0),
                  child: Column(
                    children: [
                      Center(
                        child: Container(
                          width: 270.w + 16 + 48,
                          height: contentHeight - 77 - 76,
                          padding: const EdgeInsets.all(8),
                          child: ListView.builder(
                            // gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            //   crossAxisCount: 2,
                            // ),
                            itemCount: (devices.length ~/ 2) + 1,
                            itemBuilder: (BuildContext context, int index) {
                              return Row(
                                children: [
                                  if (evenNumbers.length > index)
                                    deviceItemCON(
                                        key: ValueKey(
                                            'evenNumbers${keyID}_${index}}'),
                                        IsSelect: devicesIdx.contains(
                                            devices[evenNumbers[index]]['idx']),
                                        dItem: devices[evenNumbers[index]],
                                        dstatus: environment[
                                                devices[evenNumbers[index]]
                                                    ['idx']] ??
                                            {},
                                        changeStatus: () {
                                          int idx = devices[evenNumbers[index]]
                                              ['idx'];
                                          print('idx:$idx');
                                          _selectDevice(idx);
                                        }),
                                  if (oddNumbers.length > index)
                                    deviceItemCON(
                                        key: ValueKey(
                                            'oddNumbers${keyID}_${index}'),
                                        IsSelect: devicesIdx.contains(
                                            devices[oddNumbers[index]]['idx']),
                                        dItem: devices[oddNumbers[index]],
                                        dstatus: environment[
                                                devices[oddNumbers[index]]
                                                    ['idx']] ??
                                            {},
                                        changeStatus: () {
                                          int idx =
                                              devices[oddNumbers[index]]['idx'];
                                          _selectDevice(idx);
                                        })
                                ],
                              );
                            },
                          ),
                        ),
                      ),
                      Expanded(
                          child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          //设置四周圆角 角度
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(12.0),
                            topRight: Radius.circular(12.0),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Theme.of(context).shadowColor,
                              offset: const Offset(0, 0), // 阴影与容器的距离
                              blurRadius: 5.0, // 高斯的标准偏差与盒子的形状卷积。
                              spreadRadius: 1.0, // 在应用模糊之前，框应该膨胀的量。
                            ),
                          ],
                          //设置四周边框
                          border:
                              Border.all(width: 1, color: Colors.transparent),
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                RoundCheckBox(
                                  isChecked:
                                      devicesIdx.length == devices.length,
                                  onTap: (selected) {
                                    if (selected == true) {
                                      List all = [];
                                      for (var element in devices) {
                                        all.add(element['idx']);
                                      }
                                      devicesIdx = all;
                                      bool isControlAllAblet = devices
                                          .where((element) => devicesIdx
                                              .contains(element['idx']))
                                          .any((element) =>
                                              element['type'] != 'AC');
                                      setState(() {
                                        devicesIdx;
                                        controlAllAblet = !isControlAllAblet;
                                      });
                                    } else {
                                      setState(() {
                                        devicesIdx = [];
                                      });
                                    }
                                  },
                                  size: 26,
                                  checkedWidget: const Icon(
                                    Icons.check,
                                    color: Colors.white,
                                    size: 18,
                                  ),
                                  checkedColor:
                                      Theme.of(context).colorScheme.secondary,
                                  border: Border.all(
                                      // width: 1,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .secondary),
                                ),
                                const Padding(padding: EdgeInsets.all(10)),
                                Text(
                                  'selectALL',
                                  style: deviceCardTitle(context),
                                ).tr(),
                                const Padding(padding: EdgeInsets.all(5)),
                                Text(
                                    '( ${devicesIdx.length} / ${devices.length} )',
                                    style: deviceCardTitle(context)),
                              ],
                            ),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                conButton(
                                    name: tr('device_on'),
                                    onClick: () async {
                                      if (devicesIdx.isNotEmpty) {
                                        bool isback = await divConfirmDialog(
                                            context,
                                            confirmDescription:
                                                tr('device_onTip'));
                                        if (!isback) {
                                          return;
                                        } else {
                                          _changeDeviceOnOffStatus(1);
                                        }
                                      }
                                    },
                                    disable: false,
                                    IconStatus: const [
                                      'images/icon/ic_onClick@3x.png',
                                      'images/icon/ic_on@3x.png',
                                    ]),
                                conButton(
                                    name: tr('device_off'),
                                    onClick: () async {
                                      if (devicesIdx.isNotEmpty) {
                                        bool isback = await divConfirmDialog(
                                            context,
                                            confirmDescription:
                                                tr('device_offTip'));
                                        if (!isback) {
                                          return;
                                        } else {
                                          _changeDeviceOnOffStatus(0);
                                        }
                                      }
                                    },
                                    disable: false,
                                    IconStatus: const [
                                      'images/icon/ic_offClick@3x.png',
                                      'images/icon/ic_off@3x.png',
                                    ]),
                                conButton(
                                    name: tr('device_conall'),
                                    onClick: () {
                                      if (controlAllAblet) _setAcStatus();
                                    },
                                    disable:
                                        !controlAllAblet && devicesIdx.isEmpty,
                                    IconStatus:
                                        controlAllAblet && devicesIdx.isNotEmpty
                                            ? [
                                                'images/icon/ic_con@3x.png',
                                                'images/icon/ic_con@3x.png',
                                              ]
                                            : [
                                                'images/icon/ic_condisabel@3x.png',
                                                'images/icon/ic_condisabel@3x.png',
                                              ])
                              ],
                            )
                          ],
                        ),
                      ))
                    ],
                  ),
                ))));
  }
}

class deviceItemCON extends StatefulWidget {
  var dItem = {};
  var dstatus = {};
  bool IsSelect;
  VoidCallback changeStatus;
  deviceItemCON(
      {super.key,
      required this.dItem,
      required this.dstatus,
      required this.IsSelect,
      required this.changeStatus});

  @override
  State<deviceItemCON> createState() => _deviceItemCONState();
}

class _deviceItemCONState extends State<deviceItemCON> {
  // ignore: non_constant_identifier_names
  var Item = {};
  var status = {};
  // ignore: non_constant_identifier_names
  bool IsTapIng = false;
  bool conable = false;
  bool isOn = false;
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
    setState(() {
      Item;
      status;
      conable;
      isOn;
    });
  }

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
          border: Border.all(
              width: 2,
              color: widget.IsSelect
                  ? const Color.fromRGBO(18, 80, 123, 1)
                  : Colors.transparent),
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
                                    const Padding(padding: EdgeInsets.all(4)),
                                    SizedBox(
                                      height: 24,
                                      child: Center(
                                        child: Text(
                                          status['totalEnergy'] != null &&
                                                  conable
                                              ? '${status['totalEnergy']}'
                                              : '--',
                                          style:
                                              deviceDescriptionBlack(context),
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
                                    const Padding(padding: EdgeInsets.all(4)),
                                    SizedBox(
                                      height: 24,
                                      child: Center(
                                        child: Text(
                                          status['power'] != null && conable
                                              ? '${status['power']}'
                                              : '--',
                                          style:
                                              deviceDescriptionBlack(context),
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
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    if (IconImageMap[status['mode']] != null &&
                                        conable)
                                      Image.asset(
                                        'images/icon/${IconImageMap[status['mode']]}@3x.png',
                                        width: 24,
                                      ),
                                    const Padding(padding: EdgeInsets.all(4)),
                                    if (status['error'] != null &&
                                        status['error'] > 0 &&
                                        conable)
                                      Text(
                                        'E${status['error']}',
                                        style: deviceDescriptionError(context),
                                      ),
                                  ],
                                )
                              ],
                            )),
                      ),
                    Container(
                      padding: const EdgeInsets.fromLTRB(5, 0, 5, 0),
                      child: RoundCheckBox(
                        isChecked: widget.IsSelect,
                        onTap: (selected) {
                          widget.changeStatus();
                        },
                        size: 26,
                        checkedWidget: const Icon(
                          Icons.check,
                          color: Colors.white,
                          size: 18,
                        ),
                        checkedColor: Theme.of(context).colorScheme.secondary,
                        border: Border.all(
                            // width: 1,
                            color: Theme.of(context).colorScheme.secondary),
                      ),
                    ),
                  ],
                ),
              ))
        ],
      ),
    );
  }
}

class conButton extends StatefulWidget {
  VoidCallback onClick;
  String name;
  bool disable;
  List IconStatus;
  conButton(
      {super.key,
      required this.name,
      required this.disable,
      required this.IconStatus,
      required this.onClick});

  @override
  State<conButton> createState() => _conButtonState();
}

class _conButtonState extends State<conButton> {
  bool isActive = false;
  _active() {
    if (widget.disable) {
      return;
    }
    setState(() {
      isActive = true;
    });
  }

  _unactive() {
    if (widget.disable) {
      return;
    }
    setState(() {
      isActive = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (i) => {_active()},
      onTapUp: (i) => {_unactive()},
      onTap: () {
        if (widget.disable) {
          return;
        }
        widget.onClick();
      },
      child: SizedBox(
        height: 97,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Image.asset(
                isActive ? widget.IconStatus[0] : widget.IconStatus[1],
                width: 48,
              ),
              const Padding(padding: EdgeInsets.all(4)),
              Text(widget.name)
            ],
          ),
        ),
      ),
    );
  }
}
