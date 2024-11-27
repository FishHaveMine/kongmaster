/*
 * @Author: hanlifeng 
 * @Date: 2024-05-Tu 04:21:51 
 * @Last Modified by:   hanlifeng 
 * @Last Modified time: 2024-05-Tu 04:21:51 
 * 
 * 日程配置页面：基础日程对象   { "n": "", "t": "01:00", "weekdays": "12345", "scIdx": '' }
 *  n：名称
 *  t：时分
 *  weekdays：重复的周期（周一 ~ 周日）
 *  wdays：weekdays处理后的二进制数字
 *  scIdx：绑定的场景ID
 */

import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:kong/unit/style.dart';
import 'package:kong/views/page/NFC/page/ddssettting/page/unit.dart';
import 'package:kong/views/page/VRF/share.dart';
import 'package:kong/views/page/VRF/unit/scheduleForm.dart';
import 'package:kong/views/page/VRF/unit/udpUnit.dart';
import 'package:kong/views/public/myIcons.dart';

class schedulePage extends StatefulWidget {
  const schedulePage({super.key});

  @override
  State<schedulePage> createState() => _schedulePageState();
}

class _schedulePageState extends State<schedulePage> {
  List schedule = [];
  Map scenes = {};
  final vrfsetttingController _vrfsetttingController =
      Get.put(vrfsetttingController());

  DateTime nowDay = DateTime.now();
  int activeDay = 0;
  @override
  void dispose() {
    super.dispose();
    errorTime = 99;
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    nowDay = DateTime.now();
    setState(() {
      activeDay = nowDay.weekday;
    });
    _initList();
    _intMap();
  }

  List<int> showDay = [7, 1, 2, 3, 4, 5, 6];
  int errorTime = 0;
  _initList() async {
    print('_scencePagestate _initList');
    if (_vrfsetttingController.devices.isEmpty &&
        !_vrfsetttingController.devices_Loaded.value) {
      SmartDialog.showLoading(msg: tr("vrfsettting.getdate"));
      try {
        var back = await udpService?.post({
          "op": "get_config_deviceList",
          "data": {},
        });
        _vrfsetttingController.setScenes(back['data']['deviceList']);
        SmartDialog.dismiss();
        errorTime = 0;
      } catch (e) {
        print(e);
        if (errorTime < 6) {
          errorTime++;
          _initList();
          return;
        } else {
          SmartDialog.dismiss();
        }
      }
    }

    if (_vrfsetttingController.scenes.isEmpty &&
        !_vrfsetttingController.scenes_Loaded.value) {
      SmartDialog.showLoading(msg: tr("vrfsettting.getsceneList"));
      try {
        var back = await udpService?.post({
          "op": "get_config_sceneList",
          "data": {},
        });
        _vrfsetttingController.setScenes(back['data']['sceneList']);
        SmartDialog.dismiss();
        errorTime = 0;
      } catch (e) {
        print(e);
        if (errorTime < 6) {
          errorTime++;
          _initList();
          return;
        } else {
          SmartDialog.dismiss();
        }
      }
    }

    if (_vrfsetttingController.schedule.isEmpty &&
        !_vrfsetttingController.schedule_Loaded.value) {
      SmartDialog.showLoading(msg: tr("vrfsettting.getscheduleList"));
      try {
        var back = await udpService?.post({
          "op": "get_config_scheduleList",
          "data": {},
        });
        _vrfsetttingController.setSchedules(back['data']['scheduleList']);
        SmartDialog.dismiss();

        setState(() {
          schedule = back['data']['scheduleList'];
        });
        errorTime = 0;
      } catch (e) {
        print(e);
        if (errorTime < 6) {
          errorTime++;
          _initList();
          return;
        } else {
          SmartDialog.dismiss();
        }
      }
    } else {
      setState(() {
        schedule =
            jsonDecode(jsonEncode(_vrfsetttingController.schedule.value));
      });
    }
  }

  _intMap() {
    if (_vrfsetttingController.scenes.isNotEmpty) {
      for (var element in _vrfsetttingController.scenes) {
        scenes[element['idx'].toString()] = element;
      }
    }
    setState(() {
      scenes;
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
        MediaQuery.of(context).padding.bottom -
        50 -
        78 -
        17 -
        60;
    return schedule.isNotEmpty
        ? SizedBox(
            height: contentHeight,
            child: Column(
              children: [
                Container(
                    height: 41 + 15,
                    width: double.infinity,
                    padding: EdgeInsets.fromLTRB(0, 0, 0, 15),
                    decoration: const BoxDecoration(color: Colors.white),
                    child: Center(
                      child: SizedBox(
                        width: 270.w,
                        child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: 7,
                            itemBuilder: (BuildContext context, int index) {
                              return GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      activeDay = showDay[index];
                                    });
                                  },
                                  child: Container(
                                    width: 32,
                                    height: 41,
                                    decoration: BoxDecoration(
                                      color: activeDay == showDay[index]
                                          ? Theme.of(context)
                                              .colorScheme
                                              .secondary
                                          : const Color.fromRGBO(
                                              242, 242, 242, 1),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    margin:
                                        const EdgeInsets.fromLTRB(0, 0, 10, 0),
                                    child: Center(
                                      child: Text(
                                        tr('wdays${showDay[index]}'),
                                        style: TextStyle(
                                          color: activeDay == showDay[index]
                                              ? Colors.white
                                              : Colors.black,
                                        ),
                                      ),
                                    ),
                                  ));
                            }),
                      ),
                    )),
                SizedBox(
                  height: contentHeight - 98 - 23 - 41 - 15,
                  child: ListView.builder(
                      itemCount: schedule.isEmpty ? 1 : schedule.length,
                      itemBuilder: (BuildContext context, int index) {
                        // ignore: prefer_is_empty
                        if (schedule.length == 0) {
                          return Padding(
                              padding: const EdgeInsets.fromLTRB(0, 16, 0, 16),
                              child: ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    primary: Colors.white,
                                    onPrimary: Colors.black,
                                    elevation: 0,
                                    minimumSize:
                                        const Size(double.infinity, 50),
                                  ),
                                  onPressed: () {},
                                  icon: const Icon(Icons.add_circle_outline,
                                      color: Color.fromRGBO(51, 51, 51, 1)),
                                  label: const Text(
                                    'addSchedule',
                                    style: TextStyle(
                                        color: Color.fromRGBO(51, 51, 51, 1),
                                        fontSize: 16),
                                  ).tr()));
                        } else {
                          return schedule[index]['weekdays'] != null &&
                                  schedule[index]['weekdays']
                                      .contains(activeDay.toString())
                              ? SizedBox(
                                  width: double.infinity,
                                  child: Column(
                                    children: [
                                      Container(
                                        width: double.infinity,
                                        decoration: const BoxDecoration(
                                            color: Colors.white),
                                        child: Center(
                                          child: Column(
                                            children: [
                                              Container(
                                                width: 270.w,
                                                padding:
                                                    const EdgeInsets.fromLTRB(
                                                        0, 16, 0, 16),
                                                child: Flex(
                                                  direction: Axis.horizontal,
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceBetween,
                                                  children: [
                                                    Expanded(
                                                      child: Column(
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .center,
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          Row(
                                                            mainAxisAlignment:
                                                                MainAxisAlignment
                                                                    .spaceBetween,
                                                            children: [
                                                              GestureDetector(
                                                                  onTap: () {},
                                                                  child: Row(
                                                                    children: [
                                                                      Container(
                                                                        width:
                                                                            3,
                                                                        height:
                                                                            14,
                                                                        color: Theme.of(context)
                                                                            .colorScheme
                                                                            .secondary,
                                                                      ),
                                                                      const SizedBox(
                                                                        width:
                                                                            5,
                                                                      ),
                                                                      Text(
                                                                          schedule[index]['n']
                                                                              .toString(),
                                                                          style:
                                                                              getTipTitleAc(context))
                                                                    ],
                                                                  )),
                                                              GestureDetector(
                                                                  onTap: () {
                                                                    _editItem(
                                                                        index);
                                                                  },
                                                                  child:
                                                                      const Icon(
                                                                    MyIcons
                                                                        .icon_edit,
                                                                    // ignore: unnecessary_const
                                                                    color: const Color
                                                                            .fromRGBO(
                                                                        143,
                                                                        143,
                                                                        143,
                                                                        1),
                                                                    size: 16,
                                                                  ))
                                                            ],
                                                          ),
                                                          const Padding(
                                                            padding: EdgeInsets
                                                                .fromLTRB(0, 0,
                                                                    0, 16),
                                                          ),
                                                          Row(
                                                            children: [
                                                              Text(
                                                                  schedule[index]
                                                                          [
                                                                          't'] ??
                                                                      '--',
                                                                  style: deviceCardDescription(
                                                                      context)),
                                                              const SizedBox(
                                                                width: 14,
                                                              ),
                                                              Text(
                                                                  scenes[schedule[index]['scIdx']
                                                                              .toString()] ==
                                                                          null
                                                                      ? ''
                                                                      : scenes[schedule[index]['scIdx']
                                                                              .toString()]
                                                                          ['n'],
                                                                  style: deviceCardDescriptionBlack(
                                                                      context)),
                                                            ],
                                                          ),
                                                          const Padding(
                                                            padding: EdgeInsets
                                                                .fromLTRB(0, 0,
                                                                    0, 16),
                                                          ),
                                                          if (schedule[index][
                                                                  'weekdays'] !=
                                                              null)
                                                            SizedBox(
                                                                width: double
                                                                    .infinity,
                                                                height: 24,
                                                                child: Row(
                                                                  children: [
                                                                    Text("wdaysTitle",
                                                                            style:
                                                                                deviceCardDescription(context))
                                                                        .tr(),
                                                                    SizedBox(
                                                                      width: 270
                                                                              .w -
                                                                          100,
                                                                      height:
                                                                          24,
                                                                      child:
                                                                          weekShow(
                                                                        week: schedule[index]
                                                                            [
                                                                            'weekdays'],
                                                                      ),
                                                                    )
                                                                  ],
                                                                ))
                                                        ],
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              SizedBox(
                                                  width: 258.w,
                                                  child: const Divider(
                                                      height: 1,
                                                      color: Color.fromARGB(
                                                          46, 0, 0, 0)))
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ))
                              : Container();
                        }
                      }),
                ),
                Padding(
                    padding: const EdgeInsets.fromLTRB(0, 16, 0, 16),
                    child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          primary: Colors.white,
                          onPrimary: Colors.black,
                          elevation: 0,
                          minimumSize: const Size(double.infinity, 50),
                        ),
                        onPressed: () {
                          _addproduct();
                        },
                        icon: const Icon(Icons.add_circle_outline,
                            color: Color.fromRGBO(51, 51, 51, 1)),
                        label: const Text(
                          'addSchedule',
                          style: TextStyle(
                              color: Color.fromRGBO(51, 51, 51, 1),
                              fontSize: 16),
                        ).tr()))
              ],
            ),
          )
        : Padding(
            padding: const EdgeInsets.fromLTRB(0, 16, 0, 16),
            child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  primary: Colors.white,
                  onPrimary: Colors.black,
                  elevation: 0,
                  minimumSize: const Size(double.infinity, 50),
                ),
                onPressed: () {
                  _addproduct();
                },
                icon: const Icon(Icons.add_circle_outline,
                    color: Color.fromRGBO(51, 51, 51, 1)),
                label: const Text(
                  'addSchedule',
                  style: TextStyle(
                      color: Color.fromRGBO(51, 51, 51, 1), fontSize: 16),
                ).tr()),
          );
  }

  _addproduct() async {
    _editItem(schedule.length);
  }

  _editItem(item) async {
    bool isAdd = item == schedule.length;
    String idx = '';
    /**
     * dev_idx 需要按顺序
     */
    var _formKey = GlobalKey<FormState>();
    var editItem = isAdd
        ? {"n": "", "t": "01:00", "weekdays": "12345", "scIdx": ''}
        : json.decode(json.encode(schedule[item]));

    bool? back = await showModalBottomSheet(
      context: context,
      backgroundColor: const Color.fromARGB(0, 107, 107, 107),
      isScrollControlled: true,
      isDismissible: false,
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
                        isAdd ? tr('addSchedule') : tr('editSchedule'),
                        style: getBottomSheetTitleStyle(context),
                      ),
                    ),
                    if (isAdd)
                      const SizedBox(
                        width: 68,
                        child: Text(''),
                      ),
                    if (!isAdd)
                      Padding(
                          padding: const EdgeInsets.fromLTRB(0, 0, 15, 0),
                          child: IconButton(
                            onPressed: () async {
                              bool? isDelect = await delectConfirm(context,
                                  tip: tr('delectScheduleTip'));
                              if (isDelect == true) {
                                schedule.removeAt(item);
                                setState(() {
                                  schedule;
                                });
                                await _updataList();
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
                      width: double.infinity,
                      height: double.infinity,
                      child: SingleChildScrollView(
                          child: Container(
                        key: const ValueKey('devicesAddList'),
                        padding: const EdgeInsets.all(25.0),
                        child: Form(
                          key: _formKey,
                          autovalidateMode: AutovalidateMode.onUserInteraction,
                          child: scheduleEditForm(
                            scheduleItem: editItem,
                          ),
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
                                if (_formKey.currentState!.validate()) {
                                  _formKey.currentState?.save();
                                  if (isAdd) {
                                    schedule.add(editItem);
                                  } else {
                                    schedule[item] = editItem;
                                  }
                                  setState(() {
                                    schedule;
                                  });
                                  _updataList();
                                  Navigator.of(context).pop(true);
                                }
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

  _updataList() {
    _vrfsetttingController.setSchedules(schedule);
  }
}

class weekShow extends StatelessWidget {
  String week;
  weekShow({super.key, required this.week});

  @override
  Widget build(BuildContext context) {
    List weeks = week.split('');
    return ListView.builder(
      itemCount: weeks.length,
      scrollDirection: Axis.horizontal,
      itemBuilder: (BuildContext context, int index) {
        return Center(
          child: Text(
            tr('wdays${weeks[index]}') + (weeks.length - 1 != index ? '、' : ''),
            style: deviceCardDescription(context),
          ),
        );
      },
    );
  }
}
