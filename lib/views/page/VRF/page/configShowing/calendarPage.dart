/*
 * @Author: hanlifeng 
 * @Date: 2024-05-Tu 04:15:31 
 * @Last Modified by:   hanlifeng 
 * @Last Modified time: 2024-05-Tu 04:15:31 
 * 
 * 日程展示页：
 *  通过日历组件切换选中显示的weeday，然后过来日程，显示对应的
 * 
 */

import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:kong/unit/style.dart';
import 'package:kong/views/page/VRF/share.dart';
import 'package:table_calendar/table_calendar.dart';


class calendarPage extends StatefulWidget {
  calendarPage({super.key});

  @override
  State<calendarPage> createState() => _calendarPageState();
}

class _calendarPageState extends State<calendarPage> {
  final vrfsetttingController _vrfsetttingController =
      Get.put(vrfsetttingController());

  @override
  void initState() {
    super.initState();
  }

  DateTime _focusedDay = DateTime.now();
  String activeDayWeek = DateTime.now().weekday.toString();
  List<DateTime> _selectedDays = [DateTime.now()];

  void _onDaySelected(DateTime selectedDay, DateTime focusedDay) {
    setState(() {
      _selectedDays = [selectedDay];
      _focusedDay = focusedDay;
      activeDayWeek = focusedDay.weekday.toString();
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
                title: const Text("schedule").tr(),
                centerTitle: true,
                actions: []),
            body: Scaffold(
                resizeToAvoidBottomInset: false,
                floatingActionButton: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [],
                ),
                body: SingleChildScrollView(
                    child: Container(
                        width: double.infinity,
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                margin: const EdgeInsets.all(18),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8.0),
                                  color: Colors.white,
                                ),
                                padding: const EdgeInsets.all(15),
                                child: TableCalendar(
                                  locale: 'zh_CN',
                                  calendarBuilders: CalendarBuilders(
                                    dowBuilder: (context, day) {
                                      if (day.weekday == DateTime.sunday) {
                                        final text = DateFormat.E().format(day);

                                        return Center(
                                          child: Text(
                                            text,
                                          ),
                                        );
                                      }
                                    },
                                  ),
                                  key: ValueKey(_focusedDay.microsecond),
                                  onDaySelected: _onDaySelected,
                                  holidayPredicate: (day) {
                                    // Every 20th day of the month will be treated as a holiday
                                    // return day.day == 20;
                                    return false;
                                  },
                                  onPageChanged: (focusedDay) {},
                                  selectedDayPredicate: (day) =>
                                      _selectedDays.contains(day),
                                  firstDay: DateTime.utc(2010, 10, 16),
                                  lastDay: DateTime.utc(2030, 3, 14),
                                  focusedDay: _focusedDay,
                                  eventLoader: (day) {
                                    return [1, 5].contains(day.weekday)
                                        ? [day]
                                        : [];
                                  },
                                ),
                              ),
                              Container(
                                  margin:
                                      const EdgeInsets.fromLTRB(18, 15, 18, 0),
                                  child: Text(
                                    'today_schedule',
                                    style: deviceCardTitle(context),
                                  ).tr()),
                              scheduleList(
                                key: ValueKey(activeDayWeek),
                                activeDayWeek: activeDayWeek,
                              )
                            ]))))));
  }
}

class scheduleList extends StatefulWidget {
  String activeDayWeek;
  scheduleList({super.key, required this.activeDayWeek});

  @override
  State<scheduleList> createState() => _scheduleListState();
}

class _scheduleListState extends State<scheduleList> {
  final vrfsetttingController _vrfsetttingController =
      Get.put(vrfsetttingController());
  List ShowList = [];
  Map scenes = {};
  _initShowList() {
    if (_vrfsetttingController.scenes.value.isNotEmpty) {
      for (var element in _vrfsetttingController.scenes.value) {
        scenes[element['idx'].toString()] = element;
      }
    }
    setState(() {
      scenes;
    });
    if (_vrfsetttingController.schedule.value.isNotEmpty) {
      ShowList = _vrfsetttingController.schedule.value
          .where((element) =>
              element['weekdays'] != null &&
              element['weekdays'].contains(widget.activeDayWeek))
          .toList();
      setState(() {
        ShowList;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _initShowList();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: ShowList.length * 77 + 18,
      margin: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8.0),
        color: Colors.white,
      ),
      padding: const EdgeInsets.all(10),
      child: ListView.builder(
        physics: const NeverScrollableScrollPhysics(),
        itemCount: ShowList.length,
        itemBuilder: (BuildContext context, int index) {
          return SizedBox(
              width: double.infinity,
              // height: 67,
              child: Column(
                children: [
                  Container(
                    width: double.infinity,
                    decoration: const BoxDecoration(color: Colors.white),
                    child: Center(
                      child: Column(
                        children: [
                          Container(
                            width: 270.w,
                            padding: const EdgeInsets.fromLTRB(0, 16, 0, 16),
                            child: Flex(
                              direction: Axis.horizontal,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          GestureDetector(
                                              onTap: () {},
                                              child: Row(
                                                children: [
                                                  Container(
                                                    width: 3,
                                                    height: 14,
                                                    color: Theme.of(context)
                                                        .colorScheme
                                                        .secondary,
                                                  ),
                                                  const SizedBox(
                                                    width: 5,
                                                  ),
                                                  Text(
                                                      ShowList[index]['n']
                                                          .toString(),
                                                      style: getTipTitleAc(
                                                          context))
                                                ],
                                              )),
                                        ],
                                      ),
                                      SizedBox(
                                        height: 16,
                                      ),
                                      if (ShowList[index]['t'] != null)
                                        SizedBox(
                                            width: double.infinity,
                                            // height: 24,
                                            child: Row(
                                              children: [
                                                SizedBox(
                                                  width: 44,
                                                  child: Text(
                                                          ShowList[index]['t'],
                                                          style:
                                                              deviceCardDescription(
                                                                  context))
                                                      .tr(),
                                                ),
                                                Text(
                                                        scenes[ShowList[index][
                                                                    'scIdx'
                                                                        .toString()]] !=
                                                                null
                                                            ? scenes[ShowList[
                                                                            index]
                                                                        ['scIdx']
                                                                    .toString()]
                                                                ['n']
                                                            : '${tr("name.scene")}${ShowList[index]['scIdx']}',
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
          ;
        },
      ),
    );
  }
}
