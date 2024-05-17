/*
 * @Author: FishHaveMine 751174479@qq.com
 * @Date: 2024-05-09 14:31:22
 * @LastEditors: FishHaveMine 751174479@qq.com
 * @LastEditTime: 2024-05-09 17:03:03
 * @FilePath: /kong_matser/lib/views/page/VRF/page/configSetting/commonPage.dart
 * @Description: 这是默认设置,请设置`customMade`, 打开koroFileHeader查看配置 进行设置: https://github.com/OBKoro1/koro1FileHeader/wiki/%E9%85%8D%E7%BD%AE
 */
import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:kong/unit/style.dart';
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
  _initList() async {

    print('_commonPageState _initList');
    if (_vrfsetttingController.devices.isEmpty && !_vrfsetttingController.devices_Loaded.value) {
      SmartDialog.showLoading(msg: "请求设备数据中....");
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

    if (_vrfsetttingController.scenes.isEmpty && !_vrfsetttingController.scenes_Loaded.value) {
      SmartDialog.showLoading(msg: "请求场景数据中....");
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

    if (_vrfsetttingController.schedule.isEmpty && !_vrfsetttingController.schedule_Loaded.value) {
      SmartDialog.showLoading(msg: "请求日程数据中....");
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

    if (_vrfsetttingController.common['isAutoLock'] == null  && !_vrfsetttingController.common_Loaded.value) {
      SmartDialog.showLoading(msg: "请求配置数据中....");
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
    return common['isAutoLock'] != null
        ? SizedBox(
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
                              decoration:
                                  const BoxDecoration(color: Colors.white),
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
                                                    SizedBox(
                                                      width: 270.w,
                                                      child: Row(
                                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                      crossAxisAlignment: CrossAxisAlignment.center,
                                                      children: [
                                                        Container(
                                                          padding: EdgeInsets.fromLTRB(0, 10, 0, 0),
                                                          child: Center(
                                                            child: Text('common.isAutoLock',style:deviceCardTitle(context)).tr(),
                                                          ),
                                                        ),
                                                        ToggleSwitch(
                                                            initialLabelIndex: common['isAutoLock'],
                                                            onToggle: (val) {
                                                              setState(() {
                                                                common['isAutoLock'] = val;
                                                              });
                                                              var commondata = jsonDecode(jsonEncode(_vrfsetttingController.common));
                                                              commondata = common;
                                                              _vrfsetttingController.setCommon(commondata);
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
                                                    const Padding(
                                                        padding:
                                                            EdgeInsets.all(8)),
                                                    Text('common.isAutoLockTip',
                                                        style:
                                                            deviceCardDescription(
                                                                context)).tr(),
                                                                 const Padding(
                                                        padding:
                                                            EdgeInsets.all(8)),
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
            ]))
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
                  _initList();
                },
                icon: const Icon(Icons.refresh,
                    color: Color.fromRGBO(51, 51, 51, 1)),
                label: const Text(
                  'refresh',
                  style: TextStyle(
                      color: Color.fromRGBO(51, 51, 51, 1), fontSize: 16),
                ).tr()),
          );
  }
}
