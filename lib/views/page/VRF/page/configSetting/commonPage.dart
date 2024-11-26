/*
 * @Author: FishHaveMine 751174479@qq.com
 * @Date: 2024-05-09 14:31:22
 * @LastEditors: hanlf2 751174479@qq.com
 * @LastEditTime: 2024-11-25 18:22:57
 * @FilePath: /kong_matser/lib/views/page/VRF/page/configSetting/commonPage.dart
 * @Description: 这是默认设置,请设置`customMade`, 打开koroFileHeader查看配置 进行设置: https://github.com/OBKoro1/koro1FileHeader/wiki/%E9%85%8D%E7%BD%AE
 */
import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:kong/unit/confirm.dart';
import 'package:kong/unit/style.dart';
import 'package:kong/views/page/NFC/unit.dart';
import 'package:kong/views/page/VRF/share.dart';
import 'package:kong/views/page/VRF/unit/udpUnit.dart';
import 'package:kong/views/public/myIcons.dart';
import 'package:kong/views/public/toggleSwitch.dart';

class commonPage extends StatefulWidget {
  const commonPage({super.key});

  @override
  State<commonPage> createState() => _commonPageState();
}

class _commonPageState extends State<commonPage> {
  final vrfsetttingController _vrfsetttingController =
      Get.put(vrfsetttingController());

  Map common = {};

  @override
  void dispose() {
    super.dispose();
    errorTime = 99;
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    errorTime = 0;
    _initList();
  }

  int errorTime = 0;
  bool afterSetdatetime = false;
  var timeobject;
  String version = '--';
  _initList() async {
    if (!afterSetdatetime) {
      SmartDialog.showLoading(msg:tr("vrfsettting.getdatetime"));
      try {
        DateTime now = DateTime.now();
        var time = await udpService?.post({
          "op": "getdatetime",
        });
        setState(() {
          timeobject = time;
        });

        var otaversion = await udpService?.post({
          "op": "ota",
          "url": 'getstatus',
        });
        setState(() {
          version = otaversion["version"].toString();
        });
        afterSetdatetime = true;
        errorTime = 0;
        SmartDialog.dismiss();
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
    if (_vrfsetttingController.devices.isEmpty &&
        !_vrfsetttingController.devices_Loaded.value) {
      SmartDialog.showLoading(msg:tr("vrfsettting.getdate"));
      try {
        var back = await udpService?.post({
          "op": "get_config_deviceList",
          "data": {},
        });
        _vrfsetttingController.setScenes(back['data']['deviceList']);
        errorTime = 0;
        SmartDialog.dismiss();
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
    } else {}

    if (_vrfsetttingController.scenes.isEmpty &&
        !_vrfsetttingController.scenes_Loaded.value) {
      SmartDialog.showLoading(msg:tr("vrfsettting.getsceneList"));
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
      SmartDialog.showLoading(msg:tr("vrfsettting.getscheduleList"));
      try {
        var back = await udpService?.post({
          "op": "get_config_scheduleList",
          "data": {},
        });
        _vrfsetttingController.setSchedules(back['data']['scheduleList']);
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

    if (_vrfsetttingController.common['isAutoLock'] == null &&
        !_vrfsetttingController.common_Loaded.value) {
      SmartDialog.showLoading(msg:tr("vrfsettting.getcommon"));
      try {
        var back = await udpService?.post({
          "op": "get_config_common",
          "data": {},
        });
        _vrfsetttingController.setCommon(back['data']['common']);
        common = back['data']['common'];
        setState(() {
          common;
        });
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
    } else {
      common = _vrfsetttingController.common;

      setState(() {
        common;
      });
    }
  }

  tosetdatetime() async {
    try {
      DateTime now = DateTime.now();
      bool isback = await divConfirmDialog(context,
          confirmDescription:
            tr("vrfsettting.setdatetime",namedArgs: {
              "val":"${now.year}-${now.month}-${now.day} ${now.hour}:${now.minute}:${now.second}"
            })
             );
      if (isback) {
        await udpService?.post({
          "op": "setdatetime",
          "year": now.year,
          "month": now.month,
          "day": now.day,
          "wday": now.weekday,
          "hour": now.hour,
          "minute": now.minute,
          "second": now.second,
        });
        afterSetdatetime = true;
        errorTime = 0;
        SmartDialog.showLoading(msg: tr("vrfsettting.setdatetimeop"));
        SmartDialog.dismiss();

        SmartDialog.show(
            builder: (_) {
              return Container(
                height: 80,
                width: 180,
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: const Color.fromRGBO(0, 0, 0, 0.6),
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child:  Text(
                  tr("vrfsettting.setdatetimesuccess"),
                  style: const TextStyle(color: Colors.white),
                ),
              );
            },
            displayTime: const Duration(seconds: 5),
            animationType: SmartAnimationType.fade);

        Future.delayed(const Duration(seconds: 1), () async {
          var time = await udpService?.post({
            "op": "getdatetime",
          });
          setState(() {
            timeobject = time;
          });
        });
      }
    } catch (e) {
      print(e);
      if (errorTime < 6) {
        errorTime++;
        tosetdatetime();
        return;
      } else {
        SmartDialog.dismiss();
        SmartDialog.show(
            builder: (_) {
              return Container(
                height: 80,
                width: 180,
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: const Color.fromRGBO(0, 0, 0, 0.6),
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child:  Text(
                  tr('vrfsettting.setdatetimeerror'),
                  style: TextStyle(color: Colors.white),
                ),
              );
            },
            displayTime: const Duration(seconds: 5),
            animationType: SmartAnimationType.fade);
      }
    }
  }

  String otaurl = '';
  toOta() async {
    otaurl =
        'https://kongtech.midea.com/files/kongcube2/Firmware/269/eth2ap.bin';
    bool isback = await divConfirmDialog(context,
        confirmTitle: tr('OTA'),
        confirmWidget: Container(
          width: 320.w,
          height: 50,
          child: Form(
            child: TextFormField(
              initialValue: otaurl,
              onChanged: (value) => {otaurl = value},
              decoration: const InputDecoration(hintText: "Enter OTA URL here"),
              validator: (value) {
                if (value != null && value.isEmpty) {
                  return 'Please enter a URL';
                }
                return null;
              },
            ),
          ),
        ));
    if (isback) {
      RegExp exp = RegExp(r"^(https?|ftp):\/\/[^\s\/$.?#].[^\s]*$",
          caseSensitive: false, multiLine: false);
      if (exp.hasMatch(otaurl)) {
        errorTime = 0;
        toSendOTAURL();
      } else {
        SmartDialog.show(
            builder: (_) {
              return Container(
                height: 80,
                width: 180,
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: const Color.fromRGBO(0, 0, 0, 0.6),
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child:  Text(
                  tr('vrfsettting.urlcheck'),
                  style: TextStyle(color: Colors.white),
                ),
              );
            },
            displayTime: const Duration(seconds: 5),
            animationType: SmartAnimationType.fade);
      }
    }
  }

  toSendOTAURL() async {
    SmartDialog.showLoading(msg: tr("vrfsettting.otatip"));
    try {
      DateTime now = DateTime.now();
      var back = await udpService?.post({
        "op": "ota",
        "url": otaurl,
      });
      errorTime = 0;
      SmartDialog.dismiss();
      showPresent(tip: tr('vrfsettting.otashowPresent'));
      loadingPresent.setunit('%');
      loadingPresent.changePresent(0);
      Future.delayed(const Duration(seconds: 1), () {
        cheackOTA_status();
      });
    } catch (e) {
      print(e);
      if (errorTime < 6) {
        errorTime++;
        toSendOTAURL();
        return;
      } else {
        SmartDialog.dismiss();
      }
    }
  }

  cheackOTA_status() async {
    try {
      DateTime now = DateTime.now();
      var back = await udpService?.post({
        "op": "ota",
        "url": 'getstatus',
      });
      errorTime = 0;
      print(back);
      // #define OTA_FAIL -1
      // #define OTA_IDLE  0
      // #define OTA_BUSY  1
      // #define OTA_OK	  2

      // msgType["ota_status"] = ota_rx_lenpre == 1 ? 2 : 1;
      // msgType["ota_total_len"] = ota_total_len;
      // msgType["ota_rx_len"] = ota_total_len*ota_rx_lenpre;
      if (back["ota_status"] == 0) {
        SmartDialog.dismiss();
        SmartDialog.show(
            builder: (_) {
              return Container(
                height: 80,
                width: 180,
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: const Color.fromRGBO(0, 0, 0, 0.6),
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: const Text(
                  'vrfsettting.otainit',
                  style: TextStyle(color: Colors.white),
                ).tr(),
              );
            },
            displayTime: const Duration(seconds: 5),
            animationType: SmartAnimationType.fade);
      } else if (back["ota_status"] == -1) {
        SmartDialog.dismiss();
        SmartDialog.show(
            builder: (_) {
              return Container(
                height: 80,
                width: 180,
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: const Color.fromRGBO(0, 0, 0, 0.6),
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: const Text(
                  'vrfsettting.otaerror',
                  style: TextStyle(color: Colors.white),
                ).tr(),
              );
            },
            displayTime: const Duration(seconds: 5),
            animationType: SmartAnimationType.fade);
      } else if (back["ota_status"] == 2) {
        SmartDialog.dismiss();
        SmartDialog.show(
            builder: (_) {
              return Container(
                height: 80,
                width: 180,
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: const Color.fromRGBO(0, 0, 0, 0.6),
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: const Text(
                  'vrfsettting.otasuccess',
                  style: TextStyle(color: Colors.white),
                ).tr(),
              );
            },
            displayTime: const Duration(seconds: 5),
            animationType: SmartAnimationType.fade);
      } else if (back["ota_status"] == 1) {
        if (back["ota_total_len"] == back["ota_rx_len"]) {
          SmartDialog.dismiss();
          SmartDialog.show(
              builder: (_) {
                return Container(
                  height: 80,
                  width: 180,
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: const Color.fromRGBO(0, 0, 0, 0.6),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  alignment: Alignment.center,
                  child: const Text(
                    'vrfsettting.otasuccess',
                    style: TextStyle(color: Colors.white),
                  ).tr(),
                );
              },
              displayTime: const Duration(seconds: 5),
              animationType: SmartAnimationType.fade);
        } else {
          if (back["ota_rx_len"] != -1 && back["ota_total_len"] != -1) {
            double num1 = double.parse(back["ota_total_len"].toString());
            double num2 = double.parse(back["ota_rx_len"].toString());
            double result = num2 / num1;
            loadingPresent
                .changePresent(int.parse((result * 100).toStringAsFixed(0)));
          }
          Future.delayed(const Duration(seconds: 1), () {
            cheackOTA_status();
          });
        }
      }
    } catch (e) {
      print(e);
      if (errorTime < 6) {
        errorTime++;
        cheackOTA_status();
        return;
      } else {
        SmartDialog.show(
            builder: (_) {
              return Container(
                height: 80,
                width: 180,
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: const Color.fromRGBO(0, 0, 0, 0.6),
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: const Text(
                  'vrfsettting.otaovertime',
                  style: TextStyle(color: Colors.white),
                ).tr(),
              );
            },
            displayTime: const Duration(seconds: 5),
            animationType: SmartAnimationType.fade);
      }
    }
  }

  toRestSystem() async {
    bool isback = await divConfirmDialog(context,
        confirmTitle: '', confirmDescription: tr("vrfsettting.restartask"));
    if (isback) {
      errorTime = 0;
      sendRestSystem();
    }
  }

  sendRestSystem() async {
    SmartDialog.showLoading(msg: tr("vrfsettting.restarting"));
    try {
      await udpService?.post({"op": "ota", "url": "restart"});
      errorTime = 0;
      SmartDialog.dismiss();

      SmartDialog.show(
          builder: (_) {
            return Container(
              height: 80,
              width: 180,
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: const Color.fromRGBO(0, 0, 0, 0.6),
                borderRadius: BorderRadius.circular(10),
              ),
              alignment: Alignment.center,
              child: const Text(
                'vrfsettting.consucess',
                style: TextStyle(color: Colors.white),
              ).tr(),
            );
          },
          displayTime: const Duration(seconds: 5),
          animationType: SmartAnimationType.fade);
    } catch (e) {
      print(e);
      if (errorTime < 6) {
        errorTime++;
        sendRestSystem();
        return;
      } else {
        SmartDialog.dismiss();
        SmartDialog.show(
            builder: (_) {
              return Container(
                height: 80,
                width: 180,
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: const Color.fromRGBO(0, 0, 0, 0.6),
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: const Text(
                  'vrfsettting.conovertime',
                  style: TextStyle(color: Colors.white),
                ).tr(),
              );
            },
            displayTime: const Duration(seconds: 5),
            animationType: SmartAnimationType.fade);
      }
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
        50 -
        78 -
        17 -
        60;
    return SizedBox(
        height: contentHeight,
        child: Column(children: [
          SizedBox(
              height: contentHeight - 98 - 23,
              child: SizedBox(
                  width: double.infinity,
                  child: Column(
                    children: [
                      Container(
                          width: double.infinity,
                          decoration: const BoxDecoration(color: Colors.white),
                          child: Center(
                            child: Column(
                              children: [
                                SizedBox(
                                  width: 270.w,
                                  child: Flex(
                                    direction: Axis.horizontal,
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Row(
                                          children: [
                                            Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                if (common['isAutoLock'] !=
                                                    null)
                                                  SizedBox(
                                                    width: 270.w,
                                                    child: Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .spaceBetween,
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .center,
                                                      children: [
                                                        Container(
                                                          padding:
                                                              const EdgeInsets
                                                                      .fromLTRB(
                                                                  0, 10, 0, 0),
                                                          child: Center(
                                                            child: Text(
                                                                    'common.isAutoLock',
                                                                    style: deviceCardTitle(
                                                                        context))
                                                                .tr(),
                                                          ),
                                                        ),
                                                        ToggleSwitch(
                                                            initialLabelIndex:
                                                                common[
                                                                    'isAutoLock'],
                                                            onToggle: (val) {
                                                              setState(() {
                                                                common['isAutoLock'] =
                                                                    val;
                                                              });
                                                            var commondata =
                                                                  jsonDecode(jsonEncode(
                                                                      common));
                                                                      print(commondata);
                                                              _vrfsetttingController
                                                                  .setCommon(
                                                                      commondata);
                                                            },
                                                            activeBgColor:
                                                                Theme.of(
                                                                        context)
                                                                    .colorScheme
                                                                    .secondary,
                                                            activeTextColor:
                                                                Colors.white,
                                                            icons: [],
                                                            inactiveBgColor: Theme
                                                                    .of(context)
                                                                .unselectedWidgetColor,
                                                            inactiveTextColor:
                                                                Colors.white,
                                                            labels: [
                                                              tr('turnoff'),
                                                              tr('turnon')
                                                            ])
                                                      ],
                                                    ),
                                                  ),
                                                        
                                                if (common['isAutoLock'] !=
                                                    null)
                                                  const Padding(
                                                      padding:
                                                          EdgeInsets.all(8)),
                                                if (common['isAutoLock'] !=
                                                    null)
                                                  SizedBox(
                                                    width: 240,
                                                    child: Expanded(child: Text('common.isAutoLockTip',
                                                          style:
                                                              deviceCardDescription(
                                                                  context))
                                                      .tr()),
                                                  ),

                                                if (common['bgColor'] !=
                                                    null)
                                                  const Padding(
                                                      padding:
                                                          EdgeInsets.all(8)),
                                                 if (common['bgColor'] !=
                                                    null)
                                                  SizedBox(
                                                    width: 270.w,
                                                    child: Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .spaceBetween,
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .center,
                                                      children: [
                                                        Container(
                                                          padding:
                                                              const EdgeInsets
                                                                      .fromLTRB(
                                                                  0, 10, 0, 0),
                                                          child: Center(
                                                            child: Text(
                                                                    'common.bgColor',
                                                                    style: deviceCardTitle(
                                                                        context))
                                                                .tr(),
                                                          ),
                                                        ),
                                                        ToggleSwitch(
                                                            initialLabelIndex:
                                                                common[
                                                                    'bgColor'],
                                                            onToggle: (val) {
                                                              setState(() {
                                                                common['bgColor'] =
                                                                    val;
                                                              });
                                                              var commondata =
                                                                  jsonDecode(jsonEncode(
                                                                      common));
                                                                      print(commondata);
                                                              _vrfsetttingController
                                                                  .setCommon(
                                                                      commondata);
                                                            },
                                                            activeBgColor:
                                                                Theme.of(
                                                                        context)
                                                                    .colorScheme
                                                                    .secondary,
                                                            activeTextColor:
                                                                Colors.white,
                                                            icons: [],
                                                            inactiveBgColor: Theme
                                                                    .of(context)
                                                                .unselectedWidgetColor,
                                                            inactiveTextColor:
                                                                Colors.white,
                                                            labels: [
                                                              tr('common.bgColor0'),
                                                              tr('common.bgColor1')
                                                            ])
                                                      ],
                                                    ),
                                                  ),
                                                
                                                
                                        
                                                const Padding(
                                                    padding: EdgeInsets.all(8)),
                                                Container(
                                                  width: 270.w,
                                                  padding:
                                                      const EdgeInsets.fromLTRB(
                                                          0, 0, 0, 20),
                                                  child: Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceBetween,
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .center,
                                                    children: [
                                                      Container(
                                                        padding:
                                                            const EdgeInsets
                                                                    .fromLTRB(
                                                                0, 10, 0, 0),
                                                        child: Center(
                                                          child: Column(
                                                            mainAxisAlignment:
                                                                MainAxisAlignment
                                                                    .start,
                                                            crossAxisAlignment:
                                                                CrossAxisAlignment
                                                                    .start,
                                                            children: [
                                                              Text('common.ota',
                                                                      style: deviceCardTitle(
                                                                          context))
                                                                  .tr(),
                                                              Padding(
                                                                padding:
                                                                    const EdgeInsets
                                                                            .fromLTRB(
                                                                        0,
                                                                        15,
                                                                        0,
                                                                        0),
                                                                child: Text(
                                                                        version,
                                                                        style: deviceCardDescription(
                                                                            context))
                                                                    .tr(),
                                                              )
                                                            ],
                                                          ),
                                                        ),
                                                      ),
                                                      TextButton.icon(
                                                          onPressed: () {
                                                            toOta();
                                                          },
                                                          icon: Icon(
                                                            Icons.play_for_work,
                                                            color: Theme.of(
                                                                    context)
                                                                .colorScheme
                                                                .secondary,
                                                          ),
                                                          label: Text(
                                                            'sendcommand',
                                                            style: TextStyle(
                                                                color: Theme.of(
                                                                        context)
                                                                    .colorScheme
                                                                    .secondary),
                                                          ).tr())
                                                    ],
                                                  ),
                                                ),
                                                Container(
                                                  width: 270.w,
                                                  padding:
                                                      const EdgeInsets.fromLTRB(
                                                          0, 0, 0, 20),
                                                  child: Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceBetween,
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .center,
                                                    children: [
                                                      Container(
                                                        padding:
                                                            const EdgeInsets
                                                                    .fromLTRB(
                                                                0, 10, 0, 0),
                                                        child: Center(
                                                          child: Text(
                                                                  'common.restSystem',
                                                                  style: deviceCardTitle(
                                                                      context))
                                                              .tr(),
                                                        ),
                                                      ),
                                                      TextButton.icon(
                                                          onPressed: () {
                                                            toRestSystem();
                                                          },
                                                          icon: Icon(
                                                            Icons.play_for_work,
                                                            color: Theme.of(
                                                                    context)
                                                                .colorScheme
                                                                .secondary,
                                                          ),
                                                          label: Text(
                                                            'sendcommand',
                                                            style: TextStyle(
                                                                color: Theme.of(
                                                                        context)
                                                                    .colorScheme
                                                                    .secondary),
                                                          ).tr())
                                                    ],
                                                  ),
                                                ),
                                                Container(
                                                  width: 270.w,
                                                  padding:
                                                      const EdgeInsets.fromLTRB(
                                                          0, 0, 0, 20),
                                                  child: Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceBetween,
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .center,
                                                    children: [
                                                      Container(
                                                        padding:
                                                            const EdgeInsets
                                                                    .fromLTRB(
                                                                0, 10, 0, 0),
                                                        child: Center(
                                                          child: Column(
                                                            mainAxisAlignment:
                                                                MainAxisAlignment
                                                                    .start,
                                                            crossAxisAlignment:
                                                                CrossAxisAlignment
                                                                    .start,
                                                            children: [
                                                              Text('vrfsettting.devicetime',
                                                                      style: deviceCardTitle(
                                                                          context))
                                                                  .tr(),
                                                              if (timeobject !=
                                                                      null &&
                                                                  timeobject[
                                                                          "year"] !=
                                                                      null)
                                                                Padding(
                                                                  padding:
                                                                      const EdgeInsets
                                                                              .fromLTRB(
                                                                          0,
                                                                          15,
                                                                          0,
                                                                          0),
                                                                  child: Text(
                                                                          '${timeobject["year"]}-${timeobject["month"]}-${timeobject["day"]}  ${timeobject["hour"]}:${timeobject["minute"]}',
                                                                          style:
                                                                              deviceCardDescription(context))
                                                                      .tr(),
                                                                )
                                                            ],
                                                          ),
                                                        ),
                                                      ),
                                                      TextButton.icon(
                                                          onPressed: () {
                                                            errorTime = 0;
                                                            tosetdatetime();
                                                          },
                                                          icon: Icon(
                                                            Icons.play_for_work,
                                                            color: Theme.of(
                                                                    context)
                                                                .colorScheme
                                                                .secondary,
                                                          ),
                                                          label: Text(
                                                            'synchronize',
                                                            style: TextStyle(
                                                                color: Theme.of(
                                                                        context)
                                                                    .colorScheme
                                                                    .secondary),
                                                          ).tr())
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            )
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
                          ))
                    ],
                  )))
        ]));
  }
}
