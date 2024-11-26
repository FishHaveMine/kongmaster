/*
 * @Author: hanlifeng 
 * @Date: 2024-05-Tu 04:06:08 
 * @Last Modified by:   hanlifeng 
 * @Last Modified time: 2024-05-Tu 04:06:08 
 * 
 * 空调状态修改组件，主要通过 deviceCon deviceShow 页面底部弹框渲染
 */
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:kong/unit/style.dart';
import 'package:kong/views/public/toggleSwitch.dart';

class acConForm extends StatefulWidget {
  var acStatus;
  acConForm({super.key, required this.acStatus});

  @override
  State<acConForm> createState() => _acConFormState();
}

class _acConFormState extends State<acConForm> {
  late Map editItem;
  Map editItemBase = {"onoff": 0, "mode": 1, "temp": 26, "fan": 1 , "swing": 0 };
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    if(widget.acStatus != null)
    {editItem = widget.acStatus;} else {
      editItem = editItemBase;
    }
    editItemBase.forEach((key, value) {
      if(editItem[key] == null) {
       editItem[key] = value;
      }
    });
    if(editItem["temp"] > 30) {
      editItem["temp"] = 30;
    }

    print(editItem);
    setState(() {
      editItem;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
            padding: const EdgeInsets.fromLTRB(0, 0, 0, 20),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(tr('device_onoff'), style: deviceCardTitle(context)),
              const SizedBox(
                height: 16,
              ),
              ToggleSwitch(
                  initialLabelIndex: editItem['onoff'],
                  onToggle: (val) {
                    editItem['onoff'] = val;
                  },
                  activeBgColor: Theme.of(context).colorScheme.secondary,
                  activeTextColor: Colors.white,
                  icons: [],
                  inactiveBgColor: Theme.of(context).unselectedWidgetColor,
                  inactiveTextColor: Colors.white,
                  labels: ["关", "开"])
            ])),
        Padding(
            padding: const EdgeInsets.fromLTRB(0, 0, 0, 20),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(tr('device_mode'), style: deviceCardTitle(context)),
              const SizedBox(
                height: 16,
              ),
              modeSet(
                changeBack: (index) {
                  setState(() {
                    editItem['mode'] = index;
                  });
                },
                mode: editItem['mode'],
              )
            ])),
        Padding(
            padding: const EdgeInsets.fromLTRB(0, 0, 0, 20),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(tr('device_temp'), style: deviceCardTitle(context)),
              const SizedBox(
                height: 16,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  GestureDetector(
                      onTap: () {
                        if ((double.parse(editItem['temp'].toString()) - 0.5) >= 17) {
                          setState(() {
                            editItem['temp'] = editItem['temp'] - 0.5;
                          });
                        }
                      },
                      child: Container(
                        width: 37,
                        height: 37,
                        decoration: BoxDecoration(
                          color: const Color.fromRGBO(242, 242, 242, 1),
                          borderRadius: BorderRadius.circular(37),
                        ),
                        child: const Center(
                          child: Text(
                            '-',
                            style: TextStyle(
                                color: Color.fromRGBO(102, 102, 102, 1),
                                fontWeight: FontWeight.w500,
                                fontSize: 26),
                          ),
                        ),
                      )),
                  SizedBox(
                    width: 150,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          editItem['temp'].toString(),
                          style: deviceCardTemp(context),
                        ),
                        Padding(
                            padding: const EdgeInsets.fromLTRB(0, 10, 0, 0),
                            child: Text(
                              '°C',
                              style: deviceCardTempUnit(context),
                            ))
                      ],
                    ),
                  ),
                  GestureDetector(
                      onTap: () {
                        if ((double.parse(editItem['temp'].toString()) + 0.5) <= 30) {
                          setState(() {
                            editItem['temp'] = editItem['temp'] + 0.5;
                          });
                        }
                      },
                      child: Container(
                        width: 37,
                        height: 37,
                        decoration: BoxDecoration(
                          color: const Color.fromRGBO(242, 242, 242, 1),
                          borderRadius: BorderRadius.circular(37),
                        ),
                        child: const Center(
                          child: Text(
                            '+',
                            style: TextStyle(
                                color: Color.fromRGBO(102, 102, 102, 1),
                                fontWeight: FontWeight.w500,
                                fontSize: 26),
                          ),
                        ),
                      )),
                ],
              ),
              const Padding(padding: EdgeInsets.all(10)),
              SliderTheme(
                  data: const SliderThemeData(
                    activeTrackColor: Color.fromRGBO(18, 80, 123, 1), // 已激活部分颜色
                    inactiveTrackColor:
                        Color.fromRGBO(242, 242, 242, 1), // 未激活部分颜色
                    thumbColor: Colors.white, // 滑块颜色

                    thumbShape:
                        RoundSliderThumbShape(enabledThumbRadius: 8), // 滑块形状
                    overlayShape:
                        RoundSliderThumbShape(enabledThumbRadius: 0), // 滑块覆盖层形状
                    valueIndicatorShape:
                        PaddleSliderValueIndicatorShape(), // 值指示器形状
                    showValueIndicator: ShowValueIndicator.always, // 是否显示值指示器
                    valueIndicatorTextStyle:
                        TextStyle(color: Colors.white), // 值指示器文本样式
                    trackHeight: 20, // 轨道高度
                    activeTickMarkColor:
                        Color.fromRGBO(18, 80, 123, 1), // 激活部分刻度颜色
                    inactiveTickMarkColor:
                        Color.fromRGBO(242, 242, 242, 1), // 未激活部分刻度颜色
                    tickMarkShape:
                        RoundSliderTickMarkShape(tickMarkRadius: 4), // 刻度形状样式
                  ),
                  child: Slider(
                    min: 17,
                    max: 30, 
                    divisions: ((30 - 17) / 0.5).toInt(),
                    value: double.parse(editItem['temp'].toString()),
                    onChanged: (value) {
                      // 拖动改变进度
                      setState(() {
                        editItem['temp'] = value;
                      });
                    },
                  ))
            ])),
        Padding(
            padding: const EdgeInsets.fromLTRB(0, 0, 0, 20),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(tr('device_fan'), style: deviceCardTitle(context)),
              const SizedBox(
                height: 16,
              ),
              Row(
                children: [
                  Padding(padding: EdgeInsets.fromLTRB(18, 0, 18, 0),child: GestureDetector(
                    onTap: (){
                      setState(() {
                        editItem['fan'] = 0;
                      });
                    },
                    child:  Image.asset(
                      'images/icon/ic_fengsu${editItem['fan'] == 0 ? '' : 'off'}@3x.png',
                      width: 32,
                      height: 32,
                    ),
                  ),),
                  Expanded(
                      child: SliderTheme(
                          data: const SliderThemeData(
                            activeTrackColor:
                                Color.fromRGBO(18, 80, 123, 1), // 已激活部分颜色
                            inactiveTrackColor:
                                Color.fromRGBO(242, 242, 242, 1), // 未激活部分颜色
                            thumbColor: Colors.white, // 滑块颜色

                            thumbShape: RoundSliderThumbShape(
                                enabledThumbRadius: 8), // 滑块形状
                            overlayShape: RoundSliderThumbShape(
                                enabledThumbRadius: 0), // 滑块覆盖层形状
                            valueIndicatorShape:
                                PaddleSliderValueIndicatorShape(), // 值指示器形状
                            showValueIndicator:
                                ShowValueIndicator.always, // 是否显示值指示器
                            valueIndicatorTextStyle:
                                TextStyle(color: Colors.white), // 值指示器文本样式
                            trackHeight: 20, // 轨道高度
                            activeTickMarkColor:
                                Color.fromRGBO(18, 80, 123, 1), // 激活部分刻度颜色
                            inactiveTickMarkColor:
                                Color.fromRGBO(221, 221, 221, 1), // 未激活部分刻度颜色
                            tickMarkShape: RoundSliderTickMarkShape(
                                tickMarkRadius: 2), // 刻度形状样式
                          ),
                          child: Slider(
                            min: 0,
                            max: 7,
                            divisions: 7,
                            value: double.parse(editItem['fan'].toString()),
                            onChanged: (value) {
                              // 拖动改变进度
                              setState(() {
                                editItem['fan'] = value;
                              });
                            },
                          )))
                ],
              )
            ])),
        Padding(
            padding: const EdgeInsets.fromLTRB(0, 0, 0, 20),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(tr('device_baifeng'), style: deviceCardTitle(context)),
              const SizedBox(
                height: 16,
              ),
              
              swinget(
                changeBack: (index) {
                  setState(() {
                    editItem['swing'] = index;
                  });
                },
                swing: editItem['swing'],
              )
            ])),
      ],
    );
    ;
  }
}

class modeSet extends StatelessWidget {
  int mode;
  Function changeBack;
  modeSet({super.key, required this.mode, required this.changeBack});
  List IconImage = [
    {'key': 'auto', 'status': 5},
    {'key': 'cold', 'status': 2},
    {'key': 'heat', 'status': 3},
    {'key': 'fan', 'status': 1},
    {'key': 'humi', 'status': 6}
  ];

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
        onTap: () async {},
        child: SizedBox(
          width: 375.w,
          height: 48,
          child: ListView.builder(
            itemCount: IconImage.length,
            scrollDirection: Axis.horizontal,
            itemBuilder: (BuildContext context, int index) {
              return Center(
                  child: GestureDetector(
                onTap: () {
                  changeBack(IconImage[index]['status']);
                },
                child: Container(
                  width: 48,
                  height: 48,
                  margin: const EdgeInsets.fromLTRB(0, 0, 22, 0),
                  decoration: BoxDecoration(
                    color: mode == IconImage[index]['status']
                        ? Theme.of(context).colorScheme.secondary
                        : const Color.fromRGBO(242, 242, 242, 1),
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: Center(
                    child: Image.asset(
                      'images/icon/${IconImage[index]['key']}${mode == IconImage[index]['status'] ? 'on' : 'off'}@3x.png',
                      width: 32,
                      height: 32,
                    ),
                  ),
                ),
              ));
            },
          ),
        ));
  }
}

class swinget extends StatelessWidget {
  int swing;
  Function changeBack;
  swinget({super.key, required this.swing, required this.changeBack});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
        onTap: () async {},
        child: SizedBox(
          width: 375.w,
          height: 35,
          child: ListView.builder(
            itemCount: 6,
            scrollDirection: Axis.horizontal,
            itemBuilder: (BuildContext context, int index) {
              return Center(
                  child: GestureDetector(
                onTap: () {
                  changeBack(index);
                },
                child: Container(
                  width: 35,
                  height: 35,
                  margin: const EdgeInsets.fromLTRB(0, 0, 25, 0),
                  decoration: BoxDecoration(
                    color: swing == index
                        ? Theme.of(context).colorScheme.secondary
                        : const Color.fromRGBO(242, 242, 242, 1),
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: Center(
                    child: index == 0 ? Image.asset(
                      'images/icon/ic_auto${swing == 0  ? '' : 'off'}@3x.png',
                      width: 35,
                      height: 35,
                    ) : Text('$index',style: TextStyle(
                      color: swing == index ? Colors.white: Color.fromRGBO(102, 102, 102, 1)
                    ),),
                  ),
                ),
              ));
            },
          ),
        ));
  }
}