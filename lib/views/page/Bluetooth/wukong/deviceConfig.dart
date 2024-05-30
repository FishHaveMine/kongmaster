import 'dart:convert';
import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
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
import 'package:share_extend/share_extend.dart';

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
      RegExp spaceReg = RegExp(r'\s');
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
  final List<BottomNavigationBarItem> _barItem = [
    //底部选项列表
     BottomNavigationBarItem(icon: Icon(Icons.home), label: tr('menu_model')),
    BottomNavigationBarItem(icon: Icon(Icons.list), label:  tr('config')),
     BottomNavigationBarItem(icon: Icon(Icons.people), label: tr('menu_system')),
     BottomNavigationBarItem(icon: Icon(Icons.phone), label: tr('menu_help')),
  ];
  final _deviceConfig = Get.put(deviceConfigController());

  final ScrollController _scrollController = ScrollController();
  bool _showTip = false;
  bool _atBottom = false;
  bool configJsonIsNull = true;

  intAll() {
    // _scrollController.addListener(_scrollListener);
    clearHistory();
    configJson = {};
    try {
      configBase = _deviceConfig.deviceConfig;
      configJson = Map.from(configBase);
      setState(() {
        configJsonIsNull = configJson.isNotEmpty;
      });
    } catch (e) {
      print(e);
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
      if (configJson['deviceTypeList'][deviceItem['type']] != null) {
        configJson['deviceTypeList'][deviceItem['type']]['list']
            .add(deviceItem);
      }
    }
    setState(() {
      KeyID = DateTime.now().toString();
    });
    currentIndex.value = 0;
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    // _scrollController.addListener(_scrollListener);
    intAll();
  }

  void refreshKey() {
    // clearHistory();
    setState(() {
      KeyID = DateTime.now().toString();
    });
  }

  @override
  void dispose() {
    _scrollController.removeListener(_scrollListener);
    super.dispose();
    print('RegisterFormGetx dispose');
  }

  void _scrollListener() {
    if (currentIndex.value == 1) {
      setState(() {
        _atBottom = false;
        _showTip = false;
      });
      return;
    }
    if (currentIndex.value == 0) {
      if (_scrollController.position.atEdge) {
        if (_scrollController.position.pixels == 0) {
          // 在顶部
          if (_atBottom) {
            setState(() {
              _atBottom = false;
            });
          }
        } else {
          // 在底部
          if (!_atBottom) {
            setState(() {
              _atBottom = true;
            });
          }
        }
      } else {
        if (!_atBottom) {
          setState(() {
            _atBottom = false;
          });
        }
      }

      if (_scrollController.position.maxScrollExtent > 0 && !_showTip) {
        if (_showTip) {
          setState(() {
            _showTip = true;
          });
        }
      } else if (_scrollController.position.maxScrollExtent == 0 && _showTip) {
        if (!_showTip) {
          setState(() {
            _showTip = false;
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!configJsonIsNull) {
      return Scaffold(
        appBar: AppBar(
            title: const Text('配置信息'),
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
        body: const SizedBox(
          child: Center(child: Text('暂无配置信息')),
        ),
      );
    } else {
      /**
     * 初始化处理 场景、条件、iftt 这些不规则数组
     */
      iniTheSceneList();
      iniTheConditions();
      if (configJson['sanitize'] == null) {
        configJson['sanitize'] = [];
      }
      Widget ioWidget = IO_page(
        configJson: configJson,
      );
      Widget ModbusWidget = Modbus_page(configJson, context);
      Widget systemWidget = system_page(configJson, context);
      Widget bacnetWidget = bacnet_page(configJson, context);
      Widget meetingRoomConfigWidget =
          meetingRoomConfig_page(configJson, context);
      Widget wifiWidget = const wifi_page();
      Widget sanitizeWidget = const sanitize_page();
      Widget deviceWidget = device_page(context);

      // 将配置分类组成对应的模块
      final FromBase = <Widget>[
        TextFormField(
            initialValue: configJson['model'],
            decoration: const InputDecoration(
                labelText: 'model',
                hintText: "请输入model",
                prefixIcon: Icon(Icons.person)),
            onSaved: (value) {
              configJson['model'] = value;
            },
            validator:
                const Validation(required: true, cannotContainSpace: true)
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
                        padding: const EdgeInsets.all(15),
                        child: TextFormField(
                            initialValue: configJson['room'],
                            decoration: const InputDecoration(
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
                  meetingRoomConfigWidget,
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
      return Scaffold(
          key: ValueKey(KeyID),
          appBar: AppBar(
              title: const Text('配置信息'),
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
                if (_showTip)
                  FloatingActionButton(
                    onPressed: () {
                      _scrollController.animateTo(
                        !_atBottom
                            ? _scrollController.position.maxScrollExtent
                            : _scrollController.position.minScrollExtent,
                        duration: Duration(milliseconds: 500),
                        curve: Curves.easeInOut,
                      );
                    },
                    child: Icon(!_atBottom
                        ? Icons.keyboard_arrow_down
                        : Icons.keyboard_arrow_up),
                  ),
                const Padding(
                  padding: EdgeInsets.all(5),
                ),
                FloatingActionButton(
                  heroTag: 'refresh',
                  onPressed: () {
                    showAlertDialog(context, () => {intAll()});
                  },
                  backgroundColor: Theme.of(context).colorScheme.secondary,
                  child: const Icon(Icons.refresh),
                ),
                const Padding(
                  padding: EdgeInsets.all(5),
                ),
                FloatingActionButton(
                  heroTag: 'ConfirmDevice',
                  onPressed: () async {
                    if (_formKey.currentState!.validate()) {
                      bool? back = await showConfirm(context, '是否完成编辑？');
                      if (!back!) {
                        return;
                      }
                      Map<String, dynamic> backConfig = Map();
                      List<String> dataLimit = [
                        // 'room',
                        // 'bacnet',
                        // 'ethernet',
                        // 'IO',
                        // 'conditions', //需要特殊处理
                        // 'output', //需要特殊处理
                        // 'scene', //需要特殊处理
                        // 'input',
                        // 'Serial485',
                        // 'ifttt',
                        // 'sanitize' //需要特殊处理
                      ];
                      for (var dataLimitkeys in configBase.keys) {
                        if (!dataLimit.contains(dataLimitkeys) &&
                            dataLimitkeys != 'wifi') {
                          dataLimit.add(dataLimitkeys);
                        }
                      }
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
                        for (var typeItem in deviceTypeList.values) {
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

                        for (var inputItem in configBase['input']) {
                          var typeItemPass = inputListConfigCheck(inputItem);
                          if (typeItemPass) {
                            currentIndex.value = 1;
                            return;
                          }
                        }

                        dataLimit.forEach((element) {
                          switch (element) {
                            case 'conditions':
                              handleArrayByID(
                                  conditionsList, backConfig, 'conditions');
                              break;
                            case 'scene':
                              handleArrayByID(sceneList, backConfig, 'scene');
                              break;
                            case 'sanitize':
                              handleArrayByID(configJson['sanitize'],
                                  backConfig, 'sanitize');
                              break;
                            default:
                              if (element != 'output') {
                                backConfig[element] = configBase[element];
                              }
                          }
                        });
                      } catch (e) {
                        sleep(const Duration(milliseconds: 200));
                        SmartDialog.dismiss();
                      }
                      sleep(const Duration(milliseconds: 200));
                      SmartDialog.dismiss();

                      _formKey.currentState?.save();

                      // bool? shareback = await showConfirm(context, '是否分享配置到第三方？');
                      // if (shareback!) {
                        // ShareExtend.share(json.encode(backConfig['scene']), "text");
                      // }
                      Get.back(result: json.encode(backConfig));
                    } else {
                      showDIvToast('请先配置好表单');
                      return;
                    }
                  },
                  backgroundColor: Colors.green,
                  child: const Icon(Icons.download),
                ),
                const Padding(
                  padding: EdgeInsets.all(5),
                ),
                // FloatingActionButton(
                //   onPressed: () {},
                //   child: Icon(Icons.turn_left_outlined),
                //   backgroundColor: Theme.of(context).colorScheme.secondary,
                // )
              ],
            ),
            bottomNavigationBar: Obx(() => BottomNavigationBar(
                  items: _barItem,
                  currentIndex: currentIndex.value,
                  onTap: (int index) {
                    setState(() {
                      _showTip = false;
                      _atBottom = false;
                    });
                    currentIndex.value = index;
                  },
                  selectedItemColor: Theme.of(context).colorScheme.secondary,
                  unselectedItemColor: Theme.of(context).primaryColor,
                  selectedFontSize: 12.0,
                  type: BottomNavigationBarType.fixed,
                )),
            body: Obx(() => SizedBox(
                  height: 560.h - 56 - 97,
                  child: SingleChildScrollView(
                      controller: _scrollController,
                      child: Container(
                        key: ValueKey('body$KeyID'),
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
                      )),
                )),
          ));
    }
  }
}
