import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:get/get_rx/src/rx_typedefs/rx_typedefs.dart';
import 'package:kong/views/page/Class/deviceTypeList.dart';
import 'package:kong/views/page/NFC/page/ddssettting/page/unit.dart';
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
            padding: const EdgeInsets.fromLTRB(0, 15, 0, 15),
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
                        headerBuilder: (BuildContext context, bool isExpanded) {
                          return ListTile(
                            title: Text("面板" +
                                (item + 1).toString() +
                                ':' +
                                tr(sceneListState[item]['funtion'])),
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
                  padding: const EdgeInsets.fromLTRB(0, 15, 0, 0),
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8))),
                    icon: const Icon(Icons.add),
                    label: const Text("添加面板"),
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
  String channel = "";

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
        try {
          channel = widget.configItem['input'][0]['channel'];
        } catch (e) {
          channel = '';
        }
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

        try {
          channel = widget.configItem['input'][0]['channel'];
        } catch (e) {
          channel = '';
        }
        setState(() {
          funtionState;
          channel;
        });
    });
  }

  void addOutPut() {
    var additem = {"type": "output", "name": ""};
    widget.configItem['output'].add(additem);
    setState(() {
      outputListState = widget.configItem['output'];
      outputList = Iterable<int>.generate(outputListState.length).toList();
    });
  }

  void delectOutPut(index) {
    widget.configItem['output'].removeAt(index);
    setState(() {
      outputListState = widget.configItem['output'];
      outputList = Iterable<int>.generate(outputListState.length).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      key: ValueKey("panel_${widget.configItemIndex}${outputListState.length}"),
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
          const SizedBox(
            width: double.infinity,
            child: Text('输入'),
          ),
          Padding(
              padding: const EdgeInsets.all(15),
              child: Column(
                key: ValueKey(
                    '${funtionState}_inputList${widget.configItemIndex}_${channel}'),
                children: [
                  ...inputList.map((item) {
                    return Padding(
                        padding: const EdgeInsets.fromLTRB(0, 0, 0, 25),
                        child: panelInputWeidge(
                            configItem: inputListState[item],
                            channel: channel,
                            onChannelChange: (val) {
                              setState(() {
                                channel = val;
                              });
                            }));
                  }),
                ],
              )),
          SizedBox(
            width: double.infinity,
            child: funtionState == 'toggleLight'
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('输出'),
                      // IconButton(
                      //     onPressed: () {
                      //       addOutPut();
                      //     },
                      //     icon: const Icon(Icons.add))
                    ],
                  )
                : const Text('输出'),
          ),
          Padding(
              padding: const EdgeInsets.all(15),
              child: Column(
                key: ValueKey(
                    '${funtionState}_outputList${widget.configItemIndex}${outputListState.length}'),
                children: [
                  ...outputList.map((item) {
                    return Padding(
                        padding: const EdgeInsets.fromLTRB(0, 0, 0, 25),
                        child: funtionState == 'toggleLight'
                            ? Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: panelOutputWeidge(
                                      configItem: outputListState[item],
                                      parentFuntion: funtionState,
                                    ),
                                  ),
                                  // IconButton(
                                  //     onPressed: () {
                                  //       delectOutPut(item);
                                  //     },
                                  //     icon: const Icon(Icons.delete_outlined))
                                ],
                              )
                            : panelOutputWeidge(
                                configItem: outputListState[item],
                                parentFuntion: funtionState,
                              ));
                  }),
                ],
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

class panelInputWeidge extends StatefulWidget {
  panelInputWeidge(
      {super.key,
      required this.configItem,
      required this.channel,
      required this.onChannelChange});
  String channel;
  void Function(String) onChannelChange;
  Map<String, dynamic> configItem;
  @override
  State<panelInputWeidge> createState() => _panelInputWeidgeState();
}

class _panelInputWeidgeState extends State<panelInputWeidge> {
  late Map<String, dynamic> configItemState;
  String channel = '';
  String Model = '';
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    if(widget.configItem['Model'] == null) {
      widget.configItem['Model'] = '';
    }
    if(widget.configItem['property'] == null) {
      widget.configItem['property'] = '';
    }
    configItemState = widget.configItem;
    setState(() {
      channel = widget.channel ?? configItemState['channel'] ;
      Model = configItemState['Model'] ;
    });
  }

  void changeChannel(val) {
    widget.onChannelChange(val);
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
        if ((channel != 'Zigbee' || channel == 'Serial485') &&
            configItemState['device'] != null)
          inputSelect(
            isMultiple: false,
            title: '输入模块',
            optionsList: IOEnable ?? [],
            initValue: [configItemState['device'].toString() ?? ''],
            changeCallBack: (value) => {
              if (value != null) {configItemState['device'] = value}
            },
          ),
        if ((channel != 'Zigbee' && channel != 'Serial485') &&
            configItemState['address'] != null)
          inputSelect(
            isMultiple: false,
            title: '输入端口',
            optionsList: BOList ?? [],
            initValue: [configItemState['address'].toString() ?? ''],
            changeCallBack: (value) => {
              if (value != null) {configItemState['address'] = int.parse(value.toString())}
            },
          ),
        if (channel == 'Serial485' && configItemState['address'] != null)
          TextFormField(
              autovalidateMode: AutovalidateMode.always,
              initialValue: configItemState['address'].toString(),
              keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
              inputFormatters: [
                MinMaxTextInputIntFormatter(1, 32)
              ],
              decoration: const InputDecoration(
                labelText: '输入端点',
                hintText: "请输入输入端点",
              ),
              validator: (String? value) {
                if (value == null || value.isEmpty) {
                  return '请输入';
                } else {
                  return null;
                }
              },
              onSaved: (value) {
                configItemState['address'] =  int.parse(value.toString());
              },
              onChanged: (value) {
                configItemState['address'] =  int.parse(value.toString());
              }),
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
              autovalidateMode: AutovalidateMode.always,
              initialValue: configItemState['endpoint'].toString(),
              keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
              inputFormatters: [
                MinMaxTextInputIntFormatter(1, 32)
              ],
              decoration: const InputDecoration(
                labelText: '端点',
                hintText: "请输入端点",
              ),
              validator: (String? value) {
                var checkEnd = isPassTheEndpoint(configItemState, value);
                return checkEnd != -1
                    ? checkEnd == 999
                        ? '请输入端点'
                        : '请输入少于等于$checkEnd的值'
                    : null;
              },
              onSaved: (value) {
                if (isPassTheEndpoint(configItemState, value) == -1) {
                  configItemState['endpoint'] = value.toString();
                }
              },
              onChanged: (value) {
                if (isPassTheEndpoint(configItemState, value) == -1) {
                  configItemState['endpoint'] = value.toString();
                }
              }),
        if (channel == 'Serial485' && configItemState['Model'] != null)
          inputSelect(
            isMultiple: false,
            title: '模型',
             optionsList: Serial485ByModel.where((element) =>
                element['type'].isNotEmpty &&
                ['switch'].contains(element['type'])).toList(),
            initValue: [configItemState['Model'].toString() ?? ''],
            changeCallBack: (value) => {
              if (value != null) {configItemState['Model'] = value,setState(() {
      Model = value ;
    })}
            },
          ),
        if (channel == 'Serial485' && configItemState['property'] != null)
          inputSelect(
            isMultiple: false,
            title: '回路',
            optionsList: getTheSerial485Properties(Model) .where((element) => element['label'].contains('SWITCH'))
                    .toList(),
            initValue: [configItemState['property'].toString() ?? ''],
            changeCallBack: (value) => {
              if (value != null) {configItemState['property'] = value}
            },
          ),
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
    // if(widget.configItem['name'].runtimeType != String) {
    //   widget.configItem['name'] = widget.configItem['name'].where((item) => item != '').toList();
    // }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (widget.configItem['name'] != null)
          inputSelect(
            isMultiple: widget.parentFuntion == 'toggleLight',
            title: '控制对象',
            optionsList: type == 'scene'
                ? sceneListOp
                : getFunctionOutputOp(widget.parentFuntion),
            initValue: widget.parentFuntion == 'toggleLight' ? widget.configItem['name'].runtimeType == String ? [widget.configItem['name']] : widget.configItem['name'] ?? []: [widget.configItem['name'].toString() ?? ''],
            changeCallBack: (value) => {
              if (value != null) { widget.configItem['name'] = value.runtimeType == String  ? value : value.where((item) => item != '').toList(),print(widget.configItem['name'])}
            },
          ),
        if (widget.configItem['comments'] != null)
          TextFormField(
              autovalidateMode: AutovalidateMode.always,
              initialValue: widget.configItem['comments'].toString(),
              keyboardType: TextInputType.number, //设置键盘为数字
              decoration: const InputDecoration(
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
