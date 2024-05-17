/*
 * @Author: FishHaveMine 751174479@qq.com
 * @Date: 2024-05-11 17:29:19
 * @LastEditors: FishHaveMine 751174479@qq.com
 * @LastEditTime: 2024-05-17 09:40:08
 * @FilePath: /kong_matser/lib/views/page/VRF/page/configShowing/scenceShow.dart
 * @Description: 这是默认设置,请设置`customMade`, 打开koroFileHeader查看配置 进行设置: https://github.com/OBKoro1/koro1FileHeader/wiki/%E9%85%8D%E7%BD%AE
 */
import 'dart:async';
import 'dart:convert';
import 'dart:ffi';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:kong/unit/confirm.dart';
import 'package:kong/unit/style.dart';
import 'package:kong/views/page/VRF/share.dart';

import '../../unit/udpUnit.dart';
import 'calendarPage.dart';

class scenceShow extends StatefulWidget {
  const scenceShow({super.key});

  @override
  State<scenceShow> createState() => _scenceShowState();
}

class _scenceShowState extends State<scenceShow> {
  bool isExpend = false;
  int activeScenceIdx = -1;
  List scenceList = [
    {
      "idx": 1,
      "n": "营业场景",
      "des": "营业场景",
      "turnon": [1, 2, 3, 4, 5],
      "turnoff": [6, 7, 8]
    },
    {
      "idx": 2,
      "n": "打烊场景",
      "des": "打烊场景",
      "turnon": [1, 2, 3, 4, 5],
      "turnoff": [6, 7, 8]
    },
    {
      "idx": 3,
      "n": "店员场景",
      "des": "店员场景",
      "turnon": [1, 2, 3, 4, 5],
      "turnoff": [6, 7, 8]
    },
    {
      "idx": 4,
      "n": "自定义场景",
      "des": "自定义场景",
      "turnon": [1, 2, 3, 4, 5],
      "turnoff": [6, 7, 8]
    }
  ];
  List scheduleList = [];

  double scheduleListHeight = 0;
  Map scenes = {};

  final vrfsetttingController _vrfsetttingController =
      Get.put(vrfsetttingController());

  _intMap() {
    if (scenceList.isNotEmpty) {
      for (var element in scenceList) {
        scenes[element['idx']] = element;
      }
    }
    setState(() {
      scenes;
    });
  }

  int errorTime = 0;
  _getCurrentScene() async {
    try {
      SmartDialog.showLoading(msg: "获取设备当前运行场景中....");
      var back = await udpService?.post({
        "op": "get_current_scene",
        "data": {},
      });
      setState(() {
        activeScenceIdx = int.parse(back['scIdx'].toString());
      });
      errorTime = 0;
      SmartDialog.dismiss();
    } catch (e) {
      print(e);
      if (errorTime < 6) {
        errorTime++;
        _getCurrentScene();
        return;
      } else {
        SmartDialog.dismiss();
      }
    }
  }

  _SetCurrentScene(idx) async{
     try {
      SmartDialog.showLoading(msg: "同步场景中....");
      var back = await udpService?.post({
        "op": "set_current_scene",
        "data": {"scIdx":idx},
      });
      setState(() {
        activeScenceIdx = int.parse(back['scIdx'].toString());
      });
      errorTime = 0;
      SmartDialog.dismiss();
    } catch (e) {
      print(e);
      if (errorTime < 6) {
        errorTime++;
        _SetCurrentScene(idx);
        return;
      } else {
        SmartDialog.dismiss();
      }
    }
  }

  _initData() {
    print('_initData');
    for (var i = 0; i < 20; i++) {
      scheduleList.add({
        "n": "n${i + 1}",
        "time": "10:50",
        "weekdays": "${(i + 1) % 7 == 0 ? 1 : (i + 1) % 7}",
        "scIdx": i
      });
      scenceList.add({
        "idx": 5 + i,
        "n": "自定义场景${i + 1}",
        "des": "自定义场景${i + 1}",
        "turnon": [1, 2, 3, 4, 5],
        "turnoff": [6, 7, 8]
      });
    }
    Future.delayed(Duration.zero, () {
      List baseData = jsonDecode(jsonEncode(scheduleList));
      _vrfsetttingController.setSchedules(baseData);
    });

    setState(() {
      scenceList;
      scheduleList;
    });
  }

  @override
  void initState() {
    super.initState();
    _initData();
    _intMap();
    _getCurrentScene();
  }

  @override
  void dispose() {
    super.dispose();
  }

  void changeScence(item) async {
    bool isChange = await divConfirmDialog(context,
        confirmDescription: '是否切换场景至: ${item['n']}');
    if (isChange) {
      _SetCurrentScene(int.parse(item['idx'].toString()));
      // setState(() {
      //   activeScenceIdx = int.parse(item['idx'].toString());
      // });
    }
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

    double showHeight = scheduleList.length * 89 +
        (!isExpend
            ? (41 + 15 + 16)
            : (scenceList.length / 3).ceil() * (41 + 15 + 16)) +
        132 +
        40;
    return SingleChildScrollView(
        child: Container(
      height: showHeight > contentHeight ? showHeight : contentHeight,
      padding: const EdgeInsets.fromLTRB(35, 0, 35, 0),
      color: Colors.white,
      child: Column(
        children: [
          Padding(
              padding: const EdgeInsets.fromLTRB(0, 10, 0, 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text('场景控制', style: deviceCardTitle(context)),
                  GestureDetector(
                    onTap: () async {
                      setState(() {
                        isExpend = !isExpend;
                      });
                    },
                    child: SizedBox(
                      width: 80,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            isExpend ? '收起' : '全部',
                            style:
                                TextStyle(color: Theme.of(context).focusColor),
                          ),
                          Icon(Icons.keyboard_arrow_down,
                              color: Theme.of(context).focusColor)
                        ],
                      ),
                    ),
                  ),
                ],
              )),
          if (!isExpend)
            SizedBox(
                height: (41 + 15 + 16),
                child: ListView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: 1,
                  itemBuilder: (context, index) {
                    int startIndex = 0;
                    int endIndex = 3;
                    List sublist = scenceList.sublist(startIndex, endIndex);
                    return Row(
                      children: sublist.map((item) {
                        return Expanded(
                          child: Container(
                            margin: const EdgeInsets.all(8),
                            height: 41 + 15,
                            child: Center(
                              child: GestureDetector(
                                  onTap: () async {
                                    changeScence(item);
                                  },
                                  child: Container(
                                    height: 41,
                                    width: 64,
                                    decoration: BoxDecoration(
                                      color: activeScenceIdx == item['idx']
                                          ? Theme.of(context)
                                              .colorScheme
                                              .secondary
                                          : const Color.fromRGBO(
                                              242, 242, 242, 1),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Center(
                                      child: Text(
                                        item['n'].toString().substring(0, 2),
                                        style: TextStyle(
                                            color:
                                                activeScenceIdx == item['idx']
                                                    ? Colors.white
                                                    : Colors.black),
                                      ),
                                    ),
                                  )),
                            ),
                          ),
                        );
                      }).toList(),
                    );
                  },
                )),
          if (isExpend)
            SizedBox(
                height: (scenceList.length / 3).ceil() * (41 + 15 + 16),
                child: ListView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: (scenceList.length / 3).ceil(),
                  itemBuilder: (context, index) {
                    int startIndex = index * 3;
                    int endIndex = startIndex + 3;
                    if (endIndex > scenceList.length) {
                      endIndex = scenceList.length;
                    }
                    List sublist = scenceList.sublist(startIndex, endIndex);
                    return Row(
                      children: sublist.map((item) {
                        return Expanded(
                          child: GestureDetector(
                              onTap: () async {
                                changeScence(item);
                              },
                              child: Container(
                                margin: const EdgeInsets.all(8),
                                height: 41 + 15,
                                child: Center(
                                  child: Container(
                                    height: 41,
                                    width: 64,
                                    decoration: BoxDecoration(
                                      color: activeScenceIdx == item['idx']
                                          ? Theme.of(context)
                                              .colorScheme
                                              .secondary
                                          : const Color.fromRGBO(
                                              242, 242, 242, 1),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Center(
                                      child: Text(
                                        item['n'].toString().substring(0, 2),
                                        style: TextStyle(
                                            color:
                                                activeScenceIdx == item['idx']
                                                    ? Colors.white
                                                    : Colors.black),
                                      ),
                                    ),
                                  ),
                                ),
                              )),
                        );
                      }).toList(),
                    );
                  },
                )),
          Padding(
              padding: const EdgeInsets.fromLTRB(0, 10, 0, 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Row(
                    children: [
                      Text(
                        '今日日程',
                        style: deviceCardTitle(context),
                      ),
                      const Padding(padding: EdgeInsets.all(5)),
                      GestureDetector(
                          onTap: () async {
                            Get.to(calendarPage());
                          },
                          child: Image.asset(
                            'images/icon/ic_schedule@3x.png',
                            width: 23,
                          )),
                    ],
                  )
                ],
              )),
          SizedBox(
              height: scheduleList.length * 90,
              child: ListView.builder(
                physics: const NeverScrollableScrollPhysics(),
                itemCount: scheduleList.length,
                itemBuilder: (BuildContext context, int index) {
                  return SizedBox(
                      width: double.infinity,
                      height: 90,
                      child: Column(
                        children: [
                          Container(
                            width: double.infinity,
                            decoration:
                                const BoxDecoration(color: Colors.white),
                            child: Center(
                              child: Column(
                                children: [
                                  Container(
                                    width: 270.w,
                                    padding:
                                        const EdgeInsets.fromLTRB(0, 16, 0, 16),
                                    child: Flex(
                                      direction: Axis.horizontal,
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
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
                                                            width: 3,
                                                            height: 14,
                                                            color: Theme.of(
                                                                    context)
                                                                .colorScheme
                                                                .secondary,
                                                          ),
                                                          const SizedBox(
                                                            width: 5,
                                                          ),
                                                          Text(
                                                              scheduleList[
                                                                          index]
                                                                      ['n']
                                                                  .toString(),
                                                              style:
                                                                  getTipTitleAc(
                                                                      context))
                                                        ],
                                                      )),
                                                ],
                                              ),
                                              const Padding(
                                                padding: EdgeInsets.fromLTRB(
                                                    0, 0, 0, 16),
                                              ),
                                              if (scheduleList[index]
                                                      ['weekdays'] !=
                                                  null)
                                                SizedBox(
                                                    width: double.infinity,
                                                    height: 24,
                                                    child: Row(
                                                      children: [
                                                        Text("wdaysTitle",
                                                                style:
                                                                    deviceCardDescription(
                                                                        context))
                                                            .tr(),
                                                        SizedBox(
                                                          width: 270.w - 100,
                                                          height: 24,
                                                          child: weekShow(
                                                            week: scheduleList[
                                                                    index]
                                                                ['weekdays'],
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
                                          color: Color.fromARGB(46, 0, 0, 0)))
                                ],
                              ),
                            ),
                          ),
                        ],
                      ));
                },
              )),
        ],
      ),
    ));
  }
}
