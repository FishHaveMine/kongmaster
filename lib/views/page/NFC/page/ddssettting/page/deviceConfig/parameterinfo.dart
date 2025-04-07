/*
 * @Author: FishHaveMine 751174479@qq.com
 * @Date: 2023-05-08 09:15:59
 * @LastEditors: hanlf2 751174479@qq.com
 * @LastEditTime: 2024-11-25 11:24:59
 * @FilePath: /kong_matser/lib/views/page/NFC/page/ddssettting/page/deviceConfig/parameterinfo.dart
 * @Description: 配置设备“参数信息”  主要修改节点的 swInputDefault 属性     遍历 Product_Model 内的 objectDetail 匹配节点名称获取对应的限制属性
 */
import 'dart:async';
import 'dart:convert';

import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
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
import '../unit.dart';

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
  late Timer _timer;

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

  //定时轮询数据
  _initTableInfo() async {
    //  print('------ parameterinfo ------');
    try {
      var back = await todebug();
      if (back.data != null) {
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
    }
  }

  _updataNode(value) {
    try {
      var nodeValue = value.split('|');
      var getValue = '';
      double? flexvalue = double.tryParse(nodeValue[5]);
      try {
        getValue = flexvalue == null ? nodeValue[5] : flexvalue.toString();
      } catch (e) {
        getValue = '';
      }
      if (getValue == '') {
        return;
      }
      String? name = _nodeID[nodeValue[2]];
      // print(configMap[nodeValue[2] + '|swInputDefault']['value']);

      if (nodeValue.length == 6 &&
          editingDevice['dev_idx'].toString() == nodeValue[0].toString() &&
          configMap['${name!}|swInputDefault'] != null &&
          configMap['${name!}|swInputDefault']['value'] != null &&
          configMap['$name|swInputDefault']['value'] != getValue) {
        setState(() {
          configMap['$name|swInputDefault']['value'] = getValue;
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
            if (element['name'] != null) {
              _nodeID[element['name']] = element['id'];
              _nodeID[element['id']] = element['name'];
            }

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
      print(editingDevice["json_str"].runtimeType);
      if (editingDevice['config'] != null) {
        for (int index = 0; index < editingDevice['config'].length; index++) {
          var item = editingDevice['config'][index];
          String Key = item['nodeName'] + '|${item['property']}';
          _configMap[Key] = {'value': item['value'], 'index': index};
          if (item['property'] == 'swInputDefault') {
            _configMap['${Key}base'] = {'value': item['value'], 'index': index};
          }
        }
      }
      setState(() {
        configMap = _configMap;
      });
    } catch (e) {
      print(e);
    }
  }

  List<Widget> _buildeItemNewStyle(element, languageCode) {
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
            child: Text(
              element['page'][value.toString()],
              maxLines: languageCode == "en" ? 2 : 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  fontFamily: 'APPLE MID',
                  color: Color.fromRGBO(102, 102, 102, 1),
                  fontSize: languageCode == "en" ? 12 : 14,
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
                        title: Text(
                          configuration[index]['label'],
                          style: TextStyle(
                            fontFamily: 'APPLE MID',
                          ),
                        ).tr(),
                      );
                    },
                    body: Container(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      decoration: const BoxDecoration(),
                      child: Column(
                        children: _buildeItemNewStyle(
                            configuration[index], languageCode),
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

  int _checkConfigItem(node, key) {
    int index = editingDevice['config'].indexWhere(
        (item) => item['nodeName'] == node && item['property'] == key);

    if (index == -1) {
      var val;
      final raTPidIGain = editingDevice['json_str'].firstWhere(
        (item) => item['name'] == node,
        orElse: () => null,
      );

      if (raTPidIGain != null) {
        final swInputDefaultField = raTPidIGain['fields'].firstWhere(
          (field) => field['name'] == key,
          orElse: () => null,
        );

        if (swInputDefaultField != null) {
          val = swInputDefaultField['options']['originalValue'];
          print('$node 的 $key originalValue 值: $val');
        } else {
          print('未找到 swInputDefault 字段');
        }
      } else {
        print('未找到 $node');
      }
      editingDevice['config']
          .add({"nodeName": node, "property": key, "value": 0});
      configMap[node + '|$key'] = {
        'value': val ?? 0,
        'index': editingDevice['config'].length - 1
      };
      setState(() {
        configMap[node + '|$key'] = {
          'value': val ?? 0,
          'index': editingDevice['config'].length - 1
        };
      });
      int index = editingDevice['config'].indexWhere(
          (item) => item['nodeName'] == node && item['property'] == key);

      return index;
    } else {
      // if(configMap[node + '|$key'] == null)configMap[node + '|$key'] = {'value': 0, 'index': index};
      return index;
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
        confirmTitle: tr("debugTip"),
        confirmDescription: "$nodeName ${tr("debugTipTo")} $newValue");
    if (isback) {
      var postData = {
        'devid': widget.editItemIndex,
        'nodeid': _nodeID[nodeID],
        'outofs': 0,
        'value': newValue,
      };
      print(postData);
      await toSetDebug(postData, context);
      setState(() {
        configMap[nodeID + '|swInputDefault']['value'] = newValue;
      });
    } else {}
    return isback;
  }

  Widget _buildeItemValue(key) {
    int swInputDefaultIndex = _checkConfigItem(key, "swInputDefault");
    print(swInputDefaultIndex);
    print(configMap[key + '|swInputDefault']);
    Widget con;
    String? optionType = "3";
    dynamic options = {};
    if (propertiesMap[key] != null) {
      optionType = propertiesMap[key]?.optionType;
      options = propertiesMap[key]?.options;
    }

    // print('object $key  optionType:$optionType  options:$options');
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
              setNodeValue(key, tr(key), value).then((val) => {
                    if (!val)
                      {
                        setState(() {
                          configMap[key + '|swInputDefault']['value'] =
                              editingDevice['config'][editingDevice['config']
                                      .indexWhere((item) =>
                                          item['nodeName'] == key &&
                                          item['property'] == 'swInputDefault')]
                                  ['value'];
                        })
                      }
                    else
                      {
                        setState(() {
                          editingDevice['config'][editingDevice['config']
                                  .indexWhere((item) =>
                                      item['nodeName'] == key &&
                                      item['property'] == 'swInputDefault')]
                              ['value'] = value;
                        })
                      },
                  });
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
                      setNodeValue(key, tr(key), value).then((val) => {
                            if (!val)
                              {
                                setState(() {
                                  configMap[key + '|swInputDefault']['value'] =
                                      editingDevice['config'][editingDevice[
                                              'config']
                                          .indexWhere((item) =>
                                              item['nodeName'] == key &&
                                              item['property'] ==
                                                  'swInputDefault')]['value'];
                                })
                              }
                            else
                              {
                                setState(() {
                                  editingDevice['config'][
                                          editingDevice['config'].indexWhere(
                                              (item) =>
                                                  item['nodeName'] == key &&
                                                  item['property'] ==
                                                      'swInputDefault')]
                                      ['value'] = value;
                                })
                              },
                          }),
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
        double minValue = -10;
        double maxValue = 100;
        bool isminValue = options['minValue'] != null;
        bool ismaxValue = options['maxValue'] != null;
        int _step = 1;
        int _rolution = 1;
        try {
          if (!options.isEmpty) {
            minValue = options['minValue'] != null
                ? double.parse(options['minValue']) == 0
                    ? -1
                    : double.parse(options['minValue'])
                : -10;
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
            if (double.tryParse(
                    configMap[key + '|swInputDefault']['value'].toString())! <
                minValue) {
              widget.streamController.sink.add('FormEditBack:2');
              configMap[key + '|swInputDefault']['value'] = minValue;
            }

            if (double.tryParse(
                    configMap[key + '|swInputDefault']['value'].toString())! >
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
                SizedBox(
                  width: 76,
                  height: 48,
                  child: Focus(
                      onFocusChange: (hasFocus) async {
                        if (!hasFocus) {
                          int index = editingDevice['config'].indexWhere(
                              (item) =>
                                  item['nodeName'] == key &&
                                  item['property'] == 'swInputDefault');
                          double Setting = double.parse(
                              configMap[key + '|swInputDefault']['value']
                                  .toString());
                          print("$key ${editingDevice['config'][index]}");
                          if (!isminValue && !ismaxValue) {
                            setNodeValue(key, tr(key), Setting).then((val) => {
                                  print(
                                      "val: $val ${editingDevice['config'][index]}"),
                                  if (!val)
                                    {
                                      setState(() {
                                        configMap[key + '|swInputDefault']
                                                ['value'] =
                                            editingDevice['config'][index]
                                                ['value'];
                                      })
                                    }
                                  else
                                    {
                                      setState(() {
                                        editingDevice['config'][index]
                                            ['value'] = Setting;
                                      })
                                    },
                                  print(
                                      "val: $val ${editingDevice['config'][index]}"),
                                });
                          } else if (maxValue >= Setting &&
                              Setting >= minValue) {
                            setNodeValue(key, tr(key), Setting).then((val) => {
                                  print(
                                      "val: $val ${editingDevice['config'][index]}"),
                                  if (!val)
                                    {
                                      setState(() {
                                        configMap[key + '|swInputDefault']
                                                ['value'] =
                                            editingDevice['config'][index]
                                                ['value'];
                                      })
                                    }
                                  else
                                    {
                                      setState(() {
                                        editingDevice['config'][index]
                                            ['value'] = Setting;
                                      })
                                    },
                                  print(
                                      "val: $val ${editingDevice['config'][index]}"),
                                });
                            ;
                          } else {
                            SmartDialog.showToast(tr('inputlimit', namedArgs: {
                              "minValue": "$minValue",
                              "maxValue": "$maxValue",
                            }));
                          }
                        }
                      },
                      child: TextFormField(
                          textInputAction: TextInputAction.done, // 设置“完成”按钮
                          textAlign: TextAlign.end,
                          // readOnly: editItem['modelname'] == 'mainModelv1',
                          key: ValueKey(
                              'key_${configMap[key + '|swInputDefault']['value']}'),
                          initialValue: configMap[key + '|swInputDefault']
                                  ['value']
                              .toString(),
                          keyboardType: const TextInputType.numberWithOptions(
                              signed: true, decimal: true), //设置键盘为数字
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(RegExp(
                                // ignore: prefer_interpolation_to_compose_strings
                                r'^\d+\.?\d{0,' + _rolution.toString() + '}')),
                            if (isminValue && ismaxValue)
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
                          onSaved: (value) {
                            double Setting = double.parse(value.toString());
                            if ((!isminValue && !ismaxValue) ||
                                (ismaxValue && maxValue >= Setting) ||
                                (isminValue && Setting >= minValue)) {
                              configMap[key + '|swInputDefault']['value'] =
                                  double.parse(value.toString());
                            }
                          },
                          onChanged: (value) {
                            double Setting = double.parse(value.toString());
                            if ((!isminValue && !ismaxValue) ||
                                (ismaxValue && maxValue >= Setting) ||
                                (isminValue && Setting >= minValue)) {
                              configMap[key + '|swInputDefault']['value'] =
                                  double.parse(value.toString());
                              // editingDevice['config'][swInputDefaultIndex]
                              //     ['value'] = double.parse(value.toString());
                              print(configMap[key + '|swInputDefault']);
                            }
                          })),
                  // const Icon(Icons.chevron_right)
                ),
                const Icon(Icons.chevron_right,
                    size: 24, color: Color.fromRGBO(153, 153, 153, 1))
              ],
            ));
        break;
      default:
        String? nodeValueInt = propertiesMap[key] != null
            ? propertiesMap[key]!.optionType.toString().split('.')[0]
            : null;
        con = Text(
          nodeValueInt == null
              ? "${configMap[key + '|swInputDefault']['value'] ?? "--"}"
              : options[nodeValueInt] != null
                  ? options[nodeValueInt]['label']
                  : propertiesMap[key]!.optionType.toString(),
          textAlign: TextAlign.right,
        ).tr();
    }
    Widget back = SizedBox(
      width: 130,
      key: ValueKey(
          key + configMap[key + '|swInputDefault']['value'].toString()),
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
