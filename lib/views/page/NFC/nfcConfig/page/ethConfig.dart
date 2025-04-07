import 'dart:async';

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:kong/views/page/Class/deviceTypeList.dart';
import 'package:kong/views/page/FormValidate/unit.dart';
import 'package:kong/views/page/NFC/nfcConfig/tyepLimit.dart';
import 'package:kong/views/public/inputSelect.dart';
import '../share.dart';
import 'com/configType.dart';

var baseConfig;
String showinglanguageCode = "";
Widget createSwitchItem(context, key,
    {op = '',
    childop = '',
    required StreamController streamController,
    isEnd = false,
    isDisable = false,
    selectOp = null}) {
  String ID = childop == ''
      ? op == ''
          ? key
          : op
      : childop;
  List<String> SwitchLable = ToggleSwitchLable[ID] ?? [];
  List<Map<String, dynamic>> conditionstOp = [];
  List<dynamic> initValueSwitch = [];

  initValueSwitch.add(childop == ''
      ? op == ''
          ? baseConfig[key].toString()
          : baseConfig[key][op].toString()
      : baseConfig[key][op][childop].toString());
  if (SwitchLable.isNotEmpty) {
    for (int index = 0; index < SwitchLable.length; index++) {
      conditionstOp.add({
        'text': SwitchLable[index],
        'name': SwitchLable[index],
        'label': SwitchLable[index],
        'value': index.toString()
      });
    }
  } else if (selectOp != null) {
    conditionstOp = selectOp;
  } else {
    conditionstOp.add({'text': '关闭', 'name': '关闭', 'label': '关闭', 'value': 0});
    conditionstOp.add({'text': '开启', 'name': '开启', 'label': '开启', 'value': 1});
  }
  return Padding(
      padding: isEnd
          ? const EdgeInsets.fromLTRB(0, 10, 0, 0)
          : const EdgeInsets.fromLTRB(0, 10, 0, 0),
      child: Container(
          width: 375.w - 30 - 30,
          padding: const EdgeInsets.fromLTRB(0, 0, 0, 10),
          decoration: BoxDecoration(
            //背景
            color: Colors.transparent,
            //设置四周圆角 角度
            // borderRadius: BorderRadius.all(Radius.circular(0.0)),
            //设置四周边框
            border: isEnd
                ? null
                : Border(
                    bottom: BorderSide(
                        width: 1, color: Theme.of(context).dividerColor)),
          ),
          child:
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Container(
              width: 85.w,
              // // height: 35,
              alignment: Alignment.centerLeft,
              child: Text(
                childop != ""
                    ? tr(childop.toString().toLowerCase())
                    : tr(op.toString().toLowerCase()) == ""
                        ? key == 'TR'
                            ? tr('statustitle')
                            : op
                        : tr(op.toString().toLowerCase()),
                textAlign: TextAlign.left,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'APPLE MID',
                  fontWeight: FontWeight.w500,
                  fontSize: showinglanguageCode == "en" ? 12 : 16.0,
                ),
                maxLines: 2,
              ),
            ),
            SizedBox(
                width: 375.w - 60 - 20.w - 100.w,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    SizedBox(
                      width: 375.w - 60 - 20.w - 100.w - 25.w,
                      child: inputSelect(
                        isMultiple: false,
                        isNormalStyle: false,
                        showBorder: false,
                        isDisable: isDisable,
                        contentPadding: const EdgeInsets.fromLTRB(10, 10, 0, 0),
                        title: '',
                        textColor: const Color.fromRGBO(102, 102, 102, 1),
                        optionsList: conditionstOp,
                        initValue: initValueSwitch,
                        changeCallBack: (value) => {
                          if (value != null)
                            {
                              streamController.sink.add('isHaveEdit:true'),
                              streamController.sink.add('refreshForm:true'),
                              if (childop == '')
                                {
                                  if (op == '')
                                    {
                                      baseConfig[key] =
                                          int.parse(value.toString())
                                    }
                                  else
                                    {
                                      baseConfig[key][op] =
                                          int.parse(value.toString())
                                    }
                                }
                              else
                                {
                                  baseConfig[key][op][childop] =
                                      int.parse(value.toString())
                                }
                            }
                        },
                      ),
                    ),
                    if (!isDisable)
                      Container(
                        width: 25,
                        // height: 35,
                        alignment: Alignment.center,
                        child: const Icon(Icons.chevron_right,
                            size: 24, color: Color.fromRGBO(179, 179, 179, 1)),
                      ),
                  ],
                ))
          ])));
}

Widget createSwitchIteTitile(
  context,
  key, {
  op = '',
  childop = '',
  required StreamController streamController,
  isEnd = false,
  sizeWith = '',
  isDisable = false,
}) {
  String ID = childop == ''
      ? op == ''
          ? key
          : op
      : childop;
  List<String> SwitchLable = ToggleSwitchLable[ID] ?? [];
  List<Map<String, dynamic>> conditionstOp = [];
  List<dynamic> initValueSwitch = [];

  initValueSwitch.add(childop == ''
      ? op == ''
          ? baseConfig[key].toString()
          : baseConfig[key][op].toString()
      : baseConfig[key][op][childop].toString());
  if (SwitchLable.isNotEmpty) {
    for (int index = 0; index < SwitchLable.length; index++) {
      conditionstOp.add({
        'text': SwitchLable[index],
        'name': SwitchLable[index],
        'label': SwitchLable[index],
        'value': index.toString()
      });
    }
  } else {
    conditionstOp.add({'text': '关闭', 'name': '关闭', 'label': '关闭', 'value': 0});
    conditionstOp.add({'text': '开启', 'name': '开启', 'label': '开启', 'value': 1});
  }
  return Padding(
      padding: isEnd
          ? const EdgeInsets.fromLTRB(0, 0, 0, 0)
          : const EdgeInsets.fromLTRB(0, 0, 0, 0),
      child: Container(
          width: sizeWith == '' ? 175.w : sizeWith,
          // // height: 35,
          padding: const EdgeInsets.fromLTRB(0, 5, 0, 5),
          decoration: const BoxDecoration(
            //背景
            color: Colors.transparent,
            //设置四周圆角 角度
            // borderRadius: BorderRadius.all(Radius.circular(0.0)),
            //设置四周边框
            border: null,
          ),
          child: Wrap(direction: Axis.horizontal,
              // spacing: 10.w,
              // runSpacing: 10.w,
              children: [
                SizedBox(
                    width: sizeWith == '' ? 175.w : sizeWith,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Expanded(
                          child: inputSelect(
                            isMultiple: false,
                            isNormalStyle: false,
                            showBorder: false,
                            contentPadding:
                                const EdgeInsets.fromLTRB(10, 10, 0, 0),
                            title: '',
                            isDisable: isDisable,
                            borderColor: Colors.transparent,
                            optionsList: conditionstOp,
                            initValue: initValueSwitch,
                            changeCallBack: (value) => {
                              if (value != null)
                                {
                                  streamController.sink.add('isHaveEdit:true'),
                                  baseConfig[key] = int.parse(value.toString())
                                }
                            },
                          ),
                        ),
                        if (!isDisable)
                          Container(
                            width: 25,
                            // height: 35,
                            alignment: Alignment.center,
                            child: const Icon(Icons.chevron_right,
                                size: 24,
                                color: Color.fromRGBO(179, 179, 179, 1)),
                          ),
                      ],
                    ))
              ])));
}

Widget _createItemWidget(
  context,
  callValue,
  callKey,
  isEnabled,
  callBack, {
  isEnd = false,
  isDisable = false,
}) {
  // print('callKey:$callKey');
  var keyLimet = limitByKey[callKey] == null ? [] : [limitByKey[callKey]];
  Widget backContainer;
  bool isList = callValue is List;
  if (!isList) {
    backContainer = SizedBox(
      width: 375.w - 30 - 30 - 20 - 10.w - 80.w - 25.w,
      // height: 35,
      child: GestureDetector(
          onTap: () {
            if (!isEnabled) {
              Clipboard.setData(ClipboardData(text: callValue.toString()));
              SmartDialog.showToast(tr("copytip"));
            }
          },
          child: TextFormField(
              enabled: !isDisable && isEnabled,
              validator: (v) {
                if (callKey == "password" || callKey == 'pw') {
                  return null;
                }
                if (v == null || v.isEmpty) {
                  return tr('inpttip');
                }
                if (callKey == 'pw' && (v.length < 8 || v.length > 63)) {
                  return tr('inpttip.pw');
                }
                return null;
              },
              style: const TextStyle(
                  fontSize: 14, color: Color.fromRGBO(102, 102, 102, 1)),
              decoration: InputDecoration(
                isDense: true,
                contentPadding: const EdgeInsets.fromLTRB(10, 10, 0, 0),
                focusColor: Colors.transparent,
                border: InputBorder.none,
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(0.0),
                  borderSide:
                      const BorderSide(color: Colors.transparent, width: 0),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide:
                      const BorderSide(color: Colors.transparent, width: 1.0),
                  borderRadius: BorderRadius.circular(0.0),
                ),
                fillColor: Colors.transparent,
              ),
              textAlign: TextAlign.end,
              initialValue: callValue.toString(),
              keyboardType: callValue.runtimeType == int ||
                      callValue.runtimeType == double
                  ? const TextInputType.numberWithOptions(
                      decimal: true, signed: true)
                  : TextInputType.text,
              inputFormatters: callValue.runtimeType == int ||
                      callValue.runtimeType == double
                  ? [
                      FilteringTextInputFormatter.allow(
                          RegExp(r'^-?\d+\.?\d{0,2}')),
                      ...keyLimet
                    ]
                  : [...keyLimet],
              onSaved: (value) {
                callValue = value;
                callBack(callValue);
              },
              onChanged: (value) {
                callValue = value;
                callBack(callValue);
              })),
    );
  } else {
    backContainer = SizedBox(
      width: 375.w - 30 - 30 - 20 - 10.w - 80.w - 25.w,
      // height: 35,
      child: GestureDetector(
          onTap: () {
            if (!isEnabled) {
              Clipboard.setData(ClipboardData(text: callValue.toString()));
              SmartDialog.showToast(tr("copytip"));
            }
          },
          child: TextFormField(
              enabled: !isDisable && isEnabled,
              style: const TextStyle(
                  fontSize: 14, color: Color.fromRGBO(102, 102, 102, 1)),
              decoration: InputDecoration(
                isDense: true,
                contentPadding: const EdgeInsets.fromLTRB(10, 10, 0, 0),
                focusColor: Colors.transparent,
                border: InputBorder.none,
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(0.0),
                  borderSide:
                      const BorderSide(color: Colors.transparent, width: 1.0),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide:
                      const BorderSide(color: Colors.transparent, width: 1.0),
                  borderRadius: BorderRadius.circular(0.0),
                ),
                fillColor: Colors.transparent,
              ),
              textAlign: TextAlign.end,
              initialValue: getTaskScreen(callValue),
              onSaved: (value) {
                callValue = [];
                for (var VALUEelement in value!.split('.')) {
                  callValue.add(int.parse(VALUEelement));
                }
                callBack(callValue);
              },
              onChanged: (value) {
                callValue = [];
                for (var VALUEelement in value!.split('.')) {
                  callValue.add(int.parse(VALUEelement));
                }
                callBack(callValue);
              },
              validator: (v) {
                return validateip(v, callValue.length - 1);
              })),
    );
  }

  return Padding(
      padding: isEnd
          ? const EdgeInsets.fromLTRB(0, 0, 0, 0)
          : const EdgeInsets.fromLTRB(0, 0, 0, 0),
      child: Container(
          width: 375.w - 30 - 30,
          padding: const EdgeInsets.fromLTRB(0, 0, 0, 0),
          height: 56,
          decoration: BoxDecoration(
            //背景
            color: Colors.transparent,
            //设置四周圆角 角度
            // borderRadius: BorderRadius.all(Radius.circular(0.0)),
            //设置四周边框
            border: isEnd
                ? null
                : Border(
                    bottom: BorderSide(
                        width: 1, color: Theme.of(context).dividerColor)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 85.w,
                alignment: Alignment.centerLeft,
                child: Text(
                  tr(callKey.toString().toLowerCase()) == ""
                      ? callKey
                      : tr(callKey.toString().toLowerCase()),
                  textAlign: TextAlign.left,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'APPLE MID',
                    fontWeight: FontWeight.w500,
                    fontSize: showinglanguageCode == "en" ? 12 : 16.0,
                  ),
                  maxLines: 2,
                ),
              ),
              backContainer,
              if (!isDisable && isEnabled)
                Container(
                  width: 25,
                  // height: 35,
                  alignment: Alignment.center,
                  child: const Icon(Icons.chevron_right,
                      size: 24, color: Color.fromRGBO(179, 179, 179, 1)),
                ),
            ],
          )));
}

class groupConfigItem {
  String key;
  List<String> groupList;
  var showList;
  groupConfigItem(this.key, this.groupList, this.showList);
}

class configModeal {
  dynamic configValue;
  String configKey;
  configModeal(this.configKey, this.configValue);
}

List<Widget> eth_page(NFC_APConfig, context, StreamController streamController,
    configController configset, bool isOnLine) {
  baseConfig = NFC_APConfig;
  print(NFC_APConfig);
  List<Widget> card_Children = [];

  List<Widget> card_GroundChildren = [];
  List<String> configKeyList = baseConfig.keys.toList();

  List<String> basePase = [
    "uptime",
    "Uptime",
    "Upflag",
    "upflag",
    "stepMotorType",
    "wr",
    "msgVersion",
    "rD",
    "rT",
    "uptime",
    "kongbus",
    "WR",
    "wr",
  ];

  // if (baseConfig['model'] != null && baseConfig['model'].contains('MK4511')) {
  //   basePase.remove('kongbus');
  //   basePase.remove('bd');
  //   basePase.remove('py');
  //   basePase.remove('sb');
  // }

  passKey = [...basePase];

  // mutiFunc		int	是	RW	DA/X 功能选择, 0 所有功能禁止, 1 作为 DA 功能, 2 作为步进电机功能, 下拉列表显示
  // stepMotorType		int	否	RW	"步进电机类型, 下拉列表显示
  // 0.未初始化(不可用);
  // 1. 4相4拍单4拍(未支持);
  // 2. 4相4拍双4拍(未支持),
  // 3. 4相8拍"
  // stepMotorFreq		int	是	RW	步进电机周期, 范围 1 - 1000, 单位毫秒
  // stepMotorStep		int	是	RW	步进电机运动步数, 正负代表运行方向
  // X8		int	是	RW	作为 DA 功能时, 为设置的 DA 输出, 0 断开, 1 导通; 作为步进电机功能时, 为设置行走电平周期, 范围 0-255
  // X9		int	是	RW	作为 DA 功能时, 为设置的 DA 输出, 0 断开, 1 导通; 作为步进电机功能时, 为设置行走电平周期, 范围 0-255
  // X10		int	是	RW	作为 DA 功能时, 为设置的 DA 输出, 0 断开, 1 导通; 作为步进电机功能时, 为设置行走电平周期, 范围 0-255
  // X11		int	是	RW	作为 DA 功能时, 为设置的 DA 输出, 0 断开, 1 导通; 作为步进电机功能时, 为设置行走电平周期, 范围 0-255

  List<String> outLineHiddeKey = [
    'DI1',
    'DI2',
    'DI3',
    'DI4',
    'AI5',
    // 'AO6',
    // 'DO7',
    'DA8',
    'DA9',
    'DA10',
    'DA11'
  ];
  var groupKey = {
    '基础配置': {
      'showList': [],
      'limitKey': [
        'model',
        'sn',
        'ver',
        'slaveAddr',
        'TR',
        'err',
        'msgVersion',
        'upflag',
        'uptime',
      ]
    },
    '输入输出': {
      'showList': [],
      'limitKey': [
        'ai',
        'ao',
        'forceTime',
        'forceEn',
        'DI1',
        'DI2',
        'DI3',
        'DI4',
        'AI5',
        'AO6',
        'DO7',
        'mutiFunc',
        'X8',
        'X9',
        'X10',
        'X11',
        'stepMotorType',
        'stepMotorFreq',
        'stepMotorStep',
      ]
    },
    '传感器': {
      'showList': [],
      'limitKey': ['temp', 'humi']
    },
  };

  // print(basePase);
  for (var configKey in configKeyList) {
    for (var group in groupKey.keys) {
      if (baseConfig[configKey].runtimeType.toString() !=
              '_InternalLinkedHashMap<String, dynamic>' &&
          (!basePase.contains(configKey) &&
              !basePase.contains(configKey.toLowerCase())) &&
          groupKey[group]!['limitKey']!.contains(configKey)) {
        groupKey[group]!['showList']?.add(configKey);
      }
    }
  }
  for (var group in groupKey.keys) {
    for (var element in groupKey[group]!['showList']!) {
      passKey.add(element);
    }
  }

  createPage(element, styleSet) {
    var keyLimet = limitByKey[element] == null ? [] : [limitByKey[element]];
    print('$element :  $keyLimet');
    int flexWidth = styleSet ? 80 + 30 : 80;
    Widget element_Widget = Container(
        margin: styleSet ? const EdgeInsets.fromLTRB(15, 0, 15, 0) : null,
        padding: baseConfig[element].runtimeType.toString() !=
                '_InternalLinkedHashMap<String, dynamic>'
            ? !styleSet
                ? const EdgeInsets.fromLTRB(15, 10, 15, 10)
                : const EdgeInsets.fromLTRB(0, 10, 0, 10)
            : const EdgeInsets.fromLTRB(0, 0, 0, 15),
        width: 375.w - 30,
        decoration: baseConfig[element].runtimeType.toString() !=
                '_InternalLinkedHashMap<String, dynamic>'
            ? !styleSet
                ? BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                  )
                : BoxDecoration(
                    color: Colors.white,
                    border: Border(
                        bottom: BorderSide(
                            width: 1, color: Theme.of(context).dividerColor)),
                  )
            : null,
        child: Wrap(
            direction: Axis.horizontal,
            alignment: WrapAlignment.spaceBetween,
            runAlignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: baseConfig[element].runtimeType.toString() ==
                        '_InternalLinkedHashMap<String, dynamic>'
                    ? 375.w
                    : tr(element).length * 18 > 375.w / 2
                        ? 375.w / 2
                        : tr(element).length * 18,
                child: Text(
                  tr(element.toString().toLowerCase()) +
                      (baseConfig[element].runtimeType.toString() ==
                              '_InternalLinkedHashMap<String, dynamic>'
                          ? tr("configtitle")
                          : ''),
                  style: baseConfig[element].runtimeType.toString() ==
                          '_InternalLinkedHashMap<String, dynamic>'
                      ? TextStyle(
                          // 文字颜色
                          color: Theme.of(context).colorScheme.secondary,
                          fontFamily: 'APPLE MID',
                          // none 不显示装饰线条，underline 字体下方，overline 字体上方，lineThrough穿过文字
                          decoration: TextDecoration.none,
                          // solid 直线，double 双下划线，dotted 虚线，dashed 点下划线，wavy 波浪线
                          decorationStyle: TextDecorationStyle.solid,
                          // 装饰线的颜色
                          decorationColor:
                              Theme.of(context).colorScheme.secondary,
                          // 文字大小
                          fontSize: 18.0,
                          // normal 正常，italic 斜体
                          fontStyle: FontStyle.normal,
                          // 字体的粗细
                          fontWeight: FontWeight.w500,
                          // 文字间的宽度
                          letterSpacing: 1.0,
                          // 文本行与行的高度，作为字体大小的倍数（取值1~2，如1.2）
                          height: 1,
                          // overflow: TextOverflow.ellipsis,
                          //对齐文本的水平线:
                          //TextBaseline.alphabetic：文本基线是标准的字母基线
                          //TextBaseline.ideographic：文字基线是表意字基线；
                          //如果字符本身超出了alphabetic 基线，那么ideograhpic基线位置在字符本身的底部。
                          textBaseline: TextBaseline.alphabetic)
                      : TextStyle(
                          // 文字颜色
                          color: Colors.black,
                          fontFamily: 'APPLE MID',
                          // none 不显示装饰线条，underline 字体下方，overline 字体上方，lineThrough穿过文字
                          decoration: TextDecoration.none,
                          // solid 直线，double 双下划线，dotted 虚线，dashed 点下划线，wavy 波浪线
                          decorationStyle: TextDecorationStyle.solid,
                          // 装饰线的颜色
                          decorationColor:
                              Theme.of(context).colorScheme.secondary,
                          // 文字大小
                          fontSize: showinglanguageCode == "en" ? 12 : 16.0,
                          // normal 正常，italic 斜体
                          fontStyle: FontStyle.normal,
                          // 字体的粗细
                          fontWeight: FontWeight.w500,
                          // 文字间的宽度
                          letterSpacing: 1.0,
                          // 文本行与行的高度，作为字体大小的倍数（取值1~2，如1.2）
                          height: 1,
                          overflow: TextOverflow.ellipsis,
                          //对齐文本的水平线:
                          //TextBaseline.alphabetic：文本基线是标准的字母基线
                          //TextBaseline.ideographic：文字基线是表意字基线；
                          //如果字符本身超出了alphabetic 基线，那么ideograhpic基线位置在字符本身的底部。
                          textBaseline: TextBaseline.alphabetic),
                ),
              ),
              baseConfig[element].runtimeType.toString() !=
                      '_InternalLinkedHashMap<String, dynamic>'
                  ? ToggleSwitchLable[element] != null
                      ? Container(
                          width: 375.w - tr(element).length * 18 - flexWidth,
                          color: Colors.white,
                          child: createSwitchIteTitile(context, element,
                              streamController: streamController,
                              isDisable:
                                  isOnLine && outLineHiddeKey.contains(element),
                              sizeWith:
                                  375.w - tr(element).length * 18 - flexWidth))
                      : seletOpByKey[element] != null
                          ? Container(
                              width:
                                  375.w - tr(element).length * 18 - flexWidth,
                              height: 43,
                              color: Colors.white,
                              child: Row(
                                children: [
                                  Expanded(
                                    // width: 165.w,
                                    child: inputSelect(
                                      isMultiple: false,
                                      isNormalStyle: false,
                                      showBorder: false,
                                      contentPadding: const EdgeInsets.fromLTRB(
                                          10, 10, 0, 0),
                                      isDisable: isOnLine &&
                                              outLineHiddeKey
                                                  .contains(element) ||
                                          disableKey.contains(
                                              element.toString().toLowerCase()),
                                      title: '',
                                      optionsList: seletOpByKey[element]!,
                                      initValue: [
                                        baseConfig[element].toString()
                                      ],
                                      changeCallBack: (val) => {
                                        if (val != null &&
                                            val.toString() != '[]')
                                          {
                                            baseConfig[element] =
                                                int.parse(val.toString()),
                                            if (element == 'mutiFunc')
                                              {
                                                if (baseConfig['X8'] != null)
                                                  {baseConfig['X8'] = 0},
                                                if (baseConfig['X9'] != null)
                                                  {baseConfig['X9'] = 0},
                                                if (baseConfig['X10'] != null)
                                                  {baseConfig['X10'] = 0},
                                                if (baseConfig['X11'] != null)
                                                  {baseConfig['X11'] = 0},
                                                streamController.sink
                                                    .add('refreshForm:true'),
                                              }
                                          }
                                      },
                                    ),
                                  ),
                                  if (!disableKey.contains(
                                          element.toString().toLowerCase()) &&
                                      !(isOnLine &&
                                          outLineHiddeKey.contains(element)))
                                    Container(
                                      width: 25,
                                      // height: 35,
                                      alignment: Alignment.center,
                                      child: const Icon(Icons.chevron_right,
                                          size: 24,
                                          color:
                                              Color.fromRGBO(179, 179, 179, 1)),
                                    ),
                                ],
                              ))
                          : Container(
                              width:
                                  375.w - tr(element).length * 18 - flexWidth,
                              color: Colors.white,
                              height: 43,
                              child: Row(
                                children: [
                                  Expanded(
                                      // width: 165.w,
                                      child: GestureDetector(
                                    onTap: () {
                                      if (disableKey.contains(
                                          element.toString().toLowerCase())) {
                                        Clipboard.setData(ClipboardData(
                                            text: baseConfig[element]
                                                .toString()));
                                        SmartDialog.showToast(tr("copytip"));
                                      }
                                    },
                                    child: ['X8', 'X9', 'X10', 'X11'].contains(element) &&
                                            baseConfig['mutiFunc'] != null &&
                                            baseConfig['mutiFunc'] == 1
                                        ? inputSelect(
                                            isMultiple: false,
                                            isNormalStyle: false,
                                            showBorder: false,
                                            contentPadding:
                                                const EdgeInsets.fromLTRB(
                                                    10, 10, 0, 0),
                                            title: '',
                                            borderColor: Colors.transparent,
                                            optionsList: [
                                              {
                                                'text': tr('mutiFunc0'),
                                                'name': tr('mutiFunc0'),
                                                'label': tr('mutiFunc0'),
                                                'value': 0
                                              },
                                              {
                                                'text': tr('mutiFunc1'),
                                                'name': tr('mutiFunc1'),
                                                'label': tr('mutiFunc1'),
                                                'value': 1
                                              }
                                            ],
                                            initValue: [
                                              baseConfig[element].toString()
                                            ],
                                            changeCallBack: (value) => {
                                              if (value != null)
                                                {
                                                  streamController.sink
                                                      .add('isHaveEdit:true'),
                                                  baseConfig[element] =
                                                      int.parse(
                                                          value.toString())
                                                }
                                            },
                                          )
                                        : TextFormField(
                                            validator: (v) {
                                              if (v == null || v.isEmpty) {
                                                return tr('self.input');
                                              }
                                              return null;
                                            },
                                            style: const TextStyle(
                                                fontSize: 14,
                                                color: Color.fromRGBO(
                                                    102, 102, 102, 1)),
                                            enabled:
                                                !disableKey.contains(element.toString().toLowerCase()) &&
                                                    !(isOnLine &&
                                                        outLineHiddeKey
                                                            .contains(element)),
                                            // maxLength: 10,
                                            decoration: InputDecoration(
                                              isDense: true,
                                              border: InputBorder.none,
                                              counterText: '',
                                              contentPadding: !disableKey
                                                          .contains(element
                                                              .toString()
                                                              .toLowerCase()) &&
                                                      !(isOnLine &&
                                                          outLineHiddeKey
                                                              .contains(
                                                                  element))
                                                  ? const EdgeInsets.fromLTRB(
                                                      10, 10, 0, 10)
                                                  : const EdgeInsets.fromLTRB(
                                                      10, 10, 10, 10),
                                              focusColor: Colors.transparent,
                                              enabledBorder: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(0.0),
                                                borderSide: const BorderSide(
                                                    color: Colors.transparent,
                                                    width: 0),
                                              ),
                                              focusedBorder: OutlineInputBorder(
                                                borderSide: const BorderSide(
                                                    color: Colors.transparent,
                                                    width: 0),
                                                borderRadius:
                                                    BorderRadius.circular(0.0),
                                              ),
                                              fillColor: Colors.transparent,
                                            ),
                                            textAlign: TextAlign.end,
                                            initialValue:
                                                baseConfig[element].toString(),
                                            inputFormatters: baseConfig[element]
                                                            .runtimeType ==
                                                        int ||
                                                    intSetKeys
                                                        .contains(element) ||
                                                    doubleSetKeys
                                                        .contains(element)
                                                ? [
                                                    // FilteringTextInputFormatter.deny(RegExp(r'^-')),
                                                    // FilteringTextInputFormatter
                                                    //     .allow(RegExp(
                                                    //         r'^-?\d*\.?\d{0,2}')),
                                                    ...keyLimet,
                                                  ]
                                                : [...keyLimet],
                                            keyboardType: baseConfig[element]
                                                            .runtimeType ==
                                                        int ||
                                                    intSetKeys.contains(element) ||
                                                    doubleSetKeys.contains(element)
                                                ? const TextInputType.numberWithOptions(decimal: true, signed: true)
                                                : TextInputType.text,
                                            onSaved: (value) {
                                              try {
                                                if (intSetKeys
                                                    .contains(element)) {
                                                  baseConfig[element] =
                                                      int.parse(
                                                          value.toString());
                                                } else if (doubleSetKeys
                                                    .contains(element)) {
                                                  baseConfig[element] =
                                                      double.parse(
                                                          value.toString());
                                                } else {
                                                  baseConfig[element] = value;
                                                }
                                                streamController.sink
                                                    .add('isHaveEdit:true');
                                              } catch (e) {
                                                streamController.sink
                                                    .add('isHaveEdit:true');
                                              }
                                            },
                                            onChanged: (value) {
                                              try {
                                                if (intSetKeys
                                                    .contains(element)) {
                                                  baseConfig[element] =
                                                      int.parse(
                                                          value.toString());
                                                } else if (doubleSetKeys
                                                    .contains(element)) {
                                                  baseConfig[element] =
                                                      double.parse(
                                                          value.toString());
                                                } else {
                                                  baseConfig[element] = value;
                                                }
                                                streamController.sink
                                                    .add('isHaveEdit:true');
                                              } catch (e) {
                                                streamController.sink
                                                    .add('isHaveEdit:true');
                                              }
                                            }),
                                  )),
                                  if (!disableKey.contains(
                                          element.toString().toLowerCase()) &&
                                      !(isOnLine &&
                                          outLineHiddeKey.contains(element)))
                                    Container(
                                      width: 25,
                                      // height: 35,
                                      alignment: Alignment.center,
                                      child: const Icon(Icons.chevron_right,
                                          size: 24,
                                          color:
                                              Color.fromRGBO(179, 179, 179, 1)),
                                    ),
                                ],
                              ))
                  : Container()
            ]));
    List<Widget> formWidget_Item = [];

    if (baseConfig[element].runtimeType.toString() ==
        '_InternalLinkedHashMap<String, dynamic>') {
      List<String> showKeys;
      if (element == 'pid' && baseConfig[element]['en'].toString() == '0') {
        showKeys = ['en'];
      } else {
        showKeys = baseConfig[element].keys.toList();
      }

      int nowIndex = 0;
      int keysIndex = showKeys.where((key) => !basePase.contains(key)).length;
      for (var formItem in showKeys.where((key) => !basePase.contains(key))) {
        nowIndex++;
        if (intSetKeys.contains(formItem.toLowerCase()) ||
            intSetKeys.contains(formItem) ||
            doubleSetKeys.contains(formItem.toLowerCase()) ||
            doubleSetKeys.contains(formItem)) {
          if (ToggleSwitchLable[formItem] != null ||
              seletOpByKey[formItem] != null) {
            formWidget_Item.add(createSwitchItem(context, element,
                op: formItem,
                streamController: streamController,
                isEnd: keysIndex == nowIndex,
                isDisable: isOnLine && outLineHiddeKey.contains(formItem),
                selectOp: seletOpByKey[formItem]));
          } else {
            formWidget_Item.add(_createItemWidget(
              context,
              baseConfig[element][formItem],
              formItem,
              !disableKey.contains(formItem.toString().toLowerCase()),
              (back) {
                baseConfig[element][formItem] = back.indexOf('.') != -1
                    ? double.parse(back!)
                    : int.parse(back!);
                streamController.sink.add('isHaveEdit:true');
              },
              isEnd: keysIndex == nowIndex,
              isDisable: isOnLine && outLineHiddeKey.contains(formItem),
            ));
          }
          ;
        } else {
          switch (baseConfig[element][formItem].runtimeType) {
            case List<dynamic>:
              formWidget_Item.add(_createItemWidget(
                  context,
                  baseConfig[element][formItem],
                  formItem,
                  !disableKey.contains(formItem.toString().toLowerCase()),
                  (back) {
                baseConfig[element][formItem] = back;
                streamController.sink.add('isHaveEdit:true');
              }, isEnd: keysIndex == nowIndex));
              break;
            case int:
              if (ToggleSwitchLable[formItem] != null ||
                  seletOpByKey[formItem] != null) {
                formWidget_Item.add(createSwitchItem(context, element,
                    op: formItem,
                    streamController: streamController,
                    isEnd: keysIndex == nowIndex,
                    isDisable: isOnLine && outLineHiddeKey.contains(formItem),
                    selectOp: seletOpByKey[formItem]));
              } else {
                formWidget_Item.add(_createItemWidget(
                  context,
                  baseConfig[element][formItem],
                  formItem,
                  !disableKey.contains(formItem.toString().toLowerCase()),
                  (back) {
                    baseConfig[element][formItem] = int.parse(back!);
                    streamController.sink.add('isHaveEdit:true');
                  },
                  isEnd: keysIndex == nowIndex,
                  isDisable: isOnLine && outLineHiddeKey.contains(formItem),
                ));
              }
              break;
            case String:
              formWidget_Item.add(_createItemWidget(
                context,
                baseConfig[element][formItem],
                formItem,
                !disableKey.contains(formItem.toString().toLowerCase()),
                (back) {
                  baseConfig[element][formItem] = back;
                  streamController.sink.add('isHaveEdit:true');
                },
                isEnd: keysIndex == nowIndex,
                isDisable: isOnLine && outLineHiddeKey.contains(formItem),
              ));
              break;
            default:
          }

          if (baseConfig[element][formItem].runtimeType.toString() ==
              '_InternalLinkedHashMap<String, dynamic>') {
            formWidget_Item.add(Container(
              alignment: Alignment.centerLeft,
              child: Padding(
                  padding: const EdgeInsets.fromLTRB(0, 25, 25, 15),
                  child: Text(
                    formItem.toString().toLowerCase(),
                    style:
                        const TextStyle(fontFamily: 'APPLE MID', fontSize: 16),
                  ).tr()),
            ));

            int nowKidIndex = 0;
            int keysKidIndex = baseConfig[element][formItem].keys.length;

            for (var formItemNext in baseConfig[element][formItem].keys) {
              nowKidIndex++;
              switch (baseConfig[element][formItem][formItemNext].runtimeType) {
                case List<dynamic>:
                  formWidget_Item.add(_createItemWidget(
                      context,
                      baseConfig[element][formItem][formItemNext],
                      formItemNext,
                      !disableKey.contains(
                          formItemNext.toString().toLowerCase()), (back) {
                    baseConfig[element][formItem][formItemNext] = back;
                    streamController.sink.add('isHaveEdit:true');
                  },
                      isDisable:
                          isOnLine && outLineHiddeKey.contains(formItemNext),
                      isEnd: keysIndex == nowIndex &&
                          nowKidIndex == keysKidIndex));
                  break;
                case int:
                  if (formItemNext == 'authmode') {
                    formWidget_Item.add(createSwitchItem(context, element,
                        op: formItem,
                        childop: formItemNext,
                        streamController: streamController,
                        isDisable:
                            isOnLine && outLineHiddeKey.contains(formItemNext),
                        isEnd: keysIndex == nowIndex &&
                            nowKidIndex == keysKidIndex));
                  } else if (ToggleSwitchLable[formItemNext] != null ||
                      seletOpByKey[formItemNext] != null) {
                    formWidget_Item.add(createSwitchItem(context, element,
                        op: formItem,
                        childop: formItemNext,
                        streamController: streamController,
                        isEnd: keysIndex == nowIndex &&
                            nowKidIndex == keysKidIndex,
                        isDisable:
                            isOnLine && outLineHiddeKey.contains(formItemNext),
                        selectOp: seletOpByKey[formItemNext]));
                  } else {
                    formWidget_Item.add(_createItemWidget(
                        context,
                        baseConfig[element][formItem][formItemNext],
                        formItemNext,
                        !disableKey.contains(
                            formItemNext.toString().toLowerCase()), (back) {
                      baseConfig[element][formItem][formItemNext] =
                          int.parse(back);
                      streamController.sink.add('isHaveEdit:true');
                    },
                        isDisable:
                            isOnLine && outLineHiddeKey.contains(formItemNext),
                        isEnd: keysIndex == nowIndex &&
                            nowKidIndex == keysKidIndex));
                  }
                  break;
                case String:
                  formWidget_Item.add(_createItemWidget(
                      context,
                      baseConfig[element][formItem][formItemNext],
                      formItemNext,
                      !disableKey.contains(
                          formItemNext.toString().toLowerCase()), (back) {
                    baseConfig[element][formItem][formItemNext] = back;
                    streamController.sink.add('isHaveEdit:true');
                  },
                      isDisable:
                          isOnLine && outLineHiddeKey.contains(formItemNext),
                      isEnd: keysIndex == nowIndex &&
                          nowKidIndex == keysKidIndex));
                  break;
                default:
              }
            }
          }
        }
      }
    } else {}
    Widget element_FormWidget = Container(
        margin: !styleSet
            ? const EdgeInsets.fromLTRB(0, 0, 0, 20)
            : const EdgeInsets.fromLTRB(0, 0, 0, 0),
        padding: const EdgeInsets.all(0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius:
              !styleSet ? BorderRadius.circular(10) : BorderRadius.circular(0),
        ),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(15, 0, 15, 0),
            child: Column(
              children: formWidget_Item,
            ),
          ),
        ));
    !styleSet
        ? card_Children.add(Column(
            textDirection: TextDirection.ltr,
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [element_Widget, element_FormWidget],
          ))
        : card_GroundChildren.add(Column(
            textDirection: TextDirection.ltr,
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [element_Widget, element_FormWidget],
          ));
  }

  for (var element in configKeyList) {
    if (passKey.contains(element.toLowerCase()) || passKey.contains(element)) {
      continue;
    }
    createPage(element, false);
  }

  for (var group in groupKey.keys) {
    if (groupKey[group]!['showList']!.isNotEmpty) {
      card_GroundChildren = [];
      card_Children.add(Column(
        textDirection: TextDirection.ltr,
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            group.toString().toLowerCase(),
            style: TextStyle(
                // 文字颜色
                color: Theme.of(context).colorScheme.secondary,
                fontFamily: 'APPLE MID',
                // none 不显示装饰线条，underline 字体下方，overline 字体上方，lineThrough穿过文字
                decoration: TextDecoration.none,
                // solid 直线，double 双下划线，dotted 虚线，dashed 点下划线，wavy 波浪线
                decorationStyle: TextDecorationStyle.solid,
                // 装饰线的颜色
                decorationColor: Theme.of(context).colorScheme.secondary,
                // 文字大小
                fontSize: 18.0,
                // normal 正常，italic 斜体
                fontStyle: FontStyle.normal,
                // 字体的粗细
                fontWeight: FontWeight.w500,
                // 文字间的宽度
                letterSpacing: 1.0,
                // 文本行与行的高度，作为字体大小的倍数（取值1~2，如1.2）
                height: 1,
                // overflow: TextOverflow.ellipsis,
                //对齐文本的水平线:
                //TextBaseline.alphabetic：文本基线是标准的字母基线
                //TextBaseline.ideographic：文字基线是表意字基线；
                //如果字符本身超出了alphabetic 基线，那么ideograhpic基线位置在字符本身的底部。
                textBaseline: TextBaseline.alphabetic),
          ).tr(),
          const SizedBox(
            height: 15,
          )
        ],
      ));
      for (var element in groupKey[group]!['showList']!) {
        if (basePase.contains(element) ||
            basePase.contains(element.toLowerCase())) {
          break;
        }
        createPage(element, true);
      }
      if (card_GroundChildren.isNotEmpty) {
        card_Children.add(Container(
            margin: const EdgeInsets.fromLTRB(0, 0, 0, 20),
            padding: const EdgeInsets.fromLTRB(0, 0, 0, 0),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              children: [...card_GroundChildren],
            )));
      }
    }
  }
  return card_Children;
}

class pageItem extends StatefulWidget {
  var NFC_APConfig;
  StreamController streamController;
  pageItem(
      {super.key, required this.NFC_APConfig, required this.streamController});

  @override
  State<pageItem> createState() => _pageItemState();
}

class _pageItemState extends State<pageItem> {
  @override
  Widget build(BuildContext context) {
    return Container();
  }
}
