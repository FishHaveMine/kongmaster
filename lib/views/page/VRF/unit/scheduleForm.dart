/*
 * @Author: FishHaveMine 751174479@qq.com
 * @Date: 2024-05-08 17:04:44
 * @LastEditors: hanlf2 751174479@qq.com
 * @LastEditTime: 2024-11-06 20:22:03
 * @FilePath: /kong_matser/lib/views/page/VRF/unit/scheduleForm.dart
 * @Description: 这是默认设置,请设置`customMade`, 打开koroFileHeader查看配置 进行设置: https://github.com/OBKoro1/koro1FileHeader/wiki/%E9%85%8D%E7%BD%AE
 */
import 'package:dh_picker/dh_picker.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:kong/views/page/FormValidate/unit.dart';
import 'package:kong/views/page/VRF/share.dart';
import 'package:kong/views/public/DropdownList.dart';

import '../../../../unit/style.dart';

class scheduleEditForm extends StatefulWidget {
  var scheduleItem;
  scheduleEditForm({super.key, required this.scheduleItem});

  @override
  State<scheduleEditForm> createState() => _scheduleEditFormState();
}

class _scheduleEditFormState extends State<scheduleEditForm> {
  final vrfsetttingController _vrfsetttingController =
      Get.put(vrfsetttingController());
  late Map editItem;
  int hours = 1;
  int minu = 1;
  List weekdays = [];
  int hoursMin = 1;
  int minusMin = 1;
  List<Map<String, dynamic>> scenceOp = []; //场景选项
  _intOp() {
    if (_vrfsetttingController.scenes.isNotEmpty) {
      scenceOp = [];
      for (var scenes in _vrfsetttingController.scenes) {
        scenceOp.add({
          'text': scenes['n'],
          'label': scenes['n'],
          'value': scenes['idx']
        });
      }
      setState(() {
        scenceOp;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    editItem = widget.scheduleItem;
    if (editItem['weekdays'] != null && editItem['weekdays'] != "")
      weekdays = editItem['weekdays'].split('');
    if (editItem['t'] != null && editItem['t'].split(":").length == 2) {
      List TIME = editItem['t'].split(":");
      hours = int.parse(TIME[0].toString());
      minu = int.parse(TIME[1].toString());
      hoursMin = int.parse(TIME[0].toString());
      minusMin = int.parse(TIME[0].toString());
    }
    setState(() {
      editItem;
      hours;
      minu;
    });
    _intOp();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
            padding: const EdgeInsets.fromLTRB(0, 0, 0, 15),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(tr('scheduleName')),
              const SizedBox(
                height: 12,
              ),
              TextFormField(
                  initialValue: editItem['n'].toString(),
                  keyboardType: TextInputType.text,
                  decoration: InputDecoration(
                    // labelText: tr('deviceName'),
                    hintText: tr("scheduleNameTip"),
                    labelStyle: getTipContent(context),
                    filled: true,
                    fillColor: const Color.fromRGBO(243, 243, 243, 1),
                    focusedBorder: const UnderlineInputBorder(
                        borderSide:
                            BorderSide(color: Color.fromRGBO(0, 0, 0, 0.0))),
                    enabledBorder: const UnderlineInputBorder(
                        borderSide:
                            BorderSide(color: Color.fromRGBO(0, 0, 0, 0.0))),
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
        Padding(
            padding: const EdgeInsets.fromLTRB(0, 0, 0, 15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tr('name.scene')),
                const SizedBox(
                  height: 12,
                ),
                MyDropdownButtonFormField(
                  optionsList: scenceOp,
                  needTr: false,
                  initValue: editItem['scIdx'].toString(),
                  changeCallBack: (value) => {
                    if (value != null)
                      {
                        editItem['scIdx'] = value.toString(),
                      }
                  },
                  title: '',
                ),
              ],
            )),
        Padding(
            padding: const EdgeInsets.fromLTRB(0, 0, 0, 15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tr('scheduleTime')),
                const SizedBox(
                  height: 12,
                ),
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  SizedBox(
                    width: 100.w,
                    height: 160,
                    child: CupertinoPicker(
                      itemExtent: 32.0,
                      onSelectedItemChanged: (int index) {
                        setState(() {
                          hoursMin = 1;
                          hours = int.parse(index.toString());
                        });
                        editItem['t'] =
                            '${hours < 10 ? '0$hours' : hours}:${minu < 10 ? '0$minu' : minu}';
                      },
                      children: List<Widget>.generate(24, (int index) {
                        return Center(
                          child: Text('${index}'),
                        );
                      }),
                      scrollController:
                          FixedExtentScrollController(initialItem: hours),
                    ),

                    //  NumberPicker(
                    //   max: 24,
                    //   min: 1,
                    //   interval: 1,
                    //   looping: true,
                    //   indexFormat: (value) => "$value",
                    //   itemExtent: 60,
                    //   onSelectedItemChanged: (value) {
                    //     print(value);
                    //     setState(() {
                    //       hoursMin = 1;
                    //       hours = int.parse(value.toString());
                    //     });
                    //     editItem['t'] = '${hours < 10 ? '0$hours' : hours}:${minu < 10 ? '0$minu' : minu}';
                    //   },
                    //   textStyle: const TextStyle(fontSize: 30),
                    //   labelAlignment: Alignment.center,
                    //   label: Text(''),
                    //   labelPadding: const EdgeInsets.only(left: 50, bottom: 16),
                    // ),
                  ),
                  SizedBox(
                    height: 160,
                    child: Center(
                      child: Text("hours").tr(),
                    ),
                  ),
                  SizedBox(
                    width: 100.w,
                    height: 160,
                    child: CupertinoPicker(
                      itemExtent: 32.0,
                      onSelectedItemChanged: (int index) {
                        setState(() {
                          minusMin = 0;
                          minu = int.parse(index.toString());
                        });
                        editItem['t'] =
                            '${hours < 10 ? '0$hours' : hours}:${minu < 10 ? '0$minu' : minu}';
                      },
                      children: List<Widget>.generate(59, (int index) {
                        return Center(
                          child: Text('${index}'),
                        );
                      }),
                      scrollController:
                          FixedExtentScrollController(initialItem: minu),
                    ),
                    // NumberPicker(
                    //                 max: 59,
                    //                 min: 0,
                    //                 interval: 1,
                    //                 looping: true,
                    //                 indexFormat: (value) => "$value",
                    //                 itemExtent: 60,
                    //                 onSelectedItemChanged: (value) {
                    //                   setState(() {
                    //                     minusMin = 0;
                    //                     minu = int.parse(value.toString());
                    //                   });
                    //                   editItem['t'] = '${hours < 10 ? '0$hours' : hours}:${minu < 10 ? '0$minu' : minu}';
                    //                 },
                    //                 textStyle: const TextStyle(fontSize: 30),
                    //                 labelAlignment: Alignment.center,
                    //                 label: Text(''),
                    //                 labelPadding: const EdgeInsets.only(left: 50, bottom: 16),
                    //               ),
                  ),
                  SizedBox(
                    height: 160,
                    child: Center(
                      child: Text("minu").tr(),
                    ),
                  )
                ])
              ],
            )),
        Padding(
            padding: const EdgeInsets.fromLTRB(0, 0, 0, 15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tr('schedulewdays')),
                const Padding(padding: EdgeInsets.all(8)),
                SizedBox(
                    width: double.infinity,
                    height: 28,
                    key: ValueKey(weekdays.join('-')),
                    child: weekShow(
                      toggle: (val) {
                        String intval = val.toString();
                        if (weekdays.contains(intval)) {
                          weekdays.remove(intval);
                        } else {
                          weekdays.add(intval);
                        }
                        weekdays.sort((a, b) =>
                            int.parse(a.toString()) - int.parse(b.toString()));
                        editItem['weekdays'] = weekdays.join('');
                        setState(() {
                          weekdays;
                        });
                      },
                      week: editItem['weekdays'],
                    )),
              ],
            )),
      ],
    );
  }
}

class weekShow extends StatelessWidget {
  String week;
  Function toggle;
  weekShow({super.key, required this.week, required this.toggle});
  List<int> showDay = [7, 1, 2, 3, 4, 5, 6];

  @override
  Widget build(BuildContext context) {
    List weeks = week.split('');
    return ListView.builder(
      itemCount: showDay.length,
      scrollDirection: Axis.horizontal,
      itemBuilder: (BuildContext context, int index) {
        return Center(
            child: GestureDetector(
          onTap: () {
            toggle(showDay[index]);
          },
          child: Container(
            width: 28,
            height: 28,
            margin: const EdgeInsets.fromLTRB(0, 0, 22, 0),
            decoration: BoxDecoration(
              color: weeks.contains(showDay[index].toString())
                  ? Theme.of(context).colorScheme.secondary
                  : const Color.fromRGBO(242, 242, 242, 1),
              borderRadius: BorderRadius.circular(28),
            ),
            child: Center(
              child: Text(
                tr('weekdays${showDay[index]}'),
                style: TextStyle(
                  fontSize: 12,
                  color: weeks.contains(showDay[index].toString())
                      ? Colors.white
                      : Colors.black,
                ),
              ),
            ),
          ),
        ));
      },
    );
  }
}
