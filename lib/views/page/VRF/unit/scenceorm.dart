/*
 * @Author: hanlifeng 
 * @Date: 2024-05-Tu 04:12:58 
 * @Last Modified by:   hanlifeng 
 * @Last Modified time: 2024-05-Tu 04:12:58 
 * 
 * 场景配置页面，限制条件：
 *  1.前三个场景固定默认名称、不可删除；
 *  2.自定义场景删除之后需要同步修改日程的绑定信息；
 */

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:kong/unit/style.dart';
import 'package:kong/views/page/NFC/page/ddssettting/page/unit.dart';
import 'package:kong/views/public/myIcons.dart';
import 'package:kong/views/public/toggleSwitch.dart';
import 'package:roundcheckbox/roundcheckbox.dart';

import '../share.dart';

class sceneDeviceEdit extends StatefulWidget {
  double contentHeight;
  var editDevice;
  var sceneDevice;
  VoidCallback onDelect;
  Function(List) onDetermine;
  sceneDeviceEdit(
      {super.key,
      required this.contentHeight,
      required this.sceneDevice,
      required this.editDevice,
      required this.onDelect,
      required this.onDetermine});

  @override
  State<sceneDeviceEdit> createState() => _sceneDeviceEditState();
}

class _sceneDeviceEditState extends State<sceneDeviceEdit> {
  var editItem;
  int toggleSwitchValue = 9;
  List idxShare = [];
  final vrfsetttingController _vrfsetttingController =
      Get.put(vrfsetttingController());

  List deviceList = [];
  @override
  void initState() {
    super.initState();
    editItem = widget.editDevice;
    toggleSwitchValue = editItem['onOff'] == 'turnon'
        ? 0
        : editItem['onOff'] == 'turnoff'
            ? 1
            : 9;
    print(editItem);
    List settingIdx = widget.sceneDevice.map((i) => i['idx']).toList();
    deviceList = _vrfsetttingController.devices
        .where(
            (p) => p['idx'] != editItem['idx'] && settingIdx.contains(p['idx']))
        .toList();

    setState(() {
      editItem;
      toggleSwitchValue;
      deviceList;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 50,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const SizedBox(
                width: 68,
                child: Text(''),
              ),
              Center(
                child: Text(
                  tr('editDevice'),
                  style: getBottomSheetTitleStyle(context),
                ),
              ),
              Padding(
                  padding: const EdgeInsets.fromLTRB(0, 0, 15, 0),
                  child: IconButton(
                    onPressed: () async {
                      bool? isDelect = await delectConfirm(context,
                          tip: tr('delectDeviceTip'));
                      if (isDelect == true) {
                        widget.onDelect();
                        FocusScope.of(context).unfocus();
                        Navigator.of(context).pop(true);
                      }
                    },
                    icon: const Icon(MyIcons.icon_lajitong, size: 16),
                  ))
            ],
          ),
        ),
        const Divider(height: 1.0, color: Color.fromARGB(46, 0, 0, 0)),
        Expanded(
            child: SizedBox(
                width: 375.w,
                height: double.infinity,
                child: SingleChildScrollView(
                    child: Container(
                  width: 375.w,
                  key: const ValueKey('devicesAddList'),
                  padding: const EdgeInsets.all(25.0),
                  child: Column(
                    children: [
                      Container(
                          width: 375.w - 50,
                          padding: const EdgeInsets.fromLTRB(0, 0, 0, 25),
                          child: Column(
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(
                                  child: Text(
                                    tr('on'),
                                    style: deviceCardTitle(context),
                                  ),
                                ),
                                const SizedBox(
                                  height: 12,
                                ),
                                ToggleSwitch(
                                    initialLabelIndex: toggleSwitchValue,
                                    onToggle: (val) {
                                      toggleSwitchValue = val;
                                      editItem['onOff'] =
                                          val == 0 ? 'turnon' : 'turnoff';
                                      setState(() {
                                        toggleSwitchValue;
                                      });
                                    },
                                    activeBgColor:
                                        Theme.of(context).colorScheme.secondary,
                                    activeTextColor: Colors.white,
                                    icons: [],
                                    inactiveBgColor:
                                        Theme.of(context).unselectedWidgetColor,
                                    inactiveTextColor: Colors.white,
                                    labels: [tr('turnon'), tr('turnoff')])
                              ])),
                      Container(
                          width: 375.w - 50,
                          padding: const EdgeInsets.fromLTRB(0, 0, 0, 15),
                          child: Column(
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        tr('useInOrtherDevice'),
                                        style: deviceCardTitle(context),
                                      ),
                                      Row(
                                        children: [
                                          RoundCheckBox(
                                            isChecked: idxShare.length ==
                                                deviceList.length,
                                            onTap: (selected) {
                                              if (selected == true) {
                                                idxShare = deviceList
                                                    .map((e) => e['idx'])
                                                    .toList();
                                              } else {
                                                idxShare = [];
                                              }
                                              setState(() {
                                                idxShare;
                                              });
                                            },
                                            size: 20,
                                            checkedWidget: const Icon(
                                              Icons.check,
                                              color: Colors.white,
                                              size: 16,
                                            ),
                                            checkedColor: Theme.of(context)
                                                .colorScheme
                                                .secondary,
                                            border: Border.all(
                                                // width: 1,
                                                color: Theme.of(context)
                                                    .colorScheme
                                                    .secondary),
                                          ),
                                          const SizedBox(
                                            width: 10,
                                          ),
                                          const Text('selectALL').tr()
                                        ],
                                      ),
                                    ]),
                                const SizedBox(
                                  height: 12,
                                ),
                                SizedBox(
                                  height:
                                      widget.contentHeight - 78 - 50 - 93 - 50,
                                  child: ListView.separated(
                                    itemCount: deviceList.length,
                                    itemBuilder:
                                        (BuildContext context, int index) {
                                      return ListTile(
                                          onTap: () {},
                                          trailing: RoundCheckBox(
                                            isChecked: idxShare.contains(
                                                deviceList[index]['idx']),
                                            onTap: (selected) {
                                              if (idxShare.contains(
                                                  deviceList[index]['idx'])) {
                                                idxShare.remove(
                                                    deviceList[index]['idx']);
                                              } else {
                                                idxShare.add(
                                                    deviceList[index]['idx']);
                                              }
                                              setState(() {
                                                idxShare;
                                              });
                                            },
                                            size: 20,
                                            checkedWidget: const Icon(
                                              Icons.check,
                                              color: Colors.white,
                                              size: 16,
                                            ),
                                            checkedColor: Theme.of(context)
                                                .colorScheme
                                                .secondary,
                                            border: Border.all(
                                                // width: 1,
                                                color: Theme.of(context)
                                                    .colorScheme
                                                    .secondary),
                                          ),
                                          title: Text(deviceList[index]['n']));
                                    },
                                    separatorBuilder:
                                        (BuildContext context, int index) {
                                      return const Divider(
                                          height: 1,
                                          color: Color.fromARGB(46, 0, 0, 0));
                                    },
                                  ),
                                )
                              ]))
                    ],
                  ),
                )))),
        Padding(
            padding: const EdgeInsets.all(15),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SizedBox(
                    width: 155.w, // 宽度值必须设置为double.infinity
                    height: 48,
                    child: ElevatedButton(
                        style: ButtonStyle(
                            backgroundColor:
                                MaterialStateProperty.all(Colors.white),
                            side: MaterialStateProperty.all(BorderSide(
                                width: 1,
                                color:
                                    Theme.of(context).colorScheme.secondary)),
                            //定义文本的样式 这里设置的文本颜色，但是是不会起作用的
                            textStyle: MaterialStateProperty.all(
                                const TextStyle(
                                    fontSize: 16, color: Color(0xFF12507B))),
                            foregroundColor: MaterialStateProperty.all(
                                Theme.of(context).colorScheme.secondary),
                            // 设置按钮圆角大小
                            shape: MaterialStateProperty.all(
                                const RoundedRectangleBorder(
                                    borderRadius:
                                        BorderRadius.all(Radius.circular(8))))),
                        onPressed: () {
                          Navigator.of(context).pop(false);
                        },
                        child: Text(tr('cancel').toUpperCase()))),
                SizedBox(
                    width: 155.w, // 宽度值必须设置为double.infinity
                    height: 48,
                    child: ElevatedButton(
                        style: ButtonStyle(
                            backgroundColor: toggleSwitchValue == 9
                                ? MaterialStateProperty.all(
                                    Theme.of(context).disabledColor)
                                : MaterialStateProperty.all(
                                    Theme.of(context).colorScheme.secondary),
                            //定义文本的样式 这里设置的文本颜色，但是是不会起作用的
                            textStyle: MaterialStateProperty.all(
                                const TextStyle(fontSize: 14)),
                            // 设置按钮圆角大小
                            shape: MaterialStateProperty.all(
                                const RoundedRectangleBorder(
                                    borderRadius:
                                        BorderRadius.all(Radius.circular(8))))),
                        onPressed: () {
                          if (toggleSwitchValue != 9) {
                            widget.onDetermine(idxShare);
                            Navigator.of(context).pop(true);
                          }
                        },
                        child: Text(tr('determine').toUpperCase())))
              ],
            ))
      ],
    );
  }
}
