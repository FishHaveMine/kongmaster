/*
 * 配置“设备”页
 * 
 * 添加 是否配置完成 字段，1.如果全部设备配置完成才能部署， 2.设备配置页面进行校验，赋值这个是否配置完成的属性； 3.添加是否配置完成的状态
 */
import 'dart:convert';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:kong/unit/style.dart';
import 'package:kong/views/page/NFC/page/ddssettting/page/unit.dart';
import 'package:kong/views/page/VRF/share.dart';
import 'package:kong/views/page/VRF/unit/deviceForm.dart';
import 'package:kong/views/page/VRF/unit/udpUnit.dart';
import 'package:kong/views/public/myIcons.dart';

class ddsDevicePage extends StatefulWidget {
  ddsDevicePage({super.key});
  @override
  State<ddsDevicePage> createState() => _ddsDevicePagestate();
}

class _ddsDevicePagestate extends State<ddsDevicePage> {
  var KeyID = "";
  List devices = [];
  final vrfsetttingController _vrfsetttingController =
      Get.put(vrfsetttingController());
// #define devtype_none        0
// #define devtype_xye_idu        1 // 连接XYE口空调,
// #define devtype_x1x2_idu      2 // 连接X1X2口空调,
// #define devtype_wenkongqi_idu    3 // 连接温控器
// #define devtype_awm2611_sensor    10
// #define devtype_ksm_sensor      11
// #define devtype_mk3200        12
// #define devtype_mkb2        13
  // Map<int, String> deviceType = {
  //   0: 'devtype_none',
  //   1: 'devtype_xye_idu',
  //   2: 'devtype_x1x2_idu',
  //   3: 'devtype_wenkongqi_idu',
  //   5: 'devtype_wkq_86m_idu',
  //   8: 'pocket_lynk_modbus',
  //   6: 'devtype_x1x2ToRtu',
  //   7: 'devtype_xye_v6_idu',
  //   10: 'devtype_awm2611_sensor',
  //   11: 'devtype_ksm_sensor',
  //   12: 'devtype_mk3200',
  //   13: 'devtype_mkb2',
  // };

  List<Map<String, dynamic>> deviceTypeOp = [];
  _initOp() {
    deviceTypeOp = [];
    for (var element in deviceType.keys) {
      deviceTypeOp.add({
        'text': tr(deviceType[element]!),
        'label': tr(deviceType[element]!),
        'value': element
      });
    }
  }

  @override
  void dispose() {
    super.dispose();
    errorTime = 99;
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    errorTime = 0;
    _initList();
    _initOp();
  }

  int errorTime = 0;
  bool afterSetdatetime = false;
  _initList() async {
    print('_ddsDevicePagestate _initList');
    // if (!afterSetdatetime) {
    //   SmartDialog.showLoading(msg: "同步时间中....");
    //   try {
    //     DateTime now = DateTime.now();
    //     await udpService?.post({
    //       "op": "setdatetime",
    //       "year": now.year,
    //       "month": now.month,
    //       "day": now.day,
    //       "wday": now.weekday,
    //       "hour": now.hour,
    //       "minute": now.minute,
    //       "second": now.second,
    //     });
    //     afterSetdatetime = true;
    //     errorTime = 0;
    //     SmartDialog.dismiss();
    //   } catch (e) {
    //     print(e);
    //     if (errorTime < 6) {
    //       errorTime++;
    //       _initList();
    //       return;
    //     } else {
    //       SmartDialog.dismiss();
    //     }
    //   }
    // }

    if (_vrfsetttingController.devices.isEmpty &&
        !_vrfsetttingController.devices_Loaded.value) {
      SmartDialog.showLoading(msg: tr("vrfsettting.getdate"));
      try {
        var back = await udpService?.post({
          "op": "get_config_deviceList",
          "data": {},
        });
        print("get_config_deviceList: $back");
        _vrfsetttingController.setDevices(back['data']['deviceList']);

        devices =
            jsonDecode(jsonEncode(_vrfsetttingController.devices.toList()));
        setState(() {
          devices;
        });

        print("get_config_deviceList: $devices");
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
      setState(() {
        devices = jsonDecode(jsonEncode(_vrfsetttingController.devices));
      });
    }

    if (_vrfsetttingController.scenes.isEmpty &&
        !_vrfsetttingController.scenes_Loaded.value) {
      SmartDialog.showLoading(msg: tr("vrfsettting.getsceneList"));
      try {
        var back = await udpService?.post({
          "op": "get_config_sceneList",
          "data": {},
        });
        print(back);
        _vrfsetttingController.setScenes(back['data']['sceneList']);
        SmartDialog.dismiss();
        errorTime = 0;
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
    }

    if (_vrfsetttingController.schedule.isEmpty &&
        !_vrfsetttingController.schedule_Loaded.value) {
      SmartDialog.showLoading(msg: tr("vrfsettting.getscheduleList"));
      try {
        var back = await udpService?.post({
          "op": "get_config_scheduleList",
          "data": {},
        });
        print(back);
        _vrfsetttingController.setSchedules(back['data']['scheduleList']);
        SmartDialog.dismiss();
        errorTime = 0;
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
    }

    if (_vrfsetttingController.common['isAutoLock'] == null &&
        !_vrfsetttingController.common_Loaded.value) {
      SmartDialog.showLoading(msg: tr("vrfsettting.getcommon"));
      try {
        var back = await udpService?.post({
          "op": "get_config_common",
          "data": {},
        });
        print(back);
        _vrfsetttingController.setCommon(back['data']['common']);
        SmartDialog.dismiss();
        errorTime = 0;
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
    }
  }

  _updataList() async {
    _vrfsetttingController.setDevices(devices);
  }

  _refreshDeviceIDX(old_Idx, new_Idx) {
    var scenesList = jsonDecode(jsonEncode(_vrfsetttingController.scenes));
    for (var scenes in scenesList) {
      if (scenes.containsKey('turnon') && scenes['turnon'].contains(old_Idx)) {
        scenes['turnon'].remove(old_Idx);
        scenes['turnon'].add(new_Idx);
      }
      if (scenes.containsKey('turnoff') &&
          scenes['turnoff'].contains(old_Idx)) {
        scenes['turnoff'].remove(old_Idx);
        scenes['turnoff'].add(new_Idx);
      }
    }
    _vrfsetttingController.setScenes(scenesList);
  }

  _addproduct() {
    int deviceLimit = 1 + 12 + 50;
    if (devices.length > deviceLimit) {
      return false;
    }
    _editItem(devices.length);
  }

  _editItem(item) async {
    bool isAdd = item == devices.length;
    int idx = 0;
    /**
     * dev_idx 需要按顺序
     */
    var _formKey = GlobalKey<FormState>();
    var editItem = isAdd
        ? {"idx": idx, "n": "", "t": 12, "a": ''}
        : json.decode(json.encode(devices[item]));

    var _formKeyIn = DateTime.now().toString();

    bool? back = await showModalBottomSheet(
      context: context,
      backgroundColor: const Color.fromARGB(0, 107, 107, 107),
      isScrollControlled: true,
      builder: (BuildContext context) {
        // 获取当前的语言
        Locale currentLocale = context.locale;

        // 获取语言代码和国家代码
        String languageCode = currentLocale.languageCode ?? "";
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
                        isAdd ? tr('addDevice') : tr('editDevice'),
                        style: getBottomSheetTitleStyle(context),
                      ),
                    ),
                    if (isAdd)
                      const SizedBox(
                        width: 68,
                        child: Text(''),
                      ),
                    if (!isAdd)
                      Padding(
                          padding: const EdgeInsets.fromLTRB(0, 0, 15, 0),
                          child: IconButton(
                            onPressed: () async {
                              bool? isDelect = await delectConfirm(context,
                                  tip: tr('delectDeviceTip'));
                              if (isDelect == true) {
                                int oldIdx =
                                    jsonDecode(jsonEncode(editItem['idx']));
                                var scenesList = jsonDecode(
                                    jsonEncode(_vrfsetttingController.scenes));
                                for (var scenes in scenesList) {
                                  if (scenes.containsKey('turnon') &&
                                      scenes['turnon'].contains(oldIdx)) {
                                    scenes['turnon'].remove(oldIdx);
                                  }
                                  if (scenes.containsKey('turnoff') &&
                                      scenes['turnoff'].contains(oldIdx)) {
                                    scenes['turnoff'].remove(oldIdx);
                                  }
                                }
                                _vrfsetttingController.setScenes(scenesList);

                                devices.removeAt(item);
                                setState(() {
                                  devices;
                                });
                                await _updataList();
                                FocusScope.of(context).unfocus();
                                Navigator.of(context).pop(true);
                              }
                            },
                            icon: const Icon(MyIcons.icon_lajitong, size: 16),
                          ))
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
                          child: deviceForm(
                            key: ValueKey('_formKeyIn$_formKeyIn'),
                            deviceItem: editItem,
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
                                      TextStyle(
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
                                      TextStyle(fontSize: 16)),
                                  // 设置按钮圆角大小
                                  shape: MaterialStateProperty.all(
                                      const RoundedRectangleBorder(
                                          borderRadius: BorderRadius.all(
                                              Radius.circular(8))))),
                              onPressed: () {
                                if (_formKey.currentState!.validate()) {
                                  var idxi = editItem['t'] * 100000;
                                  if (editItem['a'] != null) {
                                    idxi = idxi +
                                        int.parse(editItem['a'].toString()) *
                                            100;
                                  }
                                  if (editItem['a2'] != null) {
                                    idxi = idxi +
                                        int.parse(editItem['a2'].toString());
                                  }
                                  print(editItem);

                                  if (isAdd) {
                                    editItem['idx'] = idxi;
                                    devices.add(editItem);
                                  } else {
                                    int oldIdx =
                                        jsonDecode(jsonEncode(editItem['idx']));
                                    _refreshDeviceIDX(oldIdx, idxi);
                                    editItem['idx'] = idxi;
                                    devices[item] = editItem;
                                  }
                                  setState(() {
                                    KeyID = DateTime.now().toString();
                                    devices;
                                  });
                                  _updataList();

                                  _formKey.currentState?.reset();
                                  Navigator.of(context).pop(true);
                                }
                              },
                              child: Text(tr('determine').toUpperCase())))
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
    // Get height of app bar
    double appBarHeight = AppBar().preferredSize.height;

    // Calculate remaining height for page content
    double contentHeight = MediaQuery.of(context).size.height -
        appBarHeight -
        MediaQuery.of(context).padding.top -
        MediaQuery.of(context).padding.bottom -
        50 -
        78 -
        17 -
        60;
    return devices.isNotEmpty
        ? SizedBox(
            height: contentHeight,
            child: Column(
              children: [
                SizedBox(
                  height: contentHeight - 98 - 23,
                  child: ListView.builder(
                      key: ValueKey('KeyID_$KeyID'),
                      itemCount: devices.isEmpty ? 1 : devices.length,
                      itemBuilder: (BuildContext context, int index) {
                        // ignore: prefer_is_empty
                        if (devices.length == 0) {
                          return Padding(
                              padding: const EdgeInsets.fromLTRB(0, 16, 0, 16),
                              child: ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    primary: Colors.white,
                                    onPrimary: Colors.black,
                                    elevation: 0,
                                    minimumSize:
                                        const Size(double.infinity, 50),
                                  ),
                                  onPressed: () {
                                    _addproduct();
                                  },
                                  icon: const Icon(Icons.add_circle_outline,
                                      color: Color.fromRGBO(51, 51, 51, 1)),
                                  label: Text(
                                    tr('addDevice'),
                                    style: const TextStyle(
                                        color: Color.fromRGBO(51, 51, 51, 1),
                                        fontSize: 16),
                                  )));
                        } else {
                          return SizedBox(
                              width: double.infinity,
                              child: Column(
                                children: [
                                  Container(
                                    width: double.infinity,
                                    height: 90,
                                    decoration: const BoxDecoration(
                                        color: Colors.white),
                                    child: Center(
                                      child: Column(
                                        children: [
                                          SizedBox(
                                            width: 270.w,
                                            height: 89,
                                            child: Flex(
                                              direction: Axis.horizontal,
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                Expanded(
                                                  child: Column(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .center,
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Row(
                                                        children: [
                                                          GestureDetector(
                                                              onTap: () {
                                                                _editItem(
                                                                    index);
                                                              },
                                                              child: Row(
                                                                children: [
                                                                  Text(
                                                                      tr(devices[index]
                                                                              [
                                                                              'n']
                                                                          .toString()),
                                                                      style: deviceCardTitle(
                                                                          context))
                                                                ],
                                                              )),
                                                          const SizedBox(
                                                            width: 10,
                                                          )
                                                        ],
                                                      ),
                                                      const Padding(
                                                        padding:
                                                            EdgeInsets.all(8),
                                                      ),
                                                      Text(
                                                          tr(deviceType[
                                                                  devices[index]
                                                                      ['t']] ??
                                                              'orther'),
                                                          style:
                                                              deviceCardDescription(
                                                                  context)),
                                                    ],
                                                  ),
                                                ),
                                                IconButton(
                                                    padding:
                                                        const EdgeInsets.all(0),
                                                    alignment:
                                                        Alignment.centerRight,
                                                    onPressed: () async {
                                                      _editItem(index);
                                                    },
                                                    icon: const Icon(
                                                      MyIcons.icon_edit,
                                                      // ignore: unnecessary_const
                                                      color:
                                                          const Color.fromRGBO(
                                                              143, 143, 143, 1),
                                                      size: 16,
                                                    ))
                                              ],
                                            ),
                                          ),
                                          SizedBox(
                                              width: 258.w,
                                              child: const Divider(
                                                  height: 1,
                                                  color: Color.fromARGB(
                                                      46, 0, 0, 0)))
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ));
                        }
                      }),
                ),
                Padding(
                    padding: const EdgeInsets.fromLTRB(0, 16, 0, 16),
                    child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          primary: Colors.white,
                          onPrimary: Colors.black,
                          elevation: 0,
                          minimumSize: const Size(double.infinity, 50),
                        ),
                        onPressed: () {
                          _addproduct();
                        },
                        icon: const Icon(Icons.add_circle_outline,
                            color: Color.fromRGBO(51, 51, 51, 1)),
                        label: const Text(
                          'addDevice',
                          style: TextStyle(
                              color: Color.fromRGBO(51, 51, 51, 1),
                              fontSize: 16),
                        ).tr()))
              ],
            ),
          )
        : Padding(
            padding: const EdgeInsets.fromLTRB(0, 16, 0, 16),
            child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  primary: Colors.white,
                  onPrimary: Colors.black,
                  elevation: 0,
                  minimumSize: const Size(double.infinity, 50),
                ),
                onPressed: () {
                  _addproduct();
                },
                icon: const Icon(Icons.add_circle_outline,
                    color: Color.fromRGBO(51, 51, 51, 1)),
                label: const Text(
                  'addDevice',
                  style: TextStyle(
                      color: Color.fromRGBO(51, 51, 51, 1), fontSize: 16),
                ).tr()),
          );
  }
}
