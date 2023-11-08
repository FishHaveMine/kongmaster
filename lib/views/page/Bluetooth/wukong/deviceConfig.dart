import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:kong/GetxController/index.dart';
import 'package:kong/unit/LogUnit.dart';
import 'package:kong/views/mockData/wukongMockDate.dart';
import 'package:kong/views/page/Bluetooth/wukong/devicePage/devicePage.dart';
import 'package:kong/views/page/Bluetooth/wukong/devicePage/page/model/conditionsCard_viewModel.dart';
import 'package:kong/views/page/Bluetooth/wukong/devicePage/page/model/sceneCard_viewModel.dart';
import 'package:kong/views/page/Class/deviceTypeList.dart';

import 'model/deviceConfig_viewModel.dart';
import 'modelPage.dart';
import 'systemPage.dart';

/**
 * 逻辑梳理：
 * 1）IO/BANET/485等属性 在IO_page直接配置
 * 2）设备编辑：
 *    遍历configJson['output']，按设备类型将JSON内的设备信息添加到 deviceTypeList 对应类型的列表内 . 备注Key: deviceTypeListSetting
 *    device_page 按 deviceTypeList 生成配置表单 ？
 */

class Validation {
  final bool? required;
  final int? minLength;
  final int? maxLength;
  final bool? email;
  final bool? cannotContainSpace;

  const Validation(
      {this.required,
      this.minLength,
      this.maxLength,
      this.email,
      this.cannotContainSpace});

  @override
  String? _validate(value) {
    if ((required != null && required != false) &&
        (value == null || value.isEmpty)) {
      return '输入不能为空';
    } else if (minLength != null && value.length < minLength) {
      return "输入最短$minLength个字符";
    } else if (maxLength != null && value.length > maxLength) {
      return "输入最长$maxLength个字符";
    } else if (cannotContainSpace != null && cannotContainSpace != false) {
      RegExp spaceReg = new RegExp(r'\s');
      if (spaceReg.hasMatch(value)) {
        return "输入不能出现空格";
      }
    }
    return null;
  }
}

class RegisterFormGetx extends StatefulWidget {
  const RegisterFormGetx({super.key});

  @override
  State<RegisterFormGetx> createState() => _RegisterFormGetxState();
}

class _RegisterFormGetxState extends State<RegisterFormGetx> {
  final _formKey = GlobalKey<FormState>();
  var KeyID = "";
  var currentIndex = 0.obs; //展示的模块
  late Map<String, dynamic> configBase; // 对应的DDC配置JSON
  List<BottomNavigationBarItem> _barItem = [
    //底部选项列表
    BottomNavigationBarItem(icon: Icon(Icons.home), label: '模块'),
    BottomNavigationBarItem(icon: Icon(Icons.list), label: '配置'),
    BottomNavigationBarItem(icon: Icon(Icons.people), label: '系统'),
    BottomNavigationBarItem(icon: Icon(Icons.phone), label: '帮助'),
  ];
  final _deviceConfig = Get.put(deviceConfigController());

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    clearHistory();
    try {
      configBase = _deviceConfig.deviceConfig;
      configJson = new Map.from(configBase);
    } catch (e) {
      print(e);
    }
    KeyID = DateTime.now().toString();
  }

  void refreshKey() {
    setState(() {
      KeyID = DateTime.now().toString();
    });
  }

  @override
  Widget build(BuildContext context) {
    print('----------- build -----------');
    var start = DateTime.now();
    if (configJson.isEmpty) {
      return Scaffold(
          appBar: AppBar(
              title: Text('配置信息'),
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
              actions: []),
          body: Text('暂无配置信息'));
    }
    /** [ deviceTypeListSetting ]
     * 遍历 output ，将JSON内的设备信息分类保存到 deviceTypeList 内;
     * print(configJson['output'].runtimeType);  //List<List<Object>>
     */
    configJson['deviceTypeList'] = deviceTypeList;
    for (var outputItem in configJson['output']) {
      var deviceItem = outputItem[1];
      deviceItem['id'] = outputItem[0];
      deviceItem.removeWhere((key, value) => key == 'comments');
      configJson['deviceTypeList'][outputItem[1]['type']]['list']
          .add(deviceItem);
    }
    /**
     * 初始化处理 场景、条件、iftt 这些不规则数组
     */
    iniTheSceneList();
    iniTheConditions();
    if (configJson['sanitize'] == null) {
      configJson['sanitize'] = [];
    }
    Widget ioWidget = IO_page(configJson, context);
    Widget ModbusWidget = Modbus_page(configJson, context);
    Widget systemWidget = system_page(configJson, context);
    Widget bacnetWidget = bacnet_page(configJson, context);
    Widget wifiWidget = wifi_page();
    Widget sanitizeWidget = sanitize_page();
    Widget deviceWidget = device_page(context);

    // 将配置分类组成对应的模块
    final FromBase = <Widget>[
      TextFormField(
          initialValue: configJson['model'],
          decoration: InputDecoration(
              labelText: 'model',
              hintText: "请输入model",
              prefixIcon: Icon(Icons.person)),
          onSaved: (value) {
            configJson['model'] = value;
          },
          validator: const Validation(required: true, cannotContainSpace: true)
              ._validate)
    ];
    var listFromLength = 0;
    var listFrom = Map<int, dynamic>();
    _barItem.forEach((element) => {
          if (listFromLength == 0)
            {
              listFrom[listFromLength] = <Widget>[ioWidget, ModbusWidget],
              listFromLength++
            }
          else if (listFromLength == 1)
            {
              listFrom[listFromLength] = <Widget>[deviceWidget],
              listFromLength++
            }
          else if (listFromLength == 2)
            {
              listFrom[listFromLength] = <Widget>[
                Card(
                  shadowColor: Theme.of(context).shadowColor, // 阴影颜色
                  elevation: 5, // 阴影高度
                  borderOnForeground: false, // 是否在 child 前绘制 border，默认为 true
                  margin: const EdgeInsets.fromLTRB(0, 0, 0, 15),
                  child: Padding(
                      padding: EdgeInsets.all(15),
                      child: TextFormField(
                          initialValue: configJson['room'],
                          decoration: InputDecoration(
                              labelText: 'ROOM NO.', hintText: "请输入ROOM NO."),
                          onSaved: (value) {
                            configJson['room'] = value;
                          },
                          validator: const Validation(
                                  required: true, cannotContainSpace: true)
                              ._validate)),
                ),
                sanitizeWidget,
                systemWidget,
                bacnetWidget,
                wifiWidget
              ],
              listFromLength++
            }
          else
            {
              listFrom[listFromLength] = <Widget>[
                Center(
                    child: Image.asset(
                  'images/code.jpg',
                  width: 200.w,
                  height: 200.w,
                ))
              ],
              listFromLength++
            }
        });
    var end = DateTime.now();
    Duration duration = start.difference(end);
    print('----------- build end  -----------' +
        duration.inMilliseconds.toString());
    return Scaffold(
        key: ValueKey(KeyID),
        appBar: AppBar(
            title: Text('配置信息'),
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
            actions: []),
        body: Scaffold(
          floatingActionButton: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              FloatingActionButton(
                heroTag: 'refresh',
                onPressed: () {
                  showAlertDialog(
                      context,
                      () => {
                            configJson = jsonDecode(
                                jsonEncode(_deviceConfig.deviceConfigBase)),
                            refreshKey()
                          });
                },
                child: Icon(Icons.refresh),
                backgroundColor: Theme.of(context).colorScheme.secondary,
              ),
              Padding(
                padding: EdgeInsets.all(5),
              ),
              FloatingActionButton(
                heroTag: 'ConfirmDevice',
                onPressed: () async {
                  bool? back = await showConfirm(context, '是否完成编辑？');
                  if (!back!) {
                    return;
                  }
                  Map<String, dynamic> backConfig = new Map();
                  List<String> dataLimit = [
                    'room',
                    'bacnet',
                    'ethernet',
                    'IO',
                    'conditions', //需要特殊处理
                    'output', //需要特殊处理
                    'scene', //需要特殊处理
                    'input',
                    'Serial485',
                    'ifttt',
                    'sanitize' //需要特殊处理
                  ];
                  if (wifiEdit) {
                    dataLimit.add('wifi');
                  }
                  try {
                    // SmartDialog.showLoading(msg: "表单校验中...");
                    /**
                     * 配置表单校验拼接
                     */

                    /**
                     * 1.校验设备配置
                     *   a.设备属性配置是否完成
                     *   b.生成配置通过的设备ID列表
                     */
                    if (passDeviceIDs.isNotEmpty) passDeviceIDs.clear();
                    passDeviceList = [];
                    for (var typeItem in configJson['deviceTypeList'].values) {
                      var typeItemPass = deviceConfigCheck(typeItem);
                      if (typeItemPass) {
                        currentIndex.value = 1;
                        return;
                      }
                    }
                    backConfig['output'] = passDeviceList;

                    /**
                     * 2.校验场景配置
                     *   a.查看场景内设备是否在 1.b内
                     */
                    for (var typeItem in sceneList) {
                      var typeItemPass = sceneListConfigCheck(typeItem);
                      if (typeItemPass) {
                        currentIndex.value = 1;
                        return;
                      }
                    }

                    for (var element in dataLimit) {
                      switch (element) {
                        case 'conditions':
                          handleArrayByID(
                              conditionsList, backConfig, 'conditions');
                          break;
                        case 'scene':
                          handleArrayByID(sceneList, backConfig, 'scene');
                          break;
                        case 'sanitize':
                          handleArrayByID(
                              configJson['sanitize'], backConfig, 'sanitize');
                          break;
                        default:
                          backConfig[element] = configBase[element];
                      }
                    }
                  } catch (e) {
                    print(e);
                    sleep(Duration(milliseconds: 200));
                    SmartDialog.dismiss();
                  }
                  sleep(Duration(milliseconds: 200));
                  SmartDialog.dismiss();
                  if (_formKey.currentState!.validate()) {
                    print("验证通过！");
                    _formKey.currentState?.save();
                  }

                  LogUtil.d(backConfig['IO']);

                  Get.back(result: jsonEncode(backConfig));
                },
                child: Icon(Icons.send_and_archive),
                backgroundColor: Colors.green,
              ),
              Padding(
                padding: EdgeInsets.all(5),
              ),
              // FloatingActionButton(
              //   onPressed: () {},
              //   child: Icon(Icons.turn_left_outlined),
              //   backgroundColor: Theme.of(context).colorScheme.secondary,
              // )
            ],
          ),
          bottomNavigationBar: Obx(() => new BottomNavigationBar(
                items: _barItem,
                currentIndex: currentIndex.value,
                onTap: (int index) {
                  currentIndex.value = index;
                },
                selectedItemColor: Theme.of(context).colorScheme.secondary,
                unselectedItemColor: Theme.of(context).primaryColor,
                selectedFontSize: 12.0,
                type: BottomNavigationBarType.fixed,
              )),
          body: Obx(() => SingleChildScrollView(
                  child: Container(
                key: ValueKey('body' + KeyID),
                padding: const EdgeInsets.all(25.0),
                child: Form(
                  key: _formKey,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  child: Column(
                    key: ValueKey(currentIndex.value),
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      ...listFrom[currentIndex.value],
                    ],
                  ),
                ),
              ))),
        ));
  }
}
