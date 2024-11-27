/*
 * @Author: hanlifeng 
 * @Date: 2024-05-Tu 04:01:44 
 * @Last Modified by:   hanlifeng 
 * @Last Modified time: 2024-05-Tu 04:01:44 
 * 
 * 展示-场景控制页面：
 *  1.获取设备当前运行的场景、修改运行的场景；
 *  2.显示当日的日程；
 */

import 'dart:convert';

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
  List scenceList = [];
  List scheduleList = [];
  double showHeight = 0;

  int todayWeek = DateTime.now().weekday;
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
      SmartDialog.showLoading(msg: tr("vrfsettting.getsceneList"));
      var back = await udpService?.post({"op": "get_current_scene"});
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

  _SetCurrentScene(idx) async {
    try {
      SmartDialog.showLoading(msg: tr("vrfsettting.getsceneList"));
      var back = await udpService?.post({
        "op": "set_current_scene",
        "scIdx": idx,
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
    if (_vrfsetttingController.schedule.isNotEmpty) {
      scheduleList = jsonDecode(jsonEncode(_vrfsetttingController.schedule));
    }
    if (_vrfsetttingController.scenes.isNotEmpty) {
      scenceList = jsonDecode(jsonEncode(_vrfsetttingController.scenes));
    }
    // Future.delayed(Duration.zero, () {
    //   List baseData = jsonDecode(jsonEncode(scheduleList));
    //   _vrfsetttingController.setSchedules(baseData);
    // });

    showHeight = scheduleList.length * 89 +
        (!isExpend
            ? (41 + 15 + 16)
            : (scenceList.length / 3).ceil() * (41 + 15 + 16)) +
        132 +
        40;
    setState(() {
      scenceList;
      showHeight;
      scheduleList = scheduleList
          .where(
              (element) => element['weekdays'].contains(todayWeek.toString()))
          .toList();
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
        confirmDescription: tr("vrfsettting.changeScence",
            namedArgs: {"item": '${item['n']}'}));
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
        MediaQuery.of(context).padding.bottom -
        78 -
        132 -
        40 -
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
                  Text('scence_con', style: deviceCardTitle(context)).tr(),
                  if (scenceList.length > 3)
                    GestureDetector(
                      onTap: () async {
                        isExpend = !isExpend;
                        showHeight = scheduleList.length * 89 +
                            (!isExpend
                                ? (41 + 15 + 16)
                                : (scenceList.length / 3).ceil() *
                                    (41 + 15 + 16)) +
                            132 +
                            40;
                        setState(() {
                          isExpend;
                          showHeight;
                        });
                      },
                      child: SizedBox(
                        width: 90,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              isExpend ? 'unexpend' : 'expend',
                              style: TextStyle(
                                  color: Theme.of(context).focusColor),
                            ).tr(),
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
                    int endIndex =
                        scenceList.length >= 3 ? 3 : scenceList.length;
                    List sublist = scenceList.length >= 3
                        ? scenceList.sublist(startIndex, endIndex)
                        : scenceList;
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
                                        item['n'].length > 2
                                            ? item['n']
                                                .toString()
                                                .substring(0, 2)
                                            : item['n'],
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
                width: 720.w,
                height: (scenceList.length / 3).ceil() * (41 + 15 + 16),
                child: SingleChildScrollView(
                  child: Wrap(
                    alignment: WrapAlignment.start, // 左对齐
                    spacing: 8.0, // 列之间的间距
                    runSpacing: 8.0, // 行之间的间距
                    children: List.generate(scenceList.length, (index) {
                      // 生成12个示例项目
                      var item = scenceList[index];
                      return Container(
                          width: 90,
                          child: Center(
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
                                      width: 200.w,
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8),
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
                                          item['n'].toString(),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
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
                          ));
                    }),
                  ),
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
                        'today_schedule',
                        style: deviceCardTitle(context),
                      ).tr(),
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
                                              if (scheduleList[index]['t'] !=
                                                  null)
                                                SizedBox(
                                                    width: double.infinity,
                                                    height: 24,
                                                    child: Row(
                                                      children: [
                                                        Text(
                                                                scheduleList[
                                                                    index]['t'],
                                                                style:
                                                                    deviceCardDescription(
                                                                        context))
                                                            .tr(),
                                                        const Padding(
                                                            padding:
                                                                EdgeInsets.all(
                                                                    8)),
                                                        Text(
                                                                scenes[scheduleList[index][
                                                                            'scIdx']] !=
                                                                        null
                                                                    ? scenes[scheduleList[index]
                                                                            [
                                                                            'scIdx']]
                                                                        ['n']
                                                                    : '',
                                                                style:
                                                                    deviceCardDescriptionBlack(
                                                                        context))
                                                            .tr(),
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
