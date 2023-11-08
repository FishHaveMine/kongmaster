// /*
//  * @Author: FishHaveMine 751174479@qq.com
//  * @Date: 2023-05-05 16:15:18
//  * @LastEditors: FishHaveMine 751174479@qq.com
//  * @LastEditTime: 2023-09-14 17:51:04
//  * @FilePath: /kong_matser/lib/views/page/NFC/page/ddssettting/page/deviceConfig/hardwareinfo.dart
//  * @Description: 按配置信息 生成”硬件信息“ 配置页面 主要修改节点的 hwExpander / hwChannelIndex 属性
//  */
// import 'dart:async';
// import 'dart:convert';

// import 'package:easy_localization/easy_localization.dart' hide TextDirection;
// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
// import 'package:kong/globalData.dart';
// import 'package:kong/views/public/inputSelect.dart';
// import 'package:provider/provider.dart';

// import '../../../index.dart';
// import '../inddexModel.dart';
// import '../page/deviceConfig/unit.dart';

// class hardwareinfo extends StatefulWidget {
//   hardwareinfo(
//       {super.key,
//       required this.editItemIndex,
//       required this.streamController,
//       required this.configBase});
//   var configBase;
//   StreamController streamController;
//   int editItemIndex;
//   @override
//   State<hardwareinfo> createState() => _hardwareinfoState();
// }

// class _hardwareinfoState extends State<hardwareinfo> {
//   late StreamSubscription streamSubscription;
//   var editingDevice; //编辑的设备对象
//   var flowObject;
//   final _formKey = GlobalKey<FormState>();
//   Map<String, dynamic> configMap = {}; //全局配置对象内的【‘config’】
//   List<dynamic> configuration = []; //硬件信息配置项
//   List<int> activeItem = [];
//   List<int> errorItem = [];
//   Map<int, List<dynamic>> _hwExpanderChooseMap = {};
//   List<String> _nodeList = []; //点位名称列表

//   _switchExpanded(key) {
//     setState(() {
//       if (activeItem.indexOf(key) == -1) {
//         activeItem.add(key);
//       } else {
//         activeItem.remove(key);
//       }
//     });
//   }

//   _allExpanded() {
//     setState(() {
//       if (activeItem.length != configuration.length) {
//         activeItem = [];
//         for (int i = 0; i < configuration.length; i++) {
//           if (activeItem.indexOf(configuration[i]['index']) == -1) {
//             activeItem.add(configuration[i]['index']);
//           }
//         }
//       } else {
//         activeItem = [];
//       }
//     });
//   }

//   setErrorItem(index) {
//     errorItem.add(index);
//   }

//   @override
//   void initState() {
//     super.initState();
//     streamSubscription = widget.streamController.stream.listen((value) {
//       var command = value.toString().split(':');
//       switch (command[0]) {
//         case 'checkForm':
//           bool pass = isPassSetting();
//           break;
//         default:
//       }
//     });
//     _initModel();
//     _initSelectOp();
//     _initTable();
//     _initTableValue();
//   }

//   @override
//   void didChangeDependencies() {
//     _hwExpanderChooseMap = {};
//   }

//   @override
//   void dispose() {
//     super.dispose();
//     streamSubscription.cancel();
//   }

//   //先按照 tag 将可选择的 模块分类
//   Map<String, List<String>> _tagMap = {};
//   List<int> addressList = [];
//   Map<String, dynamic> _modelMap = {};
//   _initModel() {
//     for (var element in widget.configBase['productAddList']) {
//       String nodeName = element['description'] ?? element['modelLabel'];
//       _modelMap[element['modelLabel']] = {
//         "text": nodeName,
//         "label": nodeName,
//         "value": element['address'],
//         "property": element['property']
//       };

//       _modelMap[element['address'].toString()] = {
//         "text": nodeName,
//         "label": nodeName,
//         "value": element['address'],
//         "property": element['property']
//       };
//       addressList.add(int.parse(element['address'].toString()));
//       element['tag'].forEach((name) => {
//             if (_tagMap[name] == null)
//               {
//                 _tagMap[name] = [nodeName]
//               }
//             else
//               {_tagMap[name]!.add(nodeName)}
//           });
//     }
//   }

//   //生成模块，按照 item['tag'] 去匹配可以选择的 widget.configBase['productAddList']内容，然后按照 item['function'] 去匹配通道
//   List<Map<String, dynamic>> _getTheModelOp(item) {
//     var back = [...allModel];
//     try {
//       List<String> canSelectModel = [];
//       item['tag'].forEach((tagName) => {
//             if (_tagMap[tagName] != null)
//               {
//                 canSelectModel = [..._tagMap[tagName]!]
//               }
//           });
//       Set<String> set = Set<String>.from(canSelectModel);
//       List<String> selectModel = List<String>.from(set);
//       selectModel.forEach((element) {
//         back.add(_modelMap[element]);
//       });
//     } catch (e) {
//       print("_getTheModelOp error ${e}");
//     }
//     return back;
//   }

//   _handelModelChange(item, value) {
//     if (value != null) {
//       if (value == -1) {
//         // 自定义
//         setState(() {
//           isDisabelModel[item['label']] = false;
//         });
//       } else {
//         item['page'].forEach((key, _pageKey) {
//           int _hwExpanderIndex = configMap[_pageKey + '|hwExpander']['index'];
//           int _hwChannelIndexIndex =
//               configMap[_pageKey + '|hwChannelIndex']['index'];

//           setState(() => {
//                 editingDevice['config'][_hwExpanderIndex]['value'] =
//                     int.parse(value),
//                 configMap[_pageKey + '|hwExpander']['value'] = int.parse(value),
//                 isDisabelModel[item['label']] = false,
//                 pageKeyMap[_pageKey] = DateTime.now().toString() //刷新组件
//               });

//           try {
//             String targetChannel = item['function'][key];
//             if (_modelMap[value.toString()]['property'] != null) {
//               _modelMap[value.toString()]['property']
//                   .forEach((key, _modelMapitem) => {
//                         _modelMapitem['support'].forEach((support) => {
//                               if (support['function'].indexOf(targetChannel) !=
//                                   -1)
//                                 {
//                                   setState(() => {
//                                         editingDevice['config']
//                                                 [_hwChannelIndexIndex]
//                                             ['value'] = int.parse(key),
//                                         configMap[_pageKey + '|hwChannelIndex']
//                                             ['value'] = int.parse(key),
//                                         isDisabelModel[item['label']] = false,
//                                         pageKeyMap[_pageKey] =
//                                             DateTime.now().toString() //刷新组件
//                                       })
//                                 }
//                             })
//                       });
//             }
//           } catch (e) {
//             print(e);
//           }
//         });
//       }
//     }
//   }

//   // 初始化判断是否自定义模块,添加 下属模块是否可选择操作状态 isDisabelModel 初始值
//   Map<String, bool> isDisabelModel = {};
//   _checkIsDisabelModel(item) {
//     try {
//       List<int> model = [];
//       item['page'].forEach((key, _pageKey) {
//         int _hwExpanderIndex = configMap[_pageKey + '|hwExpander']['index'];
//         model.add(editingDevice['config'][_hwExpanderIndex]['value']);
//       });
//       List<int> _re = model.toSet().toList();
//       if (_re.length == 1) {
//         // 判断是否自定义 （条件 _re[0] 是否在 可选模块内 ）
//         if (addressList.indexOf(_re[0]) != -1) {
//           setState(() {
//             isDisabelModel[item['label']] = true;
//           });
//           return _re[0];
//         } else {
//           setState(() {
//             isDisabelModel[item['label']] = false;
//           });
//           return -1;
//         }
//       } else {
//         setState(() {
//           isDisabelModel[item['label']] = false;
//         });
//         return -1;
//       }
//     } catch (e) {
//       print('_checkIsDisabelModel error ${item['label']} ${e}');
//     }
//     return -1;
//   }

//   bool _isSelectDisabel(_pageKey) {
//     bool isDisabel = isDisabelModel[_pageKey] ?? false;
//     return isDisabel;
//   }

//   // 初始化硬件信息配置项
//   _initTable() {
//     try {
//       editingDevice = widget.configBase['devices'][widget.editItemIndex];
//       if (editingDevice['json_str'] != null &&
//           editingDevice['json_str'] != "") {
//         try {
//           flowObject = editingDevice['json_str'];
//           for (var _flowObjectItem in flowObject) {
//             if (_flowObjectItem['configuration'] != null) {
//               for (int i = 0;
//                   i < _flowObjectItem['configuration'].length;
//                   i++) {
//                 _flowObjectItem['configuration'][i]['index'] = i;
//               }
//               setState(() {
//                 configuration = _flowObjectItem['configuration'];
//               });
//               break;
//             }
//           }
//         } catch (e) {
//           print(e);
//         }
//       }
//     } catch (e) {
//       print(e);
//     }
//   }

//   // 初始化已经配置的硬件信息 editingDevice['config'] 内
//   // {
//   //  "nodeName": "SF_Run",
//   //  "property": "hwExpander",
//   //  "value": 10
//   //} ,
//   //  hwExpander 模块 / hwChannelIndex 通道
//   _initTableValue() {
//     try {
//       if (editingDevice['config'] != null) {
//         Map<String, dynamic> _configMap = {};
//         for (int index = 0; index < editingDevice['config'].length; index++) {
//           var item = editingDevice['config'][index];
//           if (_nodeList.indexOf(item['nodeName']) == -1) {
//             _nodeList.add(item['nodeName']);
//           }
//           String Key = item['nodeName'] + '|' + item['property'];
//           _configMap[Key] = {'value': item['value'], 'index': index};
//         }
//         setState(() {
//           _nodeList;
//           configMap = _configMap;
//         });
//       }
//     } catch (e) {}
//   }

//   //初始化下拉选择项数组
//   List<Map<String, dynamic>> allModel = [
//     {"text": "自定义", "label": "自定义", "value": -1}
//   ];
//   List<Map<String, dynamic>> _configModel = []; //已经添加的模块
//   Map<String, List<dynamic>> allChannel = {}; //模块包含的通道

//   _initSelectOp() {
//     /**
//      * 遍历内存配置对象“widget.configBase” 获取已经添加的模块，生成下拉选项
//      */
//     try {
//       var _productAddList =
//           json.decode(json.encode(widget.configBase['productAddList']));
//       if (_productAddList != null) {
//         for (var modelItem in _productAddList) {
//           String nodeName = modelItem['description'] ?? modelItem['modelLabel'];

//           _configModel.add({
//             "text": nodeName,
//             "label": nodeName,
//             "value": modelItem['address']
//           });
//           String _channelKey = modelItem['address'].toString();
//           String _channelType = '';
//           if (modelItem['property'] != null && !modelItem['property'].isEmpty) {
//             modelItem['property'].forEach((key, value) =>
//                 {_addChannelOp(modelItem['address'], key, value)});
//           }
//         }
//       }
//     } catch (e) {
//       print('_initSelectOp Errpr ${e}');
//     }
//   }

//   _addChannelOp(address, key, value) {
//     // address 对应模块的地址、 value 支持的channel列表
//     if (value['support'] == null) {
//       return false;
//     }
//     for (var _value in value['support']) {
//       String _channel = '';
//       if (_value['channelType'] != null && !_value['channelType'].isEmpty) {
//         _value['channelType']
//             .forEach((i) => {_channel = _channel + '_' + i.toString()});
//         String _key = address.toString() + _channel;
//         if (allChannel[_key] == null || allChannel[_key]!.isEmpty) {
//           allChannel[_key] = [];
//         }
//         allChannel[_key]!.add({
//           "text": _value['label'],
//           "label": _value['label'],
//           "value": key,
//           'disabled': null
//         });
//       }
//     }
//     // print(allChannel);
//   }

//   _getConfigSelect() {
//     allChannel.forEach((key, value) {
//       for (var element in value) {
//         element['disabled'] = null;
//       }
//     });
//     _hwExpanderChooseMap = {};
//     for (var key in _nodeList) {
//       if (configMap[key + '|hwExpander'] != null) {
//         int _hwExpanderIndex = configMap[key + '|hwExpander']['value'];
//         int _hwChannelIndexValue = configMap[key + '|hwChannelIndex']['value'];
//         if (_hwExpanderChooseMap[_hwExpanderIndex] == null) {
//           _hwExpanderChooseMap[_hwExpanderIndex] = [];
//         }
//         _hwExpanderChooseMap[_hwExpanderIndex]!
//             .add(_hwChannelIndexValue.toString());
//       }
//     }
//   }

//   _getChannelOp(key, mapping) {
//     int _hwExpanderIndex = configMap[key + '|hwExpander']['value'];
//     int _hwChannelIndexValue = configMap[key + '|hwChannelIndex']['value'];

//     var addresss = null;

//     List<Map<String, dynamic>> _itemChannel = [];
//     if (nodeMap[key] != null) {
//       var _node = nodeMap[key];
//       addresss = configMap[key + '|' + 'hwExpander']['value'];
//       String _nodeType = _node['type'] == 'hwOutput' ? 'output' : 'input';
//       String _nodeOpType =
//           _node['type'] == 'hwOutput' ? 'hwOutputMode' : 'hwInputMode';
//       if (mapping.length == 0) {
//         var _nodeOpTypeValue = _node['_editingList']
//             .where((_fieldsItem) => _fieldsItem['name'] == _nodeOpType)
//             .toList();
//         ;

//         if (_nodeOpTypeValue[0] != null && mapping.length == 0) {
//           String _key = addresss.toString() +
//               '_' +
//               _nodeType +
//               '_' +
//               _nodeOpTypeValue[0]['options']['originalValue'].toString();
//           if (allChannel[_key] != null) {
//             for (var element in allChannel[_key]!) {
//               if (element['value'] == _hwChannelIndexValue.toString()) {
//                 element['disabled'] = true;
//               }
//               if (_hwExpanderChooseMap[_hwExpanderIndex] != null &&
//                   _hwExpanderChooseMap[_hwExpanderIndex]!
//                           .indexOf(element['value']) !=
//                       -1) {
//                 element['disabled'] = true;
//               }
//               _itemChannel.add(element);
//             }
//           }
//         }
//       } else {
//         for (var _mappingElement in mapping) {
//           String _key = addresss.toString() +
//               '_' +
//               _nodeType +
//               '_' +
//               _mappingElement.toString();
//           if (allChannel[_key] != null) {
//             for (var element in allChannel[_key]!) {
//               if (_hwExpanderChooseMap[_hwExpanderIndex] != null &&
//                   _hwExpanderChooseMap[_hwExpanderIndex]!
//                           .indexOf(element['value']) !=
//                       -1) {
//                 element['disabled'] = true;
//               }
//               _itemChannel.add(element);
//             }
//           }
//         }
//       }
//     }
//     return _itemChannel;
//   }

//   _checkConfigItem(node, key) {
//     if (configMap[node + '|${key}'] == null ||
//         configMap[node + '|${key}'].isEmpty) {
//       editingDevice['config']
//           .add({"nodeName": node, "property": key, "value": 0});
//       configMap[node + '|${key}'] = {
//         'value': 0,
//         'index': editingDevice['config'].length - 1
//       };
//     }
//   }

//   Map<String, dynamic> pageKeyMap = {};
//   //创建配置
//   _buildTableRow(item) {
//     List<TableRow> config = [];
//     if (item['page'] != null) {
//       List<int> pageList = []; //排序显示
//       item['page'].forEach((key, value) {
//         pageList.add(int.parse(key));
//       });
//       pageList.sort();
//       pageList.forEach((element) {
//         List<dynamic> mapping = item['mapping'] != null &&
//                 item['mapping'][element.toString()] != null
//             ? item['mapping'][element.toString()]
//             : [];
//         var key = element.toString();
//         var _pageKey = item['page'][key];
//         pageKeyMap[_pageKey] = DateTime.now().toString();
//         bool isRequried = item['required'].indexOf(key) != -1; //是否必填
//         /**
//          * 添加判断  如果config内没有对应的 hwExpander hwChannelIndex  则添加一个默认的配置项进去
//          */
//         _checkConfigItem(_pageKey, 'hwExpander');
//         _checkConfigItem(_pageKey, 'hwChannelIndex');

//         int _hwExpanderIndex = configMap[_pageKey + '|hwExpander']['index'];
//         int _hwChannelIndexIndex =
//             configMap[_pageKey + '|hwChannelIndex']['index'];

//         config.add(TableRow(
//             key: ValueKey(_pageKey + pageKeyMap[_pageKey]),
//             decoration: const BoxDecoration(
//                 border: Border(
//                     bottom: BorderSide(
//                         color: Color.fromRGBO(51, 51, 51, 0.2),
//                         width: 1,
//                         style: BorderStyle.solid))),
//             children: [
//               Padding(
//                   padding: const EdgeInsets.fromLTRB(0, 10, 0, 10),
//                   child: Text(tr(_pageKey) + (isRequried ? "*" : ''))),
//               inputSelect(
//                 isDisable: _isSelectDisabel(item['label']),
//                 isRequired: isRequried,
//                 isMultiple: false,
//                 isNormalStyle: false,
//                 isNormalStyleTextAlign: TextAlign.start,
//                 textColor: const Color.fromRGBO(51, 51, 51, 0.4),
//                 showBorder: false,
//                 title: '',
//                 optionsList: _configModel,
//                 onValidator: () {
//                   setErrorItem(item['index']);
//                 },
//                 initValue:
//                     editingDevice['config'][_hwExpanderIndex]['value'] == null
//                         ? []
//                         : [editingDevice['config'][_hwExpanderIndex]['value']],
//                 changeCallBack: (value) => {
//                   widget.streamController.sink.add('FormEditBack:2'),
//                   if (value != null)
//                     {
//                       editingDevice['config'][_hwExpanderIndex]['value'] =
//                           int.parse(value),
//                       setState(() => {
//                             configMap[_pageKey + '|hwExpander']['value'] =
//                                 int.parse(value)
//                           })
//                     }
//                   else
//                     {
//                       editingDevice['config'][_hwExpanderIndex]['value'] = null,
//                       setState(() =>
//                           {configMap[_pageKey + '|hwExpander']['value'] = -1})
//                     }
//                 },
//               ),
//               inputSelect(
//                 key: ValueKey(_pageKey +
//                     configMap[_pageKey + '|' + 'hwExpander']['value']
//                         .toString()),
//                 isDisable: _isSelectDisabel(item['label']),
//                 isRequired: isRequried,
//                 isMultiple: false,
//                 isNormalStyle: false,
//                 isNormalStyleTextAlign: TextAlign.start,
//                 textColor: const Color.fromRGBO(51, 51, 51, 0.4),
//                 showBorder: false,
//                 title: '',
//                 optionsList: _getChannelOp(_pageKey, mapping),
//                 onValidator: () {
//                   setErrorItem(item['index']);
//                 },
//                 initValue: editingDevice['config'][_hwChannelIndexIndex]
//                             ['value'] ==
//                         null
//                     ? []
//                     : [editingDevice['config'][_hwChannelIndexIndex]['value']],
//                 changeCallBack: (value) => {
//                   widget.streamController.sink.add('FormEditBack:2'),
//                   if (value != null)
//                     {
//                       editingDevice['config'][_hwChannelIndexIndex]['value'] =
//                           int.parse(value),
//                       setState(() => {
//                             configMap[_pageKey + '|hwChannelIndex']['value'] =
//                                 int.parse(value)
//                           })
//                     }
//                   else
//                     {
//                       editingDevice['config'][_hwChannelIndexIndex]['value'] =
//                           null,
//                       setState(() => {
//                             configMap[_pageKey + '|hwChannelIndex']['value'] =
//                                 -1
//                           })
//                     }
//                 },
//               )
//             ]));
//       });
//     }
//     return config;
//   }

//   bool isPassSetting() {
//     errorItem = [];
//     if (_formKey.currentState!.validate()) {
//       widget.streamController.sink.add('FormEditBack:1');
//       return true;
//     } else {
//       setState(() {
//         activeItem = errorItem.toSet().toList();
//         SmartDialog.showToast(tr("formValidate"));
//       });
//       widget.streamController.sink.add('FormEditBack:0');
//       return false;
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     context.read<GlobalData>().saveDDSDeviceConfig(configMap);
//     _getConfigSelect();
//     return Container(
//         width: 375.w,
//         padding: const EdgeInsets.all(15),
//         child: Column(
//           children: [
//             Container(
//               alignment: Alignment.centerRight,
//               height: 48,
//               child: TextButton(
//                 onPressed: () {
//                   _allExpanded();
//                 },
//                 child: Text(
//                     activeItem.length != configuration.length
//                         ? tr("expendAll")
//                         : tr("closeAll"),
//                     style: getTitleStyle(context)),
//               ),
//             ),
//             Container(
//                 width: 345.w,
//                 decoration: BoxDecoration(
//                     color: Colors.white,
//                     borderRadius: const BorderRadius.all(Radius.circular(5.0)),
//                     border: Border.all(
//                         color: const Color.fromRGBO(51, 51, 51, 0.2),
//                         width: 1,
//                         style: BorderStyle.solid)),
//                 padding: const EdgeInsets.all(0),
//                 child: SingleChildScrollView(
//                     child: Form(
//                         key: _formKey,
//                         autovalidateMode: AutovalidateMode.onUserInteraction,
//                         child: Container(
//                             padding: EdgeInsets.fromLTRB(0, 0, 0, 35),
//                             child: ExpansionPanelList(
//                               key: ValueKey(configuration.length),
//                               elevation: 0,
//                               dividerColor: Colors.grey,
//                               animationDuration: const Duration(seconds: 1),
//                               expansionCallback: (ExpandedKey, isExpanded) {
//                                 _switchExpanded(ExpandedKey);
//                               },
//                               children:
//                                   configuration.map<ExpansionPanel>((item) {
//                                 return ExpansionPanel(
//                                   canTapOnHeader: true,
//                                   headerBuilder:
//                                       (BuildContext context, bool isExpanded) {
//                                     return Container(
//                                       margin: EdgeInsets.fromLTRB(0, 0, 0, 0),
//                                       child: ListTile(
//                                           title: Text(item['label']).tr()),
//                                     );
//                                   },
//                                   body: Container(
//                                       padding: EdgeInsets.all(15),
//                                       decoration: BoxDecoration(
//                                           // color: Colors.white,
//                                           borderRadius: const BorderRadius.all(
//                                               Radius.circular(5.0)),
//                                           border: Border.all(
//                                               color: const Color.fromRGBO(
//                                                   51, 51, 51, 0.2),
//                                               width: 1,
//                                               style: BorderStyle.solid)),
//                                       child: Column(
//                                         children: [
//                                           Padding(
//                                             padding: const EdgeInsets.fromLTRB(
//                                                 0, 0, 0, 25),
//                                             child: inputSelect(
//                                               isMultiple: false,
//                                               showBorder: true,
//                                               title: '',
//                                               optionsList: _getTheModelOp(item),
//                                               initValue: [-1],
//                                               changeCallBack: (value) => {
//                                                 _handelModelChange(item, value)
//                                               },
//                                             ),
//                                           ),
//                                           Container(
//                                               child: Table(
//                                             textDirection: TextDirection.ltr,
//                                             columnWidths: {
//                                               0: FixedColumnWidth(140.w),
//                                               1: FixedColumnWidth(80.w),
//                                               2: FixedColumnWidth(80.w),
//                                             },
//                                             border: TableBorder.all(
//                                               color: Colors.transparent,
//                                               width: 2.0,
//                                               style: BorderStyle.solid,
//                                             ),
//                                             defaultVerticalAlignment:
//                                                 TableCellVerticalAlignment
//                                                     .middle,
//                                             children: [
//                                               TableRow(
//                                                 decoration: const BoxDecoration(
//                                                     border: Border(
//                                                         bottom: BorderSide(
//                                                             color:
//                                                                 Color.fromRGBO(
//                                                                     51,
//                                                                     51,
//                                                                     51,
//                                                                     0.2),
//                                                             width: 1,
//                                                             style: BorderStyle
//                                                                 .solid))),
//                                                 children: [
//                                                   Padding(
//                                                       padding: const EdgeInsets
//                                                               .fromLTRB(
//                                                           0, 0, 0, 10),
//                                                       child: Text(
//                                                         'configTableTitle1',
//                                                         style: tableNormal(
//                                                             context),
//                                                       ).tr()),
//                                                   Padding(
//                                                       padding: const EdgeInsets
//                                                               .fromLTRB(
//                                                           0, 0, 0, 10),
//                                                       child: Text('model',
//                                                               style:
//                                                                   tableNormal(
//                                                                       context))
//                                                           .tr()),
//                                                   Padding(
//                                                       padding: const EdgeInsets
//                                                               .fromLTRB(
//                                                           0, 0, 0, 10),
//                                                       child: Text('channel',
//                                                               style:
//                                                                   tableNormal(
//                                                                       context))
//                                                           .tr()),
//                                                 ],
//                                               ),
//                                               ..._buildTableRow(item),
//                                             ],
//                                           ))
//                                         ],
//                                       )),
//                                   isExpanded:
//                                       activeItem.indexOf(item['index']) != -1,
//                                 );
//                               }).toList(),
//                             ))))),
//           ],
//         ));
//   }
// }

// TextStyle tableNormal(context) {
//   TextStyle titleStyle = TextStyle(
//       // 文字颜色
//       color: const Color.fromRGBO(51, 51, 51, 0.4),
//       // none 不显示装饰线条，underline 字体下方，overline 字体上方，lineThrough穿过文字
//       decoration: TextDecoration.none,
//       // solid 直线，double 双下划线，dotted 虚线，dashed 点下划线，wavy 波浪线
//       decorationStyle: TextDecorationStyle.solid,
//       // 装饰线的颜色
//       decorationColor: Theme.of(context).colorScheme.secondary,
//       // 文字大小
//       fontSize: 16.0,
//       // normal 正常，italic 斜体
//       fontStyle: FontStyle.normal,
//       // 字体的粗细
//       fontWeight: FontWeight.normal,
//       // 文字间的宽度
//       letterSpacing: 1.0,
//       // 文本行与行的高度，作为字体大小的倍数（取值1~2，如1.2）
//       height: 1,
//       //对齐文本的水平线:
//       //TextBaseline.alphabetic：文本基线是标准的字母基线
//       //TextBaseline.ideographic：文字基线是表意字基线；
//       //如果字符本身超出了alphabetic 基线，那么ideograhpic基线位置在字符本身的底部。
//       textBaseline: TextBaseline.alphabetic);
//   return titleStyle;
// }
