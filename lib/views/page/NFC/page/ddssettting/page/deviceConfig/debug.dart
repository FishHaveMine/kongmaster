/*
 * @Author: FishHaveMine 751174479@qq.com
 * @Date: 2023-05-08 09:15:59
 * @LastEditors: hanlf2 751174479@qq.com
 * @LastEditTime: 2024-11-25 11:19:51
 * @FilePath: /kong_matser/lib/views/page/NFC/page/ddssettting/page/deviceConfig/debugpage.dart
 * @Description: 配置设备“参数信息”  主要修改节点的 swInputDefault 属性
 */
import 'dart:async';
import 'dart:convert';

import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:kong/unit/confirm.dart';
import 'package:kong/views/page/NFC/page/ddssettting/page/deviceConfig/unit.dart';
import 'package:kong/views/public/inputSelect.dart';
import 'package:kong/views/public/toggleSwitch.dart';

import '../../inddexModel.dart';
import '../dds_deviceCharts.dart';
import '../unit.dart';
import 'parameterinfo.dart';

class debugpage extends StatefulWidget {
  debugpage({super.key, required this.editItemIndex, required this.configBase});
  var configBase;
  int editItemIndex;
  @override
  State<debugpage> createState() => _debugpageState();
}

class _debugpageState extends State<debugpage> {
  var editingDevice; //编辑的设备对象
  var flowObject;
  List<dynamic> configuration = []; //参数信息配置项
  List<bool> _isExpandedList = [];
  late Timer _timer;
  Map<String, properties> propertiesMap = {};

  @override
  void initState() {
    super.initState();
    print(
        '---------------- hardwareinfo initState ---------------- ${Product_ModelBase} ');
    if (Product_ModelBase != null &&
        Product_ModelBase['objectDetail'] != null) {
      //初始化节点的限制
      Product_ModelBase['objectDetail'].forEach((item) => {
            propertiesMap[item['label']] =
                properties.fromJson(item['properties'])
          });
    }
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
    ]);
    _initTable();
    _startDebug();
  }

  @override
  void dispose() {
    _endDebug();
    super.dispose();
  }

  @override
  void deactivate() {
    super.deactivate();
    _endDebug();
  }

  // 初始化参数信息配置项
  Map<String, String> _nodeID = {};
  Map<String, bool> _nodeFields = {};
  Map<String, String> _nodeValue = {};
  Map<String, String> _nodeValueBase = {};
  _initTable() {
    try {
      editingDevice = widget.configBase['devices'][widget.editItemIndex];
      if (editingDevice['json_str'] != null) {
        try {
          if (editingDevice['json_str'].runtimeType == String) {
            flowObject = json.decode(editingDevice['json_str']);
          } else {
            flowObject = editingDevice['json_str'];
          }
          initDeviceConifg(editingDevice['json_str']);
          for (var element in flowObject) {
            if (element['name'] != null && nodeMap[element['name']] == null) {
              nodeMap[element['name']] = {
                'id': element['id'],
                'type': element['type'],
                'name': element['name']
              };
            }
            if (element['type'] == "swInput") {
              for (var fields in element['fields']) {
                if (fields['name'] == "swInputType" &&
                    fields['options']['originalValue'] == 0) {
                  _nodeFields[element['name']] = true;
                }
              }
            }
            if (element['debug'] != null) {
              for (int i = 0; i < element['debug'].length; i++) {
                element['debug'][i]['index'] = i;
                configuration.add(element['debug'][i]);
                _isExpandedList.add(false);
              }
            } else {
              _nodeID[element['name']] = element['id'];
              _nodeValue[element['id']] = "";
              _nodeValue[element['id'] + 'Key'] = element['id'];
              _nodeValue[element['id'] + 'Setting'] = "";
              _nodeValue[element['id'] + 'Status'] = "";

              _nodeValueBase[element['id']] = "";
              _nodeValueBase[element['id'] + 'Key'] = element['id'];
              _nodeValueBase[element['id'] + 'Setting'] = "";
            }
          }
        } catch (e) {}
      }
      setState(() {
        editingDevice;
        configuration;
        _isExpandedList;
        _nodeID;
        _nodeValue;
        _nodeFields;
      });
    } catch (e) {
      print("_initTable error $e");
    }
  }

  _setNodeValue(nodeID, nodeName, newValue) async {
    bool isback = await divConfirmDialog(context,
        confirmTitle: tr("debugTip"),
        confirmDescription: "${nodeName} ${tr("debugTipTo")} ${newValue}");
    if (isback) {
      var postData = {
        'devid': widget.editItemIndex,
        'nodeid': nodeID,
        'outofs': 0,
        'value': newValue,
      };
      await toSetDebug(postData, context);
    } else {
      String changeKey = '${nodeID}Setting';
      setState(() => {
            _nodeValue[nodeID + 'Key'] = nodeID + DateTime.now().toString(),
            _nodeValue[changeKey] = _nodeValueBase[changeKey]!
          });
    }
  }

  //定时轮询数据
  _initTableInfo() async {
    // print('------ debugpage ------');
    if (kDebugMode) {
      // print("定时轮询数据");
      print('debugpage');
    }
    try {
      var back = await todebug();
      if (back.data != null) {
        var nodeList = json.decode(back.data);
        nodeList['data'].forEach((data) => {_updataNode(data)});
      }
    } catch (e) {
      _endDebug();
    }
  }

  _updataNode(value) {
    try {
      var nodeValue = value.split('|');
      var getValue = '';
      var getValueStatus = '';
      double? flexvalue = double.tryParse(nodeValue[5]);
      int? node_state = int.tryParse(nodeValue[3]);
      try {
        getValue = flexvalue == null ? nodeValue[5] : flexvalue.toString();
        getValueStatus =
            node_state == null ? nodeValue[3] : node_state.toString();
      } catch (e) {
        getValue = '';
      }
      if (getValue == '') {
        return;
      }
      if (nodeValue.length == 6 &&
          editingDevice['dev_idx'].toString() == nodeValue[0].toString() &&
          _nodeValue[nodeValue[2]] != null &&
          _nodeValue[nodeValue[2]] != getValue) {
        setState(() {
          _nodeValueBase[nodeValue[2]] = getValue;
          _nodeValue[nodeValue[2] + 'Status'] = getValueStatus;
          _nodeValue[nodeValue[2]] = getValue;
          _nodeValue[nodeValue[2] + 'Key'] =
              nodeValue[2] + DateTime.now().toString();
        });
      }
    } catch (e) {}
  }

  _endDebug() {
    try {
      if (_timer != null && _timer.isActive) {
        _timer.cancel();
      }
    } catch (e) {}
  }

  _startDebug() {
    _endDebug();
    _timer = Timer.periodic(const Duration(seconds: 3), (timer) {
      _initTableInfo();
    });
  }

  @override
  Widget build(BuildContext context) {
    Locale currentLocale = context.locale;

    // 获取语言代码和国家代码
    String languageCode = currentLocale.languageCode;
    return Column(
      children: [
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 50),
          itemCount: configuration.length,
          separatorBuilder: (BuildContext context, int index) {
            return const SizedBox(height: 15);
          },
          itemBuilder: (BuildContext context, int index) {
            return Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                  color: Colors.white, borderRadius: BorderRadius.circular(10)),
              child: ExpansionPanelList(
                elevation: 0,
                expansionCallback: (int panelIndex, bool isExpanded) {
                  setState(() {
                    _isExpandedList[index] = !isExpanded;
                  });
                },
                children: [
                  ExpansionPanel(
                    isExpanded: _isExpandedList[index],
                    headerBuilder: (BuildContext context, bool isExpanded) {
                      return ListTile(
                          title: Row(
                        children: [
                          Text(
                            configuration[index]['label'],
                            style: const TextStyle(
                              fontFamily: 'APPLE MID',
                            ),
                          ).tr(),
                          const SizedBox(
                            width: 15,
                          ),
                          // GestureDetector(
                          //     onTap: () async {
                          //       _endDebug();
                          //       var back = await Get.to(() => svgPrint(
                          //             editingDevice: editingDevice,
                          //           ));
                          //       _startDebug();
                          //     },
                          //     child: Image.asset(
                          //       'images/icon/showData.png',
                          //       width: 18,
                          //     ))
                        ],
                      ));
                    },
                    body: Container(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      decoration: const BoxDecoration(),
                      child: Column(
                        children:
                            _buildeItem(configuration[index], languageCode),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        )
      ],
    );
  }

  List<Widget> _buildeItem(element, languageCode) {
    List<Widget> _page = [];
    if (element['page'] != null) {
      element['page'].forEach((key, value) {
        String? optionType = "6";
        dynamic options = {};
        if (propertiesMap[value.toString()] != null) {
          optionType = propertiesMap[value.toString()]?.optionType;
          options = propertiesMap[value.toString()]?.options;
        }
        // print('key: $value   optionType: $optionType    options: $options');

        String nodeIDbyName = _nodeID[value.toString()] ?? "";

        String changeKey = '${nodeIDbyName}Setting';
        bool nodeCanEdit = false;
        try {
          var _node = nodeMap[value.toString()];
          nodeCanEdit = _node['type'] != 'hwInput';
        } catch (e) {
          print('${value}不存在');
        }
        if (_nodeValue[changeKey] == '') {
          _nodeValue[changeKey] = '0';
          _nodeValueBase[changeKey] = '0';
        }
        if (_nodeValue[nodeIDbyName] == '') {
          _nodeValue[nodeIDbyName] = '0';
          _nodeValueBase[nodeIDbyName] = '0';
        }
        // print('_nodeValue[$changeKey] : ${_nodeValue[changeKey]}');
        Widget con;
        if (!nodeCanEdit) {
          String nodeValueInt =
              _nodeValue[nodeIDbyName].toString().split('.')[0];
          /** 不开编辑组件 */
          con = Center(
              child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                  options[nodeValueInt] != null
                      ? tr(options[nodeValueInt]['label'])
                      : _nodeValue[nodeIDbyName].toString(),
                  textAlign: TextAlign.right,
                  style: const TextStyle(fontSize: 14)),
              const SizedBox(
                width: 28,
              )
            ],
          ));
        } else {
          switch (optionType) {
            case "1":
              List<String> labelsArry = [];
              try {
                if (!options.isEmpty) {
                  labelsArry = [options['0']['label'], options['1']['label']];
                }
              } catch (e) {}
              con = ToggleSwitch(
                  initialLabelIndex:
                      double.parse(_nodeValue[nodeIDbyName]!).toInt(),
                  onToggle: (val) {
                    _nodeValue[changeKey] = val.toString();
                    _setNodeValue(nodeIDbyName, value, val.toString());
                  },
                  activeBgColor: Theme.of(context).colorScheme.secondary,
                  activeTextColor: Colors.white,
                  icons: [],
                  inactiveBgColor: Theme.of(context).unselectedWidgetColor,
                  inactiveTextColor: Colors.white,
                  labels: labelsArry);
              break;
            case "2":
              List<Map<String, dynamic>> selectList = [];
              try {
                if (!options.isEmpty) {
                  options.forEach((key, value) => {
                        selectList.add({
                          'name': value['label'],
                          'text': value['label'],
                          'label': value['label'],
                          'value': key
                        })
                      });
                }
              } catch (e) {}
              con = Row(
                children: [
                  SizedBox(
                    width: 100,
                    child: inputSelect(
                      isMultiple: false,
                      isNormalStyle: false,
                      showBorder: false,
                      title: '',
                      optionsList: selectList,
                      initValue: [_nodeValue[nodeIDbyName].toString()],
                      changeCallBack: (val) => {
                        if (val != null)
                          {
                            _nodeValue[changeKey] = val,
                            _setNodeValue(nodeIDbyName, value, val)
                          }
                      },
                    ),
                  ),
                  const Icon(Icons.chevron_right)
                ],
              );
              break;
            case "3":
              double minValue = 0;
              double maxValue = 100;
              int _step = 1;
              int _rolution = 1;
              try {
                if (!options.isEmpty) {
                  minValue = options['minValue'] != null
                      ? double.parse(options['minValue'])
                      : 0;
                  maxValue = options['maxValue'] != null
                      ? double.parse(options['maxValue']) > 0
                          ? double.parse(options['maxValue'])
                          : double.parse(options['maxValue']) + 1
                      : 0;
                  _step = propertiesMap[key]?.stepLength != null &&
                          propertiesMap[key]?.stepLength != ""
                      ? int.parse(propertiesMap[key]?.stepLength as String)
                      : 1;

                  _rolution = propertiesMap[key]?.resolution != null &&
                          propertiesMap[key]?.resolution != ""
                      ? int.parse(propertiesMap[key]?.resolution as String)
                      : 1;

                  if (minValue >= maxValue) {
                    maxValue = minValue + _step;
                  }
                }
              } catch (e) {
                print(e);
              }
              con = SizedBox(
                  width: 126,
                  height: 48,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      SizedBox(
                        width: 76,
                        height: 48,
                        child: Focus(
                            onFocusChange: (hasFocus) async {
                              if (!hasFocus) {
                                double Setting = double.parse(
                                    _nodeValue[changeKey].toString());
                                if (maxValue >= Setting &&
                                    Setting >= minValue) {
                                  _setNodeValue(nodeIDbyName, value, Setting);
                                } else {
                                  SmartDialog.showToast(tr('inputlimit',
                                      namedArgs: {
                                        "minValue": "$minValue",
                                        "maxValue": "$maxValue"
                                      }));
                                }
                              }
                            },
                            child: TextFormField(
                                textAlign: TextAlign.end,
                                // readOnly: editItem['modelname'] == 'mainModelv1',
                                initialValue:
                                    _nodeValue[nodeIDbyName].toString(),
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                        signed: true, decimal: true), //设置键盘为数字
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(
                                      RegExp(r'^\d+\.?\d{0,2}')),
                                  MinMaxTextInputFormatter(minValue, maxValue),
                                ],
                                decoration: const InputDecoration(
                                    border: InputBorder.none,
                                    hintStyle: TextStyle(
                                        color: Colors.black, fontSize: 12.0)),
                                validator: (v) {
                                  if (v == null || v.isEmpty) {
                                    return tr('value.isEmpty');
                                  }
                                  return null;
                                },
                                onSaved: (val) {
                                  double Setting = double.parse(val.toString());
                                  if (maxValue >= Setting &&
                                      Setting >= minValue) {
                                    _nodeValue[changeKey] = val.toString();
                                    setState(() => {
                                          _nodeValue[changeKey] = val.toString()
                                        });
                                  }
                                },
                                onChanged: (val) {
                                  double Setting = double.parse(val.toString());
                                  if (maxValue >= Setting &&
                                      Setting >= minValue) {
                                    _nodeValue[changeKey] = val.toString();
                                    setState(() => {
                                          _nodeValue[changeKey] = val.toString()
                                        });
                                  }
                                })),
                        // const Icon(Icons.chevron_right)
                      ),
                      // const Icon(Icons.chevron_right)
                    ],
                  ));
              break;
            default:
              String nodeValueInt =
                  _nodeValue[nodeIDbyName].toString().split('.')[0];
              nodeCanEdit = false;
              con = Center(
                  child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                      options[nodeValueInt] != null
                          ? tr(options[nodeValueInt]['label'])
                          : _nodeValue[nodeIDbyName].toString(),
                      textAlign: TextAlign.right,
                      style: const TextStyle(fontSize: 14)),
                  const SizedBox(
                    width: 28,
                  )
                ],
              ));
          }
        }
        if (nodeIDbyName != "") {
          _page.add(ListTile(
            title: Row(
              children: [
                Icon(
                  _nodeValue['${nodeIDbyName}Status'].toString() == '' ||
                          _nodeValue['${nodeIDbyName}Status'].toString() == '3'
                      ? Icons.circle
                      : Icons.circle,
                  size: 16,
                  color: _nodeValue['${nodeIDbyName}Status'].toString() == '' ||
                          _nodeValue['${nodeIDbyName}Status'].toString() == '3'
                      ? Colors.red
                      : _nodeValue['${nodeIDbyName}Status'].toString() == '2'
                          ? Colors.grey
                          : Colors.green,
                ),
                const SizedBox(
                  width: 10,
                ),
                GestureDetector(
                    onTap: () async {
                      if (_nodeFields[value] != null) {
                        _endDebug();
                        var back = await Get.to(dds_deviceCharts(
                          dev_id: editingDevice['dev_idx'].toString(),
                          watchNodeId: [nodeIDbyName],
                          watchNodeName: [value],
                        ));
                        _startDebug();
                      }
                    },
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 100),
                      child: Text(
                        value,
                        maxLines: languageCode == "en" ? 2 : 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontFamily: 'APPLE MID',
                            // ignore: prefer_const_constructors
                            color: Color.fromRGBO(102, 102, 102, 1),
                            fontSize: languageCode == "en" ? 12 : 14,
                            fontWeight: FontWeight.w400),
                      ).tr(),
                    )),
                const SizedBox(
                  width: 10,
                ),
                if (_nodeFields[value] != null)
                  GestureDetector(
                      onTap: () async {
                        _endDebug();
                        var back = await Get.to(dds_deviceCharts(
                          dev_id: editingDevice['dev_idx'].toString(),
                          watchNodeId: [nodeIDbyName],
                          watchNodeName: [value],
                        ));
                        _startDebug();
                      },
                      child: Image.asset(
                        'images/showData.png',
                        width: 16,
                        height: null,
                      ))
              ],
            ),
            trailing: SizedBox(
                width: 124,
                height: 48,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Container(
                        width: 100,
                        height: 48,
                        key: ValueKey(value + _nodeValue[nodeIDbyName + 'Key']),
                        child: Focus(
                          onFocusChange: (hasFocus) async {},
                          child: con,
                        )),
                    if (nodeCanEdit)
                      const Icon(Icons.chevron_right,
                          size: 24, color: Color.fromRGBO(153, 153, 153, 1))
                  ],
                )),
          ));
        }
        _page.add(const Divider());
      });
    }
    return _page;
  }
}

TextStyle listTitle(context) {
  TextStyle titleStyle = new TextStyle(
      // 文字颜色
      color: Theme.of(context).colorScheme.secondary,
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
      fontWeight: FontWeight.bold,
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
