import 'dart:async';

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:kong/views/page/FormValidate/unit.dart';
import 'package:kong/views/public/toggleSwitch.dart';
import 'package:kong/views/public/inputSelect.dart';
import 'com/configType.dart';
import 'unit.dart';

Widget createSwitchItem(context, nFC_APConfig, key,
    {op = '', childop = '', required StreamController streamController,isEnd = false}) {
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
          ? nFC_APConfig[key].toString()
          : nFC_APConfig[key][op].toString()
      : nFC_APConfig[key][op][childop].toString());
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
      padding: isEnd ? const EdgeInsets.fromLTRB(0, 10, 0, 0) : const EdgeInsets.fromLTRB(0, 10, 0, 10),
      child: Container(
          width: 375.w - 30 - 30,
          padding: const EdgeInsets.fromLTRB(0, 0, 0, 10),
          decoration: BoxDecoration(
            //背景
            color: Colors.transparent,
            //设置四周圆角 角度
            // borderRadius: BorderRadius.all(Radius.circular(0.0)),
            //设置四周边框
            border: isEnd ? null:Border(
                bottom: BorderSide(
                    width: 1, color: Theme.of(context).dividerColor)),
          ),
          child: Wrap(
            direction: Axis.horizontal,
            spacing: 10.w,
            runSpacing: 10.w,
            children:  [
                Container(
                  width: 80.w,
                  height: 35,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    tr(op) == ""
                        ? key == 'TR'
                            ? '状态'
                            : op
                        : tr(op),
                    textAlign: TextAlign.left,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 14.0),
                    maxLines: 2,
                  ),
                ),
                SizedBox(
                    width: 375.w - 30 - 30 - 20 - 10.w - 80.w,
                    child: Row(
                      mainAxisAlignment:MainAxisAlignment.end,
                      children: [
                        SizedBox(
                          width: 165.w,
                          child: inputSelect(
                            isMultiple: false,
                            isNormalStyle: false,
                            showBorder: false,
                            title: '',
                            optionsList: conditionstOp,
                            initValue: initValueSwitch,
                            changeCallBack: (value) => {
                              if (value != null)
                                {
                                  streamController.sink.add('isHaveEdit:true'),
                                  if (childop == '')
                                    {
                                      if (op == '')
                                        {
                                          nFC_APConfig[key] =
                                              int.parse(value.toString())
                                        }
                                      else
                                        {
                                          nFC_APConfig[key][op] =
                                              int.parse(value.toString())
                                        }
                                    }
                                  else
                                    {
                                      nFC_APConfig[key][op][childop] =
                                          int.parse(value.toString())
                                    }
                                }
                            },
                          ),
                        ),
                        Container(
                                width: 25.w,
                                height: 35,
                                alignment: Alignment.center,
                                child:
                                    const Icon(Icons.chevron_right, size: 16),
                              ),
                      ],
                    ))
              ])));

  //       Column(
  //         textDirection: TextDirection.rtl,
  //         crossAxisAlignment: CrossAxisAlignment.start,
  //         mainAxisSize: MainAxisSize.min,
  //         children: [
  //           inputSelect(
  //  isRequired: true,
  //       isMultiple: false,
  //       isNormalStyle: false,
  //       isNormalStyleTextAlign: TextAlign.end,
  //       textColor:  Colors.black,
  //       showBorder: false,
  //   title: '',
  //   optionsList: conditionstOp,
  //   initValue: initValueSwitch,
  //   changeCallBack: (value) => {
  //     if (value != null)
  //       {

  //         if (childop == '') {
  //                     if (op == '') {
  //                       nFC_APConfig[key] = int.parse(value.toString())
  //                     } else {
  //                       nFC_APConfig[key][op] = int.parse(value.toString())
  //                     }
  //                   } else {
  //                     nFC_APConfig[key][op][childop] = int.parse(value.toString())
  //                   }
  //       }
  //   },
  // ),
  // if (SwitchLable.length < 3)
  //   ToggleSwitch(
  //       initialLabelIndex: childop == ''
  //           ? op == ''
  //               ? nFC_APConfig[key]
  //               : nFC_APConfig[key][op]
  //           : nFC_APConfig[key][op][childop],
  //       onToggle: (value) {
  //         streamController.sink.add('isHaveEdit:true');
  //         if (childop == '') {
  //           if (op == '') {
  //             nFC_APConfig[key] = value;
  //           } else {
  //             nFC_APConfig[key][op] = value;
  //           }
  //         } else {
  //           nFC_APConfig[key][op][childop] = value;
  //         }
  //       },
  //       activeBgColor:
  //           Theme.of(context).colorScheme.secondary,
  //       activeTextColor: Colors.white,
  //       icons: [],
  //       inactiveBgColor:
  //           Theme.of(context).unselectedWidgetColor,
  //       inactiveTextColor: Colors.white,
  //       labels: SwitchLable.length > 0
  //           ? SwitchLable
  //           : ["关闭", "开启"]),
  // if (SwitchLable.length >= 3)
  //   Container(
  //     child: SizedBox(
  //       width: double.infinity,
  //       child: inputSelect(
  //         isNormalStyle: false,
  //         isMultiple: false,
  //         title: '',
  //         optionsList: conditionstOp,
  //         initValue: initValueSwitch,
  //         changeCallBack: (value) => {
  //           streamController.sink.add('isHaveEdit:true'),
  //           if (childop == '')
  //             {
  //               streamController.sink.add('isHaveEdit:true'),
  //               if (op == '')
  //                 {
  //                   nFC_APConfig[key] =
  //                       int.parse(value.toString())
  //                 }
  //               else
  //                 {
  //                   nFC_APConfig[key][op] =
  //                       int.parse(value.toString())
  //                 }
  //             }
  //           else
  //             {
  //               streamController.sink.add('isHaveEdit:true'),
  //               nFC_APConfig[key][op][childop] =
  //                   int.parse(value.toString())
  //             }
  //         },
  //       ),
  //     ),
  //   )

  //     ],
  //   ),
  // ),
  // if (SwitchLable.length >= 3)
  //   Container(
  //     width: 25.w,
  //     height: 35,
  //     alignment: Alignment.centerLeft,
  //     child: const Icon(Icons.chevron_right, size: 16),
  //   ),
  // ],
  // )));
}

Widget _createItemWidget(context, callValue, callKey, callBack,{ isEnd = false}) {
  Widget backContainer;
  bool isList = callValue is List;
  if (!isList) {
    backContainer = SizedBox(
      width: 375.w - 30 - 30 - 20 - 10.w - 80.w - 25.w - 15,
      child: TextFormField(
          decoration: InputDecoration(
            isDense: true,
            contentPadding: const EdgeInsets.fromLTRB(10, 10, 10, 0),
            focusColor: Colors.transparent,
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
          initialValue: callValue.toString(),
          keyboardType:
              callValue.runtimeType == int || callValue.runtimeType == double
                  ? TextInputType.number
                  : TextInputType.text,
          onSaved: (value) {
            callValue = value;
            callBack(callValue);
          },
          onChanged: (value) {
            callValue = value;
            callBack(callValue);
          }),
    );
  } else {
    backContainer = SizedBox(
      width: 375.w - 30 - 30 - 20 - 10.w - 80.w - 25.w - 15,
      child: TextFormField(
          decoration: InputDecoration(
            isDense: true,
            contentPadding: const EdgeInsets.fromLTRB(10, 10, 10, 0),
            focusColor: Colors.transparent,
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
          }),
    );
  }

  return Padding(
      padding: isEnd ? const EdgeInsets.fromLTRB(0, 10, 0, 0) : const EdgeInsets.fromLTRB(0, 10, 0, 10),
      child: Container(
        width: 375.w - 30 - 30,
          padding: const EdgeInsets.fromLTRB(0, 0, 0, 10),
          decoration: BoxDecoration(
            //背景
            color: Colors.transparent,
            //设置四周圆角 角度
            // borderRadius: BorderRadius.all(Radius.circular(0.0)),
            //设置四周边框
            border: isEnd ? null : Border(
                bottom: BorderSide(
                    width: 1, color: Theme.of(context).dividerColor)),
          ),
          child: Wrap(
            direction: Axis.horizontal,
            spacing: 10.w,
            runSpacing: 10.w,
            children: [
              Container(
                width: 80.w,
                height: 35,
                alignment: Alignment.centerLeft,
                child: Text(
                  tr(callKey) == "" ? callKey : tr(callKey),
                  textAlign: TextAlign.left,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 14.0),
                  maxLines: 2,
                ),
              ),
              backContainer,
              Container(
                width: 25.w,
                height: 35,
                alignment: Alignment.center,
                child: const Icon(Icons.chevron_right, size: 16),
              ),
            ],
          )));
}

class configModeal {
  dynamic configValue;
  String configKey;
  configModeal(this.configKey, this.configValue);
}

List<Widget> eth_page(
    NFC_APConfig, context, StreamController streamController) {
  List<Widget> card_Children = [];
  const intConstKey = ['db', 'intv'];
  for (var element in NFC_APConfig.keys) {
    const passKey = ["uptime", "sn", "version", "upflag", "kongbus"];
    if (passKey.contains(element.toLowerCase())) {
      continue;
    }
    if (element == 'sn') {
      continue;
    }
    if (element == 'version') {
      continue;
    }

    Widget element_Widget = Container(
        padding: NFC_APConfig[element].runtimeType.toString() !=
                '_InternalLinkedHashMap<String, dynamic>'
            ? const EdgeInsets.fromLTRB(15, 10, 15, 10)
            : const EdgeInsets.fromLTRB(0, 0, 0, 15),
        width: 375.w - 30,
        decoration: NFC_APConfig[element].runtimeType.toString() !=
                '_InternalLinkedHashMap<String, dynamic>'
            ? BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
              )
            : null,
        child: Wrap(
            direction: Axis.horizontal,
            alignment: WrapAlignment.spaceBetween,
            runAlignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                tr(element) +
                    (NFC_APConfig[element].runtimeType.toString() ==
                            '_InternalLinkedHashMap<String, dynamic>'
                        ? "配置"
                        : ''),
                style: NFC_APConfig[element].runtimeType.toString() ==
                        '_InternalLinkedHashMap<String, dynamic>'
                    ? TextStyle(
                        // 文字颜色
                        color: Theme.of(context).colorScheme.secondary,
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
                        fontWeight: FontWeight.bold,
                        // 文字间的宽度
                        letterSpacing: 1.0,
                        // 文本行与行的高度，作为字体大小的倍数（取值1~2，如1.2）
                        height: 1,
                        //对齐文本的水平线:
                        //TextBaseline.alphabetic：文本基线是标准的字母基线
                        //TextBaseline.ideographic：文字基线是表意字基线；
                        //如果字符本身超出了alphabetic 基线，那么ideograhpic基线位置在字符本身的底部。
                        textBaseline: TextBaseline.alphabetic)
                    : TextStyle(
                        // 文字颜色
                        color: Colors.black,
                        // none 不显示装饰线条，underline 字体下方，overline 字体上方，lineThrough穿过文字
                        decoration: TextDecoration.none,
                        // solid 直线，double 双下划线，dotted 虚线，dashed 点下划线，wavy 波浪线
                        decorationStyle: TextDecorationStyle.solid,
                        // 装饰线的颜色
                        decorationColor:
                            Theme.of(context).colorScheme.secondary,
                        // 文字大小
                        fontSize: 15.0,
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
                        textBaseline: TextBaseline.alphabetic),
              ),
              NFC_APConfig[element].runtimeType.toString() !=
                      '_InternalLinkedHashMap<String, dynamic>'
                  ? NFC_APConfig[element].runtimeType == int &&
                          ((NFC_APConfig[element] == 0 ||
                                  NFC_APConfig[element] == 1) &&
                              ToggleSwitchLable[element] != null)
                      ? createSwitchItem(context, NFC_APConfig, element,
                          streamController: streamController)
                      : Container(
                          width: 185.w+10,
                          color: Colors.white,
                          child: Row(
                            children: [
                              SizedBox(
                                width: 165.w,
                                child: TextFormField(
                                    decoration: InputDecoration(
                                      isDense: true,
                                      contentPadding: const EdgeInsets.fromLTRB(
                                          10, 10, 10, 0),
                                      focusColor: Colors.transparent,
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius:
                                            BorderRadius.circular(0.0),
                                        borderSide: const BorderSide(
                                            color: Colors.transparent,
                                            width: 1.0),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderSide: const BorderSide(
                                            color: Colors.transparent,
                                            width: 1.0),
                                        borderRadius:
                                            BorderRadius.circular(0.0),
                                      ),
                                      fillColor: Colors.transparent,
                                    ),
                                    textAlign: TextAlign.end,
                                    initialValue:
                                        NFC_APConfig[element].toString(),
                                    keyboardType:
                                        NFC_APConfig[element].runtimeType == int
                                            ? TextInputType.number
                                            : TextInputType.text,
                                    onSaved: (value) {
                                      NFC_APConfig[element] = value;
                                      streamController.sink
                                          .add('isHaveEdit:true');
                                    },
                                    onChanged: (value) {
                                      NFC_APConfig[element] = value;
                                      streamController.sink
                                          .add('isHaveEdit:true');
                                    }),
                              ),
                              Container(
                                width: 25.w,
                                height: 35,
                                alignment: Alignment.center,
                                child:
                                    const Icon(Icons.chevron_right, size: 16),
                              ),
                            ],
                          ))
                  : Container()
            ]));
    List<Widget> formWidget_Item = [];

    if (NFC_APConfig[element].runtimeType.toString() ==
        '_InternalLinkedHashMap<String, dynamic>') {
          int nowIndex = 0;
          int keysIndex =  NFC_APConfig[element].keys.length;
      for (var formItem in NFC_APConfig[element].keys) {
        nowIndex++;
        if (intConstKey.contains(formItem.toLowerCase())) {
          formWidget_Item.add(_createItemWidget(
              context, NFC_APConfig[element][formItem], formItem, (back) {
            NFC_APConfig[element][formItem] = back.indexOf('.') != -1
                ? double.parse(back!)
                : int.parse(back!);
            streamController.sink.add('isHaveEdit:true');
          },isEnd:keysIndex==nowIndex));
        } else {
          switch (NFC_APConfig[element][formItem].runtimeType) {
            case List<dynamic>:
              formWidget_Item.add(_createItemWidget(
                  context, NFC_APConfig[element][formItem], formItem, (back) {
                NFC_APConfig[element][formItem] = back;
                streamController.sink.add('isHaveEdit:true');
              },isEnd:keysIndex==nowIndex));
              break;
            case int:
              if (NFC_APConfig[element][formItem] == 0 ||
                  NFC_APConfig[element][formItem] == 1) {
                formWidget_Item.add(createSwitchItem(
                    context, NFC_APConfig, element,
                    op: formItem, streamController: streamController,isEnd:keysIndex==nowIndex));
              } else {
                formWidget_Item.add(_createItemWidget(
                    context, NFC_APConfig[element][formItem], formItem, (back) {
                  NFC_APConfig[element][formItem] = int.parse(back!);
                  streamController.sink.add('isHaveEdit:true');
                },isEnd:keysIndex==nowIndex));
              }
              break;
            case String:
              formWidget_Item.add(_createItemWidget(
                  context, NFC_APConfig[element][formItem], formItem, (back) {
                NFC_APConfig[element][formItem] = back;
                streamController.sink.add('isHaveEdit:true');
              },isEnd:keysIndex==nowIndex));
              break;
            default:
          }

          if (NFC_APConfig[element][formItem].runtimeType.toString() ==
              '_InternalLinkedHashMap<String, dynamic>') {
            formWidget_Item.add(Container(
              alignment:Alignment.centerLeft,
              child: Padding(
                    padding: const EdgeInsets.fromLTRB(0, 25, 25, 15),
                    child: Text(formItem).tr()),
            ));


            int nowKidIndex = 0;
            int keysKidIndex =  NFC_APConfig[element][formItem].keys.length;
            for (var formItemNext in NFC_APConfig[element][formItem].keys) {
              nowKidIndex++;
              switch (
                  NFC_APConfig[element][formItem][formItemNext].runtimeType) {
                case List<dynamic>:
                  formWidget_Item.add(_createItemWidget(
                      context,
                      NFC_APConfig[element][formItem][formItemNext],
                      formItemNext, (back) {
                    NFC_APConfig[element][formItem][formItemNext] = back;
                    streamController.sink.add('isHaveEdit:true');
                  },isEnd:keysIndex==nowIndex&&nowKidIndex==keysKidIndex));
                  break;
                case int:
                  if (formItemNext == 'authmode') {
                    formWidget_Item.add(createSwitchItem(
                        context, NFC_APConfig, element,
                        op: formItem,
                        childop: formItemNext,
                        streamController: streamController,isEnd:keysIndex==nowIndex&&nowKidIndex==keysKidIndex));
                  } else if (NFC_APConfig[element][formItem][formItemNext] ==
                          0 ||
                      NFC_APConfig[element][formItem][formItemNext] == 1 || ToggleSwitchLable[formItemNext] != null ) {
                    formWidget_Item.add(createSwitchItem(
                        context, NFC_APConfig, element,
                        op: formItem,
                        childop: formItemNext,
                        streamController: streamController,isEnd:keysIndex==nowIndex&&nowKidIndex==keysKidIndex));
                  } else {
                    formWidget_Item.add(_createItemWidget(
                        context,
                        NFC_APConfig[element][formItem][formItemNext],
                        formItemNext, (back) {
                      NFC_APConfig[element][formItem][formItemNext] =
                          int.parse(back);
                      streamController.sink.add('isHaveEdit:true');
                    },isEnd:keysIndex==nowIndex&&nowKidIndex==keysKidIndex));
                  }
                  break;
                case String:
                  formWidget_Item.add(_createItemWidget(
                      context,
                      NFC_APConfig[element][formItem][formItemNext],
                      formItemNext, (back) {
                    NFC_APConfig[element][formItem][formItemNext] = back;
                    streamController.sink.add('isHaveEdit:true');
                  },isEnd:keysIndex==nowIndex&&nowKidIndex==keysKidIndex));
                  break;
                default:
              }
            }
          }
        }
      }
    } else {}
    Widget element_FormWidget = Container(
        margin: const EdgeInsets.fromLTRB(0, 0, 0, 20),
        padding: const EdgeInsets.all(0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
        ),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(15, 0, 15, 0),
            child: Column(
              children: formWidget_Item,
            ),
          ),
        ));
    card_Children.add(Column(
      textDirection: TextDirection.ltr,
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [element_Widget, element_FormWidget],
    ));
  }
  return card_Children;
}
