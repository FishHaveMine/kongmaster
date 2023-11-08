/*
 * @Author: FishHaveMine 751174479@qq.com
 * @Date: 2023-05-08 09:15:59
 * @LastEditors: FishHaveMine 751174479@qq.com
 * @LastEditTime: 2023-09-26 14:34:31
 * @FilePath: /kong_matser/lib/views/page/NFC/page/ddssettting/page/deviceConfig/parameterinfo.dart
 * @Description: 配置设备“参数信息”  主要修改节点的 swInputDefault 属性     遍历 Product_Model 内的 objectDetail 匹配节点名称获取对应的限制属性
 */
import 'dart:async';
import 'dart:convert';

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:kong/globalData.dart';
import 'package:kong/unit/confirm.dart';
import 'package:kong/views/page/NFC/page/ddssettting/page/deviceConfig/unit.dart';
import 'package:kong/views/public/inputSelect.dart';
import 'package:kong/views/public/toggleSwitch.dart';
import 'package:numberpicker/numberpicker.dart';
import 'package:provider/provider.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../inddexModel.dart';
import '../dds_deviceCharts.dart';

class parameterinfo extends StatefulWidget {
  parameterinfo(
      {super.key,
      required this.editItemIndex,
      required this.streamController,
      required this.configBase});
  var configBase;
  int editItemIndex;
  StreamController streamController;
  @override
  State<parameterinfo> createState() => _parameterinfoState();
}

class properties {
  String? optionType;
  dynamic? options;
  String? defaultValue;
  String? resolution;
  String? stepLength;
  properties(this.optionType, this.options, this.defaultValue, this.resolution,
      this.stepLength);

  properties.fromJson(Map item) {
    optionType = item['optionType'] ?? "";
    options = item['options'] ?? {};
    defaultValue = item['defaultValue'] ?? "";
    resolution = item['resolution'] ?? "";
    stepLength = item['stepLength'] ?? "";
  }
}

class _parameterinfoState extends State<parameterinfo> {
  var editingDevice; //编辑的设备对象
  Map<String, dynamic> configMap = {}; //全局配置对象内的【‘config’】
  var flowObject;
  List<dynamic> configuration = []; //参数信息配置项
  Map<String, properties> propertiesMap = {};
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();

    print('---------------- hardwareinfo initState ----------------');
    if (Product_ModelBase != null &&
        Product_ModelBase['objectDetail'] != null) {
      //初始化节点的限制
      Product_ModelBase['objectDetail'].forEach((item) => {
            propertiesMap[item['label']] =
                properties.fromJson(item['properties'])
          });
    }
    _initTable();
    _initTableValue(); //初始化修改的值
  }

  Map<String, String> _nodeID = {};
  Map<String, bool> _nodeFields = {};
  List<bool> _isExpandedList = [];
  // 初始化参数信息配置项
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
          for (var element in flowObject) {
            // if(element['type'] == "swInput") {
            //   for (var fields in element['fields']) {
            //     if(fields['name'] == "swInputType" && fields['options']['originalValue'] == 0) {
            //       _nodeFields[element['name']] = true;
            //     }
            //   }
            // }
            if (element['name'] != null)
              _nodeID[element['name']] = element['id'];

            if (element['paraConfig'] != null) {
              for (int i = 0; i < element['paraConfig'].length; i++) {
                element['paraConfig'][i]['index'] = i;
                configuration.add(element['paraConfig'][i]);
                _isExpandedList.add(false);
              }
            }
          }
        } catch (e) {
          print(e);
        }
      }
    } catch (e) {}
    setState(() {
      editingDevice;
      configuration;
      _isExpandedList;
      _nodeID;
    });
  }

  _initTableValue() {
    try {
      Map<String, dynamic> _configMap = {};
      if (context.read<GlobalData>().ddsDeviceConfigMap != null) {
        _configMap = context.read<GlobalData>().ddsDeviceConfigMap;
      } else if (editingDevice['config'] != null) {
        for (int index = 0; index < editingDevice['config'].length; index++) {
          var item = editingDevice['config'][index];
          String Key = item['nodeName'] + '|' + item['property'];
          _configMap[Key] = {'value': item['value'], 'index': index};
        }
      }
      setState(() {
        configMap = _configMap;
      });
    } catch (e) {}
  }

  List<Widget> _buildeItemNewStyle(element) {
    List<Widget> page = [];
    if (element['page'] != null) {
      List<int> pageList = [];
      element['page'].forEach((key, value) {
        pageList.add(int.parse(key));
      });
      pageList.sort();
      pageList.forEach((value) {
        page.add(ListTile(
          title: SizedBox(
            width: 345.w - 130,
            child:Text(
                    element['page'][value.toString()],
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: Color.fromRGBO(102, 102, 102, 1),
                        fontSize: 14,
                        fontWeight: FontWeight.w400),
                  ).tr(),
          ),
          trailing: _buildeItemValue(element['page'][value.toString()]),
        ));
        page.add(const Divider());
      });
    }
    return page;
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
                        title: Text(configuration[index]['label']).tr(),
                      );
                    },
                    body: Container(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      decoration: const BoxDecoration(),
                      child: Column(
                        children: _buildeItemNewStyle(configuration[index]),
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

  _checkConfigItem(node, key) {
    if (configMap[node + '|${key}'] == null ||
        configMap[node + '|${key}'].isEmpty) {
      editingDevice['config']
          .add({"nodeName": node, "property": key, "value": 0});
      configMap[node + '|${key}'] = {
        'value': 0,
        'index': editingDevice['config'].length - 1
      };
    }
  }

  //创建节点属性编辑
  //optionType种类：
  // 1、write_boolean:如on/off等
  // 2、write_uint:多态，如模式包括制冷、制热、通风等
  // 3、write_number:数值输入
  // 4、read_boolean:只读、如on/off等
  // 5、read_uint:只读多态，如模式包括制冷、制热、通风等
  // 6、read_number:只读数值
  setNodeValue(nodeID, nodeName, newValue) async {
    bool isback = await divConfirmDialog(context,
        confirmTitle: "是否下发修改",
        confirmDescription: "${nodeID}: ${nodeName} 修改至：${newValue}");
    if (isback) {
      var postData = {
        'devid': widget.editItemIndex,
        'nodeid': nodeName,
        'outofs': 1,
        'value': newValue,
      };
      await toSetDebug(postData);
    } else {}
  }

  Widget _buildeItemValue(key) {
    _checkConfigItem(key, "swInputDefault");
    int swInputDefaultIndex = configMap[key + '|swInputDefault']['index'];
    Widget con;
    String? optionType = "6";
    dynamic options = {};
    if (propertiesMap[key] != null) {
      optionType = propertiesMap[key]?.optionType;
      options = propertiesMap[key]?.options;
    }
    switch (optionType) {
      case "1":
        List<String> labelsArry = [];
        try {
          if (!options.isEmpty) {
            labelsArry = [options['0']['label'], options['1']['label']];
          }
        } catch (e) {}
        con = ToggleSwitch(
            initialLabelIndex: configMap[key + '|swInputDefault']['value'],
            onToggle: (value) {
               setNodeValue(key,tr(key),value);
              widget.streamController.sink.add('FormEditBack:2');
              configMap[key + '|swInputDefault']['value'] = value;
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
                initValue: [
                  configMap[key + '|swInputDefault']['value'].toString()
                ],
                changeCallBack: (value) => {
                  if (value != null)
                    {
                       setNodeValue(key,tr(key),value),
                      widget.streamController.sink.add('FormEditBack:2'),
                      configMap[key + '|swInputDefault']['value'] = value
                    }
                },
              ),
            ),
            const Icon(Icons.chevron_right)
          ],
        );
        break;
      case "3":
        int minValue = 0;
        int maxValue = 100;
        int _step = 1;
        try {
          if (!options.isEmpty) {
            minValue = options['minValue'] != null
                ? int.parse(options['minValue'])
                : 0;
            maxValue = options['maxValue'] != null
                ? int.parse(options['maxValue']) + 1
                : 0;
            _step = propertiesMap[key]?.stepLength != null &&
                    propertiesMap[key]?.stepLength != ""
                ? int.parse(propertiesMap[key]?.stepLength as String)
                : 1;

            if (minValue >= maxValue) {
              maxValue = minValue + _step;
            }
            if (configMap[key + '|swInputDefault']['value'].toInt() <
                minValue) {
              widget.streamController.sink.add('FormEditBack:2');
              configMap[key + '|swInputDefault']['value'] = minValue;
            }

            if (configMap[key + '|swInputDefault']['value'].toInt() >
                maxValue) {
              widget.streamController.sink.add('FormEditBack:2');
              configMap[key + '|swInputDefault']['value'] = maxValue;
            }
          }
        } catch (e) {
          print(e);
        }
        con = SizedBox(
            width: 100,
            height: 48,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Container(
                    width: 76,
                    height: 48,
                    child: Focus(
                          onFocusChange: (hasFocus) async {
                            if (!hasFocus) {
                              setNodeValue(key,tr(key),editingDevice['config'][swInputDefaultIndex]
                              ['value']);
                            }
                          },
                          child: TextFormField(
                        textAlign: TextAlign.end,
                        // readOnly: editItem['modelname'] == 'mainModelv1',
                        initialValue: configMap[key + '|swInputDefault']
                                ['value']
                            .toString(),
                        keyboardType: TextInputType.number, //设置键盘为数字
                        decoration: const InputDecoration(
                            border: InputBorder.none,
                            hintStyle:
                                TextStyle(color: Colors.black, fontSize: 12.0)),
                        validator: (v) {
                          if (v == null || v.isEmpty) {
                            return '输入不能为空';
                          }
                          if (minValue < int.parse(v) ||
                              int.parse(v) > maxValue) {
                            return '请输入${minValue}至${maxValue}范围内值';
                          }
                          return null;
                        },
                        onSaved: (value) {
                          // widget.streamController.sink.add('FormEditBack:2');
                          editingDevice['config'][swInputDefaultIndex]
                              ['value'] = int.parse(value.toString());
                          setState(() => {
                                configMap[key + '|swInputDefault']['value'] =
                                    int.parse(value.toString())
                              });
                        },
                        onChanged: (value) {
                          // widget.streamController.sink.add('FormEditBack:2');
                          editingDevice['config'][swInputDefaultIndex]
                              ['value'] = int.parse(value.toString());
                          setState(() => {
                                configMap[key + '|swInputDefault']['value'] =
                                    int.parse(value.toString())
                              });
                        })),
                // const Icon(Icons.chevron_right)
            )],
            ));
        break;
      default:
        con = Text(propertiesMap[key]!.optionType.toString()).tr();
    }
    Widget back = SizedBox(
      width: 130,
      child: con,
    );
    return back;
  }

  List<Widget> _buildeItem() {
    List<Widget> list = [];
    for (var element in configuration) {
      List<Widget> page = [];
      if (element['page'] != null) {
        List<int> pageList = [];
        element['page'].forEach((key, value) {
          pageList.add(int.parse(key));
        });
        pageList.sort();
        pageList.forEach((value) {
          page.add(ListTile(
            title: SizedBox(
              width: 345.w - 130,
              child: Text(element['page'][value.toString()]).tr(),
            ),
            trailing: _buildeItemValue(element['page'][value.toString()]),
          ));
        });
      }

      list.add(Container(
        margin: const EdgeInsets.fromLTRB(0, 0, 0, 15),
        decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: const BorderRadius.all(Radius.circular(10.0)),
            border: Border.all(
                color: Colors.transparent, width: 1, style: BorderStyle.solid)),
        child: Container(
          width: 345.w,
          alignment: Alignment.topLeft,
          padding: const EdgeInsets.all(20),
          child: Column(
            textDirection: TextDirection.ltr,
            children: [
              Row(
                  textDirection: TextDirection.ltr,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 4,
                      height: 14,
                      margin: const EdgeInsets.fromLTRB(0, 0, 15, 0),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.secondary,
                        borderRadius:
                            const BorderRadius.all(Radius.circular(5.0)),
                      ),
                    ),
                    Text(
                      element['label'],
                      style: listTitle(context),
                    ).tr()
                  ]),
              const Divider(),
              ...page
            ],
          ),
        ),
      ));
    }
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
