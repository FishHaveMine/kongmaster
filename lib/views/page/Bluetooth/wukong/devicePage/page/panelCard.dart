import 'package:flutter/material.dart';
import 'package:kong/views/page/Class/deviceTypeList.dart';
import 'package:kong/views/public/inputSelect.dart';

import 'model/deviceCard_viewModel.dart';
import 'model/panelCard_viewModel.dart';

class panelCard extends StatefulWidget {
  const panelCard({super.key});
  @override
  State<panelCard> createState() => _panelCardState();
}

class _panelCardState extends State<panelCard> {
  late int activeItem = 999;
  late List<dynamic> sceneListState;
  late List<int> fixedList;

  @override
  void initState() {
    super.initState();
    /**
     * 初始化下拉选项
     */
    setTheZigbeeByType();
    setTheIOEnable();
    initFunctionType();
    initZigbeeDeviceOp();
    initDeviceOp();
    if (configJson['input'] == null) {
      configJson['input'] = [];
    }
    activeItem = 999;
    sceneListState = configJson['input'];
    fixedList = Iterable<int>.generate(sceneListState.length).toList();
  }

  void change(int active) {
    setState(() {
      activeItem = active;
    });
  }

  void delectSence(index) {
    setState(() {
      configJson['input'].removeAt(index);
      activeItem = 999;
      sceneListState = configJson['input'];
      fixedList = Iterable<int>.generate(sceneListState.length).toList();
    });
  }

  void addSence() {
    setState(() {
      // 面板内容要根据调用方法动态获取
      configJson['input'].add({"funtion": "", "input": [], "output": []});
      activeItem = 999;
      sceneListState = configJson['input'];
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
                            title: Text("面板" +
                                (item + 1).toString() +
                                ':' +
                                sceneListState[item]['funtion']),
                          );
                        },
                        body: Container(
                          // height: 300,
                          child: activeItem == item
                              ? buildTheSecenConfigItemInput(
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
                  padding: EdgeInsets.fromLTRB(0, 15, 0, 0),
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                        minimumSize: Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30))),
                    icon: Icon(Icons.add),
                    label: Text("添加面板"),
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

class _buildTheSecenConfigItemInputState
    extends State<buildTheSecenConfigItemInput> {
  /**
       * 配置对象的  input 、 output 内容要根据 funtion 改变（通过  functionTypeMap 获取）
       */
  String funtionState = "";

  late List<dynamic> inputListState;
  late List<int> inputList;

  late List<dynamic> outputListState;
  late List<int> outputList;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    funtionState = widget.configItem['funtion'];
    inputListState = widget.configItem['input'];
    inputList = Iterable<int>.generate(inputListState.length).toList();

    outputListState = widget.configItem['output'];
    outputList = Iterable<int>.generate(outputListState.length).toList();
  }

  void changeItemfuntion(value) {
    setState(() {
      var resetTypeObject = functionTypeMap[value];
      widget.configItem['input'] = resetTypeObject['input'];
      widget.configItem['output'] = resetTypeObject['output'];

      inputListState = widget.configItem['input'];
      inputList = Iterable<int>.generate(inputListState.length).toList();

      outputListState = widget.configItem['output'];
      outputList = Iterable<int>.generate(outputListState.length).toList();

      funtionState = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      key: ValueKey("panel_" + widget.configItemIndex.toString()),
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
                child: inputSelect(
                  key: ValueKey(
                      funtionState + widget.configItemIndex.toString()),
                  isMultiple: false,
                  title: '调用方法',
                  optionsList: functionTypOp ?? [],
                  initValue: [widget.configItem['funtion'].toString() ?? ''],
                  changeCallBack: (value) => {
                    if (value != null)
                      {
                        widget.configItem['funtion'] = value,
                        changeItemfuntion(value)
                      }
                  },
                ),
              )),
          Column(
            key: ValueKey(funtionState +
                '_inputList' +
                widget.configItemIndex.toString()),
            children: [
              ...inputList.map((item) {
                return panelInputWeidge(configItem: inputListState[item]);
              }),
            ],
          ),
          Column(
            key: ValueKey(funtionState +
                '_outputList' +
                widget.configItemIndex.toString()),
            children: [
              ...outputList.map((item) {
                return panelOutputWeidge(
                  configItem: outputListState[item],
                  parentFuntion: funtionState,
                );
              }),
            ],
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
              label: Text("删除面板"),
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

class panelInputWeidge extends StatefulWidget {
  panelInputWeidge({super.key, required this.configItem});

  Map<String, dynamic> configItem;
  @override
  State<panelInputWeidge> createState() => _panelInputWeidgeState();
}

class _panelInputWeidgeState extends State<panelInputWeidge> {
  late Map<String, dynamic> configItemState;
  String channel = '';
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    configItemState = widget.configItem;
    channel = configItemState['channel'] ?? '';
  }

  void changeChannel(val) {
    setState(() {
      channel = val;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      // key: ValueKey(configItemState['channel'] ?? ''),
      children: [
        if (configItemState['channel'] != null)
          inputSelect(
            isMultiple: false,
            title: '设备通道',
            optionsList: channelOp ?? [],
            initValue: [configItemState['channel'].toString() ?? ''],
            changeCallBack: (value) => {
              if (value != null)
                {configItemState['channel'] = value, changeChannel(value)}
            },
          ),
        if (channel != 'Zigbee' && configItemState['device'] != null)
          inputSelect(
            isMultiple: false,
            title: '输入模块',
            optionsList: IOEnable ?? [],
            initValue: [configItemState['device'].toString() ?? ''],
            changeCallBack: (value) => {
              if (value != null) {configItemState['device'] = value}
            },
          ),
        if (channel != 'Zigbee' && configItemState['address'] != null)
          inputSelect(
            isMultiple: false,
            title: '输入端口',
            optionsList: BOList ?? [],
            initValue: [configItemState['address'].toString() ?? ''],
            changeCallBack: (value) => {
              if (value != null) {configItemState['address'] = value}
            },
          ),
        if (channel == 'Zigbee' && configItemState['Mac'] != null)
          inputSelect(
            isMultiple: false,
            title: 'Mac',
            optionsList: switchZigbee ?? [],
            initValue: [configItemState['Mac'].toString() ?? ''],
            changeCallBack: (value) => {
              if (value != null) {configItemState['Mac'] = value}
            },
          ),
        if (channel == 'Zigbee' && configItemState['endpoint'] != null)
          TextFormField(
              initialValue: configItemState['endpoint'].toString(),
              keyboardType: TextInputType.number, //设置键盘为数字
              decoration: InputDecoration(
                labelText: '端点',
                hintText: "请输入端点",
              ),
              validator: (String? value) {
                var checkEnd = isPassTheEndpoint(configItemState, value);
                return checkEnd != -1
                    ? checkEnd == 999
                        ? '请输入端点'
                        : '请输入少于等于' + checkEnd.toString() + '的值'
                    : null;
              },
              onSaved: (value) {
                if (isPassTheEndpoint(configItemState, value) == -1)
                  configItemState['endpoint'] = value.toString();
              },
              onChanged: (value) {
                if (isPassTheEndpoint(configItemState, value) == -1)
                  configItemState['endpoint'] = value.toString();
              })
      ],
    );
  }
}

class panelOutputWeidge extends StatefulWidget {
  panelOutputWeidge(
      {super.key, required this.configItem, required this.parentFuntion});

  String parentFuntion;
  Map<String, dynamic> configItem;

  @override
  State<panelOutputWeidge> createState() => _panelOutputWeidgeState();
}

class _panelOutputWeidgeState extends State<panelOutputWeidge> {
  String type = '';

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    type = widget.configItem['type'] ?? '';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (widget.configItem['name'] != null)
          inputSelect(
            isMultiple: false,
            title: '控制对象',
            optionsList: type == 'scene'
                ? sceneListOp
                : getFunctionOutputOp(widget.parentFuntion),
            initValue: [widget.configItem['name'].toString() ?? ''],
            changeCallBack: (value) => {
              if (value != null) {widget.configItem['name'] = value}
            },
          ),
        if (widget.configItem['comments'] != null)
          TextFormField(
              initialValue: widget.configItem['comments'].toString(),
              keyboardType: TextInputType.number, //设置键盘为数字
              decoration: InputDecoration(
                labelText: '备注',
                hintText: "请输入备注",
              ),
              onSaved: (value) {
                widget.configItem['comments'] = value;
              },
              onChanged: (value) {
                widget.configItem['comments'] = value;
              })
      ],
    );
  }
}
