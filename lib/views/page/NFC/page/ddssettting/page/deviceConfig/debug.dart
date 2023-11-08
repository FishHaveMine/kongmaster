/*
 * @Author: FishHaveMine 751174479@qq.com
 * @Date: 2023-05-08 09:15:59
 * @LastEditors: FishHaveMine 751174479@qq.com
 * @LastEditTime: 2023-10-25 14:21:59
 * @FilePath: /kong_matser/lib/views/page/NFC/page/ddssettting/page/deviceConfig/debugpage.dart
 * @Description: 配置设备“参数信息”  主要修改节点的 swInputDefault 属性
 */
import 'dart:async';
import 'dart:convert';

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:kong/unit/confirm.dart';
import 'package:kong/views/page/NFC/page/ddssettting/page/deviceConfig/unit.dart';

import '../../inddexModel.dart';
import '../dds_deviceCharts.dart';
import '../svgPrint/svgDemo.dart';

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

  @override
  void initState() {
    super.initState();
    print('---------------- hardwareinfo initState ----------------');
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

  // 初始化参数信息配置项
  Map<String, String> _nodeID = {};
  Map<String, bool> _nodeFields = {};
  Map<String, String> _nodeValue = {};
  _initTable() {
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
  }

  //定时轮询数据
  _initTableInfo() async {
    try {
      var back = await todebug();
      if (back.data != null) {
        var nodeList = json.decode(back.data);
        nodeList['data'].forEach((data) => {_updataNode(data)});
      }
    } catch (e) {
      print('_initTableInfo ${e}');
    }
  }

  _updataNode(value) {
    var nodeValue = value.split('|');
    if (nodeValue.length == 6 &&
        _nodeValue[nodeValue[2]] != null &&
        _nodeValue[nodeValue[2]] != nodeValue[5]) {
      setState(() {
        _nodeValue[nodeValue[2]] = nodeValue[5];
        _nodeValue[nodeValue[2] + 'Key'] =
            nodeValue[2] + DateTime.now().toString();
      });
    }
  }

  _endDebug() {
    if (_timer != null && _timer!.isActive) {
      _timer.cancel();
    }
  }

  _startDebug() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _initTableInfo();
    });
  }

  @override
  Widget build(BuildContext context) {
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
                          Text(configuration[index]['label']).tr(),
                          SizedBox(
                            width: 15,
                          ),
                          GestureDetector(
                              onTap: () async {
                                _endDebug();
                                var back = await Get.to(() => svgPrint(
                                      editingDevice: editingDevice,
                                    ));
                                _startDebug();
                              },
                              child: Image.asset(
                                'images/icon/showData.png',
                                width: 18,
                              ))
                        ],
                      ));
                    },
                    body: Container(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      decoration: const BoxDecoration(),
                      child: Column(
                        children: _buildeItem(configuration[index]),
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

  List<Widget> _buildeItem(element) {
    List<Widget> _page = [];
    if (element['page'] != null) {
      element['page'].forEach((key, value) {
        String nodeIDbyName = _nodeID[value.toString()] ?? "";
        String changeKey = '${nodeIDbyName}Setting';
        bool nodeCanEdit = false;
        try {
          var _node = nodeMap[value.toString()];
          nodeCanEdit = _node['type'] != 'hwInput';
        } catch (e) {
          print('${value}不存在');
        }
        if (nodeIDbyName != "") {
          _page.add(ListTile(
            title: Row(
              children: [
                ConstrainedBox(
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
                ),
                const SizedBox(
                  width: 10,
                ),
                if (_nodeFields[value] != null)
                  GestureDetector(
                      onTap: () async {
                        _endDebug();
                        var back = await Get.to(dds_deviceCharts(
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
                width: 100,
                height: 48,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Container(
                        width: 76,
                        height: 48,
                        key: ValueKey(value + _nodeValue[nodeIDbyName + 'Key']),
                        child: Focus(
                          onFocusChange: (hasFocus) async {
                            if (!hasFocus &&
                                _nodeValue[changeKey] !=
                                    _nodeValue[nodeIDbyName]) {
                              bool isback = await divConfirmDialog(context,
                                  confirmTitle: "是否下发修改",
                                  confirmDescription:
                                      "${value.toString()}: ${_nodeValue[nodeIDbyName]!.toString()} 修改至：${_nodeValue[changeKey]}");
                              if (isback) {
                                var postData = {
                                  'devid': widget.editItemIndex,
                                  'nodeid': nodeIDbyName,
                                  'outofs': 1,
                                  'value': _nodeValue[changeKey],
                                };
                                await toSetDebug(postData);
                                setState(() {
                                  _nodeValue[nodeIDbyName] =
                                      _nodeValue[changeKey]!;
                                });
                              } else {
                                setState(() {
                                  _nodeValue[nodeIDbyName] =
                                      _nodeValue[nodeIDbyName]!;
                                  _nodeValue['${nodeIDbyName}Key'] =
                                      nodeIDbyName + DateTime.now().toString();
                                  _nodeValue[changeKey] =
                                      _nodeValue[nodeIDbyName]!;
                                });
                              }
                            }
                          },
                          child: TextFormField(
                              textAlign: TextAlign.end,
                              enabled: nodeCanEdit,
                              initialValue:
                                  _nodeValue[nodeIDbyName]!.toString(),
                              keyboardType: TextInputType.number, //设置键盘为数字
                              decoration: const InputDecoration(
                                  border: InputBorder.none,
                                  hintStyle: TextStyle(
                                      color: Colors.black, fontSize: 12.0)),
                              validator: (String? value) {
                                return null;
                              },
                              onChanged: (value) {
                                if (nodeIDbyName != "") {
                                  _nodeValue[changeKey] = value;
                                }
                              }),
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
