import 'dart:async';
import 'dart:math';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:kong/unit/confirm.dart';
import 'package:kong/unit/style.dart';
import 'package:kong/views/page/VRF/share.dart';
import 'package:kong/views/page/VRF/unit/udpUnit.dart';
import 'package:kong/views/public/DropdownList.dart';

import '../../FormValidate/unit.dart';

class deviceForm extends StatefulWidget {
  var deviceItem;
  deviceForm({super.key, required this.deviceItem});

  @override
  State<deviceForm> createState() => _deviceFormState();
}

// 最多一个传感器   12个空调   50个灯
// 三元组(devtype, a1, a2) 不能重复.
// idx=devtype*100000+a1*100+a2,
class _deviceFormState extends State<deviceForm> {
  final vrfsetttingController _vrfsetttingController =
      Get.put(vrfsetttingController());

  Map<int, String> deviceType = {
    1: 'devtype_xye_idu',
    2: 'devtype_x1x2_idu',
    3: 'devtype_wenkongqi_idu',
    10: 'devtype_awm2611_sensor',
    11: 'devtype_ksm_sensor',
    12: 'devtype_mk3200',
    13: 'devtype_mkb2',
  };

  Map<int, List<Map<String, dynamic>>> acBus = {};
  String acBusKey = '';

  Map<String, List> deviceTypeLimit = {
    'deviceType-ac': [1, 2, 3],
    'deviceType-light': [12, 13],
    'deviceType-sensor': [10, 11]
  };

  Map<String, int> deviceTypeCount = {
    'deviceType-ac': 0,
    'deviceType-light': 0,
    'deviceType-sensor': 0
  };

  List<Map<String, dynamic>> deviceTypeOp = [
    {
      'text': tr('deviceType-light'),
      'label': tr('deviceType-light'),
      'value': 1
    },
    {'text': tr('deviceType-ac'), 'label': tr('deviceType-ac'), 'value': 2},
    {
      'text': tr('deviceType-sensor'),
      'label': tr('deviceType-sensor'),
      'value': 3
    }
  ]; //设备协议选项

  Map deviceTypeSetting = {};
  late Map editItem;
  int editItem_t = 0;

  List<Map<String, dynamic>> deviceModelOp = []; //设备协议选项
  _intAcBus() {
    if (_vrfsetttingController.acBus.isNotEmpty) {
      Map<String, int> deviceTypeCount = {
        'deviceType-ac': 0,
        'deviceType-light': 0,
        'deviceType-sensor': 0
      };
      Map<String, int> acBustype = {
        'xye_list': 1,
        'x1x2_list': 2,
        'wkq_list': 3
      };
      acBustype.forEach((key, value) {
        if (_vrfsetttingController.acBus.value[key] != null) {
          List xye_list = _vrfsetttingController.acBus.value[key] ?? [];
          if (xye_list.isNotEmpty) {
            acBus[value] = [];
          }
          for (var xye_item in xye_list) {
            acBus[value]?.add({
              'text': xye_item.toString(),
              'label': xye_item.toString(),
              'value': xye_item
            });
          }
        }
      });
      if ((editItem['a'] == -1 ||
          acBus[editItem_t] != null &&
              !acBus[editItem_t]!
                  .any((element) => element['value'] == editItem['a']))) {
        editItem['a'] = acBus[editItem_t]![0]['value'];
      }
      setState(() {
        acBus;
        editItem;
        acBusKey = DateTime.now().toString();
      });
    }
  }

  _initOp() {
    _intAcBus();
    if (_vrfsetttingController.devices.isNotEmpty) {
      // int deviceTypeAc = _vrfsetttingController.devices
      //     .where((e) => deviceTypeLimit['deviceType-ac']!.contains(e['t']))
      //     .toList()
      //     .length;
      // int deviceTypeLight = _vrfsetttingController.devices
      //     .where((e) => deviceTypeLimit['deviceType-light']!.contains(e['t']))
      //     .toList()
      //     .length;
      // int deviceTypeSensor = _vrfsetttingController.devices
      //     .where((e) => deviceTypeLimit['deviceType-sensor']!.contains(e['t']))
      //     .toList()
      //     .length;

      int deviceTypeAc = 0;
      int deviceTypeLight = 0;
      int deviceTypeSensor = 0;
      for (var e in _vrfsetttingController.devices) {
        int tKey = int.parse(e['t'].toString());
        if (deviceTypeLimit['deviceType-ac']!.contains(tKey)) {
          deviceTypeAc++;
        }
        if (deviceTypeLimit['deviceType-light']!.contains(tKey)) {
          deviceTypeLight++;
        }
        if (deviceTypeLimit['deviceType-sensor']!.contains(tKey)) {
          deviceTypeSensor++;
        }
        if (!deviceTypeSetting.containsKey(tKey)) {
          deviceTypeSetting[tKey] = {'a': [], 'a2': []};
        }
        if (e['idx'] != editItem['idx']) {
          if (e.containsKey('a')) {
            if (!deviceTypeSetting[tKey]['a'].contains(e['a'])) {
              deviceTypeSetting[tKey]['a'].add(int.parse(e['a'].toString()));
            }
          }
          if (e.containsKey('a2')) {
            if (!deviceTypeSetting[tKey]['a2'].contains(e['a2'])) {
              deviceTypeSetting[tKey]['a2'].add(int.parse(e['a2'].toString()));
            }
          }
        }
      }

      deviceTypeCount = {
        'deviceType-ac': deviceTypeAc,
        'deviceType-light': deviceTypeLight,
        'deviceType-sensor': deviceTypeSensor
      };

      if (deviceTypeAc >= 12 && deviceItemType != 2) {
        deviceType.removeWhere(
            (key, value) => deviceTypeLimit['deviceType-ac']!.contains(key));
        deviceTypeOp.removeWhere((element) => element['value'] == 2);
      }
      if (deviceTypeLight >= 50 && deviceItemType != 1) {
        deviceType.removeWhere(
            (key, value) => deviceTypeLimit['deviceType-light']!.contains(key));
        deviceTypeOp.removeWhere((element) => element['value'] == 1);
      }
      if (deviceTypeSensor >= 1 && deviceItemType != 3) {
        deviceType.removeWhere((key, value) =>
            deviceTypeLimit['deviceType-sensor']!.contains(key));
        deviceTypeOp.removeWhere((element) => element['value'] == 3);
      }
    }

    deviceModelOp = [];
    for (var element in deviceType.keys) {
      deviceModelOp.add({
        'text': tr(deviceType[element]!),
        'label': tr(deviceType[element]!),
        'value': element
      });
    }
  }

  int _reloadAcBusError = 0;
  _getAcBus() async {
    try {
      var back = await udpService?.post({
        "op": "get_ac_list",
      });
      _vrfsetttingController.set_acBus({
        "xye_list": back['xye_list'],
        "x1x2_list": back['x1x2_list'],
        "wkq_list": back['wkq_list']
      });
    } catch (e) {}
  }

  _reloadAcBus() async {
    SmartDialog.showLoading(msg: "搜索协议总线可用地址中,请稍等....");
    try {
      var back = await udpService?.post({
        "op": "search_ac_bus",
        "bus": editItem_t == 1
            ? 'xye'
            : editItem_t == 2
                ? 'x1x2'
                : 'wenkongqi',
      });
      SmartDialog.dismiss();
      SmartDialog.show(
          clickMaskDismiss: false,
          builder: (_) {
            return Container(
              height: 100,
              width: 180,
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(10),
              ),
              alignment: Alignment.center,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('搜索中,请稍等', style: TextStyle(color: Colors.white)),
                  loadingPresent(),
                ],
              ),
            );
          });
      int clock = 29;
      Timer t = Timer.periodic(const Duration(seconds: 1), (timer) {
        loadingPresent.changePresent(clock--);
        if (clock % 2 == 0) {
          _getAcBus();
        }
      });
      Timer(const Duration(seconds: 29), () {
        t.cancel();
        SmartDialog.dismiss();
        loadingPresent.changePresent(30);
        _intAcBus();
      });
    } catch (e) {
      _reloadAcBusError++;
      if (_reloadAcBusError < 6) {
        _reloadAcBus();
      } else {
        SmartDialog.dismiss();
        divTipConfirmDialog(context, confirmDescription: '搜索指令下发失败，请重新尝试');
      }
    }
  }

  int deviceItemType = 1; // 1——灯   2——空调    3——传感器
  chengeDeviceType(value) {
    setState(() {
      deviceItemType = int.parse(value.toString());
      editItem['t'] = '';
    });
  }

  upeditItem_t(val) {
    if (deviceItemType == 2) editItem['a'] = '';
    setState(() {
      editItem;
      editItem_t = val;
    });
  }

  setTheA2() {
    if (editItem['a2'] == null) {
      setState(() {
        editItem['a2'] = '';
      });
    }
  }

  delectTheA2() {
    if (editItem['a2'] != null) {
      setState(() {
        editItem.remove('a2');
      });
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    deviceItemType = deviceTypeLimit['deviceType-ac']!
            .contains(widget.deviceItem['t'])
        ? 2
        : deviceTypeLimit['deviceType-light']!.contains(widget.deviceItem['t'])
            ? 1
            : 3;
    editItem = widget.deviceItem;
    print(editItem);
    editItem_t = int.parse(widget.deviceItem['t'].toString());
    if (deviceItemType != 2 && editItem['a'] == -1) {
      editItem['a'] = 1;
    }
    setState(() {
      editItem;
      editItem_t;
    });
    _initOp();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
            padding: const EdgeInsets.fromLTRB(0, 0, 0, 15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tr('deviceType')),
                const SizedBox(
                  height: 12,
                ),
                MyDropdownButtonFormField(
                  optionsList: deviceTypeOp,
                  initValue: deviceItemType.toString(),
                  changeCallBack: (value) => {
                    if (value != null) {chengeDeviceType(value)}
                  },
                  title: '',
                ),
              ],
            )),
        Padding(
            padding: const EdgeInsets.fromLTRB(0, 0, 0, 15),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(tr('deviceName')),
              const SizedBox(
                height: 12,
              ),
              TextFormField(
                  initialValue: editItem['n'].toString(),
                  keyboardType: TextInputType.text,
                  decoration: InputDecoration(
                    // labelText: tr('deviceName'),
                    hintText: tr("deviceNameTip"),
                    labelStyle: getTipContent(context),
                    filled: true,
                    fillColor: const Color.fromRGBO(243, 243, 243, 1),
                    focusedBorder: const UnderlineInputBorder(
                        borderSide:
                            BorderSide(color: Color.fromRGBO(0, 0, 0, 0.0))),
                    enabledBorder: const UnderlineInputBorder(
                        borderSide:
                            BorderSide(color: Color.fromRGBO(0, 0, 0, 0.0))),
                  ),
                  validator: (v) {
                    return validateLength(v, 10);
                  },
                  onSaved: (value) {
                    editItem['n'] = value.toString();
                  },
                  onChanged: (value) {
                    editItem['n'] = value.toString();
                  })
            ])),
        Padding(
            padding: const EdgeInsets.fromLTRB(0, 0, 0, 15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tr('S0device_t')),
                const SizedBox(
                  height: 12,
                ),
                MyDropdownButtonFormField(
                  key: ValueKey('deviceItemType-$deviceItemType'),
                  optionsList: deviceModelOp
                      .where((x) => (deviceItemType == 1
                              ? deviceTypeLimit['deviceType-light']
                              : deviceItemType == 2
                                  ? deviceTypeLimit['deviceType-ac']
                                  : deviceTypeLimit['deviceType-sensor'])!
                          .contains(x['value']))
                      .toList(),
                  initValue: editItem['t'].toString(),
                  changeCallBack: (value) => {
                    if (value != null)
                      {
                        editItem['t'] = int.parse(value.toString()),
                        upeditItem_t(int.parse(value.toString())),
                        if (editItem['t'] == 12)
                          {setTheA2()}
                        else
                          {delectTheA2()}
                      }
                  },
                  title: '',
                ),
              ],
            )),
        Padding(
            padding: const EdgeInsets.fromLTRB(0, 0, 0, 15),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(tr('S0device_a')),
              const SizedBox(
                height: 12,
              ),
              if (deviceItemType != 2)
                TextFormField(
                    initialValue: editItem['a'].toString(),
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      // labelText: tr('deviceName'),
                      hintText: tr("S0device_a"),
                      labelStyle: getTipContent(context),
                      filled: true,
                      fillColor: const Color.fromRGBO(243, 243, 243, 1),
                      focusedBorder: const UnderlineInputBorder(
                          borderSide:
                              BorderSide(color: Color.fromRGBO(0, 0, 0, 0.0))),
                      enabledBorder: const UnderlineInputBorder(
                          borderSide:
                              BorderSide(color: Color.fromRGBO(0, 0, 0, 0.0))),
                    ),
                    validator: (v) {
                      if (deviceTypeSetting.containsKey(editItem['t']) &&
                          (deviceTypeSetting[editItem['t']]['a']
                                  .contains(int.parse(v.toString())) ||
                              deviceTypeSetting[editItem['t']]['a']
                                  .contains(v.toString()))) {
                        return '该${tr('S0device_a')}已使用,请输入其他${tr('S0device_a')}';
                      }
                      return validateLength(v, 10);
                    },
                    onSaved: (value) {
                      editItem['a'] = int.parse(value.toString());
                    },
                    onChanged: (value) {
                      editItem['a'] = int.parse(value.toString());
                    }),
              if (deviceItemType == 2)
                Row(
                  children: [
                    SizedBox(
                      width: 375.w - 40 - 60,
                      child: MyDropdownButtonFormField(
                        isRequired: true,
                        key: ValueKey('$acBusKey-$editItem_t'),
                        divValidator: (String? v) {
                          if (deviceTypeSetting.containsKey(editItem['t']) &&
                              (deviceTypeSetting[editItem['t']]['a']
                                      .contains(int.parse(v.toString())) ||
                                  deviceTypeSetting[editItem['t']]['a']
                                      .contains(v.toString()))) {
                            return '该${tr('S0device_a')}已使用,请输入其他${tr('S0device_a')}';
                          } else {
                            return null;
                          }
                        },
                        optionsList: acBus[editItem_t] ?? [],
                        initValue: editItem['a'].toString(),
                        changeCallBack: (value) => {
                          if (value != null)
                            {editItem['a'] = int.parse(value.toString())}
                        },
                        title: '',
                      ),
                    ),
                    IconButton(
                        onPressed: () {
                          _reloadAcBusError = 0;
                          _reloadAcBus();
                        },
                        icon: const Icon(Icons.replay_outlined))
                  ],
                )
            ])),
        if (editItem['a2'] != null)
          Padding(
              padding: const EdgeInsets.fromLTRB(0, 0, 0, 15),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tr('S0device_a2')),
                    const SizedBox(
                      height: 12,
                    ),
                    TextFormField(
                        initialValue: editItem['a2'].toString(),
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          // labelText: tr('deviceName'),
                          hintText: tr("S0device_a2"),
                          labelStyle: getTipContent(context),
                          filled: true,
                          fillColor: const Color.fromRGBO(243, 243, 243, 1),
                          focusedBorder: const UnderlineInputBorder(
                              borderSide: BorderSide(
                                  color: Color.fromRGBO(0, 0, 0, 0.0))),
                          enabledBorder: const UnderlineInputBorder(
                              borderSide: BorderSide(
                                  color: Color.fromRGBO(0, 0, 0, 0.0))),
                        ),
                        validator: (v) {
                          if (deviceTypeSetting.containsKey(editItem['t']) &&
                              deviceTypeSetting[editItem['t']]['a2']
                                  .contains(int.parse(v.toString()))) {
                            return '该${tr('S0device_a2')}已使用,请输入其他${tr('S0device_a2')}';
                          }
                          return validateLength(v, 10);
                        },
                        onSaved: (value) {
                          editItem['a2'] = int.parse(value.toString());
                        },
                        onChanged: (value) {
                          editItem['a2'] = int.parse(value.toString());
                        })
                  ])),
      ],
    );
  }
}

class loadingPresent extends StatelessWidget {
  loadingPresent({super.key});
  static var _present = 30.obs;

  @override
  Widget build(BuildContext context) {
    return Obx(() => Text(
          '${_present}s',
          style: const TextStyle(color: Colors.white, fontSize: 28),
        ));
  }

  static void changePresent(int present) {
    _present.value = present;
  }
}
