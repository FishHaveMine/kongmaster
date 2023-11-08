import 'dart:convert';
import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:kong/views/page/Bluetooth/wukong/devicePage/page/model/sceneCard_viewModel.dart';
import 'package:kong/views/page/Class/deviceTypeList.dart';
import 'package:kong/views/public/bottomSelectSheet.dart';
import 'package:kong/views/public/inputSelect.dart';
import 'package:flutter_svg/flutter_svg.dart';

class sceneCard extends StatefulWidget {
  const sceneCard({super.key});
  @override
  State<sceneCard> createState() => _sceneCardState();
}

class _sceneCardState extends State<sceneCard> {
  late int activeItem = 999;
  late List<dynamic> sceneListState;
  late List<int> fixedList;

  @override
  void initState() {
    super.initState();
    initTheIconList();
    activeItem = 999;
    sceneListState = iniTheSceneList();
    fixedList = Iterable<int>.generate(sceneListState.length).toList();
  }

  void change(int active) {
    setState(() {
      activeItem = active;
    });
  }

  void delectSence(index) {
    setState(() {
      sceneList.removeAt(index);
      activeItem = 999;
      sceneListState = sceneList;
      fixedList = Iterable<int>.generate(sceneListState.length).toList();
    });
  }

  void addSence() {
    setState(() {
      var Max = 0;
      for (var element in sceneList) {
        if (element['id'] != null && element['id'].indexOf('-') != -1) {
          var ids = element['id'].contains('_')
              ? element['id'].split('_')
              : element['id'].split('-');
          if (ids.length == 2) {
            int idMax = int.parse(ids[1]);
            Max = idMax >= Max ? idMax + 1 : Max;
          }
        }
      }
      sceneList
          .add({"name": "", "id": 'scene-' + Max.toString(), "targets": []});
      activeItem = 999;
      sceneListState = sceneList;
      fixedList = Iterable<int>.generate(sceneListState.length).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
        child: Container(
            padding: EdgeInsets.fromLTRB(0, 15, 0, 15),
            child: Column(
              children: [
                Card(
                  child: ExpansionPanelList(
                    // key: ValueKey(activeItem),
                    animationDuration: Duration(seconds: 1),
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
                        headerBuilder: (BuildContext context, bool isExpanded) {
                          return ListTile(
                            title: Text(sceneListState[item]['name']),
                          );
                        },
                        body: Container(
                          // height: 300,
                          child: activeItem == item
                              ? buildTheSecenConfigItemInput(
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
                  padding: EdgeInsets.fromLTRB(0, 15, 0, 0),
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                        minimumSize: Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30))),
                    icon: Icon(Icons.add),
                    label: Text("添加场景"),
                    onPressed: () {
                      addSence();
                    },
                  ),
                )
              ],
            )));
  }
}

class buildTheSecenConfigItemInput extends StatefulWidget {
  buildTheSecenConfigItemInput(
      {super.key,
      required this.configItem,
      required this.onDelect,
      required this.configItemIndex});
  int configItemIndex;
  Map<String, dynamic> configItem;
  late final VoidCallback onDelect;
  @override
  State<buildTheSecenConfigItemInput> createState() =>
      _buildTheSecenConfigItemInputState();
}

GlobalKey<_seceneDeviceListState> childKey = GlobalKey();

class _buildTheSecenConfigItemInputState
    extends State<buildTheSecenConfigItemInput> {
  var DeviceListWeidge;

  String iconName = '';
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    if (widget.configItem['iconName'] == null) {
      widget.configItem['iconName'] = '';
    }
    iconName = widget.configItem['iconName'];
  }

  bool isIconOnPack() {
    bool back = iconName != '';
    if (back) {
      back = IconList.indexOf('images/' + iconName + '.svg') != -1;
    }
    return back;
  }

  void changeIcon(value) {
    setState(() {
      widget.configItem['iconName'] = value;
      iconName = widget.configItem['iconName'];
    });
  }

  @override
  Widget build(BuildContext context) {
    DeviceListWeidge = seceneDeviceList(
      key: childKey,
      configItemIndex: widget.configItemIndex,
    );
    return Padding(
      padding: EdgeInsets.all(15),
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
                  padding: EdgeInsets.fromLTRB(0, 0, 0, 15),
                  child: TextFormField(
                      initialValue: widget.configItem['name'],
                      decoration: InputDecoration(
                        labelText: '场景名称',
                        hintText: "请输入场景名称",
                        // prefixIcon: Icon(Icons.person)
                      ),
                      onSaved: (value) {
                        widget.configItem['name'] = value;
                      },
                      onChanged: (value) {
                        widget.configItem['name'] = value;
                      }))),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            mainAxisSize: MainAxisSize.max,
            children: [
              Container(
                  height: 80.h,
                  width: 100.w,
                  padding: EdgeInsets.fromLTRB(15, 15, 15, 15),
                  child: Text('场景图标')),
              Container(
                  height: 80.h,
                  width: 100.w,
                  padding: EdgeInsets.fromLTRB(15, 15, 15, 15),
                  child: GestureDetector(
                      onTap: () async {
                        Future<sheetBack?> selectedIndex =
                            await showIconSelectBottomSheet(context,
                                baseValue: iconName);
                        selectedIndex.then((value) => {
                              if (value != null)
                                {
                                  changeIcon(value.baseValue![0]
                                      .replaceAll('images/', '')
                                      .replaceAll('.svg', ''))
                                }
                            });
                      },
                      child: isIconOnPack()
                          ? SvgPicture.asset('images/' + iconName + '.svg',
                              width: 30.w,
                              height: 30.w,
                              color: Colors.black,
                              semanticsLabel: 'A red up arrow')
                          : Text('点击选择')))
            ],
          ),
          DeviceListWeidge,
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            mainAxisSize: MainAxisSize.max,
            children: [
              Container(
                height: 45.h,
                width: 120.w,
                padding: EdgeInsets.fromLTRB(0, 15.h, 0, 0),
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                      minimumSize: Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30))),
                  icon: Icon(Icons.add),
                  label: Text("addDevice").tr(),
                  onPressed: () {
                    childKey.currentState?.addDevice();
                  },
                ),
              ),
              Container(
                height: 45.h,
                width: 120.w,
                padding: EdgeInsets.fromLTRB(0, 15.h, 0, 0),
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      minimumSize: Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30))),
                  icon: Icon(Icons.delete_forever),
                  label: Text("删除场景"),
                  onPressed: () {
                    widget.onDelect();
                  },
                ),
              )
            ],
          ),
        ],
      ),
    );
  }
}

class seceneDeviceList extends StatefulWidget {
  seceneDeviceList({super.key, required this.configItemIndex});
  int configItemIndex;
  late final VoidCallback onDelect;
  @override
  State<seceneDeviceList> createState() => _seceneDeviceListState();
}

class _seceneDeviceListState extends State<seceneDeviceList> {
  late int activeItem = 999;
  late List<dynamic> targetsList;
  late List<int> fixedList;

  @override
  void initState() {
    super.initState();
    this.activeItem = 999;
    targetsList = iniTheTargetsList(widget.configItemIndex) ?? [];
    fixedList = Iterable<int>.generate(targetsList.length).toList();
  }

  void change(int active) {
    setState(() {
      activeItem = active;
    });
  }

  void delectDevice(index) {
    setState(() {
      targetsList.removeAt(index);
      activeItem = 999;
      fixedList = Iterable<int>.generate(targetsList.length).toList();
    });
  }

  void addDevice() {
    setState(() {
      targetsList.add({
        "name": "",
        "target": "",
        "onoff": "",
        "mode": "",
        "fanspeed": "",
        "setTemperature": "26",
        "DimmerAble": false
      });
      activeItem = 999;
      fixedList = Iterable<int>.generate(targetsList.length).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      key: ValueKey(fixedList.length),
      children: [
        ExpansionPanelList(
          key: ValueKey(fixedList.length),
          animationDuration: Duration(seconds: 1),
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
              headerBuilder: (BuildContext context, bool isExpanded) {
                return ListTile(
                  title: Text("场景关联设备" + (item + 1).toString()),
                );
              },
              body: Container(
                // height: 300,
                child: activeItem == item
                    ? DeviceSelectWidget(
                        key: ValueKey(targetsList[item]['name']),
                        configItem: targetsList[item],
                        onDelect: () => {
                              delectDevice(item),
                            },
                        onTypeChange: (type) => {changeDeviceType(item, type)})
                    : Container(),
              ),
              isExpanded: activeItem == item,
            );
          }).toList(),
        ),
      ],
    );
  }

  changeDeviceType(item, DeviceType) {}
}

//定义回调
typedef typeCallBack = Function(String val1);

class DeviceSelectWidget extends StatefulWidget {
  DeviceSelectWidget(
      {super.key,
      required this.configItem,
      required this.onDelect,
      required this.onTypeChange});
  Map<String, dynamic> configItem;
  final VoidCallback onDelect;
  final typeCallBack onTypeChange;
  @override
  State<DeviceSelectWidget> createState() => _DeviceSelectWidgetState();
}

class _DeviceSelectWidgetState extends State<DeviceSelectWidget> {
  late String DeviceType;
  late bool DimmerAble;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    DeviceType = DeviceTypeMap[widget.configItem['name']] ?? "";
    DimmerAble = widget.configItem['DimmerAble'] == "true";
  }

  void changeDeviceType() {
    setState(() {
      DeviceType = DeviceTypeMap[widget.configItem['name']] ?? "";
      widget.onTypeChange(DeviceType);
      DimmerAble = dimmerDeviceIDs.contains(widget.configItem['DimmerAble']);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      key: ValueKey(DeviceType),
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(15, 0, 15, 0),
          child: inputSelect(
            key: ValueKey(
                widget.configItem['name'].toString() ?? DeviceType + '.name'),
            isMultiple: false,
            title: '设备',
            optionsList: DeviceOptionsList ?? [],
            initValue: [widget.configItem['name'].toString() ?? ''],
            changeCallBack: (value) => {
              if (value != null)
                {widget.configItem['name'] = value, changeDeviceType()}
            },
          ),
        ),
        if (DeviceType != 'ac' && !DimmerAble)
          Padding(
            padding: EdgeInsets.fromLTRB(15, 0, 15, 0),
            child: inputSelect(
              isMultiple: false,
              title: '开关',
              optionsList: DeviceType == 'curtain'
                  ? caOptionsList ?? []
                  : baseOptionsList ?? [],
              initValue: [widget.configItem['target'].toString() ?? ''],
              changeCallBack: (value) => {
                if (value != null)
                  {
                    widget.configItem['target'] = value
                  }
              },
            ),
          ),
        if (DeviceType != 'ac' && DimmerAble)
          Padding(
            padding: EdgeInsets.fromLTRB(15, 0, 15, 0),
            child: inputSelect(
              isMultiple: false,
              title: '调光',
              optionsList: dimmerAbleOptionsList ?? [],
              initValue: [widget.configItem['target'].toString() ?? ''],
              changeCallBack: (value) => {
                if (value != null)
                  {
                    widget.configItem['target'] = value
                  }
              },
            ),
          ),
        if (DeviceType == 'ac')
          Padding(
            padding: EdgeInsets.fromLTRB(15, 0, 15, 0),
            child: inputSelect(
              isMultiple: false,
              title: '启停',
              optionsList: airOptionsList ?? [],
              initValue: [widget.configItem['onoff'].toString() ?? ''],
              changeCallBack: (value) => {
                if (value != null) {widget.configItem['onoff'] = value}
              },
            ),
          ),
        if (DeviceType == 'ac')
          Padding(
            padding: EdgeInsets.fromLTRB(15, 0, 15, 0),
            child: inputSelect(
              isMultiple: false,
              title: '模式',
              optionsList: dimmerAbleOptionsList ?? [],
              initValue: [widget.configItem['mode'].toString() ?? ''],
              changeCallBack: (value) => {
                if (value != null) {widget.configItem['mode'] = value}
              },
            ),
          ),
        if (DeviceType == 'ac')
          Padding(
            padding: EdgeInsets.fromLTRB(15, 0, 15, 0),
            child: inputSelect(
              isMultiple: false,
              title: '风速',
              optionsList: dimmerAbleOptionsList ?? [],
              initValue: [widget.configItem['fanspeed'].toString() ?? ''],
              changeCallBack: (value) => {
                if (value != null) {widget.configItem['fanspeed'] = value}
              },
            ),
          ),
        if (DeviceType == 'ac')
          Padding(
            padding: EdgeInsets.fromLTRB(15, 0, 15, 0),
            child: TextFormField(
                initialValue: widget.configItem['setTemperature'].toString(),
                keyboardType: TextInputType.number, //设置键盘为数字
                decoration: InputDecoration(
                  labelText: '温度',
                  hintText: "请输入温度",
                ),
                validator: (String? value) {
                  return null;
                },
                onSaved: (value) {
                  widget.configItem['setTemperature'] = value;
                },
                onChanged: (value) {
                  widget.configItem['setTemperature'] = value;
                }),
          ),
        Padding(
          padding: EdgeInsets.fromLTRB(15, 15, 15, 15),
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                minimumSize: Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30))),
            icon: Icon(Icons.delete_forever),
            label: Text("删除设备"),
            onPressed: () {
              widget.onDelect();
            },
          ),
        )
      ],
    );
  }
}
