import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:kong/views/page/Class/deviceTypeList.dart';
import 'package:kong/views/public/inputSelect.dart';
import 'package:kong/views/public/bottomSelectSheet.dart';
// import '../../../class/deviceTypeList.dart';
import './model/deviceCard_viewModel.dart';

class deviceCard extends StatelessWidget {
  const deviceCard({super.key});

  @override
  Widget build(BuildContext context) {
    print('------------------ deviceCard build ------------------');
    List<Widget> cardList = [];
    setTheZigbeeByType();
    setTheSerial485ByType();
    setTheIOEnable();
    for (var typeItem in configJson['deviceTypeList'].values) {
      setTheTypeProxyNameMap(typeItem['key']);
      deviceConfigItem_page deviceConfigCardPage =
          deviceConfigItem_page(typeItem: typeItem['key']);
      cardList.add(Card(
        shadowColor: Theme.of(context).shadowColor, // 阴影颜色
        elevation: 5, // 阴影高度
        borderOnForeground: false, // 是否在 child 前绘制 border，默认为 true
        margin: const EdgeInsets.fromLTRB(5, 0, 5, 15), // 外边距
        child: Column(
          children: [
            Container(
                child: ListTile(
                    trailing: IconButton(
                      icon: Icon(Icons.add_rounded),
                      color: Theme.of(context).colorScheme.secondary,
                      onPressed: () {
                        //添加新的设备
                        var targetKey = typeItem['key'];
                        var addItem = configJson['deviceTypeList'][targetKey]
                                ['baseObject']
                            .getBase();
                        int max = 0;
                        if (configJson['deviceTypeList'][targetKey]['list']
                                .length >
                            0) {
                          for (var element in configJson['deviceTypeList']
                              [targetKey]['list']) {
                            var ids = element['id'].contains('_')
                                ? element['id'].split('_')
                                : element['id'].split('-');
                            if (ids.length == 2) {
                              int idMax = int.parse(ids[1]);
                              max = idMax >= max ? idMax + 1 : max;
                            }
                          }
                        }
                        addItem['id'] = targetKey + '-' + max.toString();
                        addItem['name'] = targetKey + '-' + max.toString();
                        addItem['type'] = targetKey;
                        configJson['deviceTypeList'][targetKey]['list']
                            .add(addItem);
                        deviceConfigCardPage.resetList();
                      },
                    ),
                    title: Padding(
                      padding: EdgeInsets.all(15),
                      child: Text(
                        typeItem['label'].toString(),
                        style: TextStyle(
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
                            textBaseline: TextBaseline.alphabetic),
                      ),
                    )),
                decoration: BoxDecoration(
                    border: Border(
                        bottom: BorderSide(
                            // 设置单侧边框的样式
                            color: Theme.of(context).colorScheme.secondary,
                            width: 1,
                            style: BorderStyle.solid)))),
            Container(
              child: SingleChildScrollView(child: deviceConfigCardPage),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
              ),
            )
          ],
        ),
      ));
    }
    return SingleChildScrollView(
        child: Container(
      padding: EdgeInsets.fromLTRB(0, 15, 0, 15),
      child: Column(
        children: cardList,
      ),
    ));
  }
}

class deviceConfigItem_page extends StatefulWidget {
  deviceConfigItem_page({super.key, required this.typeItem});
  String typeItem;
  _deviceConfigItem_pageState myContentState = _deviceConfigItem_pageState();
  @override
  State<deviceConfigItem_page> createState() => myContentState;

  void resetList() {
    myContentState.resetDeviceTypeList();
  }
}

class _deviceConfigItem_pageState extends State<deviceConfigItem_page> {
  late int activeItem = 999;
  late List<dynamic> deviceTypeList;

  @override
  void initState() {
    super.initState();
    this.deviceTypeList = configJson['deviceTypeList'][widget.typeItem]['list']
        .asMap()
        .entries
        .map((entry) {
      int index = entry.key;
      entry.value['index'] = index;
      return entry.value;
    }).toList();
  }

  void change(active) {
    setState(() {
      activeItem = active;
    });
  }

  void resetDeviceTypeList() {
    setState(() {
      activeItem = 999;
      if (!deviceTypeList.isEmpty) {
        deviceTypeList.clear();
      }
      deviceTypeList = configJson['deviceTypeList'][widget.typeItem]['list']
          .asMap()
          .entries
          .map((entry) {
        int index = entry.key;
        entry.value['index'] = index;
        return entry.value;
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return ExpansionPanelList(
      key: ValueKey(configJson['deviceTypeList'][widget.typeItem]['list']
          .length
          .toString()),
      animationDuration: Duration(seconds: 1),
      expansionCallback: (ExpandedKey, isExpanded) {
        if (activeItem == ExpandedKey) {
          change(999);
        } else {
          change(ExpandedKey);
        }
      },
      children: deviceTypeList.map<ExpansionPanel>((item) {
        return ExpansionPanel(
          canTapOnHeader: true,
          headerBuilder: (BuildContext context, bool isExpanded) {
            return ListTile(
              title: Text(item['name']),
            );
          },
          body: Container(
            // height: 300,
            child: activeItem == item['index']
                ? buildTheDeviceConfigItemInput(
                    configItem: item, refresh: () => resetDeviceTypeList())
                : Container(),
          ),
          isExpanded: activeItem == item['index'],
        );
      }).toList(),
    );
  }
}

class buildTheDeviceConfigItemInput extends StatefulWidget {
  buildTheDeviceConfigItemInput(
      {super.key, required this.configItem, required this.refresh});
  Map<String, dynamic> configItem;
  final refresh;
  @override
  State<buildTheDeviceConfigItemInput> createState() =>
      _buildTheDeviceConfigItemInputState();
}

class _buildTheDeviceConfigItemInputState
    extends State<buildTheDeviceConfigItemInput> {
  late String itemType = widget.configItem['channel'];
  void change(active) {
    setState(() {
      itemType = active;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
        padding: EdgeInsets.all(15),
        child: SingleChildScrollView(
          child: Column(
            children: [
              GestureDetector(
                  onTap: () {
                    FocusScopeNode currentFocus = FocusScope.of(context);
                    if (!currentFocus.hasPrimaryFocus) {
                      currentFocus.focusedChild?.unfocus();
                    }
                  },
                  child: TextFormField(
                      initialValue: widget.configItem['name'],
                      decoration: InputDecoration(
                        labelText: '名称',
                        hintText: "请输入名称",
                        // prefixIcon: Icon(Icons.person)
                      ),
                      onSaved: (value) {
                        widget.configItem['name'] = value;
                      },
                      onChanged: (value) {
                        widget.configItem['name'] = value;
                      })),
              inputSelect(
                isMultiple: false,
                title: '设备通道',
                optionsList: [
                  {'label': 'IO', 'value': 'IO'},
                  {'label': 'Zigbee', 'value': 'Zigbee'},
                  {'label': 'Serial485', 'value': 'Serial485'},
                  {'label': 'bacnet', 'value': 'bacnet'},
                ],
                initValue: [widget.configItem['channel']],
                changeCallBack: (value) =>
                    {widget.configItem['channel'] = value, change(value)},
              ),
              if (itemType == 'IO' || itemType == 'bacnet')
                IoWidget(configItem: widget.configItem),
              if (itemType == 'Zigbee')
                ZigbeeWidget(configItem: widget.configItem),
              if (itemType == 'Serial485')
                Serial485Widget(configItem: widget.configItem),
              Padding(
                padding: EdgeInsets.fromLTRB(0, 15, 0, 0),
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      minimumSize: Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30))),
                  icon: Icon(Icons.delete_forever),
                  label: Text("删除"),
                  onPressed: () {
                    showMyDialog(context, () {
                      configJson['deviceTypeList'][widget.configItem['type']]
                              ['list']
                          .removeAt(widget.configItem['index']);
                      widget.refresh();
                    });
                  },
                ),
              )
            ],
          ),
        ));
    ;
  }
}

class ZigbeeWidget extends StatelessWidget {
  ZigbeeWidget({super.key, required this.configItem});
  Map<String, dynamic> configItem;
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        inputSelect(
          isMultiple: false,
          title: 'Mac',
          optionsList: getTheZigbeeByType(configItem['type']),
          initValue: [configItem['Mac']],
          changeCallBack: (value) => {configItem['Mac'] = value},
        ),
        TextFormField(
            initialValue: configItem['endpoint'].toString(),
            keyboardType: TextInputType.number, //设置键盘为数字
            decoration: InputDecoration(
              labelText: '端点',
              hintText: "请输入端点",
            ),
            validator: (String? value) {
              var checkEnd = isPassTheEndpoint(configItem, value);
              return checkEnd != -1
                  ? checkEnd == 999
                      ? '请输入端点'
                      : '请输入少于等于' + checkEnd.toString() + '的值'
                  : null;
            },
            onSaved: (value) {
              if (isPassTheEndpoint(configItem, value) == -1)
                configItem['endpoint'] = value.toString();
            },
            onChanged: (value) {
              if (isPassTheEndpoint(configItem, value) == -1)
                configItem['endpoint'] = value.toString();
            })
      ],
    );
  }
}

class Serial485Widget extends StatefulWidget {
  Serial485Widget({super.key, required this.configItem});
  Map<String, dynamic> configItem;
  @override
  State<Serial485Widget> createState() => _Serial485WidgetState();
}

class _Serial485WidgetState extends State<Serial485Widget> {
  String busValue = '';
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    setState(() {
      busValue = widget.configItem['bus'].toString() ?? 'busKey';
    });
  }

  changeBus(value) {
    setState(() {
      busValue = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        inputSelect(
          isMultiple: false,
          title: '总线',
          optionsList: getTheSerial485ByType(widget.configItem['type']),
          initValue: [widget.configItem['bus'].toString() ?? ''],
          changeCallBack: (value) => {
            if (value != null)
              {
                widget.configItem['bus'] = value.toString(),
                changeBus(value.toString())
              }
          },
        ),
        inputSelect(
          key: ValueKey(busValue),
          isMultiple: false,
          title: '地址',
          optionsList: getTheSerial485bus(widget.configItem['bus'].toString()),
          initValue: [widget.configItem['address'] ?? ''],
          changeCallBack: (value) => {widget.configItem['address'] = value},
        ),
      ],
    );
  }
}

class IoWidget extends StatefulWidget {
  IoWidget({super.key, required this.configItem});
  Map<String, dynamic> configItem;
  @override
  State<IoWidget> createState() => _IoWidgetState();
}

class _IoWidgetState extends State<IoWidget> {
  int activeItem = 999;
  bool delayShow = false;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    delayShow = widget.configItem['delay'] != null;
  }

  void change(active) {
    setState(() {
      activeItem = active;
    });
  }

  @override
  Widget build(BuildContext context) {
    DeviceConfig base =
        configJson['deviceTypeList'][widget.configItem['type']]['baseObject'];
    return ExpansionPanelList(
        key: ValueKey(widget.configItem['id']),
        animationDuration: Duration(seconds: 1),
        expansionCallback: (ExpandedKey, isExpanded) {
          if (activeItem == ExpandedKey) {
            change(999);
          } else {
            change(ExpandedKey);
          }
        },
        children: [
          ExpansionPanel(
            canTapOnHeader: true,
            headerBuilder: (BuildContext context, bool isExpanded) {
              return ListTile(
                title: Text("固定属性"),
              );
            },
            body: Container(
              child: Column(
                children: [
                  if (delayShow)
                    Padding(
                        padding: EdgeInsets.fromLTRB(15, 0, 15, 15),
                        child: TextFormField(
                            initialValue: widget.configItem['delay'].toString(),
                            keyboardType: TextInputType.number, //设置键盘为数字
                            decoration: InputDecoration(
                              labelText: '运行时间(秒)',
                              hintText: "请输入运行时间",
                            ),
                            validator: (String? value) {
                              return null;
                            },
                            onSaved: (value) {
                              widget.configItem['delay'] = value;
                            },
                            onChanged: (value) {
                              widget.configItem['delay'] = value;
                            })),
                  ListView(
                    shrinkWrap: true, // use it
                    children: [
                      ...base.getrequiredList().map<Widget>((item) {
                        if (widget.configItem[item.key] == null) {
                          widget.configItem[item.key] = {
                            "channel": "",
                            "device": "",
                            "type": "",
                            "address": ""
                          };
                        }
                        return Io_InputWidget(
                            baseItem: item,
                            configItem: widget.configItem,
                            showDelect: false,
                            onDelect: () {});
                      }).toList()
                    ],
                  )
                ],
              ),
            ),
            isExpanded: activeItem == 0,
          ),
          ExpansionPanel(
            canTapOnHeader: true,
            headerBuilder: (BuildContext context, bool isExpanded) {
              return ListTile(
                title: Text("可选属性"),
              );
            },
            body: Container(
                child: noRequiredListWeidge(configItem: widget.configItem)),
            isExpanded: activeItem == 1,
          )
        ]);
  }
}

class Io_InputWidget extends StatefulWidget {
  Io_InputWidget(
      {super.key,
      required this.baseItem,
      required this.configItem,
      required this.showDelect,
      required this.onDelect});
  DeviceConfigItem baseItem;
  Map<String, dynamic> configItem;
  late bool showDelect;
  late final VoidCallback onDelect;
  @override
  State<Io_InputWidget> createState() => _Io_InputWidgetState();
}

class _Io_InputWidgetState extends State<Io_InputWidget> {
  @override
  Widget build(BuildContext context) {
    return Column(
      key: ValueKey(widget.configItem['channel']),
      children: [
        ListTile(
          title: Text("设备属性：" + widget.baseItem.name),
          trailing: widget.showDelect == true
              ? IconButton(
                  icon: Icon(Icons.delete),
                  color: Colors.white,
                  onPressed: () {
                    widget.onDelect;
                  },
                )
              : null,
          isThreeLine: false, //  是否三行 默认false，为ture时 ,subtitle不可以为空
          dense: false, // 是否使用缩小布局// 形状
          style: ListTileStyle
              .list, // ListTile 样式  list 使用适合列表的标题字体，drawer 使用适合抽屉的标题字体
          selectedColor: Colors.white, // 选中时 组件颜色
          iconColor: Colors.white, // icon 颜色
          textColor: Colors.white, // 文本颜色
          contentPadding: EdgeInsets.all(8), // 内容内边距
          enabled: true, // 是否可用,默认为 true
          selected: true, // 是否选中
          autofocus: false, // 是否自动聚焦
          tileColor: Theme.of(context).colorScheme.secondary, //Tile颜色
          selectedTileColor:
              Theme.of(context).colorScheme.secondary, // 选中时 Tile颜色
          enableFeedback: true, // 是否给予按压反馈
          horizontalTitleGap: 16.0, // 标题和左右组件的水平间隔
          minVerticalPadding: 6, // 垂直方向 最小内边距
          minLeadingWidth: 20, // 左侧组件 最小宽度
        ),
        Padding(
            padding: EdgeInsets.fromLTRB(15, 0, 15, 15),
            child: Io_SelectWidget(
                baseItem: widget.baseItem, configItem: widget.configItem))
      ],
    );
  }
}

class Io_SelectWidget extends StatefulWidget {
  Io_SelectWidget(
      {super.key, required this.baseItem, required this.configItem});
  DeviceConfigItem baseItem;
  Map<String, dynamic> configItem;
  @override
  State<Io_SelectWidget> createState() => _Io_SelectWidgetState();
}

class _Io_SelectWidgetState extends State<Io_SelectWidget> {
  String intemType = '';
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    intemType = widget.configItem[widget.baseItem.key]['type'] ?? '';
  }

  void changeType(value) {
    setState(() {
      intemType = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        inputSelect(
          isMultiple: false,
          title: widget.baseItem.name + '模块',
          optionsList: IOEnable,
          initValue: [
            widget.configItem[widget.baseItem.key]['device'].toString() ?? ''
          ],
          changeCallBack: (value) => {
            if (value != null)
              {
                if (widget.configItem[widget.baseItem.key] == null)
                  {
                    widget.configItem[widget.baseItem.key] = {
                      "enable": true,
                      "device": value.toString(),
                      "type": "",
                      "address": ""
                    }
                  }
                else
                  {
                    widget.configItem[widget.baseItem.key]['device'] =
                        value.toString()
                  }
              }
          },
        ),
        inputSelect(
          isMultiple: false,
          title: widget.baseItem.name + '模块类型',
          optionsList:
              widget.configItem['channel'] == 'IO' ? outputType : BACneType,
          initValue: [widget.configItem[widget.baseItem.key]['type'] ?? ''],
          changeCallBack: (value) => {
            if (value != null)
              {
                if (widget.configItem[widget.baseItem.key] == null)
                  {
                    widget.configItem[widget.baseItem.key] = {
                      "enable": true,
                      "device": '',
                      "type": value,
                      "address": ""
                    },
                    changeType(value)
                  }
                else
                  {
                    if (widget.configItem[widget.baseItem.key]['type'] !=
                            'AO' &&
                        value == 'AO')
                      {widget.configItem[widget.baseItem.key]['address'] = ''},
                    widget.configItem[widget.baseItem.key]['type'] = value,
                    changeType(value)
                  }
              }
          },
        ),
        if (intemType != '')
          inputSelect(
            key: ValueKey(intemType),
            isMultiple: false,
            title: widget.baseItem.name + '端口',
            optionsList: intemType == 'AO' ? AOList : BOList,
            initValue: [
              widget.configItem[widget.baseItem.key]['address'].toString() ?? ''
            ],
            changeCallBack: (value) => {
              if (value != null)
                {
                  if (widget.configItem[widget.baseItem.key] == null)
                    {
                      widget.configItem[widget.baseItem.key] = {
                        "enable": true,
                        "device": "",
                        "type": "",
                        "address": value.toString()
                      }
                    }
                  else
                    {
                      widget.configItem[widget.baseItem.key]['address'] =
                          value.toString()
                    }
                }
            },
          )
      ],
    );
  }
}

class noRequiredListWeidge extends StatefulWidget {
  noRequiredListWeidge({super.key, required this.configItem});
  Map<String, dynamic> configItem;
  @override
  State<noRequiredListWeidge> createState() => _noRequiredListWeidgeState();
}

class _noRequiredListWeidgeState extends State<noRequiredListWeidge> {
  List<String> canAddProxy = []; //保存尚未添加的可选属性列表
  List<String> settingProxy = []; //保存尚未添加的可选属性列表
  Map<String, DeviceConfigItem> ProxyMap = new Map();
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    DeviceConfig base =
        configJson['deviceTypeList'][widget.configItem['type']]['baseObject'];
    for (DeviceConfigItem element in base.getNotRequiredList()) {
      ProxyMap[element.key] = element;
      if (widget.configItem[element.key] == null) {
        canAddProxy.add(element.key);
      } else {
        settingProxy.add(element.key);
      }
    }
  }

  void addProxy(value) {
    setState(() {
      var addItem = canAddProxy.removeAt(value);
      settingProxy.add(addItem);
      if (widget.configItem[addItem] == null) {
        widget.configItem[addItem] = {
          "enable": true,
          "device": '',
          "type": '',
          "address": ""
        };
      }
    });
  }

  void delProxy(value) {
    setState(() {
      canAddProxy.add(value.key);
      settingProxy.remove(value.key);
    });
  }

  @override
  Widget build(BuildContext context) {
    DeviceConfig base =
        configJson['deviceTypeList'][widget.configItem['type']]['baseObject'];
    return Container(
      child: Column(
        children: [
          ...base
              .getNotRequiredList()
              .where((e) => settingProxy.indexOf(e.key) != -1)
              .map<Widget>((item) {
            return Io_InputWidget(
              baseItem: item,
              configItem: widget.configItem,
              showDelect: true,
              onDelect: () {
                delProxy(item);
              },
            );
          }).toList(),
          if (canAddProxy.length > 0)
            Padding(
              padding: EdgeInsets.all(15),
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                    minimumSize: Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30))),
                icon: Icon(Icons.add),
                label: Text("添加可选属性"),
                onPressed: () async {
                  List<Map<String, dynamic>> _options = [];
                  canAddProxy.forEach((element) {
                    var opBase = ProxyMap[element];
                    _options.add({'label': opBase?.name, 'value': opBase?.key});
                  });
                  Future<sheetBack?> selectedIndex =
                      await showCustomModalBottomSheet(
                          isMultiple: false,
                          context,
                          _options,
                          baseValue: [],
                          titleName: '可选属性');
                  selectedIndex.then((value) => {
                        if (value != null)
                          {
                            value?.indexValue!.asMap().forEach((key, value) {
                              addProxy(key);
                            })
                          }
                      });
                },
              ),
            )
        ],
      ),
    );
  }
}
