import 'package:flutter/material.dart';
import 'package:kong/views/page/Class/deviceTypeList.dart';
import 'package:kong/views/public/inputSelect.dart';

import 'model/IFTTTCard_viewModel.dart';
import 'model/panelCard_viewModel.dart';
import 'model/sceneCard_viewModel.dart';

class IFTTTCardCard extends StatefulWidget {
  const IFTTTCardCard({super.key});
  @override
  State<IFTTTCardCard> createState() => _IFTTTCardCardState();
}

class _IFTTTCardCardState extends State<IFTTTCardCard> {
  late int activeItem = 999;
  late List<dynamic> sceneListState;
  late List<int> fixedList;

  @override
  void initState() {
    super.initState();
    initDeviceOp();
    initConditionstOp();
    if (configJson['ifttt'] == null) {
      configJson['ifttt'] = [];
    }
    activeItem = 999;
    sceneListState = configJson['ifttt'];
    fixedList = Iterable<int>.generate(sceneListState.length).toList();
  }

  void change(int active) {
    setState(() {
      activeItem = active;
    });
  }

  void delectSence(index) {
    setState(() {
      configJson['ifttt'].removeAt(index);
      activeItem = 999;
      sceneListState = configJson['ifttt'];
      fixedList = Iterable<int>.generate(sceneListState.length).toList();
    });
  }

  void addSence() {
    setState(() {
      configJson['ifttt'].add({
        "condition": {"name": ""},
        "scenes": []
      });
      activeItem = 999;
      sceneListState = configJson['ifttt'];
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
                            title: Text("自定义方法" + (item + 1).toString()),
                          );
                        },
                        body: Container(
                          // height: 300,
                          child: activeItem == item
                              ? IFTTTinputWidget(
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
                            borderRadius: BorderRadius.circular(8))),
                    icon: Icon(Icons.add),
                    label: Text("添加自定义"),
                    onPressed: () {
                      addSence();
                    },
                  ),
                )
              ],
            )));
  }
}

class IFTTTinputWidget extends StatefulWidget {
  IFTTTinputWidget(
      {super.key,
      required this.configItem,
      required this.onDelect,
      required this.configItemIndex});
  int configItemIndex;
  Map<String, dynamic> configItem;
  late final VoidCallback onDelect;
  @override
  State<IFTTTinputWidget> createState() => _IFTTTinputWidgetState();
}

class _IFTTTinputWidgetState extends State<IFTTTinputWidget> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      key: ValueKey("IFTTT_" + widget.configItemIndex.toString()),
      padding: EdgeInsets.all(15),
      child: Column(
        children: [
          inputSelect(
            isMultiple: false,
            title: '触发条件',
            optionsList: conditionstOp,
            initValue: [
              widget.configItem['condition']['name'].toString() ?? ''
            ],
            changeCallBack: (value) => {
              if (value != null)
                {widget.configItem['condition']['name'] = value}
            },
          ),
          scenesListWidget(
            configItem: widget.configItem,
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(15, 15, 15, 15),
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
              icon: Icon(Icons.delete_forever),
              label: Text("删除自定义方法"),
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

class scenesListWidget extends StatefulWidget {
  scenesListWidget({super.key, required this.configItem});
  Map<String, dynamic> configItem;
  @override
  State<scenesListWidget> createState() => _scenesListWidgetState();
}

class _scenesListWidgetState extends State<scenesListWidget> {
  late int activeItem = 999;
  late List<dynamic> targetsList;
  late List<int> fixedList;

  @override
  void initState() {
    super.initState();
    this.activeItem = 999;
    targetsList = widget.configItem['scenes'];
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
      targetsList.add({"name": ""});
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
            padding: EdgeInsets.fromLTRB(0, 15, 0, 0),
            child: ExpansionPanelList(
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
                      title: Text("触发场景" + (item + 1).toString()),
                    );
                  },
                  body: Container(
                    // height: 300,
                    child: activeItem == item
                        ? sceneSelectWidget(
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
          padding: EdgeInsets.fromLTRB(15, 15, 15, 0),
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
                minimumSize: Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8))),
            icon: Icon(Icons.add),
            label: Text("添加触发场景"),
            onPressed: () {
              addDevice();
            },
          ),
        )
      ],
    );
  }
}

class sceneSelectWidget extends StatefulWidget {
  sceneSelectWidget(
      {super.key, required this.configItem, required this.onDelect});
  Map<String, dynamic> configItem;
  final VoidCallback onDelect;
  @override
  State<sceneSelectWidget> createState() => _sceneSelectWidgetState();
}

class _sceneSelectWidgetState extends State<sceneSelectWidget> {
  @override
   Widget build(BuildContext context) {
    return Padding(
        padding: EdgeInsets.fromLTRB(0, 0, 0, 15),
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(15, 0, 15, 0),
              child: inputSelect(
                isMultiple: false,
                title: '触发场景',
                optionsList: sceneListOp,
                initValue: [widget.configItem['name'].toString() ?? ''],
                changeCallBack: (value) => {
                  if (value != null)
                    {widget.configItem['name'] = value}
                },
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(15, 15, 15, 15),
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
                icon: Icon(Icons.delete_forever),
                label: Text("删除触发场景"),
                onPressed: () {
                  widget.onDelect();
                },
              ),
            )
          ],
        ));
  }
}
