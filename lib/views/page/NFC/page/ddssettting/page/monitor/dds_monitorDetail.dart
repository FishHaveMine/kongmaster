/*
 * @Author: FishHaveMine 751174479@qq.com
 * @Date: 2023-05-08 09:15:59
 * @LastEditors: hanlf2 751174479@qq.com
 * @LastEditTime: 2024-11-25 11:27:11
 * @FilePath: /kong_matser/lib/views/page/NFC/page/ddssettting/page/deviceConfig/dds_monitorDetail.dart
 * @Description: 配置设备“参数信息”  主要修改节点的 swInputDefault 属性
 */
import 'dart:async';
import 'dart:convert';

import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:kong/unit/confirm.dart';
import 'package:kong/views/page/NFC/page/ddssettting/inddexModel.dart';
import 'package:kong/views/page/NFC/page/ddssettting/page/dds_deviceCharts.dart';
import 'package:kong/views/page/NFC/page/ddssettting/page/deviceConfig/unit.dart';
import 'package:kong/views/public/inputSelect.dart';
import 'package:kong/views/public/toggleSwitch.dart';

import '../deviceConfig/parameterinfo.dart';
import '../unit.dart';

// ignore: camel_case_types
class dds_monitorDetail extends StatefulWidget {
  dds_monitorDetail(
      {super.key, required this.configBase, required this.configurationkey});
  // ignore: prefer_typing_uninitialized_variables
  var configBase;
  String configurationkey;
  @override
  State<dds_monitorDetail> createState() => _dds_monitorDetailState();
}

// ignore: camel_case_types
class _dds_monitorDetailState extends State<dds_monitorDetail> {
  // ignore: prefer_typing_uninitialized_variables
  var editingDevice; //编辑的设备对象
  // ignore: prefer_typing_uninitialized_variables
  var flowObject;
  Map<String, List<dynamic>> configuration = {}; //参数信息配置项
  late Timer _timer;
  String selfConfigurationkey = '';
  String selfConfigurationkeyIndex = '';
  String devId = '';
  bool isEding = false;
  Map<String, properties> propertiesMap = {};
  @override
  void initState() {
    super.initState();
    if (kDebugMode) {
      print('---------------- hardwareinfo initState ----------------');
    }
    if (Product_ModelBase != null &&
        Product_ModelBase['objectDetail'] != null) {
      //初始化节点的限制
      Product_ModelBase['objectDetail'].forEach((item) => {
            propertiesMap[item['label']] =
                properties.fromJson(item['properties'])
          });
    }
    List<String> deviceName = widget.configurationkey.toString().split('.');
    String dis = deviceName[1] ?? "";
    String indexName = (int.parse(deviceName[0]) + 1).toString();
    setState(() {
      devId = deviceName[0];
      selfConfigurationkey = dis;
      selfConfigurationkeyIndex = indexName;
    });
    _initTable();
    _startDebug();
  }

  @override
  void dispose() {
    super.dispose();
    _endDebug();
  }

  @override
  void deactivate() {
    super.deactivate();
    _endDebug();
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

  // 初始化参数信息配置项
  Map<String, String> _nodeID = {};
  Map<String, String> _nodeValue = {};
  Map<String, bool> _nodeFields = {};
  Map<String, String> _nodedevicesIds = {};
  Map<String, String> _nodeValueBase = {};

  List<bool> _isExpandedList = [];
  _initTable() {
    if (widget.configBase['devices'] != null) {
      int deviceIndex = 0;
      for (var editingDevice in widget.configBase['devices']) {
        configuration[editingDevice['name']] = [];
        if (editingDevice['json_str'] != null) {
          try {
            if (editingDevice['json_str'].runtimeType == String) {
              flowObject = json.decode(editingDevice['json_str']);
            } else {
              flowObject = editingDevice['json_str'];
            }
            for (var element in flowObject) {
              try {
                String? optionType = propertiesMap[element['name']]?.optionType;
                _nodeFields[element['name']] = optionType == '6';
              } catch (e) {}
              if (element['type'] == "swInput") {
                for (var fields in element['fields']) {
                  if (fields['name'] == "swInputType" &&
                      fields['options']['originalValue'] == 0) {
                    _nodeFields[element['name']] = true;
                  }
                }
              }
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
                  configuration[editingDevice['name']]!
                      .add(element['monitor'][i]);

                  _isExpandedList.add(false);
                }
              } else {
                _nodeID[element['name']] = element['id'];
                _nodedevicesIds[element['id']] =
                    editingDevice['dev_idx'].toString();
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
        deviceIndex++;
      }
    }

    setState(() {
      _nodeID;
      _nodeValue;
      _nodeFields;
      configuration;
      flowObject;
    });
  }

  //定时轮询数据
  _initTableInfo() async {
    // print('------ dds_monitorDetail ------');
    if (kDebugMode) {
      print('------ dds_monitorDetail ------');
    }
    try {
      var back = await todebug();
      if (back.data != null) {
        var nodeList = json.decode(back.data);
        nodeList['data'].forEach((data) => {_updataNode(data)});
      }
    } catch (e) {
      _endDebug();
      if (kDebugMode) {
        print('_initTableInfo ${e}');
      }
    }
  }

  _updataNode(value) {
    try {
      //  "1|0|8c9f7a|1|0|0.000" ---> "device_id|app_id|node_id|node_state|node_outOfService|node_value"
      //   node_state: 1:正常；2:已经1分钟未更新；3:超时未更新 (其它值无效/异常)
      //   node_outOfService: 0:正常；1:处于强制模式 (其它值无效/异常)
      var nodeValue = value.split('|');
      var getValue = '';
      var getValueStatus = '';
      double? flexValue = double.tryParse(nodeValue[5]);
      int? node_state = int.tryParse(nodeValue[3]);
      try {
        getValue = flexValue == null ? nodeValue[5] : flexValue.toString();
        getValueStatus =
            node_state == null ? nodeValue[3] : node_state.toString();
      } catch (e) {
        getValue = '';
      }
      if (getValue == '') {
        return;
      }
      if (nodeValue[0].toString() == devId &&
          nodeValue.length == 6 &&
          _nodeValue[nodeValue[2]] != null &&
          _nodeValue[nodeValue[2]] != getValue) {
        setState(() {
          _nodeValue[nodeValue[2]] = getValue;
          _nodeValue[nodeValue[2] + 'Status'] = getValueStatus;
          _nodeValueBase[nodeValue[2]] = getValue;
          _nodeValue[nodeValue[2] + 'Key'] =
              nodeValue[2] + DateTime.now().toString();
        });
      }
    } catch (e) {}
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
        onWillPop: () async {
          return !isEding;
        },
        child: Scaffold(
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
              title: Text(
                  '${tr("device")}{selfConfigurationkeyIndex}(${selfConfigurationkey})'),
              centerTitle: true,
            ),
            body: SingleChildScrollView(
                child: Column(
              children: [
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 50),
                  itemCount: configuration[selfConfigurationkey]!.length,
                  separatorBuilder: (BuildContext context, int index) {
                    return const SizedBox(height: 15);
                  },
                  itemBuilder: (BuildContext context, int index) {
                    return Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10)),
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
                            headerBuilder:
                                (BuildContext context, bool isExpanded) {
                              return ListTile(
                                title: Text(configuration[
                                        selfConfigurationkey]![index]['label'])
                                    .tr(),
                              );
                            },
                            body: Container(
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                              decoration: const BoxDecoration(),
                              child: Column(
                                children: _buildeItemNewStyle(configuration[
                                    selfConfigurationkey]![index]),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                )
              ],
            ))));
  }

  _setNodeValue(nodeID, nodeName, newValue) async {
    isEding = true;
    bool isback = await divConfirmDialog(context,
        confirmTitle: tr("debugTip"),
        confirmDescription: "${nodeName} ${tr("debugTipTo")} ${newValue}");
    if (isback) {
      var postData = {
        'devid': _nodedevicesIds[nodeID],
        'nodeid': nodeID,
        'outofs': 0,
        'value': newValue,
      };
      await toSetDebug(postData, context);
    } else {
      try {
        String changeKey = '${nodeID}Setting';
        setState(() => {
              _nodeValue[nodeID + 'Key'] = nodeID + DateTime.now().toString(),
              _nodeValue[changeKey] = _nodeValueBase[changeKey]!
            });
      } catch (e) {}
    }
    isEding = false;
  }

  List<Widget> _buildeItemNewStyle(element) {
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
          // print('${value}不存在');
        }
        if (_nodeValue[changeKey] == '') {
          _nodeValue[changeKey] = '0';
        }
        if (_nodeValue[nodeIDbyName] == '') {
          _nodeValue[nodeIDbyName] = '0';
        }
        // print('_nodeValue[$changeKey] : ${_nodeValue[changeKey]}');
        Widget con;
        if (!nodeCanEdit) {
          /** 不开编辑组件 */
          String nodeValueInt =
              _nodeValue[nodeIDbyName].toString().split('.')[0];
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
              bool isminValue = options['minValue'] != null;
              bool ismaxValue = options['maxValue'] != null;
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
                                isEding = false;
                                double Setting = double.parse(
                                    _nodeValue[changeKey].toString());

                                double? OldValue = double.tryParse(
                                    _nodeValueBase[changeKey].toString());
                                if (Setting == OldValue) {
                                  return;
                                }
                                if (!isminValue && !ismaxValue) {
                                  _setNodeValue(nodeIDbyName, value, Setting);
                                } else if ((ismaxValue &&
                                        maxValue >= Setting) ||
                                    (isminValue && Setting >= minValue)) {
                                  _setNodeValue(nodeIDbyName, value, Setting);
                                } else {
                                  SmartDialog.showToast(tr('inputlimit',
                                      namedArgs: {
                                        "minValue": "$minValue",
                                        "maxValue": "$maxValue"
                                      }));
                                }
                              } else {
                                isEding = true;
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
                                  FilteringTextInputFormatter.allow(RegExp(
                                      r'^\d+\.?\d{0,' +
                                          _rolution.toString() +
                                          '}')),
                                  if (isminValue || ismaxValue)
                                    MinMaxTextInputFormatter(
                                        minValue, maxValue),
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
                                  print(
                                      "isminValue:$isminValue   ismaxValue:$ismaxValue");
                                  double Setting = double.parse(val.toString());
                                  if (!isminValue && !ismaxValue) {
                                    _nodeValue[changeKey] = val.toString();
                                  } else if (maxValue >= Setting &&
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
              nodeCanEdit = false;
              String nodeValueInt =
                  _nodeValue[nodeIDbyName].toString().split('.')[0];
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
                      if (_nodeFields[value] == true) {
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
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: Color.fromRGBO(102, 102, 102, 1),
                            fontSize: 14,
                            fontWeight: FontWeight.w400),
                      ).tr(),
                    )),
                // Text('(${_nodeValue[nodeIDbyName].toString()})'),
                const SizedBox(
                  width: 10,
                ),
                if (_nodeFields[value] == true)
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
                        key: ValueKey(value + _nodeValue['${nodeIDbyName}Key']),
                        child: Focus(
                          onFocusChange: (hasFocus) async {},
                          child: con,
                        )),
                    if (nodeCanEdit) const Icon(Icons.chevron_right)
                  ],
                )),
          ));
        }
        _page.add(const Divider());
      });
    }
    return _page;
  }

  List<Widget> _buildeItem() {
    List<Widget> list = [];
    String showIngDevice = selfConfigurationkey;

    configuration.forEach((configurationkey, configurationvalue) {
      if (configurationkey == showIngDevice) {
        for (var element in configurationvalue) {
          if (element['label'] != 'summary') {
            List<Widget> page = [
              ListTile(
                title: Text(tr("configTableTitle1"),
                    style: TextStyle(fontSize: 14, color: Color(0xFF666666))),
                trailing: Text(tr("configTableTitle2"),
                    style: TextStyle(fontSize: 14, color: Color(0xFF666666))),
              )
            ];
            page = [...page, ..._buildeItemNewStyle(element)];
            // if (element['page'] != null) {
            //   element['page'].forEach((key, value) {
            //     bool nodeCanEdit = false;
            //     try {
            //       var _node = nodeMap[value];
            //       nodeCanEdit = _node['type'] == 'hwInput';
            //     } catch (e) {}
            //     String nodeIDbyName = _nodeID[value.toString()] ?? "";
            //     String changeKey = '${nodeIDbyName}Setting';
            //     if (nodeIDbyName != "") {
            //       _page.add(ListTile(
            //           key: ValueKey(changeKey),
            //           title: Text(value.toString(),
            //                   style: const TextStyle(
            //                       fontSize: 14, color: Colors.black))
            //               .tr(),
            //           trailing: GestureDetector(
            //             onTap: () async {
            //               _endDebug();
            //               var back = await Get.to(dds_deviceCharts(
            //                 watchNodeId: [nodeIDbyName],
            //                 watchNodeName: [value.toString()],
            //               ));
            //               _startDebug();
            //             },
            //             child: SizedBox(
            //               width: 120,
            //               child: !nodeCanEdit
            //                   ? Row(
            //                       mainAxisAlignment: MainAxisAlignment.end,
            //                       children: [
            //                         Text(_nodeValue[nodeIDbyName]!.toString(),
            //                                 style: const TextStyle(
            //                                     fontSize: 14,
            //                                     color: Colors.black))
            //                             .tr(),
            //                         // const Icon(Icons.chevron_right)
            //                       ],
            //                     )
            //                   : Container(
            //                       width: 120,
            //                       height: 48,
            //                       key: ValueKey(
            //                           value + _nodeValue[nodeIDbyName + 'Key']),
            //                       child: Focus(
            //                         onFocusChange: (hasFocus) async {
            //                           if (!hasFocus &&
            //                               _nodeValue[changeKey] !=
            //                                   _nodeValue[nodeIDbyName]) {
            //                             bool isback = await divConfirmDialog(
            //                                 context,
            //                                 confirmTitle: tr("debugTip"),
            //                                 confirmDescription:
            //                                     "${value.toString()}: ${_nodeValue[nodeIDbyName]!.toString()} ${tr('debugTipTo')}{_nodeValue[changeKey]}");
            //                             if (isback) {
            //                               var postData = {
            //                                 'devid': element['index'],
            //                                 'nodeid': nodeIDbyName,
            //                                 'outofs': 0,
            //                                 'value': _nodeValue[changeKey],
            //                               };
            //                               await toSetDebug(postData);
            //                               setState(() {
            //                                 _nodeValue[nodeIDbyName] =
            //                                     _nodeValue[changeKey]!;
            //                               });
            //                             } else {
            //                               setState(() {
            //                                 _nodeValue[nodeIDbyName] =
            //                                     _nodeValue[nodeIDbyName]!;
            //                                 _nodeValue['${nodeIDbyName}Key'] =
            //                                     nodeIDbyName +
            //                                         DateTime.now().toString();
            //                                 _nodeValue[changeKey] =
            //                                     _nodeValue[nodeIDbyName]!;
            //                               });
            //                             }
            //                           }
            //                         },
            //                         child: TextFormField(
            //                             textAlign: TextAlign.end,
            //                             style: const TextStyle(fontSize: 14),
            //                             initialValue: _nodeValue[nodeIDbyName]!
            //                                 .toString(),
            //                             keyboardType:
            //                                 TextInputType.number, //设置键盘为数字
            //                             decoration: const InputDecoration(
            //                                 border: InputBorder.none,
            //                                 hintStyle: TextStyle(
            //                                     color: Colors.black,
            //                                     fontSize: 12.0)),
            //                             validator: (String? value) {
            //                               return null;
            //                             },
            //                             onChanged: (value) {
            //                               if (nodeIDbyName != "") {
            //                                 _nodeValue[changeKey] = value;
            //                               }
            //                             }),
            //                       )),
            //             ),
            //           )));
            //     }
            //   });
            // }
            list.add(Container(
              margin: const EdgeInsets.fromLTRB(0, 0, 0, 15),
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: const BorderRadius.all(Radius.circular(10.0)),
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
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      textDirection: TextDirection.ltr,
                      children: [
                        SizedBox(
                          width: 345.w,
                          height: 14 + 15,
                          child: Stack(children: [
                            Positioned(
                                left: 0.h,
                                top: 0.h,
                                child: Row(
                                    textDirection: TextDirection.ltr,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      Container(
                                        width: 4,
                                        height: 14,
                                        margin: const EdgeInsets.fromLTRB(
                                            0, 0, 15, 0),
                                        decoration: BoxDecoration(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .secondary,
                                          borderRadius: const BorderRadius.all(
                                              Radius.circular(5.0)),
                                        ),
                                      ),
                                      Text(
                                        element['label'],
                                        style: listTitle(context),
                                      ).tr()
                                    ])),
                          ]),
                        ),
                        const Divider(),
                        ...page
                      ],
                    ),
                  )),
            ));
          }
        }
      }
    });

    return list;
  }
}

TextStyle listTitle(context) {
  TextStyle titleStyle = TextStyle(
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
