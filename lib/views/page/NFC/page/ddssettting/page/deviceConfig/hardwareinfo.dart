/*
 * @Author: FishHaveMine 751174479@qq.com
 * @Date: 2023-05-05 16:15:18
 * @LastEditors: hanlf2 751174479@qq.com
 * @LastEditTime: 2024-11-25 11:21:40
 * @FilePath: /kong_matser/lib/views/page/NFC/page/ddssettting/page/deviceConfig/hardwareinfo.dart
 * @Description: 按配置信息 生成”硬件信息“ 配置页面 主要修改节点的 hwExpander / hwChannelIndex 属性
 */
import 'dart:async';
import 'dart:convert';

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:kong/globalData.dart';
import 'package:kong/views/public/inputSelect.dart';
import 'package:provider/provider.dart';

import '../../../../index.dart';
import '../../inddexModel.dart';
import 'unit.dart';

GlobalKey<_hardwareinfoState> globalKey = GlobalKey();

class hardwareinfo extends StatefulWidget {
  hardwareinfo(
      {super.key,
      required this.editItemIndex,
      required this.streamController,
      required this.configBase});
  var configBase;
  StreamController streamController;
  int editItemIndex;

  @override
  State<hardwareinfo> createState() => _hardwareinfoState();
}

class _hardwareinfoState extends State<hardwareinfo> {
  late StreamSubscription streamSubscription;
  // ignore: prefer_typing_uninitialized_variables
  var editingDevice; //编辑的设备对象
  // ignore: prefer_typing_uninitialized_variables
  var flowObject;
  final _formKey = GlobalKey<FormState>();
  Map<String, dynamic> configMap = {}; //全局配置对象内的【‘config’】
  List<dynamic> configuration = []; //硬件信息配置项
  List<int> activeItem = [];
  List<int> errorItem = [];
  Map<int, List<dynamic>> _hwExpanderChooseMap = {};
  List<String> _nodeList = []; //点位名称列表
  List<Map<String, dynamic>> unitOp = [];
  //先按照 tag 将可选择的 模块分类
  Map<String, List<String>> _tagMap = {};
  List<int> addressList = [];
  Map<String, dynamic> _modelMap = {};
  // 初始化判断是否自定义模块,添加 下属模块是否可选择操作状态 isDisabelModel 初始值
  Map<String, bool> isDisabelModel = {};
  List<bool> _isExpandedList = [];
  //初始化下拉选择项数组
  List<Map<String, dynamic>> allModel = [
    {"text": "自定义", "label": "自定义", "value": -1}
  ];
  List<Map<String, dynamic>> _configModel = []; //已经添加的模块
  Map<String, List<dynamic>> allChannel = {}; //模块包含的通道
  List<String> needValue = ["bacnetObjectUnits"];
  Map<String, dynamic> pageKeyMap = {};
  Map<String, String> modelyRefresh = {};

  final List<String> _editingKey = [
    'hwInputConvertLowLimit',
    'hwInputConvertHightLimit',
    'hwOutputConvertLowLimit',
    'hwOutputConvertHightLimit',
  ];
  List<String> needRemove = [
    'hwOutputMode',
    'hwInputMode',
    'bacnetObjectUnits'
  ];
  clearSetting(pageKey) {
    print('clearSetting: $pageKey');
    try {
      for (var element in [..._editingKey, ...needRemove]) {
        try {
          if (configMap['$pageKey|$element'] != null) {
                int removeTypeIndex = editingDevice['config'].indexWhere(
                              (item) =>
                                  item['nodeName'] == pageKey &&
                                  item['property'] == element);
            editingDevice['config'].removeAt(removeTypeIndex);
            configMap.remove('$pageKey|$pageKey');
          }
        } catch (e) {}
      }
      setState(() {
        configMap;
        editingDevice;
      });
    } catch (e) {
      print('清空 失败 $e');
    }
  }

  _allExpanded() {
    for (var i = 0; i < _isExpandedList.length; i++) {
      _isExpandedList[i] = activeItem.length != configuration.length;
    }
    setState(() {
      _isExpandedList;
      if (activeItem.length != configuration.length) {
        activeItem = [];
        for (int i = 0; i < configuration.length; i++) {
          if (!activeItem.contains(configuration[i]['index'])) {
            activeItem.add(configuration[i]['index']);
          }
        }
      } else {
        activeItem = [];
      }
    });
  }

  setErrorItem(index) {
    errorItem.add(index);
  }

  _init() async {
    _initModel();
    await _initSelectOp();
    _initTable();
    _initTableValue();
  }

  @override
  void initState() {
    super.initState();
    print('```` initState `````');
    _init();
    streamSubscription = widget.streamController.stream.listen((value) {
      var command = value.toString().split(':');
      switch (command[0]) {
        case 'checkForm':
          bool pass = isPassSetting();
          break;
        default:
      }
    });
  }

  refreshForm() {
    configMap = {}; //全局配置对象内的【‘config’】
    configuration = []; //硬件信息配置项
    activeItem = [];
    errorItem = [];
    _hwExpanderChooseMap = {};
    _nodeList = []; //点位名称列表
    unitOp = [];
    //先按照 tag 将可选择的 模块分类
    _tagMap = {};
    addressList = [];
    _modelMap = {};
    // 初始化判断是否自定义模块,添加 下属模块是否可选择操作状态 isDisabelModel 初始值
    isDisabelModel = {};
    _isExpandedList = [];
    //初始化下拉选择项数组
    allModel = [
      {"text": "自定义", "label": "自定义", "value": -1}
    ];
    _configModel = []; //已经添加的模块
    allChannel = {}; //模块包含的通道
    needValue = ["bacnetObjectUnits"];
    pageKeyMap = {};
    modelyRefresh = {};

    _initModel();
    _initSelectOp();
    _initTable();
    _initTableValue();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _hwExpanderChooseMap = {};
  }

  @override
  void dispose() {
    super.dispose();
    streamSubscription.cancel();
  }

  _initModel() {
    for (var element in widget.configBase['productAddList']) {
      String nodeName = element['description'] ?? element['modelLabel'];
      _modelMap[element['modelLabel']] = {
        "text": nodeName,
        "label": nodeName,
        "value": element['address'],
        "property": element['property']
      };

      _modelMap[element['address'].toString()] = {
        "text": nodeName,
        "label": nodeName,
        "value": element['address'],
        "property": element['property']
      };
      addressList.add(int.parse(element['address'].toString()));
      element['tag'].forEach((name) => {
            if (_tagMap[name] == null)
              {
                _tagMap[name] = [nodeName]
              }
            else
              {_tagMap[name]!.add(nodeName)}
          });
    }
  }

  //生成模块，按照 item['tag'] 去匹配可以选择的 widget.configBase['productAddList']内容，然后按照 item['function'] 去匹配通道
  List<Map<String, dynamic>> _getTheModelOp(item) {
    var back = [...allModel];
    try {
      List<String> canSelectModel = [];
      item['tag'].forEach((tagName) => {
            if (_tagMap[tagName] != null)
              {
                canSelectModel = [..._tagMap[tagName]!]
              }
          });
      Set<String> set = Set<String>.from(canSelectModel);
      List<String> selectModel = List<String>.from(set);
      selectModel.forEach((element) {
        back.add(_modelMap[element]);
      });
    } catch (e) {
      print("_getTheModelOp error $e");
    }
    return back;
  }

  _handelModelChange(item, value) {
    if (value != null) {
      if (value == '-1' || value.isEmpty) {
        // // 自定义
        setState(() {
          isDisabelModel[item['label']] = false;
        });
        return;
      } else {
        item['page'].forEach((key, pageKey) {
          int hwExpanderIndex = editingDevice['config'].indexWhere(
                              (item) =>
                                  item['nodeName'] == pageKey &&
                                  item['property'] == 'hwExpander');
          int hwChannelIndexIndex =editingDevice['config'].indexWhere(
                              (item) =>
                                  item['nodeName'] == pageKey &&
                                  item['property'] == 'hwChannelIndex');

          setState(() => {
                editingDevice['config'][editingDevice['config'].indexWhere(
                              (item) =>
                                  item['nodeName'] == pageKey &&
                                  item['property'] == 'hwExpander')]['value'] =
                    int.parse(value),
                configMap['$pageKey|hwExpander']['value'] = int.parse(value),
                isDisabelModel[item['label']] = false,
                pageKeyMap[pageKey] = DateTime.now().toString() //刷新组件
              });

          try {
            String targetChannel = item['function'][key];
            if (_modelMap[value.toString()]['property'] != null) {
              _modelMap[value.toString()]['property']
                  .forEach((key, modelMapitem) => {
                        modelMapitem['support'].forEach((support) => {
                              if (support['function'].indexOf(targetChannel) !=
                                  -1)
                                {
                                  editingDevice['config'][hwChannelIndexIndex]
                                      ['value'] = int.parse(key),
                                  configMap['$pageKey|hwChannelIndex']
                                      ['value'] = int.parse(key),
                                  isDisabelModel[item['label']] = false,
                                  pageKeyMap[pageKey] =
                                      DateTime.now().toString() //刷新组件
                                }
                            })
                      });
            }
            if (configMap['$pageKey|hwChannelIndex']['value'] == -1) {
              clearSetting(pageKey);
            }
            setState(() => {
                  editingDevice,
                  configMap,
                  isDisabelModel[item['label']] = false,
                  pageKeyMap[pageKey] = DateTime.now().toString() //刷新组件
                });
          } catch (e) {
            print(e);
          }
        });
      }
    }
  }

  bool _isSelectDisabel(pageKey) {
    bool isDisabel = isDisabelModel[pageKey] ?? false;
    return isDisabel;
  }

  // 初始化硬件信息配置项
  _initTable() {
    try {
      editingDevice = widget.configBase['devices'][widget.editItemIndex];
      if (editingDevice['json_str'] != null &&
          editingDevice['json_str'] != "") {
        try {
          flowObject = editingDevice['json_str'];
          for (var flowObjectItem in flowObject) {
            if (flowObjectItem['configuration'] != null) {
              for (int i = 0; i < flowObjectItem['configuration'].length; i++) {
                flowObjectItem['configuration'][i]['index'] = i;
                _isExpandedList.add(false);
              }
              setState(() {
                _isExpandedList;
                configuration = flowObjectItem['configuration'];
              });
              break;
            }
          }
        } catch (e) {
          print(e);
        }
      }
    } catch (e) {
      print(e);
    }
  }

  // 初始化已经配置的硬件信息 editingDevice['config'] 内
  // {
  //  "nodeName": "SF_Run",
  //  "property": "hwExpander",
  //  "value": 10
  //} ,
  //  hwExpander 模块 / hwChannelIndex 通道

  bool afterInitTableValue = false;
  _initTableValue() {
    try {
      if (editingDevice['config'] != null) {
        print(editingDevice['config']);
        for (int index = 0; index < editingDevice['config'].length; index++) {
          var item = editingDevice['config'][index];
          if (!_nodeList.contains(item['nodeName'])) {
            _nodeList.add(item['nodeName']);
          }
          String Key = '${item['nodeName']}|${item['property']}';
          configMap[Key] = {'value': item['value'], 'index': index};
        }
        print(configMap);
        afterInitTableValue = true;
        setState(() {
          _nodeList;
          configMap;
          afterInitTableValue;
        });
        _getConfigSelect();
      }
    } catch (e) {}
  }

  _initSelectOp() async {
    /**
     * 遍历内存配置对象“widget.configBase” 获取已经添加的模块，生成下拉选项
     */
    try {
      var productAddList =
          json.decode(json.encode(widget.configBase['productAddList']));
      if (productAddList != null) {
        for (var modelItem in productAddList) {
          String nodeName = modelItem['description'] ?? modelItem['modelLabel'];

          _configModel.add({
            "text": nodeName,
            "label": nodeName,
            "value": modelItem['address']
          });
          String channelKey = modelItem['address'].toString();
          String channelType = '';
          if (modelItem['property'] != null && !modelItem['property'].isEmpty) {
            modelItem['property'].forEach((key, value) =>
                {_addChannelOp(modelItem['address'], key, value)});
          }
        }
      }
    } catch (e) {
      print('_initSelectOp Errpr $e');
    }
  }

  _addChannelOp(address, _addChannelOpkey, value) async {
    // address 对应模块的地址、 value 支持的channel列表
    if (value['support'] == null) {
      return false;
    }
    for (var value in value['support']) {
      if (value['property'] != null && value['channelType'] == null) {
        value['channelType'] = value['property'];
      }
      String channel = '';
      if (value['channelType'] != null && !value['channelType'].isEmpty) {
        value['channelType'].forEach((i) => {channel = '${channel}_$i'});
        String key = address.toString() + channel;
        // print('_addChannelOp $key');
        if (allChannel[key] == null || allChannel[key]!.isEmpty) {
          allChannel[key] = [];
        }
        allChannel[key]!.add({
          "text": value['label'],
          "label": value['label'],
          "value": _addChannelOpkey,
          "baseobject": value,
          'disabled': null
        });
      }
    }
    // print(allChannel);
  }

  _getConfigSelect() {
    try {
      allChannel.forEach((key, value) {
        for (var element in value) {
          element['disabled'] = null;
        }
      });
      _hwExpanderChooseMap = {};
      for (var key in _nodeList) {
        try {
          // _checkConfigItem(key, 'hwExpander');
          // _checkConfigItem(key, 'hwChannelIndex');
          if (configMap['$key|hwExpander'] != null) {
            int hwExpanderIndex = editingDevice['config'].indexWhere(
                              (item) =>
                                  item['nodeName'] == key &&
                                  item['property'] == 'hwExpander');
            int hwChannelIndexValue = configMap['$key|hwChannelIndex']['value'];
            if (_hwExpanderChooseMap[hwExpanderIndex] == null) {
              _hwExpanderChooseMap[hwExpanderIndex] = [];
            }
            _hwExpanderChooseMap[hwExpanderIndex]!
                .add(hwChannelIndexValue.toString());
          }
        } catch (e) {}
      }
    } catch (e) {}
  }

  _getChannelOp(key, mapping) {
    _checkConfigItem(key, 'hwExpander');
    _checkConfigItem(key, 'hwChannelIndex');
    List<Map<String, dynamic>> itemChannel = [];
    try {
      int hwExpanderIndex = editingDevice['config'].indexWhere(
                              (item) =>
                                  item['nodeName'] == key &&
                                  item['property'] == 'hwExpander');
      int hwChannelIndexValue = configMap['$key|hwChannelIndex']['value'] ?? -1;

      // ignore: prefer_typing_uninitialized_variables
      var addresss;

      List<String> itemChannelONLY = [];
      if (nodeMap[key] != null) {
        var node = nodeMap[key];
        addresss = configMap['$key|hwExpander']['value'];
        String nodeType = node['type'] == 'hwOutput' ? 'output' : 'input';
        String nodeOpType =
            node['type'] == 'hwOutput' ? 'hwOutputMode' : 'hwInputMode';
        if (mapping.length == 0) {
          var nodeOpTypeValue = node['_editingList']
              .where((fieldsItem) => fieldsItem['name'] == nodeOpType)
              .toList();
          ;

          if (nodeOpTypeValue[0] != null && mapping.length == 0) {
            String key =
                '${addresss}_${nodeType}_${nodeOpTypeValue[0]['options']['originalValue']}';
            if (allChannel[key] != null) {
              for (var element in allChannel[key]!) {
                if (element['value'] == hwChannelIndexValue.toString()) {
                  element['disabled'] = true;
                }
                if (_hwExpanderChooseMap[hwExpanderIndex] != null &&
                    _hwExpanderChooseMap[hwExpanderIndex]!
                        .contains(element['value'])) {
                  element['disabled'] = true;
                }
                if (!itemChannelONLY.contains(element['value'].toString())) {
                  itemChannel.add(element);
                  itemChannelONLY.add(element['value'].toString());
                }
              }
            }
          }
        } else {
          for (var mappingElement in mapping) {
            String key = '${addresss}_${nodeType}_$mappingElement';
            if (allChannel[key] != null) {
              for (var element in allChannel[key]!) {
                bool isAdd = true;
                if (_hwExpanderChooseMap[hwExpanderIndex] != null &&
                    _hwExpanderChooseMap[hwExpanderIndex]!
                        .contains(element['value'])) {
                  element['disabled'] = true;
                }
                if (!itemChannelONLY.contains(element['value'].toString())) {
                  itemChannel.add(element);
                  itemChannelONLY.add(element['value'].toString());
                }
              }
            }
          }
        }
      }
      // print('itemChannel : ${itemChannel}');
      return itemChannel;
    } catch (e) {
      print(e);
      return itemChannel;
    }
  }

  getUnitOp(node) {
    if (unitOp.isNotEmpty) {
      return unitOp;
    }
    List<dynamic> _datas = nodeMap[node]['fields']
        .where((_fieldsItem) => _fieldsItem['name'] == 'bacnetObjectUnits')
        .toList();

    if (_datas[0]['options']['options'] != null) {
      for (var options in _datas[0]['options']['options']) {
        String opKey = options.keys.toList()[0];
        String opValue = options.values.toList()[0];
        unitOp.add(
          {'text': opValue, 'label': opValue, 'value': opKey.toString()},
        );
      }
    }
    return unitOp;
  }

  _checkConfigItem(node, key) {
    int val = 0;
    if (_editingKey.contains(key) || needValue.contains(key)) {
      print(
          "_checkConfigItem :  $node  $key  ------------------------- >>>>>>>>>>>>  ${configMap['$node|$key']}");
      if (configMap['$node|$key'] != null) {
        return;
      }
      List<dynamic> _datas = nodeMap[node]['fields']
          .where((_fieldsItem) => _fieldsItem['name'] == key)
          .toList();
      try {
        if (_datas.isNotEmpty &&
            _datas[0]['options']['originalValue'] != null) {
          val = _datas[0]['options']['originalValue'];
        }
      } catch (e) {}
    }
    if (key == 'hwInputConvert' || key == 'hwOutputConvert') {
      val = 1;
    }

    if (configMap['$node|$key'] == null) {
      editingDevice['config']
          .add({"nodeName": node, "property": key, "value": val});
      configMap['$node|$key'] = {
        'value': val,
        'index': editingDevice['config'].length - 1
      };
    }

    // print(
    //     "_checkConfigItem :  $node  $key     <<<<<<<<<<<<<<<<< -------------------------");
  }

  //创建配置
  _buildTableRow(item) {
    const inputNeeedExpansion = ['2', '3', '4', '10'];
    const outputNeeedExpansion = ['2', '3', '4', '5'];
    List<TableRow> config = [];
    if (item['page'] != null) {
      List<int> pageList = []; //排序显示
      item['page'].forEach((key, value) {
        pageList.add(int.parse(key));
      });
      pageList.sort();
      pageList.forEach((element) {
        List<dynamic> mapping = item['mapping'] != null &&
                item['mapping'][element.toString()] != null
            ? item['mapping'][element.toString()]
            : [];
        var key = element.toString();
        var pageKey = item['page'][key];
        pageKeyMap[pageKey] = DateTime.now().toString();
        bool isRequried = item['required'].indexOf(key) != -1; //是否必填
        /**
         * 添加判断  如果config内没有对应的 hwExpander hwChannelIndex  则添加一个默认的配置项进去
         */
        _checkConfigItem(pageKey, 'hwExpander');
        _checkConfigItem(pageKey, 'hwChannelIndex');
        int hwExpanderIndex = editingDevice['config'].indexWhere(
                              (item) =>
                                  item['nodeName'] == pageKey &&
                                  item['property'] == 'hwExpander');

        modelyRefresh[configMap['$pageKey|hwExpander']['value'].toString()] =
            DateTime.now().microsecondsSinceEpoch.toString();
        int hwChannelIndexIndex = editingDevice['config'].indexWhere(
                              (item) =>
                                  item['nodeName'] == pageKey &&
                                  item['property'] == 'hwChannelIndex');


        print("editingDevice['config'][${hwChannelIndexIndex}]['value'] : ${editingDevice['config'][hwChannelIndexIndex]
                            ['value']}");

        print(_getChannelOp(pageKey, mapping));
        
        config.add(TableRow(
            key: ValueKey(pageKey + pageKeyMap[pageKey]),
            decoration: const BoxDecoration(
                border: Border(
                    bottom: BorderSide(
                        color: Color.fromRGBO(0, 0, 0, 0.06),
                        width: 1,
                        style: BorderStyle.solid))),
            children: [
              Padding(
                  padding: const EdgeInsets.fromLTRB(0, 10, 0, 10),
                  child: Text(
                    tr(pageKey) + (isRequried ? "*" : '') ,
                    // "editingDevice['config'][${hwChannelIndexIndex}]['value']",
                    style: const TextStyle(
                      fontFamily: 'APPLE MID',
                    ),
                  )),
              inputSelect(
                // isDisable: _isSelectDisabel(item['label']),
                isRequired: isRequried,
                isMultiple: false,
                isNormalStyle: false,
                isNormalStyleTextAlign: TextAlign.start,
                textColor: const Color.fromRGBO(51, 51, 51, 0.4),
                showBorder: false,
                title: '',
                optionsList: _configModel,
                onValidator: () {
                  setErrorItem(item['index']);
                },
                initValue:
                    editingDevice['config'][editingDevice['config'].indexWhere(
                              (item) =>
                                  item['nodeName'] == pageKey &&
                                  item['property'] == 'hwExpander')]['value'] == null
                        ? []
                        : [editingDevice['config'][editingDevice['config'].indexWhere(
                              (item) =>
                                  item['nodeName'] == pageKey &&
                                  item['property'] == 'hwExpander')]['value']],
                changeCallBack: (value) => {
                  widget.streamController.sink.add('FormEditBack:2'),
                  if (value != null)
                    {
                      editingDevice['config'][editingDevice['config'].indexWhere(
                              (item) =>
                                  item['nodeName'] == pageKey &&
                                  item['property'] == 'hwExpander')]['value'] =
                          int.parse(value),
                      configMap['$pageKey|hwExpander']['value'] =
                          int.parse(value),
                      handelChannelSetting(
                          pageKey,
                          editingDevice['config'].indexWhere(
                              (item) =>
                                  item['nodeName'] == pageKey &&
                                  item['property'] == 'hwChannelIndex'),
                          editingDevice['config'][editingDevice['config'].indexWhere(
                              (item) =>
                                  item['nodeName'] == pageKey &&
                                  item['property'] == 'hwChannelIndex')]['value']
                              .toString(),
                          _getChannelOp(pageKey, mapping)),
                      setState(() => {
                            editingDevice['config'][editingDevice['config'].indexWhere(
                              (item) =>
                                  item['nodeName'] == pageKey &&
                                  item['property'] == 'hwExpander')]['value'] =
                                int.parse(value),
                            configMap['$pageKey|hwExpander']['value'] =
                                int.parse(value)
                          })
                    }
                  else
                    {
                      editingDevice['config'][editingDevice['config'].indexWhere(
                              (item) =>
                                  item['nodeName'] == pageKey &&
                                  item['property'] == 'hwExpander')]['value'] = null,
                      configMap['$pageKey|hwExpander']['value'] = -1,
                      setState(() => {
                            editingDevice['config'][editingDevice['config'].indexWhere(
                              (item) =>
                                  item['nodeName'] == pageKey &&
                                  item['property'] == 'hwExpander')]['value'] =
                                null,
                            configMap['$pageKey|hwExpander']['value'] = -1
                          })
                    }
                },
              ),
              inputSelect(
                key: ValueKey(pageKey +
                    configMap['$pageKey|hwExpander']['value'].toString() +
                    modelyRefresh[
                        configMap['$pageKey|hwExpander']['value'].toString()]),
                // isDisable: _isSelectDisabel(item['label']),
                isRequired: isRequried,
                isMultiple: false,
                isNormalStyle: false,
                isNormalStyleTextAlign: TextAlign.start,
                textColor: const Color.fromRGBO(51, 51, 51, 0.4),
                showBorder: false,
                title: '',
                optionsList: _getChannelOp(pageKey, mapping),
                onValidator: () {
                  setErrorItem(item['index']);
                },
                initValue: editingDevice['config'][editingDevice['config'].indexWhere(
                              (item) =>
                                  item['nodeName'] == pageKey &&
                                  item['property'] == 'hwChannelIndex')]
                            ['value'] ==
                        null
                    ? []
                    : [
                        editingDevice['config'][editingDevice['config'].indexWhere(
                              (item) =>
                                  item['nodeName'] == pageKey &&
                                  item['property'] == 'hwChannelIndex')]['value']
                            .toString()
                      ],
                changeCallBack: (value) => {
                  handelChannelSetting(pageKey, editingDevice['config'].indexWhere(
                              (item) =>
                                  item['nodeName'] == pageKey &&
                                  item['property'] == 'hwChannelIndex'), value,
                      _getChannelOp(pageKey, mapping))
                },
              ),
              const Icon(Icons.chevron_right,
                  size: 24, color: Color.fromRGBO(153, 153, 153, 1)),
            ]));

        if (configMap['$pageKey|hwChannelIndex']['value'] != -1) {
          if (configMap['$pageKey|hwInputMode'] != null &&
                  inputNeeedExpansion.contains(
                      configMap['$pageKey|hwInputMode']['value'].toString()) ||
              configMap['$pageKey|hwOutputMode'] != null &&
                  outputNeeedExpansion.contains(
                      configMap['$pageKey|hwOutputMode']['value'].toString())) {
            int type = configMap['$pageKey|hwInputMode'] != null &&
                    inputNeeedExpansion.contains(
                        configMap['$pageKey|hwInputMode']['value'].toString())
                ? 1
                : 2;
            String minKey = type == 1
                ? 'hwInputConvertLowLimit'
                : 'hwOutputConvertLowLimit';
            String maxKey = type == 1
                ? 'hwInputConvertHightLimit'
                : 'hwOutputConvertHightLimit';
            if (type == 1) {
              _checkConfigItem(pageKey, 'hwInputConvert');
            } else {
              _checkConfigItem(pageKey, 'hwOutputConvert');
            }

            _checkConfigItem(pageKey, minKey);
            _checkConfigItem(pageKey, maxKey);
            config.add(TableRow(
                key: ValueKey(pageKey + pageKeyMap[pageKey] + 'Expanded_min'),
                decoration: const BoxDecoration(
                    border: Border(
                        bottom: BorderSide(
                            color: Color.fromRGBO(0, 0, 0, 0.06),
                            width: 1,
                            style: BorderStyle.solid))),
                children: [
                  TableCell(child: Text('engMin').tr()),
                  TableCell(child: Container()),
                  TableCell(
                      child: Padding(
                    padding: const EdgeInsets.fromLTRB(10, 0, 15, 0),
                    child: TextFormField(
                        textAlign: TextAlign.start,
                        style: const TextStyle(
                            color: Color.fromRGBO(51, 51, 51, 0.4)),
                        initialValue:
                            configMap['$pageKey|$minKey']['value'].toString(),
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true), //设置键盘为数字
                        inputFormatters: [],
                        decoration: const InputDecoration(
                            border: InputBorder.none,
                            hintStyle:
                                TextStyle(color: Colors.black, fontSize: 12.0)),
                        validator: (v) {
                          if (v == null || v.isEmpty) {
                            return tr('validateTip');
                          }
                          return null;
                        },
                        onSaved: (val) {
                          int LimitIndex =
                              configMap['$pageKey|$minKey']['index'];
                          double Setting = double.parse(val.toString());
                          editingDevice['config'][LimitIndex]['value'] =
                              double.parse(val!);
                          configMap['$pageKey|$minKey']['value'] =
                              double.parse(val);
                        },
                        onChanged: (val) {
                          int LimitIndex =
                              configMap['$pageKey|$minKey']['index'];
                          double Setting = double.parse(val.toString());
                          editingDevice['config'][LimitIndex]['value'] =
                              double.parse(val!);
                          configMap['$pageKey|$minKey']['value'] =
                              double.parse(val);
                        }),
                  )),
                  const Icon(Icons.chevron_right,
                      size: 24, color: Color.fromRGBO(153, 153, 153, 1)),
                ]));
            config.add(TableRow(
                key: ValueKey(pageKey + pageKeyMap[pageKey] + 'Expanded_max'),
                decoration: const BoxDecoration(
                    border: Border(
                        bottom: BorderSide(
                            color: Color.fromRGBO(0, 0, 0, 0.06),
                            width: 1,
                            style: BorderStyle.solid))),
                children: [
                   TableCell(child: Text('engMax').tr()),
                  TableCell(child: Container()),
                  TableCell(
                      child: Padding(
                    padding: const EdgeInsets.fromLTRB(10, 0, 15, 0),
                    child: TextFormField(
                        textAlign: TextAlign.start,
                        style: const TextStyle(
                            color: Color.fromRGBO(51, 51, 51, 0.4)),
                        initialValue:
                            configMap['$pageKey|$maxKey']['value'].toString(),
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true), //设置键盘为数字
                        inputFormatters: [],
                        decoration: const InputDecoration(
                            border: InputBorder.none,
                            hintStyle:
                                TextStyle(color: Colors.black, fontSize: 12.0)),
                        validator: (v) {
                          if (v == null || v.isEmpty) {
                            return tr('validateTip');
                          }
                          return null;
                        },
                        onSaved: (val) {
                          int LimitIndex =
                              configMap['$pageKey|$maxKey']['index'];
                          double Setting = double.parse(val.toString());
                          editingDevice['config'][LimitIndex]['value'] =
                              double.parse(val!);
                          configMap['$pageKey|$maxKey']['value'] =
                              double.parse(val);
                        },
                        onChanged: (val) {
                          int LimitIndex =
                              configMap['$pageKey|$maxKey']['index'];
                          double Setting = double.parse(val.toString());
                          editingDevice['config'][LimitIndex]['value'] =
                              double.parse(val!);
                          configMap['$pageKey|$maxKey']['value'] =
                              double.parse(val);
                        }),
                  )),
                  const Icon(Icons.chevron_right,
                      size: 24, color: Color.fromRGBO(153, 153, 153, 1)),
                ]));
          }

          if (configMap['$pageKey|hwInputMode'] != null &&
                  !["1"].contains(
                      configMap['$pageKey|hwInputMode']['value'].toString()) ||
              configMap['$pageKey|hwOutputMode'] != null &&
                  !["1", "6"].contains(
                      configMap['$pageKey|hwOutputMode']['value'].toString())) {
            _checkConfigItem(pageKey, 'bacnetObjectUnits');
            int bacnetObjectUnitsIndex =
                configMap['$pageKey|bacnetObjectUnits']['index'];
            config.add(TableRow(
                key: ValueKey(
                    pageKey + pageKeyMap[pageKey] + 'bacnetObjectUnits'),
                decoration: const BoxDecoration(
                    border: Border(
                        bottom: BorderSide(
                            color: Color.fromRGBO(0, 0, 0, 0.06),
                            width: 1,
                            style: BorderStyle.solid))),
                children: [
                   TableCell(child: Text('unit').tr()),
                  TableCell(child: Container()),
                  TableCell(
                      child: Padding(
                    padding: const EdgeInsets.fromLTRB(0, 0, 15, 0),
                    child: inputSelect(
                      isMultiple: false,
                      isNormalStyle: false,
                      isNormalStyleTextAlign: TextAlign.start,
                      textColor: const Color.fromRGBO(51, 51, 51, 0.4),
                      showBorder: false,
                      title: '',
                      optionsList: getUnitOp(pageKey),
                      onValidator: () {},
                      initValue: configMap['$pageKey|bacnetObjectUnits'] == null
                          ? []
                          : [configMap['$pageKey|bacnetObjectUnits']['value']],
                      changeCallBack: (value) => {
                        editingDevice['config'][bacnetObjectUnitsIndex]
                            ['value'] = int.parse(value!),
                        configMap['$pageKey|bacnetObjectUnits']['value'] =
                            int.parse(value)
                      },
                    ),
                  )),
                  const Icon(Icons.chevron_right,
                      size: 24, color: Color.fromRGBO(153, 153, 153, 1)),
                ]));
          }
        }
      });
    }
    return config;
  }

  /**
   * 根据 Channel 获取到 channelType 生成对应的 hwOutputMode / hwInputMode  并赋值
   */
  handelChannelSetting(pageKey, hwChannelIndexIndex, value, allOp) {
    var targetOp;

    for (var element in allOp) {
      if (element['value'] == value) {
        targetOp = element['baseobject'];
      }
    }
    /** 清空属性 */
    if (targetOp == null) {
      clearSetting(pageKey);
      editingDevice['config'][editingDevice['config'].indexWhere(
                              (item) =>
                                  item['nodeName'] == pageKey &&
                                  item['property'] == 'hwChannelIndex')]['value'] = null;
      setState(() => {configMap['$pageKey|hwChannelIndex']['value'] = -1});
      return;
    }
    // print('editingDevice[config].length: ${editingDevice['config'].length}');
    /** 生成对应的属性并赋值 */
    String nodeOpType =
        targetOp['channelType'][0] != 'input' ? 'hwOutputMode' : 'hwInputMode';
    _checkConfigItem(pageKey, nodeOpType);
    int nodeOpTypeIndex =
        int.parse(configMap['$pageKey|$nodeOpType']['index'].toString());
    widget.streamController.sink.add('FormEditBack:2');
    if (value != null) {
      editingDevice['config'][editingDevice['config'].indexWhere(
                              (item) =>
                                  item['nodeName'] == pageKey &&
                                  item['property'] == 'hwChannelIndex')]['value'] = int.parse(value);
      editingDevice['config'][nodeOpTypeIndex]['value'] =
          int.parse(targetOp['channelType'][1]);
      setState(() => {
            configMap['$pageKey|hwChannelIndex']['value'] = int.parse(value),
            configMap['$pageKey|$nodeOpType']['value'] =
                int.parse(targetOp['channelType'][1])
          });
    } else {
      configMap.remove('$pageKey|$nodeOpType');
      editingDevice['config'][editingDevice['config'].indexWhere(
                              (item) =>
                                  item['nodeName'] == pageKey &&
                                  item['property'] == 'hwChannelIndex')]['value'] = null;
      int hwExpanderIndex = editingDevice['config'].indexWhere(
                              (item) =>
                                  item['nodeName'] == pageKey &&
                                  item['property'] == 'hwExpander');
      _hwExpanderChooseMap.remove(hwExpanderIndex);
      setState(() => {configMap['$pageKey|hwChannelIndex']['value'] = -1});
    }
    setState(() {
      modelyRefresh[configMap['$pageKey|hwExpander']['value'].toString()] =
          DateTime.now().microsecondsSinceEpoch.toString();
    });
    _getConfigSelect();
  }

  bool isPassSetting() {
    print('isPassSetting');
    errorItem = [];
    if (_formKey.currentState!.validate()) {
      SmartDialog.showToast(tr("formValidateSuccess"));
      return true;
    } else {
      activeItem = errorItem.toSet().toList();
      SmartDialog.showToast(tr("formValidate"));
      for (var element in activeItem) {
        _isExpandedList[element] = true;
      }
      setState(() {
        _isExpandedList;
      });
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    context.read<GlobalData>().saveDDSDeviceConfig(configMap);
    _getConfigSelect();
    return Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Column(
          key: ValueKey(afterInitTableValue),
          children: [
            Container(
              alignment: Alignment.centerRight,
              height: 48,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
              child: TextButton(
                onPressed: () {
                  _allExpanded();
                },
                child: Text(
                    activeItem.length != configuration.length
                        ? tr("expendAll")
                        : tr("closeAll"),
                    style: getTitleStyle(context)),
              ),
            ),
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
                        headerBuilder: (BuildContext context, bool isExpanded) {
                          return ListTile(
                            title: Text(
                              configuration[index]['label'],
                              style: const TextStyle(
                                fontFamily: 'APPLE MID',
                              ),
                            ).tr(),
                          );
                        },
                        body: Container(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                            decoration: const BoxDecoration(),
                            child: Column(
                              children: [
                                Container(
                                  height: 48,
                                  decoration: BoxDecoration(
                                      color: Theme.of(context).backgroundColor,
                                      borderRadius: BorderRadius.circular(8)),
                                  padding:
                                      const EdgeInsets.fromLTRB(12, 0, 0, 0),
                                  margin:
                                      const EdgeInsets.fromLTRB(0, 0, 0, 25),
                                  child: inputSelect(
                                    isMultiple: false,
                                    showBorder: false,
                                    borderColor: Colors.transparent,
                                    title: '',
                                    optionsList:
                                        _getTheModelOp(configuration[index]),
                                    initValue: [-1],
                                    changeCallBack: (value) => {
                                      _handelModelChange(
                                          configuration[index], value)
                                    },
                                  ),
                                ),
                                Table(
                                  textDirection: TextDirection.ltr,
                                  columnWidths: {
                                    0: FixedColumnWidth(140.w - 24),
                                    1: FixedColumnWidth(80.w),
                                    2: FixedColumnWidth(80.w),
                                    3: const FixedColumnWidth(24),
                                  },
                                  border: TableBorder.all(
                                    color: Colors.transparent,
                                    width: 2.0,
                                    style: BorderStyle.solid,
                                  ),
                                  defaultVerticalAlignment:
                                      TableCellVerticalAlignment.middle,
                                  children: !afterInitTableValue
                                      ? [
                                          TableRow(
                                            decoration: const BoxDecoration(
                                                border: Border(
                                                    bottom: BorderSide(
                                                        color: Color.fromRGBO(
                                                            0, 0, 0, 0.06),
                                                        width: 1,
                                                        style: BorderStyle
                                                            .solid))),
                                            children: [
                                              Padding(
                                                  padding:
                                                      const EdgeInsets.fromLTRB(
                                                          0, 0, 0, 10),
                                                  child: Text(
                                                    'configTableTitle1',
                                                    style: tableNormal(context),
                                                  ).tr()),
                                              Padding(
                                                  padding:
                                                      const EdgeInsets.fromLTRB(
                                                          8, 0, 0, 10),
                                                  child: Text('model',
                                                          style: tableNormal(
                                                              context))
                                                      .tr()),
                                              Padding(
                                                  padding:
                                                      const EdgeInsets.fromLTRB(
                                                          8, 0, 0, 10),
                                                  child: Text('channel',
                                                          style: tableNormal(
                                                              context))
                                                      .tr()),
                                              Padding(
                                                  padding:
                                                      const EdgeInsets.fromLTRB(
                                                          0, 0, 0, 10),
                                                  child: Text('',
                                                          style: tableNormal(
                                                              context))
                                                      .tr()),
                                            ],
                                          ),
                                        ]
                                      : [
                                          TableRow(
                                            decoration: const BoxDecoration(
                                                border: Border(
                                                    bottom: BorderSide(
                                                        color: Color.fromRGBO(
                                                            0, 0, 0, 0.06),
                                                        width: 1,
                                                        style: BorderStyle
                                                            .solid))),
                                            children: [
                                              Padding(
                                                  padding:
                                                      const EdgeInsets.fromLTRB(
                                                          0, 0, 0, 10),
                                                  child: Text(
                                                    'configTableTitle1',
                                                    style: tableNormal(context),
                                                  ).tr()),
                                              Padding(
                                                  padding:
                                                      const EdgeInsets.fromLTRB(
                                                          8, 0, 0, 10),
                                                  child: Text('model',
                                                          style: tableNormal(
                                                              context))
                                                      .tr()),
                                              Padding(
                                                  padding:
                                                      const EdgeInsets.fromLTRB(
                                                          8, 0, 0, 10),
                                                  child: Text('channel',
                                                          style: tableNormal(
                                                              context))
                                                      .tr()),
                                              Padding(
                                                  padding:
                                                      const EdgeInsets.fromLTRB(
                                                          0, 0, 0, 10),
                                                  child: Text('',
                                                          style: tableNormal(
                                                              context))
                                                      .tr()),
                                            ],
                                          ),
                                          ..._buildTableRow(
                                              configuration[index]),
                                        ],
                                )
                              ],
                            )),
                      ),
                    ],
                  ),
                );
              },
            )
          ],
        ));
  }
}

TextStyle tableNormal(context) {
  TextStyle titleStyle = TextStyle(
      // 文字颜色
      color: const Color.fromRGBO(51, 51, 51, 0.4),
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
      fontWeight: FontWeight.normal,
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
