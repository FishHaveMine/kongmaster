import 'package:flutter/material.dart';
import 'package:kong/views/page/Class/deviceTypeList.dart';
import 'package:kong/views/public/inputSelect.dart';

import 'model/sceneCard_viewModel.dart';
import 'model/conditionsCard_viewModel.dart';

class conditionsCard extends StatefulWidget {
  const conditionsCard({super.key});
  @override
  State<conditionsCard> createState() => _conditionsCardState();
}

class _conditionsCardState extends State<conditionsCard> {
  late int activeItem = 999;
  late List<dynamic> sceneListState;
  late List<int> fixedList;

  @override
  void initState() {
    super.initState();
    checkTheDevice();
    activeItem = 999;
    sceneListState = conditionsList;
    fixedList = Iterable<int>.generate(sceneListState.length).toList();
  }

  void change(int active) {
    setState(() {
      activeItem = active;
    });
  }

  void delectSence(index) {
    setState(() {
      conditionsList.removeAt(index);
      activeItem = 999;
      sceneListState = conditionsList;
      fixedList = Iterable<int>.generate(sceneListState.length).toList();
    });
  }

  void addSence() {
    setState(() {
      var Max = 0;
      for (var element in conditionsList) {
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
      conditionsList.add({
        "name": "",
        "id": 'conditionsList-' + Max.toString(),
        "trigger": "any",
        "conditions": []
      });
      activeItem = 999;
      sceneListState = conditionsList;
      fixedList = Iterable<int>.generate(sceneListState.length).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    checkTheDevice();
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
                            title: Text("条件" +
                                (item + 1).toString() +
                                ':' +
                                sceneListState[item]['name']),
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
                    label: const Text("添加条件"),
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
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
  }

  void changeItemfuntion(value) {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      key: ValueKey("conditions_" + widget.configItemIndex.toString()),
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
                      autovalidateMode: AutovalidateMode.always,
                      initialValue: widget.configItem['name'],
                      decoration: const InputDecoration(
                        labelText: '条件名称',
                        hintText: "请输入条件名称",
                        // prefixIcon: Icon(Icons.person)
                      ),validator: (String? value) {
                      if (value == null || value.isEmpty) {
                        return '请输入';
                      } else {
                        return null;
                      }
                    },
                      onSaved: (value) {
                        widget.configItem['name'] = value;
                      },
                      onChanged: (value) {
                        widget.configItem['name'] = value;
                      }))),
          inputSelect(
            isMultiple: false,
            title: '触发条件',
            optionsList: triggerOp,
            initValue: [widget.configItem['trigger'].toString() ?? ''],
            changeCallBack: (value) => {
              if (value != null) {widget.configItem['trigger'] = value}
            },
          ),
          conditionsSelectListWeidget(
            configItem: widget.configItem,
          ),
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
              label: const Text("删除条件"),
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

class conditionsSelectListWeidget extends StatefulWidget {
  conditionsSelectListWeidget({super.key, required this.configItem});
  Map<String, dynamic> configItem;
  @override
  State<conditionsSelectListWeidget> createState() =>
      _conditionsSelectListWeidgetState();
}

class _conditionsSelectListWeidgetState
    extends State<conditionsSelectListWeidget> {
  late int activeItem = 999;
  late List<dynamic> targetsList;
  late List<int> fixedList;

  @override
  void initState() {
    super.initState();
    this.activeItem = 999;
    targetsList = widget.configItem['conditions'];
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
      targetsList
          .add({"name": "", "property": "", "judgment": "", "value": ""});
      activeItem = 999;
      fixedList = Iterable<int>.generate(targetsList.length).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      key: ValueKey(fixedList.length),
      children: [
        Padding(
            padding: const EdgeInsets.fromLTRB(0, 15, 0, 0),
            child: ExpansionPanelList(
              key: ValueKey(fixedList.length),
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
                      title: Text("条件列" + (item + 1).toString()),
                    );
                  },
                  body: Container(
                    // height: 300,
                    child: activeItem == item
                        ? conditionsRow(
                            configItem: targetsList[item],
                            onDelect: () {
                              delectDevice(item);
                            },
                          )
                        : Container(),
                  ),
                  isExpanded: activeItem == item,
                );
              }).toList(),
            )),
        Padding(
          padding: const EdgeInsets.fromLTRB(15, 15, 15, 0),
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8))),
            icon: const Icon(Icons.add),
            label: const Text("添加条件列"),
            onPressed: () {
              addDevice();
            },
          ),
        )
      ],
    );
  }
}

class conditionsRow extends StatefulWidget {
  conditionsRow({super.key, required this.configItem, required this.onDelect});
  Map<String, dynamic> configItem;
  final VoidCallback onDelect;
  @override
  State<conditionsRow> createState() => _conditionsRowState();
}

class _conditionsRowState extends State<conditionsRow> {
  String device_id = '';

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    this.device_id = widget.configItem['name'];
  }

  void change(value) {
    setState(() {
      this.device_id = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    checkTheDevice();
    return Padding(
        padding: const EdgeInsets.fromLTRB(0, 0, 0, 15),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(15, 0, 15, 0),
              child: inputSelect(
                isMultiple: false,
                title: '对应设备',
                optionsList: DeviceOptionsList,
                initValue: [widget.configItem['name'].toString() ?? ''],
                changeCallBack: (value) => {
                  if (value != null)
                    {widget.configItem['name'] = value, change(value)}
                },
              ),
            ),
            if (device_id != '')
              Padding(
                padding: const EdgeInsets.fromLTRB(15, 0, 15, 0),
                child: inputSelect(
                  isMultiple: false,
                  title: '对应属性',
                  optionsList: getDeviceProperty(device_id),
                  initValue: [widget.configItem['property'].toString() ?? ''],
                  changeCallBack: (value) => {
                    if (value != null) {widget.configItem['property'] = value}
                  },
                ),
              ),
            if (device_id != '')
              Padding(
                padding: const EdgeInsets.fromLTRB(15, 0, 15, 0),
                child: inputSelect(
                  isMultiple: false,
                  title: '判断条件',
                  optionsList: judgmentOp,
                  initValue: [widget.configItem['judgment'].toString() ?? ''],
                  changeCallBack: (value) => {
                    if (value != null) {widget.configItem['judgment'] = value}
                  },
                ),
              ),
            if (device_id != '')
              Padding(
                padding: const EdgeInsets.fromLTRB(15, 0, 15, 0),
                child: TextFormField(
                    autovalidateMode: AutovalidateMode.always,
                    initialValue: widget.configItem['value'].toString(),
                    decoration: const InputDecoration(
                      labelText: '判断值',
                      hintText: "请输入判断值",
                    ),
                    validator: (String? value) {
                      if (value == null || value.isEmpty) {
                        return '请输入';
                      } else {
                        return null;
                      }
                    },
                    onSaved: (value) {
                      widget.configItem['value'] = value;
                    },
                    onChanged: (value) {
                      widget.configItem['value'] = value;
                    }),
              ),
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
                label: const Text("删除条件列"),
                onPressed: () {
                  widget.onDelect();
                },
              ),
            )
          ],
        ));
  }
}
