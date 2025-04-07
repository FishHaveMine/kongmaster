/*
 * @Author: FishHaveMine 751174479@qq.com
 * @Date: 2024-04-29 16:43:58
 * @LastEditors: hanlf2 751174479@qq.com
 * @LastEditTime: 2024-11-25 13:59:29
 * @FilePath: /kong_matser/lib/views/page/VRF/page/configSetting/senceEditPage.dart
 * @Description: 这是默认设置,请设置`customMade`, 打开koroFileHeader查看配置 进行设置: https://github.com/OBKoro1/koro1FileHeader/wiki/%E9%85%8D%E7%BD%AE
 */
import 'dart:convert';
import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:kong/unit/confirm.dart';
import 'package:kong/unit/style.dart';
import 'package:kong/views/page/FormValidate/unit.dart';
import 'package:kong/views/page/NFC/page/ddssettting/page/unit.dart';
import 'package:kong/views/page/VRF/share.dart';
import 'package:kong/views/page/VRF/unit/scenceorm.dart';
import 'package:kong/views/public/kongButton.dart';
import 'package:kong/views/public/myIcons.dart';
import 'package:roundcheckbox/roundcheckbox.dart';

class senceEditPage extends StatefulWidget {
  int editItemIndex;
  senceEditPage({super.key, required this.editItemIndex});

  @override
  State<senceEditPage> createState() => _senceEditPageState();
}

class _senceEditPageState extends State<senceEditPage> {
  final vrfsetttingController _vrfsetttingController =
      Get.put(vrfsetttingController());
  var editItem;
  int idx = 0;
  List scenes = [];
  List schedule = [];

  List sceneDevice = [];
  Map deviceIdxMap = {};

  String limitLength(String? input) {
    if (input == null) {
      return "";
    }
    return input.length > 3 ? input.substring(0, 3) : input;
  }

  @override
  void initState() {
    super.initState();

    if (_vrfsetttingController.devices.isNotEmpty) {
      for (var devices in _vrfsetttingController.devices) {
        deviceIdxMap[devices['idx']] = devices['n'];
      }
    }
    scenes = jsonDecode(jsonEncode(_vrfsetttingController.scenes));
    schedule = jsonDecode(jsonEncode(_vrfsetttingController.schedule));
    if (scenes.isNotEmpty) {
      idx = scenes.map((e) => e['idx']).reduce((a, b) => a > b ? a : b) + 1;
    }
    String scenceName = '自定义';
    switch (scenes.length) {
      case 0:
        scenceName = '打烊';
        break;
      case 1:
        scenceName = '营业';
        break;
      case 2:
        scenceName = '店员';
        break;
      default:
        scenceName = '自定义';
    }
    editItem = scenes.length == widget.editItemIndex
        ? {"idx": idx, "n": scenceName, "des": "", "turnon": [], "turnoff": []}
        : Map.from(scenes[widget.editItemIndex]);
    if (editItem['turnon'] != null) {
      for (var element in editItem['turnon']) {
        sceneDevice.add({'idx': element, 'onOff': 'turnon'});
      }
    }

    editItem['n'] = limitLength(editItem['n']);
    if (editItem['des'] == null) {
      editItem['des'] = "";
    }

    if (editItem['turnoff'] != null) {
      for (var element in editItem['turnoff']) {
        sceneDevice.add({'idx': element, 'onOff': 'turnoff'});
      }
    }
    setState(() {
      idx;
      editItem;
      sceneDevice;
      deviceIdxMap;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Get height of app bar
    double appBarHeight = AppBar().preferredSize.height;

    // Calculate remaining height for page content
    double contentHeight = MediaQuery.of(context).size.height -
        appBarHeight -
        MediaQuery.of(context).padding.top -
        MediaQuery.of(context).padding.bottom;

    return WillPopScope(
        onWillPop: () async {
          bool isback = await divConfirmDialog(context,
              confirmDescription: tr('layoutfirm'));
          if (isback) {
            _save();
          }
          return true;
        },
        child: Scaffold(
            resizeToAvoidBottomInset: false,
            // key: ValueKey(_.test.value),
            appBar: AppBar(
                flexibleSpace: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color.fromRGBO(29, 94, 141, 1),
                        Color.fromRGBO(31, 100, 144, 1),
                      ],
                    ),
                  ),
                ),
                leading: IconButton(
                  icon: Icon(
                    Platform.isAndroid
                        ? Icons.arrow_back
                        : Icons.arrow_back_ios,
                  ),
                  onPressed: () async {
                    Get.back();
                  },
                ),
                title: Text(widget.editItemIndex == scenes.length
                        ? "addScence"
                        : "editScence")
                    .tr(),
                centerTitle: true,
                actions: [
                  if (widget.editItemIndex != scenes.length &&
                      widget.editItemIndex > 2)
                    TextButton(
                        onPressed: () async {
                          bool? isback = await delectConfirm(context,
                              tip: tr('delectScencefirm'));
                          if (isback == true) {
                            int removeidx = scenes[widget.editItemIndex]['idx'];
                            if (schedule.any((element) =>
                                element['scIdx'] == removeidx.toString())) {
                              for (var scheduleItem in schedule) {
                                if (scheduleItem['scIdx'] ==
                                    removeidx.toString()) {
                                  scheduleItem['scIdx'] = '';
                                }
                              }
                              _vrfsetttingController.setSchedules(schedule);
                            }
                            scenes.removeAt(widget.editItemIndex);

                            _vrfsetttingController.setScenes(scenes);
                            Navigator.of(context).pop();
                          }
                        },
                        child: Text(tr('self.delect'),
                            style: const TextStyle(
                                color: Colors.white, fontSize: 16)))
                ]),
            body: Scaffold(
                resizeToAvoidBottomInset: false,
                floatingActionButton: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [],
                ),
                body: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                          child: Container(
                        width: 375.w,
                        decoration: BoxDecoration(
                          color: const Color.fromRGBO(243, 243, 243, 1),
                          border:
                              Border.all(color: Colors.transparent, width: 0),
                          borderRadius: const BorderRadius.all(
                            Radius.circular(8.0),
                          ),
                        ),
                        padding: const EdgeInsets.fromLTRB(17, 17, 17, 0),
                        child: SingleChildScrollView(
                          child: Column(
                            children: [
                              Padding(
                                  padding:
                                      const EdgeInsets.fromLTRB(0, 0, 0, 15),
                                  child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(tr('sceneName')),
                                        const SizedBox(
                                          height: 12,
                                        ),
                                        TextFormField(
                                            maxLength: 3,
                                            initialValue:
                                                editItem['n'].toString(),
                                            decoration: InputDecoration(
                                              // labelText: tr('deviceName'),
                                              hintText: tr("sceneName"),
                                              labelStyle:
                                                  getTipContent(context),
                                              filled: true,
                                              fillColor: const Color.fromRGBO(
                                                  255, 255, 255, 1),
                                              focusedBorder:
                                                  const UnderlineInputBorder(
                                                      borderSide: BorderSide(
                                                          color: Color.fromRGBO(
                                                              0, 0, 0, 0.0))),
                                              enabledBorder:
                                                  const UnderlineInputBorder(
                                                      borderSide: BorderSide(
                                                          color: Color.fromRGBO(
                                                              0, 0, 0, 0.0))),
                                            ),
                                            validator: (v) {
                                              return validateLength(v, 10);
                                            },
                                            onSaved: (value) {
                                              editItem['n'] = value.toString();
                                            },
                                            onChanged: (value) {
                                              editItem['n'] = value.toString();
                                            })
                                      ])),
                              if (editItem['des'] != null)
                                Padding(
                                    padding:
                                        const EdgeInsets.fromLTRB(0, 0, 0, 15),
                                    child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(tr('sceneDis')),
                                          const SizedBox(
                                            height: 12,
                                          ),
                                          TextFormField(
                                              maxLength: 20,
                                              initialValue:
                                                  editItem['des'].toString(),
                                              decoration: InputDecoration(
                                                // labelText: tr('deviceName'),
                                                hintText: tr("sceneDis"),
                                                labelStyle:
                                                    getTipContent(context),
                                                filled: true,
                                                fillColor: const Color.fromRGBO(
                                                    255, 255, 255, 1),
                                                focusedBorder:
                                                    const UnderlineInputBorder(
                                                        borderSide: BorderSide(
                                                            color:
                                                                Color.fromRGBO(
                                                                    0,
                                                                    0,
                                                                    0,
                                                                    0.0))),
                                                enabledBorder:
                                                    const UnderlineInputBorder(
                                                        borderSide: BorderSide(
                                                            color:
                                                                Color.fromRGBO(
                                                                    0,
                                                                    0,
                                                                    0,
                                                                    0.0))),
                                              ),
                                              validator: (v) {
                                                return validateLength(v, 10);
                                              },
                                              onSaved: (value) {
                                                editItem['des'] =
                                                    value.toString();
                                              },
                                              onChanged: (value) {
                                                editItem['des'] =
                                                    value.toString();
                                              })
                                        ])),
                              Padding(
                                  padding:
                                      const EdgeInsets.fromLTRB(0, 0, 0, 15),
                                  child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                            '${tr('sceneDevice')} ( ${(sceneDevice.length).toString()} )'),
                                        const SizedBox(
                                          height: 12,
                                        ),
                                        SizedBox(
                                            height: contentHeight -
                                                78 -
                                                50 -
                                                (editItem['des'] != null
                                                    ? 95 * 2 + 25
                                                    : 95) -
                                                17 * 2 -
                                                70,
                                            child: ListView.builder(
                                              itemCount: sceneDevice.length,
                                              itemBuilder:
                                                  (BuildContext context,
                                                      int index) {
                                                return Container(
                                                  padding:
                                                      const EdgeInsets.fromLTRB(
                                                          20, 10, 20, 10),
                                                  margin:
                                                      const EdgeInsets.fromLTRB(
                                                          0, 0, 0, 5),
                                                  decoration:
                                                      const BoxDecoration(
                                                    color: Colors.white,
                                                    borderRadius:
                                                        BorderRadius.all(
                                                            Radius.circular(
                                                                8.0)),
                                                  ),
                                                  child: Column(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment.start,
                                                    children: [
                                                      Row(
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .spaceBetween,
                                                        children: [
                                                          Text(
                                                            deviceIdxMap[
                                                                    sceneDevice[
                                                                            index]
                                                                        [
                                                                        'idx']] ??
                                                                '${tr('device')}${sceneDevice[index]['idx']}',
                                                            style:
                                                                getTipTitleAc(
                                                                    context),
                                                          ),
                                                          IconButton(
                                                              padding:
                                                                  const EdgeInsets
                                                                      .all(0),
                                                              alignment: Alignment
                                                                  .centerRight,
                                                              onPressed:
                                                                  () async {
                                                                _editDevice(
                                                                    index);
                                                              },
                                                              icon: const Icon(
                                                                MyIcons
                                                                    .icon_edit,
                                                                size: 16,
                                                                color: Color
                                                                    .fromRGBO(
                                                                        153,
                                                                        153,
                                                                        153,
                                                                        1),
                                                              ))
                                                        ],
                                                      ),
                                                      const Divider(
                                                          height: 1,
                                                          color: Color.fromARGB(
                                                              46, 0, 0, 0)),
                                                      Padding(
                                                        padding:
                                                            const EdgeInsets
                                                                    .fromLTRB(
                                                                0, 10, 0, 5),
                                                        child: SizedBox(
                                                          width:
                                                              double.infinity,
                                                          child: Text(
                                                            tr(sceneDevice[
                                                                    index]
                                                                ['onOff']),
                                                            style:
                                                                deviceCardDescription(
                                                                    context),
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                );
                                              },
                                            )),
                                        const SizedBox(
                                          height: 10,
                                        ),
                                        ElevatedButton.icon(
                                            style: ElevatedButton.styleFrom(
                                              primary: Colors.white,
                                              onPrimary: Colors.black,
                                              elevation: 0,
                                              minimumSize: const Size(
                                                  double.infinity, 50),
                                            ),
                                            onPressed: () {
                                              _selectDevice();
                                            },
                                            icon: const Icon(
                                                Icons.add_circle_outline,
                                                color: Color.fromRGBO(
                                                    51, 51, 51, 1)),
                                            label: Text(
                                              sceneDevice.isEmpty
                                                  ? 'addDevice'
                                                  : 'selectDevice',
                                              style: const TextStyle(
                                                  color: Color.fromRGBO(
                                                      51, 51, 51, 1),
                                                  fontSize: 16),
                                            ).tr())
                                      ]))
                            ],
                          ),
                        ),
                      )),
                      Container(
                          width: 375.w,
                          height: 48 + 30,
                          padding: const EdgeInsets.all(15),
                          decoration: const BoxDecoration(
                              color: Color.fromRGBO(243, 243, 243, 1),
                              // color: Colors.white,
                              border: null,
                              borderRadius: BorderRadius.only(
                                topRight: Radius.circular(0.0),
                                topLeft: Radius.circular(0),
                                bottomRight: Radius.circular(8.0),
                                bottomLeft: Radius.circular(8.0),
                              )),
                          child: Flex(
                            direction: Axis.horizontal,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              kongButton(
                                buttonSize: Size(167.w, 48),
                                label: tr('cancel'),
                                onPress: () async {
                                  Navigator.of(context).pop();
                                },
                                isSubmit: false,
                              ),
                              kongButton(
                                buttonSize: Size(167.w, 48),
                                label: tr('finish'),
                                onPress: () async {
                                  bool isback = await divConfirmDialog(context,
                                      confirmDescription: tr('layoutfirm'));
                                  if (isback) {
                                    _save();
                                  }
                                },
                                isSubmit: true,
                              ),
                            ],
                          ))
                    ]))));
  }

  _save() {
    List turnon = [];
    List turnoff = [];
    for (var element in sceneDevice) {
      if (element['onOff'] == 'turnon') {
        turnon.add(element['idx']);
      } else {
        turnoff.add(element['idx']);
      }
    }
    editItem['turnon'] = turnon;
    editItem['turnoff'] = turnoff;
    if (scenes.length == widget.editItemIndex) {
      scenes.add(editItem);
    } else {
      scenes[widget.editItemIndex] = editItem;
    }

    _vrfsetttingController.setScenes(scenes);
    Navigator.of(context).pop();
  }

  _editDevice(index) async {
    var editItem = sceneDevice[index];
    bool? back = await showModalBottomSheet(
      context: context,
      backgroundColor: const Color.fromARGB(0, 107, 107, 107),
      isScrollControlled: true,
      builder: (BuildContext context) {
        return Container(
          width: double.infinity,
          height: MediaQuery.of(context).size.height * 0.75,
          clipBehavior: Clip.antiAlias,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20.0),
              topRight: Radius.circular(20.0),
            ),
          ),
          child: sceneDeviceEdit(
            contentHeight: MediaQuery.of(context).size.height * 0.75,
            sceneDevice: sceneDevice,
            editDevice: editItem,
            onDelect: () {
              sceneDevice.removeWhere((de) => de['idx'] == editItem['idx']);
              setState(() {
                sceneDevice;
              });
            },
            onDetermine: (val) {
              if (val.isNotEmpty) {
                for (var element in sceneDevice) {
                  if (val.contains(element['idx'])) {
                    element['onOff'] = editItem['onOff'];
                  }
                }
              }
              sceneDevice[index] = editItem;
              setState(() {
                sceneDevice;
              });
            },
          ),
        );
      },
    );
  }

  _selectDevice() async {
    List sceneDeviceBase = jsonDecode(jsonEncode(sceneDevice));
    bool? back = await showModalBottomSheet(
      context: context,
      backgroundColor: const Color.fromARGB(0, 107, 107, 107),
      isScrollControlled: true,
      builder: (BuildContext context) {
        return Container(
          width: double.infinity,
          height: MediaQuery.of(context).size.height * 0.75,
          clipBehavior: Clip.antiAlias,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20.0),
              topRight: Radius.circular(20.0),
            ),
          ),
          child: Column(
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
                        tr('selectDevice'),
                        style: getBottomSheetTitleStyle(context),
                      ),
                    ),
                    const SizedBox(
                      width: 68,
                      child: Text(''),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1.0, color: Color.fromARGB(46, 0, 0, 0)),
              Expanded(
                  child: Container(
                      width: double.infinity,
                      height: double.infinity,
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                      child: ListView.separated(
                        itemCount: _vrfsetttingController.devices.length,
                        itemBuilder: (BuildContext context, int index) {
                          return ListTile(
                              onTap: () {},
                              trailing: RoundCheckBox(
                                isChecked: sceneDeviceBase.any((de) =>
                                    de['idx'] ==
                                    _vrfsetttingController.devices[index]
                                        ['idx']),
                                onTap: (selected) {
                                  if (sceneDeviceBase.any((de) =>
                                      de['idx'] ==
                                      _vrfsetttingController.devices[index]
                                          ['idx'])) {
                                    sceneDeviceBase.removeWhere((de) =>
                                        de['idx'] ==
                                        _vrfsetttingController.devices[index]
                                            ['idx']);
                                  } else {
                                    sceneDeviceBase.add({
                                      'idx': _vrfsetttingController
                                          .devices[index]['idx'],
                                      'onOff': ''
                                    });
                                  }
                                },
                                size: 20,
                                checkedWidget: const Icon(
                                  Icons.check,
                                  color: Colors.white,
                                  size: 16,
                                ),
                                checkedColor:
                                    Theme.of(context).colorScheme.secondary,
                                border: Border.all(
                                    // width: 1,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .secondary),
                              ),
                              title: Text(
                                  _vrfsetttingController.devices[index]['n']));
                        },
                        separatorBuilder: (BuildContext context, int index) {
                          return const Divider(
                              height: 1, color: Color.fromARGB(46, 0, 0, 0));
                        },
                      ))),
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
                                      color: Theme.of(context)
                                          .colorScheme
                                          .secondary)),
                                  //定义文本的样式 这里设置的文本颜色，但是是不会起作用的
                                  textStyle: MaterialStateProperty.all(
                                      const TextStyle(
                                          fontSize: 16,
                                          color: Color(0xFF12507B))),
                                  foregroundColor: MaterialStateProperty.all(
                                      Theme.of(context).colorScheme.secondary),
                                  // 设置按钮圆角大小
                                  shape: MaterialStateProperty.all(
                                      const RoundedRectangleBorder(
                                          borderRadius: BorderRadius.all(
                                              Radius.circular(8))))),
                              onPressed: () {
                                Navigator.of(context).pop(false);
                              },
                              child: Text(tr('cancel').toUpperCase()))),
                      SizedBox(
                          width: 155.w, // 宽度值必须设置为double.infinity
                          height: 48,
                          child: ElevatedButton(
                              style: ButtonStyle(
                                  backgroundColor: MaterialStateProperty.all(
                                      Theme.of(context).colorScheme.secondary),
                                  //定义文本的样式 这里设置的文本颜色，但是是不会起作用的
                                  textStyle: MaterialStateProperty.all(
                                      const TextStyle(fontSize: 14)),
                                  // 设置按钮圆角大小
                                  shape: MaterialStateProperty.all(
                                      const RoundedRectangleBorder(
                                          borderRadius: BorderRadius.all(
                                              Radius.circular(8))))),
                              onPressed: () {
                                setState(() {
                                  sceneDevice = sceneDeviceBase;
                                });
                                Navigator.of(context).pop(true);
                              },
                              child: Text(tr('determine').toUpperCase())))
                    ],
                  ))
            ],
          ),
        );
      },
    );
  }
}
