/*
 * 配置“调试”页
 */
import 'dart:async';
import 'dart:convert';

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:kong/unit/confirm.dart';
import 'package:kong/views/page/NFC/page/ddssettting/inddexModel.dart';

import 'deviceConfig/dds_debugDetail.dart';
import 'deviceConfig/unit.dart';

// ignore: camel_case_types
class dds_debug extends StatefulWidget {
  dds_debug({super.key, required this.configBase});
  // ignore: prefer_typing_uninitialized_variables
  var configBase;
  @override
  State<dds_debug> createState() => _dds_debugState();
}

// ignore: camel_case_types
class _dds_debugState extends State<dds_debug> {
  // ignore: prefer_typing_uninitialized_variables
  var editingDevice; //编辑的设备对象
  // ignore: prefer_typing_uninitialized_variables
  var flowObject;
  Map<String, List<dynamic>> configuration = {}; //参数信息配置项
  Map<String, dynamic> devices = {}; //参数信息配置项
  late Timer _timer;

  @override
  void initState() {
    super.initState();
    if (kDebugMode) {
      print('---------------- hardwareinfo initState ----------------');
    }
    _initTable();
    _startDebug();
  }

  @override
  void dispose() {
    super.dispose();
    _endDebug();
    try {
      _timer.cancel();
    } catch (e) {}
  }

  @override
  void deactivate() {
    super.deactivate();
    _endDebug();
  }

  // 初始化参数信息配置项
  Map<String, String> _nodeID = {};
  Map<String, String> _nodeValue = {};
  _initTable() {
    // print('-------------------- _initTable ------------------------');
    if (widget.configBase['devices'] != null) {
      int deviceIndex = 0;
      for (var editingDevice in widget.configBase['devices']) {
        // print('------------------  初始化参数信息配置项  --------------');
        String configKey =
            '${editingDevice['dev_idx']}.' + editingDevice['name'];
        devices[editingDevice['dev_idx'].toString()] = editingDevice;
        configuration[configKey] = [];
        if (editingDevice['json_str'] != null) {
          try {
            if (editingDevice['json_str'].runtimeType == String) {
              flowObject = json.decode(editingDevice['json_str']);
            } else {
              flowObject = editingDevice['json_str'];
            }
            for (var element in flowObject) {
              if (element['name'] != null && nodeMap[element['name']] == null) {
                nodeMap[element['name']] = {
                  'id': element['id'],
                  'type': element['type'],
                  'name': element['name']
                };
              }
              if (element['monitor'] != null) {
                for (int i = 0; i < element['monitor'].length; i++) {
                  element['monitor'][i]['index'] = deviceIndex;
                  configuration[configKey]!.add(element['monitor'][i]);
                }
              } else {
                _nodeID[element['name']] = element['id'];
                String devid = '${editingDevice['dev_idx']}_${element['id']}';
                _nodeValue[devid] = "";
                _nodeValue['${devid}Key'] = element['id'];
                _nodeValue['${devid}Setting'] = "";
              }
            }
          } catch (e) {}
        }
        deviceIndex++;
      }
    }
    setState(() {
      flowObject;
      _nodeID;
      _nodeValue;
      configuration;
      devices;
    });
  }

  _startDebug() {
    _endDebug();
    _timer = Timer.periodic(const Duration(seconds: 3), (timer) {
      _initTableInfo();
    });
  }

  _endDebug() {
    try {
      if (_timer != null && _timer.isActive) {
        _timer.cancel();
      }
    } catch (e) {}
  }

  //定时轮询数据
  _initTableInfo() async {
    // print('------ dds_debug ------');
    if (kDebugMode) {
      // print("定时轮询数据");
       print('dds_debug');
    }
    try {
      var back = await todebug();
      if (back != null && back.data != null) {
        var nodeList = json.decode(back.data);
        nodeList['data'].forEach((data) => {_updataNode(data)});
      }
    } catch (e) {
      _endDebug();
      // AwesomeDialog(
      //   context: context,
      //   animType: AnimType.SCALE,
      //   dialogType: DialogType.ERROR,
      //   dismissOnTouchOutside: false,
      //   body: const Padding(
      //     padding: EdgeInsets.all(15),
      //     child: Center(
      //       child: Text('获取实时数据接口异常'),
      //     ),
      //   ),
      //   title: '',
      //   desc: '',
      //   btnOkOnPress: () => {},
      // ).show();
      if (kDebugMode) {
        print('_initTableInfo ${e}');
      }
    }
  }

  _updataNode(value) {
    var nodeValue = value.split('|');
    String devid = '${nodeValue[0]}_${nodeValue[2]}';
    if (nodeValue.length == 6 &&
        _nodeValue[devid] != null &&
        _nodeValue[devid] != nodeValue[5]) {
      try {
        double? value = double.tryParse(nodeValue[5]);
        String getValue = value == null ? nodeValue[5] : value.toString();
        setState(() {
          _nodeValue[devid] = getValue;
          _nodeValue['${devid}Key'] =
              devid + DateTime.now().toString();
        });
      } catch (e) {}
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
        width: 375.w,
        padding: const EdgeInsets.all(0),
        child: SingleChildScrollView(child: Column(children: _buildeItem())));
  }

  List<Widget> _buildeItem() {
    List<Widget> list = [];
    configuration.forEach((configurationkey, configurationvalue) {
      for (var element in configurationvalue) {
        if (element['label'] == 'summary') {
          List<Widget> _page = [];
          if (element['page'] != null) {
            element['page'].forEach((key, value) {
             String nodeIDbyName = _nodeID[value.toString()] ?? "";
              if (nodeIDbyName != "" && _nodeValue['${nodeIDbyName}Key'] != null) {
                String nod = '${configurationkey.toString().split('.')[0]}_$nodeIDbyName';
                nodeIDbyName = nod;
                String changeKey = '${nodeIDbyName}Setting';
                bool nodeCanEdit = false;
                try {
                  var _node = nodeMap[value];
                  nodeCanEdit = _node['type'] == 'hwInput';
                } catch (e) {}
                _page.add(Padding(
                  padding: EdgeInsets.fromLTRB(0, 8, 0, 0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('$value', style: listInput(context))
                          .tr(),
                      Expanded(
                        child: !nodeCanEdit
                            ? Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  Text(_nodeValue[nodeIDbyName]!.toString(),
                                          style: listInput(context))
                                      .tr(),
                                  // const Icon(Icons.chevron_right)
                                ],
                              )
                            : Container(
                                height: 20,
                                key: ValueKey(
                                    value + _nodeValue['${nodeIDbyName}Key']),
                                child: Focus(
                                  onFocusChange: (hasFocus) async {
                                    if (!hasFocus &&
                                        _nodeValue[changeKey] !=
                                            _nodeValue[nodeIDbyName]) {
                                      bool isback = await divConfirmDialog(
                                          context,
                                          confirmTitle: tr("debugTip"),
                                          confirmDescription:
                                              "${value.toString()}: ${_nodeValue[nodeIDbyName]!.toString()} ${tr('debugTipTo')}${_nodeValue[changeKey]}");
                                      if (isback) {
                                        var postData = {
                                          'devid': element['index'],
                                          'nodeid': nodeIDbyName,
                                          'outofs': 0,
                                          'value': _nodeValue[changeKey],
                                        };
                                        await toSetDebug(postData, context);
                                        setState(() {
                                          _nodeValue[nodeIDbyName] =
                                              _nodeValue[changeKey]!;
                                        });
                                      } else {
                                        setState(() {
                                          _nodeValue[nodeIDbyName] =
                                              _nodeValue[nodeIDbyName]!;
                                          _nodeValue['${nodeIDbyName}Key'] =
                                              nodeIDbyName +
                                                  DateTime.now().toString();
                                          _nodeValue[changeKey] =
                                              _nodeValue[nodeIDbyName]!;
                                        });
                                      }
                                    }
                                  },
                                  child: TextFormField(
                                      textAlign: TextAlign.end,
                                      style: listInput(context),
                                      initialValue:
                                          _nodeValue[nodeIDbyName]!.toString(),
                                      keyboardType:
                                          TextInputType.number, //设置键盘为数字
                                      decoration: InputDecoration(
                                          border: InputBorder.none,
                                          hintText:
                                              '${tr("inputTip")}${tr(value.toString())}',
                                          hintStyle: listInput(context)),
                                      validator: (String? value) {
                                        return null;
                                      },
                                      onChanged: (value) {
                                        if (nodeIDbyName != "") {
                                          _nodeValue[changeKey] = value;
                                        }
                                      }),
                                )),
                      )
                    ],
                  ),
                ));
              }
            });
          }

          List<String> deviceName = configurationkey.toString().split('.');
          String dis = devices[deviceName[0]]['description'] ?? "";
          String indexName = (int.parse(deviceName[0]) + 1).toString();
          list.add(Container(
            margin: const EdgeInsets.fromLTRB(0, 0, 0, 0),
            decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.all(Radius.circular(0.0)),
                border: Border.all(
                    color: Colors.transparent,
                    width: 1,
                    style: BorderStyle.solid)),
            child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: () {
                  // 触摸收起键盘
                  FocusScope.of(context).requestFocus(FocusNode());
                },
                child: Container(
                  width: 345.w,
                  alignment: Alignment.topLeft,
                  padding: const EdgeInsets.fromLTRB(0, 20, 0, 0),
                  child: Column(
                    textDirection: TextDirection.ltr,
                    children: [
                      Center(
                        child: SizedBox(
                          width: 258.w,
                          child: Flex(
                              direction: Axis.horizontal,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                // Padding(
                                //   padding: EdgeInsets.fromLTRB(0, 0, 15, 0),
                                //   child: Center(
                                //     child: Text(indexName),
                                //   ),
                                // ),
                                Container(
                                    width: 258.w - 15 - 24,
                                    child: Flex(
                                        direction: Axis.vertical,
                                        children: [
                                      Row(
                                        children: [
                                          Text(
                                            deviceName[1],
                                            style: listTitle(context),
                                          ).tr(),
                                        ],
                                      ),
                                      if (dis != '')
                                        const SizedBox(
                                          height: 10,
                                        ),
                                      if (dis != '')
                                        Row(
                                          children: [
                                            Text(
                                              dis,
                                              style: listInput(context),
                                            ).tr(),
                                          ],
                                        ),
                                      ..._page
                                    ])),
                                SizedBox(
                                  width: 15,
                                ),
                                GestureDetector(
                                  onTap: () async {
                                    _endDebug();
                                    var dataBack = await Get.to(dds_debugDetail(
                                      editItemIndex: element['index'],
                                      configBase: widget.configBase,
                                    ));
                                    _startDebug();
                                  },
                                  child: const Icon(
                                    Icons.chevron_right,size: 24,
                                        color: Color.fromRGBO(153, 153, 153, 1),
                                  ),
                                )
                              ]),
                        ),
                      ),
                      SizedBox(
                        height: 20,
                      ),
                      SizedBox(width: 258.w, child: const Divider(height: 1))
                    ],
                  ),
                )),
          ));
        }
      }
    });

    return list;
  }
}

TextStyle listTitle(context) {
  TextStyle titleStyle = TextStyle(
      // 文字颜色
      color: Color.fromRGBO(51, 51, 51, 1),
      // none 不显示装饰线条，underline 字体下方，overline 字体上方，lineThrough穿过文字
      decoration: TextDecoration.none,
      // solid 直线，double 双下划线，dotted 虚线，dashed 点下划线，wavy 波浪线
      decorationStyle: TextDecorationStyle.solid,
      // 装饰线的颜色
      decorationColor: Theme.of(context).colorScheme.secondary,
      // 文字大小
      fontSize: 16.0,
      // normal 正常，italic 斜体
      fontStyle: FontStyle.normal,
      // 字体的粗细
      fontWeight: FontWeight.w500,
      // 文字间的宽度
      letterSpacing: 1.0,
      // 文本行与行的高度，作为字体大小的倍数（取值1~2，如1.2）
      height: 1,
      //对齐文本的水平线:
      //TextBaseline.alphabetic：文本基线是标准的字母基线
      //TextBaseline.ideographic：文字基线是表意字基线；
      //如果字符本身超出了alphabetic 基线，那么ideograhpic基线位置在字符本身的底部。
      textBaseline: TextBaseline.alphabetic);
  return titleStyle;
}

TextStyle listInput(context) {
  TextStyle titleStyle = TextStyle(
      // 文字颜色
      color: Color.fromRGBO(153, 153, 153, 1),fontFamily: 'APPLE MID',
      // none 不显示装饰线条，underline 字体下方，overline 字体上方，lineThrough穿过文字
      decoration: TextDecoration.none,
      // solid 直线，double 双下划线，dotted 虚线，dashed 点下划线，wavy 波浪线
      decorationStyle: TextDecorationStyle.solid,
      // 装饰线的颜色
      decorationColor: Theme.of(context).colorScheme.secondary,
      // 文字大小
      fontSize: 12.0,
      // normal 正常，italic 斜体
      fontStyle: FontStyle.normal,
      // 字体的粗细
      fontWeight: FontWeight.w400,
      // 文字间的宽度
      letterSpacing: 1.0,
      // 文本行与行的高度，作为字体大小的倍数（取值1~2，如1.2）
      height: 1,
      //对齐文本的水平线:
      //TextBaseline.alphabetic：文本基线是标准的字母基线
      //TextBaseline.ideographic：文字基线是表意字基线；
      //如果字符本身超出了alphabetic 基线，那么ideograhpic基线位置在字符本身的底部。
      textBaseline: TextBaseline.alphabetic);
  return titleStyle;
}
