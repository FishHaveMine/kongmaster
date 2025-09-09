import 'package:flutter/material.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:get/get_rx/src/rx_typedefs/rx_typedefs.dart';
import 'package:kong/views/page/Class/deviceTypeList.dart';
import 'package:kong/views/public/inputSelect.dart';
import 'package:wifi_scan/wifi_scan.dart';

import 'devicePage/page/model/IFTTTCard_viewModel.dart';
import 'devicePage/page/model/panelCard_viewModel.dart';

class Validation {
  final bool? required;
  final int? minLength;
  final int? maxLength;
  final bool? email;
  final bool? cannotContainSpace;

  const Validation(
      {this.required,
      this.minLength,
      this.maxLength,
      this.email,
      this.cannotContainSpace});

  @override
  String? _validate(value) {
    if ((required != null && required != false) &&
        (value == null || value.isEmpty)) {
      return '输入不能为空';
    } else if (minLength != null && value.length < minLength) {
      return "输入最短$minLength个字符";
    } else if (maxLength != null && value.length > maxLength) {
      return "输入最长$maxLength个字符";
    } else if (cannotContainSpace != null && cannotContainSpace != false) {
      RegExp spaceReg = new RegExp(r'\s');
      if (spaceReg.hasMatch(value)) {
        return "输入不能出现空格";
      }
    }
    return null;
  }
}

/**
 * 页面构造方法
 * 
 * system_page: 系统配置组件
 * 
 * createPluginItem: 以太网展框组件
 */
Widget createPluginSwitch(_index, configJson) {
  var itemValue = true.obs;
  itemValue.value =
      configJson['ethernet']['plugin']['ETH' + (_index + 1).toString()];
  return Obx(() => Container(
        child: ListTile(
            title: Padding(
              padding: const EdgeInsets.fromLTRB(0, 0, 0, 0),
              child: Text('ETH' + (_index + 1).toString()),
            ),
            trailing: Switch(
                value: itemValue.value,
                onChanged: (value) {
                  itemValue.value = value;
                  configJson['ethernet']['plugin']
                      ['ETH' + (_index + 1).toString()] = value;
                })),
      ));
}

Widget createPluginItemSwitch(configJson) {
  return Padding(
      padding: const EdgeInsets.all(15),
      child: ListView.separated(
          //排列方向 垂直和水平
          scrollDirection: Axis.vertical,
          //分割线构建器
          separatorBuilder: (BuildContext context, int index) {
            return Divider(height: 2, color: Theme.of(context).shadowColor);
          },
          itemBuilder: (BuildContext context, int position) {
            return createPluginSwitch(position, configJson);
          },
          itemCount: configJson['ethernet']['plugin'].length));
}

List<ExpansionPanel> createPluginItem(configJson, activeItem, context) {
  var back = <ExpansionPanel>[];
  back.add(ExpansionPanel(
      canTapOnHeader: true,
      isExpanded: activeItem.value == 0,
      headerBuilder: (context, isExpanded) {
        return const ListTile(
          title: Text("以太网接入"),
        );
      },
      body: Container(
        height: 120,
        child: createPluginItemSwitch(configJson),
      )));
  return back;
}

Widget system_page(configJson, context) {
  var activeItem = 999.obs;
  var FromBase = Card(
    shadowColor: Theme.of(context).shadowColor, // 阴影颜色
    elevation: 5, // 阴影高度
    borderOnForeground: false, // 是否在 child 前绘制 border，默认为 true
    margin: const EdgeInsets.fromLTRB(0, 0, 0, 15), // 外边距
    child: Obx(() => Column(
          children: [
            Container(
              child: ListTile(
                  title: Padding(
                padding: const EdgeInsets.fromLTRB(0, 15, 0, 15),
                child: Text(
                  "IP配置",
                  style: TextStyle(
                      // 文字颜色
                      color: Theme.of(context).colorScheme.secondary,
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
              )),
              // decoration: BoxDecoration(
              //     border: Border(
              //         bottom: BorderSide(
              //             // 设置单侧边框的样式
              //             color: Theme.of(context).colorScheme.secondary,
              //             width: 1,
              //             style: BorderStyle.solid)))
            ),
            Padding(
                padding: const EdgeInsets.all(15),
                child: TextFormField(
                    initialValue: configJson['ethernet']['address'],
                    decoration: const InputDecoration(
                        labelText: 'ethernet', hintText: "请输入IP"),
                    onSaved: (value) {
                      configJson['ethernet']['address'] = value;
                    },
                    validator: const Validation(
                            required: true, cannotContainSpace: true)
                        ._validate)),
            Padding(
                padding: const EdgeInsets.all(15),
                child: TextFormField(
                    initialValue: configJson['ethernet']['netmask'],
                    decoration: const InputDecoration(
                        labelText: '子网掩码', hintText: "请输入子网掩码"),
                    onSaved: (value) {
                      configJson['ethernet']['netmask'] = value;
                    },
                    validator: const Validation(
                            required: true, cannotContainSpace: true)
                        ._validate)),
            Padding(
                padding: const EdgeInsets.all(15),
                child: TextFormField(
                    initialValue: configJson['ethernet']['gateway'],
                    decoration: const InputDecoration(
                        labelText: '默认网关', hintText: "请输入默认网关"),
                    onSaved: (value) {
                      configJson['ethernet']['gateway'] = value;
                    },
                    validator: const Validation(
                            required: true, cannotContainSpace: true)
                        ._validate)),
            ExpansionPanelList(
              animationDuration: const Duration(seconds: 1),
              expansionCallback: (index, isExpanded) {
                if (activeItem.value == index) {
                  activeItem.value = 999;
                } else {
                  activeItem.value = index;
                }
              },
              children: createPluginItem(configJson, activeItem, context),
            )
          ],
        )),
  );
  return FromBase;
}

/**
 * 页面构造方法
 * 
 * bacnet: bacnet配置组件
 * 
 */
Widget bacnet_page(configJson, context) {
  var FromBase = Card(
    shadowColor: Theme.of(context).shadowColor, // 阴影颜色
    elevation: 5, // 阴影高度
    borderOnForeground: false, // 是否在 child 前绘制 border，默认为 true
    margin: const EdgeInsets.fromLTRB(0, 0, 0, 15), // 外边距
    child: Column(
      children: [
        Container(
          child: ListTile(
              title: Padding(
            padding: const EdgeInsets.fromLTRB(0, 15, 0, 15),
            child: Text(
              "BACnet配置",
              style: TextStyle(
                  // 文字颜色
                  color: Theme.of(context).colorScheme.secondary,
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
          )),
          // decoration: BoxDecoration(
          //     border: Border(
          //         bottom: BorderSide(
          //             // 设置单侧边框的样式
          //             color: Theme.of(context).colorScheme.secondary,
          //             width: 1,
          //             style: BorderStyle.solid)))
        ),
        Padding(
            padding: const EdgeInsets.all(15),
            child: TextFormField(
                initialValue: configJson['bacnet']['instance'].toString(),
                decoration:
                    const InputDecoration(labelText: '地址', hintText: "请输入地址"),
                onSaved: (value) {
                  configJson['bacnet']['instance'] = value;
                },
                validator:
                    const Validation(required: true, cannotContainSpace: true)
                        ._validate)),
        Padding(
            padding: const EdgeInsets.all(15),
            child: TextFormField(
                initialValue: configJson['bacnet']['name'].toString(),
                decoration:
                    const InputDecoration(labelText: '名字', hintText: "请输入名字"),
                onSaved: (value) {
                  configJson['bacnet']['name'] = value;
                },
                validator:
                    const Validation(required: true, cannotContainSpace: true)
                        ._validate))
      ],
    ),
  );
  return FromBase;
}

Widget meetingRoomConfig_page(configJson, context) {
  if (configJson['meetingRoomConfig'] == null) {
    return Container();
  }
  var FromBase = Card(
    shadowColor: Theme.of(context).shadowColor, // 阴影颜色
    elevation: 5, // 阴影高度
    borderOnForeground: false, // 是否在 child 前绘制 border，默认为 true
    margin: const EdgeInsets.fromLTRB(0, 0, 0, 15), // 外边距
    child: Column(
      children: [
        Container(
          child: ListTile(
              title: Padding(
            padding: const EdgeInsets.fromLTRB(0, 15, 0, 15),
            child: Text(
              "会议逻辑配置",
              style: TextStyle(
                  // 文字颜色
                  color: Theme.of(context).colorScheme.secondary,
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
          )),
        ),
        Padding(
            padding: const EdgeInsets.all(15),
            child: TextFormField(
                initialValue: configJson['meetingRoomConfig']
                        ['humanLeaveDelayMinutes']
                    .toString(),
                decoration: const InputDecoration(
                    labelText: '无人状态触发时间', hintText: "请输入无人状态触发时间"),
                keyboardType: TextInputType.number,
                onSaved: (value) {
                  configJson['meetingRoomConfig']['humanLeaveDelayMinutes'] =
                      value;
                },
                validator:
                    const Validation(required: true, cannotContainSpace: true)
                        ._validate)),
        Padding(
            padding: const EdgeInsets.all(15),
            child: TextFormField(
                initialValue: configJson['meetingRoomConfig']
                        ['meetingPrepareAheadMinutes']
                    .toString(),
                decoration: const InputDecoration(
                    labelText: '会议提前准备时间', hintText: "请输入会议提前准备时间"),
                keyboardType: TextInputType.number,
                onSaved: (value) {
                  configJson['meetingRoomConfig']
                      ['meetingPrepareAheadMinutes'] = value;
                },
                validator:
                    const Validation(required: true, cannotContainSpace: true)
                        ._validate)),
        Padding(
            padding: const EdgeInsets.all(15),
            child: ListTile(
                title: const Padding(
                  padding: EdgeInsets.fromLTRB(0, 0, 0, 0),
                  child: Text("启用"),
                ),
                trailing: switchBox(
                    baseValue: configJson['meetingRoomConfig']
                        ['onlyTriggerWhenIdle'],
                    onChanged: (value) {
                      configJson['meetingRoomConfig']['onlyTriggerWhenIdle'] =
                          value ? 1 : 0;
                    }))),
        Padding(
            padding: const EdgeInsets.all(15),
            child: ListTile(
                title: const Padding(
                  padding: EdgeInsets.fromLTRB(0, 0, 0, 0),
                  child: Text("仅在散会期间生效"),
                ),
                trailing: switchBox(
                    baseValue: configJson['meetingRoomConfig']
                        ['meetingLogicEnable'],
                    onChanged: (value) {
                      configJson['meetingRoomConfig']['meetingLogicEnable'] =
                          value ? 1 : 0;
                    }))),
      ],
    ),
  );
  return FromBase;
}

class switchBox extends StatefulWidget {
  int baseValue;
  void Function(bool)? onChanged;
  switchBox({super.key, required this.baseValue, required this.onChanged});

  @override
  State<switchBox> createState() => _switchBoxState();
}

class _switchBoxState extends State<switchBox> {
  int value = 0;
  @override
  void initState() {
    super.initState();
    setState(() {
      value = widget.baseValue;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Switch(
        value: value == 1,
        onChanged: (val) {
          widget.onChanged!(val);
          setState(() {
            value = val ? 1 : 0;
          });
        });
  }
}

class sanitize_page extends StatefulWidget {
  const sanitize_page({super.key});

  @override
  State<sanitize_page> createState() => _sanitize_pageState();
}

class _sanitize_pageState extends State<sanitize_page> {
  // configJson['sanitize']
  late int activeItem = 999;
  late List<dynamic> sceneListState;
  late List<int> fixedList;

  @override
  void initState() {
    super.initState();
    if (configJson['sanitize'] == null) {
      configJson['sanitize'] = [];
    }
    initDeviceOp();
    initConditionstOp();
    activeItem = 999;
    sceneListState = configJson['sanitize'];
    fixedList = Iterable<int>.generate(sceneListState.length).toList();
  }

  void change(int active) {
    setState(() {
      activeItem = active;
    });
  }

  void delectSence(index) {
    setState(() {
      configJson['sanitize'].removeAt(index);
      activeItem = 999;
      sceneListState = configJson['sanitize'];
      fixedList = Iterable<int>.generate(sceneListState.length).toList();
    });
  }

  void addSence() {
    setState(() {
      configJson['sanitize'].add({
        "name": "",
        "id": "",
        "condition": {"name": ""},
        "stopScene": {"name": ""},
        "startScene": {"name": ""}
      });
      activeItem = 999;
      sceneListState = configJson['sanitize'];
      fixedList = Iterable<int>.generate(sceneListState.length).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      shadowColor: Theme.of(context).shadowColor, // 阴影颜色
      elevation: 5, // 阴影高度
      borderOnForeground: false, // 是否在 child 前绘制 border，默认为 true
      margin: const EdgeInsets.fromLTRB(0, 0, 0, 15), // 外边距
      child: Column(
        children: [
          Container(
            child: ListTile(
                title: Padding(
              padding: const EdgeInsets.all(15),
              child: Text(
                '科室配置',
                style: TextStyle(
                    // 文字颜色
                    color: Theme.of(context).colorScheme.secondary,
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
            )),
            // decoration: BoxDecoration(
            //     border: Border(
            //         bottom: BorderSide(
            //             // 设置单侧边框的样式
            //             color: Theme.of(context).colorScheme.secondary,
            //             width: 1,
            //             style: BorderStyle.solid)))
          ),
          Container(
            child: SingleChildScrollView(
                child: Container(
                    padding: const EdgeInsets.all(15),
                    child: Column(
                      children: [
                        Card(
                          child: ExpansionPanelList(
                            // key: ValueKey(activeItem),
                            animationDuration: const Duration(seconds: 1),
                            expansionCallback: (ExpandedKey, isExpanded) {
                              if (activeItem == ExpandedKey) {
                                change(999);
                              } else {
                                change(ExpandedKey);
                              }
                            },
                            children: fixedList.map<ExpansionPanel>((item) {
                              return ExpansionPanel(
                                canTapOnHeader: true,
                                headerBuilder:
                                    (BuildContext context, bool isExpanded) {
                                  return ListTile(
                                    title: Text("科室" + (item + 1).toString()),
                                  );
                                },
                                body: Container(
                                  // height: 300,
                                  child: activeItem == item
                                      ? buildTheSanitizeItemInput(
                                          key: ValueKey(item),
                                          configItemIndex: item,
                                          configItem: sceneListState[item],
                                          onDelect: () => delectSence(item))
                                      : Container(),
                                ),
                                isExpanded: activeItem == item,
                              );
                            }).toList(),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(0, 15, 0, 0),
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                                minimumSize: const Size(double.infinity, 50),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8))),
                            icon: const Icon(Icons.add),
                            label: const Text("添加科室"),
                            onPressed: () {
                              addSence();
                            },
                          ),
                        )
                      ],
                    ))),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
            ),
          )
        ],
      ),
    );
  }
}

class buildTheSanitizeItemInput extends StatefulWidget {
  buildTheSanitizeItemInput(
      {super.key,
      required this.configItem,
      required this.onDelect,
      required this.configItemIndex});
  int configItemIndex;
  Map<String, dynamic> configItem;
  late final VoidCallback onDelect;
  @override
  State<buildTheSanitizeItemInput> createState() =>
      _buildTheSanitizeItemInputState();
}

class _buildTheSanitizeItemInputState extends State<buildTheSanitizeItemInput> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      key: ValueKey("sanitize_" + widget.configItemIndex.toString()),
      padding: const EdgeInsets.all(15),
      child: Column(
        children: [
          GestureDetector(
              onTap: () {
                FocusScopeNode currentFocus = FocusScope.of(context);
                if (!currentFocus.hasPrimaryFocus) {
                  currentFocus.focusedChild?.unfocus();
                }
              },
              child: Padding(
                  padding: const EdgeInsets.fromLTRB(0, 0, 0, 15),
                  child: TextFormField(
                      initialValue: widget.configItem['id'].toString(),
                      keyboardType: TextInputType.number, //设置键盘为数字
                      decoration: const InputDecoration(
                        labelText: 'ID',
                        hintText: "请输入id",
                      ),
                      onSaved: (value) {
                        widget.configItem['id'] = value.toString();
                      },
                      onChanged: (value) {
                        widget.configItem['id'] = value.toString();
                      }))),
          GestureDetector(
              onTap: () {
                FocusScopeNode currentFocus = FocusScope.of(context);
                if (!currentFocus.hasPrimaryFocus) {
                  currentFocus.focusedChild?.unfocus();
                }
              },
              child: Padding(
                  padding: const EdgeInsets.fromLTRB(0, 0, 0, 15),
                  child: TextFormField(
                      initialValue: widget.configItem['name'].toString(),
                      keyboardType: TextInputType.number, //设置键盘为数字
                      decoration: const InputDecoration(
                        labelText: '名称',
                        hintText: "请输入名称",
                      ),
                      onSaved: (value) {
                        widget.configItem['name'] = value.toString();
                      },
                      onChanged: (value) {
                        widget.configItem['name'] = value.toString();
                      }))),
          Padding(
              padding: const EdgeInsets.fromLTRB(0, 0, 0, 15),
              child: inputSelect(
                isMultiple: false,
                title: '执行条件',
                optionsList: conditionstOp ?? [],
                initValue: [
                  widget.configItem['condition']['name'].toString() ?? ''
                ],
                changeCallBack: (value) => {
                  if (value != null)
                    {widget.configItem['condition']['name'] = value}
                },
              )),
          Padding(
              padding: const EdgeInsets.fromLTRB(0, 0, 0, 15),
              child: inputSelect(
                isMultiple: false,
                title: '停止场景',
                optionsList: sceneListOp ?? [],
                initValue: [
                  widget.configItem['stopScene']['name'].toString() ?? ''
                ],
                changeCallBack: (value) => {
                  if (value != null)
                    {widget.configItem['stopScene']['name'] = value}
                },
              )),
          Padding(
              padding: const EdgeInsets.fromLTRB(0, 0, 0, 15),
              child: inputSelect(
                isMultiple: false,
                title: '开启场景',
                optionsList: sceneListOp ?? [],
                initValue: [
                  widget.configItem['startScene']['name'].toString() ?? ''
                ],
                changeCallBack: (value) => {
                  if (value != null)
                    {widget.configItem['startScene']['name'] = value}
                },
              )),
          Padding(
            padding: const EdgeInsets.fromLTRB(15, 15, 15, 15),
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 50),
                  textStyle:
                      const TextStyle(fontSize: 16, color: Color(0xFF12507B)),
                  foregroundColor: Theme.of(context).colorScheme.secondary,
                  shape: RoundedRectangleBorder(
                      side: BorderSide(
                          width: 1,
                          color: Theme.of(context).colorScheme.secondary),
                      borderRadius: BorderRadius.circular(8))),
              icon: const Icon(Icons.delete_forever),
              label: const Text("删除面板"),
              onPressed: () {
                widget.onDelect();
              },
            ),
          )
        ],
      ),
    );
  }
}

class wifi_page extends StatefulWidget {
  const wifi_page({super.key});

  @override
  State<wifi_page> createState() => _wifi_pageState();
}

class _wifi_pageState extends State<wifi_page> {
  List<Map<String, dynamic>> OptionsList = [];
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    wifiScarn().then((value) => {
          setState(() {
            OptionsList = value;
          })
        });
  }

  @override
  Widget build(BuildContext context) {
    if (configJson['wifi'] == null) {
      configJson['wifi'] = {
        "ssid": "",
        "address": "",
        "password": "",
        "connected": false,
      };
    }
    if (configJson['wifi']['password'] == null) {
      configJson['wifi']['password'] = "";
    }
    var FromBase = Card(
      shadowColor: Theme.of(context).shadowColor, // 阴影颜色
      elevation: 5, // 阴影高度
      borderOnForeground: false, // 是否在 child 前绘制 border，默认为 true
      margin: const EdgeInsets.fromLTRB(0, 0, 0, 15), // 外边距
      child: Column(
        children: [
          Container(
            child: ListTile(
                title: Padding(
              padding: const EdgeInsets.fromLTRB(0, 15, 0, 15),
              child: Text(
                "Wireless Network 配置",
                style: TextStyle(
                    // 文字颜色
                    color: Theme.of(context).colorScheme.secondary,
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
            )),
            // decoration: BoxDecoration(
            //     border: Border(
            //         bottom: BorderSide(
            //             // 设置单侧边框的样式
            //             color: Theme.of(context).colorScheme.secondary,
            //             width: 1,
            //             style: BorderStyle.solid)))
          ),
          Padding(
              padding: const EdgeInsets.all(15),
              child: TextFormField(
                  initialValue: configJson['wifi']['address'].toString(),
                  decoration:
                      const InputDecoration(labelText: 'IP', hintText: "请输入IP"),
                  onSaved: (value) {
                    configJson['wifi']['address'] = value;
                  },
                  validator: const Validation(
                          required: false, cannotContainSpace: true)
                      ._validate)),
          Padding(
              padding: const EdgeInsets.all(15),
              child: TextFormField(
                initialValue: configJson['wifi']['connected'] ? '已链接' : '未链接',
                decoration:
                    const InputDecoration(labelText: '是否连接', hintText: ""),
                enabled: false,
              )),
          Padding(
              padding: const EdgeInsets.all(15),
              child: OptionsList.isNotEmpty
                  ? inputSelect(
                      isMultiple: false,
                      isRequired: false,
                      title: '名称',
                      optionsList: OptionsList,
                      initValue: [configJson['wifi']['ssid'].toString() ?? ''],
                      changeCallBack: (value) => {
                        if (value != null)
                          {configJson['wifi']['ssid'] = value, wifiEdit = true}
                      },
                    )
                  : TextFormField(
                      initialValue: configJson['wifi']['ssid'].toString(),
                      decoration: const InputDecoration(
                          labelText: '名称', hintText: "请输入名称"),
                      onSaved: (value) {
                        configJson['wifi']['ssid'] = value;
                        wifiEdit = true;
                      })),
          Padding(
              padding: const EdgeInsets.all(15),
              child: TextFormField(
                  initialValue: configJson['wifi']['password'].toString(),
                  decoration:
                      const InputDecoration(labelText: '密码', hintText: "请输入密码"),
                  onSaved: (value) {
                    configJson['wifi']['password'] = value;
                    wifiEdit = true;
                  })),
        ],
      ),
    );
    return FromBase;
  }
}

Future<List<Map<String, dynamic>>> wifiScarn() async {
  List<Map<String, dynamic>> wifiScarnOp = [];
  List<String> wifiScarnOpIDS = [];
  final can = await WiFiScan.instance.canStartScan();
  if (can != CanStartScan.yes) {
    // SmartDialog.showToast('请开启WiFi');
    return wifiScarnOp;
  }
  final result = await WiFiScan.instance.startScan();
  final results = await WiFiScan.instance.getScannedResults();
  for (var element in results) {
    if (element.ssid != null &&
        element.ssid != '' &&
        wifiScarnOpIDS.indexOf(element.ssid) == -1) {
      wifiScarnOpIDS.add(element.ssid);
      wifiScarnOp.add(
          {'label': element.ssid, 'name': element.ssid, 'value': element.ssid});
    }
  }
  return wifiScarnOp;
}
