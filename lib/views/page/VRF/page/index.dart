/*
 * @Author: FishHaveMine 751174479@qq.com
 * @Date: 2023-04-19 10:58:29
 * @LastEditors: FishHaveMine 751174479@qq.com
 * @LastEditTime: 2024-05-16 14:03:43
 * @FilePath: /kong_matser/lib/views/page/NFC/page/vrfsettting/index.dart
 * @Description: DDS配置页面
 */
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:kong/unit/confirm.dart';
import 'package:kong/views/page/File/index.dart';
import 'package:kong/views/page/File/nfcConfigLocalListModel.dart';
import 'package:kong/views/page/NFC/page/ddssettting/inddexModel.dart';
import 'package:kong/views/page/VRF/unit/udpUnit.dart';
import 'package:kong/views/public/kongButton.dart';

import '../index.dart';
import '../indexType.dart';
import '../share.dart';
import 'configSetting/vrf_configIndex.dart';
import 'configShowing/vrf_configIndex.dart';

RawDatagramSocket? udpsocket;

// gettoken	获取token
// get_device_status	获取设备状态
// device_control	控制设备
// set_config_common	设置common配置
// set_config_deviceList	设置设备列表
// set_config_sceneList	设置情景配置
// set_config_scheduleList	设置日程配置
// get_config_common	获取common配置
// get_config_deviceList	获取设备列表
// get_config_sceneList	获取情景配置
// get_config_scheduleList	获取日程配置
// get_ac_list	获取空调列表
// search_ac_bus	搜索空调总线

class vrfsettting extends StatefulWidget {
  const vrfsettting({super.key});
  @override
  State<vrfsettting> createState() => _vrfsetttingState();
}

class _vrfsetttingState extends State<vrfsettting>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int tabActiveIndex = 0;
  TextStyle activeTextStyle = const TextStyle(
      color: Color.fromRGBO(18, 80, 123, 1),
      fontFamily: 'APPLE MID',
      fontSize: 16,
      fontWeight: FontWeight.w500);
  TextStyle unActiveTextStyle = const TextStyle(
      color: Color.fromRGBO(13, 13, 13, 0.75),
      fontSize: 16,
      fontWeight: FontWeight.w400);

  final vrfsetttingController _vrfsetttingController =
      Get.put(vrfsetttingController());
  bool udpsocketInit = false;
  var KeyID = "";

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
    _vrfsetttingController.cleanHistory();
  }

  Future<void> _handTabSelection(val) async {
    if (!_vrfsetttingController.isEdit.value) {
      setState(() {
        tabActiveIndex = val;
      });
      _tabController.animateTo(val);
    } else {
      late AwesomeDialog tip;
      tip = AwesomeDialog(
        context: context,
        animType: AnimType.SCALE,
        dialogType: DialogType.NO_HEADER,
        // title: '请先完成设备部署',
        // desc: '完成设备部署后,可以进入调试页面',
        body: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            children: [
              Image.asset(
                'images/AwesomeDialogInfo.png',
                width: 120,
              ),
              Text(
                _vrfsetttingController.devices.isEmpty
                    ? '请先创建设备并同步到控制器'
                    : '请先同步配置到控制器',
                style: const TextStyle(
                    color: Color.fromRGBO(38, 38, 38, 1),
                    fontSize: 16,
                    fontWeight: FontWeight.w500),
              ),
              const SizedBox(
                height: 12,
              ),
              const Text(
                '完成配置同步后,可以进入展示页面',
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: Color.fromRGBO(15, 17, 28, 0.5),
                    fontSize: 16,
                    fontWeight: FontWeight.w400),
              ),
              const SizedBox(
                height: 24,
              ),
            ],
          ),
        ),
        btnOk: Column(children: [
          Container(
            width: double.infinity,
            height: 48,
            decoration: BoxDecoration(
                color: const Color.fromRGBO(18, 80, 123, 1),
                borderRadius: BorderRadius.circular(8)),
            child: TextButton(
              onPressed: () {
                tip.dismiss();
              },
              child: const Text(
                '我知道了',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w500),
              ),
            ),
          ),
          const SizedBox(
            height: 14,
          ),
        ]),
        btnOkOnPress: () {},
      );
      tip.show();
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    KeyID = DateTime.now().toString();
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

    return GetBuilder<vrfsetttingController>(
        builder: (_) => WillPopScope(
            onWillPop: () async {
              bool isback = await divConfirmDialog(context,
                  confirmDescription: tr('leaveTip'));
              return isback;
            },
            child: Scaffold(
                key: ValueKey('body$KeyID'),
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
                        bool isback = await divConfirmDialog(context,
                            confirmDescription: tr('leaveTip'));
                        if (isback) {
                          Navigator.pop(context);
                        }
                      },
                    ),
                    title: const Text("DDS_indexBtn2").tr(),
                    centerTitle: true,
                    actions: [
                      GestureDetector(
                          onTap: () async {
                            var dataBack = await Get.to(nfcConfigList(
                              isSelectImport: true,
                              deviceType: '_VRF',
                            ));
                            try {
                              if (dataBack != null) {
                                var check = dataBack.runtimeType == String
                                    ? json.decode(dataBack)
                                    : dataBack;

                                if (check['common'] != null) {
                                  _vrfsetttingController
                                      .setCommon(check['common']);
                                }
                                if (check['deviceList'] != null) {
                                  _vrfsetttingController
                                      .setDevices(check['deviceList']);
                                }
                                if (check['sceneList'] != null) {
                                  _vrfsetttingController
                                      .setScenes(check['sceneList']);
                                }
                                if (check['scheduleList'] != null) {
                                  _vrfsetttingController
                                      .setSchedules(check['scheduleList']);
                                }

                                setState(() {
                                  KeyID = DateTime.now().toString();
                                });
                              }
                            } catch (e) {
                              print(e);
                              SmartDialog.showToast(tr("configHanderError"));
                            }
                          },
                          child: Row(
                            children: [
                              const Icon(Icons.file_download_outlined),
                              const Padding(padding: EdgeInsets.all(2)),
                              const Text(
                                'import',
                                style: TextStyle(color: Colors.white),
                              ).tr()
                            ],
                          )),
                      const Padding(padding: EdgeInsets.all(8))
                    ]),
                body: Scaffold(
                    key: ValueKey('Scaffoldbody$KeyID'),
                    resizeToAvoidBottomInset: false,
                    floatingActionButton: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [],
                    ),
                    body: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            key: ValueKey('boisToMonitordy1_$KeyID'),
                            width: 375.w,
                            height: contentHeight - 78,
                            decoration: BoxDecoration(
                              color: const Color.fromRGBO(243, 243, 243, 1),
                              border: Border.all(
                                  color: Colors.transparent, width: 0),
                              borderRadius: const BorderRadius.all(
                                Radius.circular(8.0),
                              ),
                            ),
                            padding: const EdgeInsets.fromLTRB(17, 17, 17, 0),
                            child: Stack(
                              children: [
                                Container(
                                    width: 375.w,
                                    height: 50,
                                    decoration: BoxDecoration(
                                      color: const Color.fromRGBO(
                                          230, 230, 230, 1),
                                      border: Border.all(
                                          color: Colors.transparent, width: 0),
                                      borderRadius: const BorderRadius.only(
                                          topLeft: Radius.circular(8.0),
                                          topRight: Radius.circular(8.0)),
                                    ),
                                    child: Flex(
                                      direction: Axis.horizontal,
                                      children: [
                                        Expanded(
                                            flex: 6,
                                            child: GestureDetector(
                                              onTap: () {
                                                _handTabSelection(0);
                                              },
                                              child: Container(
                                                height: 50,
                                                decoration: BoxDecoration(
                                                  color: tabActiveIndex == 0
                                                      ? Colors.white
                                                      : const Color.fromRGBO(
                                                          230, 230, 230, 1),
                                                  border: Border.all(
                                                      color: tabActiveIndex == 0
                                                          ? Colors.white
                                                          : const Color
                                                                  .fromRGBO(
                                                              230, 230, 230, 1),
                                                      width: 0),
                                                  borderRadius:
                                                      const BorderRadius.only(
                                                          topLeft:
                                                              Radius.circular(
                                                                  8.0),
                                                          topRight:
                                                              Radius.circular(
                                                                  2.0)),
                                                ),
                                                child: Center(
                                                  child: Text('配置',
                                                      style: tabActiveIndex == 0
                                                          ? activeTextStyle
                                                          : unActiveTextStyle),
                                                ),
                                              ),
                                            )),
                                        const SizedBox(
                                          width: 0,
                                          height: 50,
                                        ),
                                        tabActiveIndex == 0
                                            ? Transform(
                                                alignment: Alignment.center,
                                                transform:
                                                    Matrix4.rotationY(pi),
                                                child: Center(
                                                  child: Triangle(),
                                                ),
                                              )
                                            : Center(
                                                child: Triangle(),
                                              ),
                                        const SizedBox(
                                          width: 0,
                                          height: 50,
                                        ),
                                        Expanded(
                                          flex: 6,
                                          child: GestureDetector(
                                              onTap: () {
                                                _handTabSelection(1);
                                              },
                                              child: Container(
                                                height: 50,
                                                decoration: BoxDecoration(
                                                  color: tabActiveIndex == 1
                                                      ? Colors.white
                                                      : const Color.fromRGBO(
                                                          230, 230, 230, 1),
                                                  border: Border.all(
                                                      color: tabActiveIndex == 1
                                                          ? Colors.white
                                                          : const Color
                                                                  .fromRGBO(
                                                              230, 230, 230, 1),
                                                      width: 0),
                                                  borderRadius:
                                                      const BorderRadius.only(
                                                          topRight:
                                                              Radius.circular(
                                                                  8.0),
                                                          topLeft:
                                                              Radius.circular(
                                                                  2.0)),
                                                ),
                                                child: Center(
                                                  child: Text('展示',
                                                      style: tabActiveIndex == 1
                                                          ? activeTextStyle
                                                          : unActiveTextStyle),
                                                ),
                                              )),
                                        ),
                                      ],
                                    )),
                                Positioned(
                                    left: 0,
                                    top: 49,
                                    child: Column(
                                      children: [
                                        Container(
                                          width: 375.w - 17 * 2,
                                          height: contentHeight - 50 - 78 - 17,
                                          decoration: BoxDecoration(
                                              // color: Colors.white,
                                              border: null,
                                              borderRadius: BorderRadius.only(
                                                topRight: tabActiveIndex == 0
                                                    ? const Radius.circular(8.0)
                                                    : const Radius.circular(0),
                                                topLeft: tabActiveIndex == 1
                                                    ? const Radius.circular(8.0)
                                                    : const Radius.circular(0),
                                                bottomRight:
                                                    const Radius.circular(8.0),
                                                bottomLeft:
                                                    const Radius.circular(8.0),
                                              )),
                                          child: SizedBox(
                                              width: double.infinity,
                                              height: double.infinity,
                                              child: TabBarView(
                                                physics:
                                                    const NeverScrollableScrollPhysics(),
                                                controller: _tabController,
                                                children: [
                                                  configIndex(),
                                                  showingIndex(),
                                                ],
                                              )),
                                        ),
                                      ],
                                    ))
                              ],
                            ),
                          ),
                          Container(
                              key: ValueKey('boisToMonitordy2_$KeyID'),
                              width: 375.w,
                              height: 48 + 30,
                              padding: const EdgeInsets.all(15),
                              decoration: BoxDecoration(
                                  color: const Color.fromRGBO(243, 243, 243, 1),
                                  // color: Colors.white,
                                  border: null,
                                  borderRadius: BorderRadius.only(
                                    topRight: tabActiveIndex == 0
                                        ? const Radius.circular(8.0)
                                        : const Radius.circular(0),
                                    topLeft: tabActiveIndex == 1
                                        ? const Radius.circular(8.0)
                                        : const Radius.circular(0),
                                    bottomRight: const Radius.circular(8.0),
                                    bottomLeft: const Radius.circular(8.0),
                                  )),
                              child: Flex(
                                direction: Axis.horizontal,
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  kongButton(
                                    buttonSize: Size(167.w, 48),
                                    label: '保存为快捷',
                                    onPress: () async {
                                      bool isback = await divConfirmDialog(
                                          context,
                                          confirmTitle: "",
                                          confirmDescription:
                                              tr("createLocalConfigTip"));
                                      if (isback) {
                                        var saveData = {
                                          "common":
                                              _vrfsetttingController.common,
                                          "deviceList":
                                              _vrfsetttingController.devices,
                                          "sceneList":
                                              _vrfsetttingController.scenes,
                                          "scheduleList":
                                              _vrfsetttingController.schedule,
                                        };
                                        var text =
                                            await SendCommentPage.show2<String>(
                                                context);
                                        String fileName = text!;
                                        createFile(
                                            fileName, json.encode(saveData),
                                            type: '_VRF');
                                      }
                                    },
                                    isSubmit: false,
                                  ),
                                  kongButton(
                                    buttonSize: Size(167.w, 48),
                                    label: '同步到控制器',
                                    onPress: () {
                                      _uploadTheConfig(context);
                                    },
                                    isSubmit: true,
                                  ),
                                ],
                              ))
                        ])))));
  }

  int _sendConigError = 0;
  _sendConig() async {
    if (_sendConigError > 5) {
      _vrfsetttingController.setIsEdit();
      SmartDialog.dismiss();
      divTipConfirmDialog(context,
          confirmTitle: "提示", confirmDescription: "同步超时，请稍后尝试");
      return;
    }

    try {
      List device_List = [];
      if (_vrfsetttingController.devices.isNotEmpty) {
        for (var devices in _vrfsetttingController.devices.value) {
          device_List.add({
            "n": devices['n'],
            "idx": devices['idx'],
          });
        }
      }
      print(device_List);

      var back = await udpService?.post({
        "op": "set_config_deviceList",
        "data": {"deviceList": device_List},
      });
      _sendConigError = 0;
    } catch (e) {
      print(e);
      if (_sendConigError < 6) {
        _sendConigError++;
        _sendConig();
        return;
      } else {}
    }

    try {
      var back = await udpService?.post({
        "op": "set_config_sceneList",
        "data": {"sceneList": _vrfsetttingController.scenes.value},
      });
      _sendConigError = 0;
    } catch (e) {
      print(e);
      if (_sendConigError < 6) {
        _sendConigError++;
        _sendConig();
        return;
      } else {}
    }

    try {
      List sendScenes = [];
      if (_vrfsetttingController.schedule.isNotEmpty) {
        for (var schedule in _vrfsetttingController.schedule.value) {
          sendScenes.add({
            "n": schedule['n'],
            "t": schedule['t'],
            "wdays": schedule['wdays'],
            "scIdx": schedule['scIdx']
          });
        }
      }
      print(sendScenes);
      var back = await udpService?.post({
        "op": "set_config_scheduleList",
        "data": {"scheduleList": sendScenes},
      });
      _sendConigError = 0;
    } catch (e) {
      print(e);
      if (_sendConigError < 6) {
        _sendConigError++;
        _sendConig();
        return;
      } else {}
    }

    try {
      var back = await udpService?.post({
        "op": "set_config_common",
        "data": {"common": _vrfsetttingController.common}
      });
      _sendConigError = 0;
      SmartDialog.dismiss();
      _vrfsetttingController.resetIsEdit();
      divTipConfirmDialog(context, confirmDescription: '同步数据成功');
    } catch (e) {
      print(e);
      if (_sendConigError < 6) {
        _sendConigError++;
        _sendConig();
        return;
      } else {}
    }
  }

  _uploadTheConfig(context) {
    _sendConigError = 0;
    SmartDialog.showLoading(msg: "同步数据中....");
    _sendConig();
  }
}

class TrianglePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final path = Path();
    path.moveTo(0, size.height);
    path.lineTo(size.width, size.height);
    path.lineTo(size.width, 0);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(CustomPainter old) => false;
}

class Triangle extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: TrianglePainter(),
      size: const Size(40, 50),
    );
  }
}
