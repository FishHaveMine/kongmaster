/*
 * @Author: hanlifeng 
 * @Date: 2024-05-Tu 04:07:27 
 * @Last Modified by:   hanlifeng 
 * @Last Modified time: 2024-05-Tu 04:07:27 
 * 
 * 设备配置页面，限制条件：
 *  1.最多一个传感器   12个空调   50个灯；
 *  2.idx=devtype*100000+a1*100+a2；
 *  
 * 加载逻辑：
 *  先分类统计已创建的设备类型个数如，  AC：-- 个   light：--个，生成可选的设备类型选项；
 *  按选择的设备协议判断是否需要配置 a2 属性，不需要的删除 a2；
 *  同一个协议只能配置一个地址到一个设备（ 设备 t -> a 互斥 ）；
 *  修改或删除设备后，同步修改场景配置内的 turnon turnoff 数组；
 */
import 'dart:async';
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

  Map<int, List<Map<String, dynamic>>> acBus = {};
  String acBusKey = '';

  Map<int, String> deviceType = {
    1: 'devtype_xye_idu',
    2: 'devtype_x1x2_idu',
    3: 'devtype_wenkongqi_idu',

    5: 'devtype_wkq_86m_idu',
    6: 'devtype_x1x2ToRtu',
    7: 'devtype_xye_v6_idu',

    10: 'devtype_awm2611_sensor',
    9: 'devtype_dds_sensor',
    11: 'devtype_ksm_sensor',
    12: 'devtype_mk3200',
    13: 'devtype_mkb2',
  };
  Map<String, List> deviceTypeLimit = {
    'deviceType-ac': [1, 2, 3,5,6,7],
    'deviceType-light': [12, 13],
    'deviceType-sensor': [10, 11, 9]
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

  String key = '';
  Map deviceTypeSetting = {};
  Map editItem = {};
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
          List xye_list = [];
          if (_vrfsetttingController.acBus.value[key] != null) {
            xye_list = _vrfsetttingController.acBus.value[key].toSet().toList();
          }
          if (xye_list.isNotEmpty) {
            acBus[value] = [];
          }
          for (var xye_item in xye_list) {
            acBus[value]?.add({
              'text': xye_item.toString(),
              'label': xye_item.toString(),
              'value': xye_item.toString()
            });
          }
        }
      });
     
      String baseA = editItem['a'].toString();
      if ((editItem['a'] == -1 ||
          acBus[editItem_t] != null &&
              !acBus[editItem_t]!
                  .any((element) => element['value'] == baseA))) {
                    acBus[editItem_t]?.add({
              'text': '${editItem['a']}(offline)',
              'label': '${editItem['a']}(offline)',
              'value': editItem['a'].toString()
            });
        // editItem['a'] = int.parse(acBus[editItem_t]![0]['value']);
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

    deviceModelOp = [];
    for (var element in deviceType.keys) {
      deviceModelOp.add({
        'text': tr(deviceType[element]!),
        'label': tr(deviceType[element]!),
        'value': element
      });
    }

    if (_vrfsetttingController.devices.isNotEmpty) {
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
              deviceTypeSetting[tKey]['a2'].add('${e['a']}_${e['a2']}');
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
        // deviceType.removeWhere(
        //     (key, value) => deviceTypeLimit['deviceType-ac']!.contains(key));
        deviceTypeOp.removeWhere((element) => element['value'] == 2);
      }
      if (deviceTypeLight >= 50 && deviceItemType != 1) {
        // deviceType.removeWhere(
        //     (key, value) => deviceTypeLimit['deviceType-light']!.contains(key));
        deviceTypeOp.removeWhere((element) => element['value'] == 1);
      }
      if (deviceTypeSensor >= 1 && deviceItemType != 3) {
        // deviceType.removeWhere((key, value) =>
        //     deviceTypeLimit['deviceType-sensor']!.contains(key));
        deviceTypeOp.removeWhere((element) => element['value'] == 3);
      }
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

  _initAcBus() async{
    SmartDialog.showLoading(msg: "搜索协议总线可用地址中,请稍等....");
    try {
      var back = await udpService?.post({
        "op": "get_ac_list",
      });
      _vrfsetttingController.set_acBus({
        "xye_list": back['xye_list'],
        "x1x2_list": back['x1x2_list'],
        "wkq_list": back['wkq_list']
      });

      SmartDialog.dismiss();
      _intAcBus();
      _reloadAcBusError = 0;
    } catch (e) {
      _reloadAcBusError++;
      SmartDialog.dismiss();
      if(_reloadAcBusError < 6) {
        _initAcBus();
      }
    }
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
                  const Text('搜索协议总线可用地址中..', style: TextStyle(color: Colors.white)),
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
    deviceItemType = int.parse(value.toString());
    editItem['t'] = '';
    List? limit = deviceItemType == 1
        ? deviceTypeLimit['deviceType-light']
        : deviceItemType == 2
            ? deviceTypeLimit['deviceType-ac']
            : deviceTypeLimit['deviceType-sensor'];
    List op =
        deviceModelOp.where((x) => (limit!.contains(x['value']))).toList();
    String key = deviceItemType == 1
        ? 'deviceType-light'
        : deviceItemType == 2
            ? 'deviceType-ac'
            : 'deviceType-sensor';
    upeditItem_t(deviceTypeLimit[key]![0]);
    setState(() {
      deviceItemType;
      editItem;
    });
  }

  upeditItem_t(val) {
    editItem['t'] = int.parse(val.toString());
    if (val == 12) {
      setTheA2();
    } else {
      delectTheA2();
    }
    editItem['a'] = '';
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

  setTheA(val) {
    setState(() {
      editItem['a'] = int.parse(val.toString());
    });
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
    editItem_t = int.parse(widget.deviceItem['t'].toString());
    if (deviceItemType != 2 && editItem['a'] == -1) {
      editItem['a'] = 1;
    }
    setState(() {
      editItem;
      editItem_t;
    });
    _initOp();
    if (editItem['t'] == 12) {
      setTheA2();
    } else {
      delectTheA2();
    }

    if(editItem['type'] == 'AC' && _vrfsetttingController.acBus.isEmpty) {
      _initAcBus();
    }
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
                Text('${tr('S0device_t')}  $deviceItemType  '),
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
                        upeditItem_t(int.parse(value.toString())),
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
                    key: ValueKey('editItem_a_$editItem_t'),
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
                      try {
                        if (!editItem.containsKey('a2')) {
                          if (deviceTypeSetting.containsKey(editItem['t']) &&
                              (deviceTypeSetting[editItem['t']]['a']
                                      .contains(int.parse(v.toString())) ||
                                  deviceTypeSetting[editItem['t']]['a']
                                      .contains(v.toString()))) {
                            return '该${tr('S0device_a')}已使用,请输入其他${tr('S0device_a')}';
                          } else {
                            return null;
                          }
                        } else {
                          if ((v == null || v.isEmpty)) {
                            return '输入不能为空';
                          } else {
                            return null;
                          }
                        }
                      } catch (e) {
                        if ((v == null || v.isEmpty)) {
                          return '输入不能为空';
                        } else {
                          return null;
                        }
                      }
                    },
                    onSaved: (value) {
                      setState(() {
                        editItem['a'] = int.parse(value.toString());
                      });
                    },
                    onChanged: (value) {
                      setState(() {
                        editItem['a'] = int.parse(value.toString());
                      });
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
                          try {
                            if (deviceTypeSetting.containsKey(editItem['t']) &&
                                (deviceTypeSetting[editItem['t']]['a']
                                        .contains(int.parse(v.toString())) ||
                                    deviceTypeSetting[editItem['t']]['a']
                                        .contains(v.toString()))) {
                              return '该${tr('S0device_a')}已使用,请输入其他${tr('S0device_a')}';
                            } else {
                              return null;
                            }
                          } catch (e) {}
                        },
                        optionsList: acBus[editItem_t] ?? [],
                        initValue: editItem['a'].toString(),
                        changeCallBack: (value) => {
                          if (value != null) {setTheA(value)}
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
                        key: ValueKey('editItem_a2_$editItem_t'),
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
                          if ((v == null || v.isEmpty)) {
                            return '输入不能为空';
                          } else if (deviceTypeSetting
                                  .containsKey(editItem['t']) &&
                              deviceTypeSetting[editItem['t']]['a2'].contains(
                                  '${editItem['a'].toString()}_${v}')) {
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
