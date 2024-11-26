/*
 * 配置“设备”页
 * 
 * 添加 是否配置完成 字段，1.如果全部设备配置完成才能部署， 2.设备配置页面进行校验，赋值这个是否配置完成的属性； 3.添加是否配置完成的状态
 */
import 'dart:convert';
import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:kong/unit/style.dart';
import 'package:kong/views/page/FormValidate/unit.dart';
import 'package:kong/views/page/NFC/page/ddssettting/page/unit.dart';
import 'package:kong/views/page/VRF/share.dart';
import 'package:kong/views/page/VRF/unit/udpUnit.dart';
import 'package:kong/views/public/DropdownList.dart';
import 'package:kong/views/public/myIcons.dart';

import 'senceEditPage.dart';

class scencePage extends StatefulWidget {
  scencePage({super.key});
  @override
  State<scencePage> createState() => _scencePagestate();
}

class _scencePagestate extends State<scencePage> {
  var KeyID = "";
  List devices = [];
  List scenes = [];
  final vrfsetttingController _vrfsetttingController =
      Get.put(vrfsetttingController());

  @override
  void dispose() {
    super.dispose();
    errorTime = 99;
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _initList();
  }

  int errorTime = 0;
  _initList() async {
    print('_scencePagestate _initList');
    if (_vrfsetttingController.devices.isEmpty && !_vrfsetttingController.devices_Loaded.value) {
      SmartDialog.showLoading(msg:tr("vrfsettting.getdate"));
      try {
        var back = await udpService?.post({
          "op": "get_config_deviceList",
          "data": {},
        });
        setState(() {
          devices = back['data']['deviceList'];
        });
        errorTime = 0;
        _vrfsetttingController.setScenes(devices);
        SmartDialog.dismiss();
      } catch (e) {
        SmartDialog.dismiss();
        print(e);
        if(errorTime < 2) {
          errorTime++;
          _initList();
        }
      }
    } else {
      setState(() {
        devices = jsonDecode(jsonEncode(_vrfsetttingController.devices));
      });
    }

    if (_vrfsetttingController.scenes.isEmpty && !_vrfsetttingController.scenes_Loaded.value) {
      SmartDialog.showLoading(msg:tr("vrfsettting.getsceneList"));
      try {
        var back = await udpService?.post({
          "op": "get_config_sceneList",
          "data": {},
        });
        setState(() {
          scenes = back['data']['sceneList'];
          _updataList();
        });
        errorTime = 0;
        SmartDialog.dismiss();
      } catch (e) {
        SmartDialog.dismiss();
        print(e);
        if(errorTime < 2) {
          errorTime++;
          _initList();
        }
      }
    } else {
      setState(() {
        scenes = jsonDecode(jsonEncode(_vrfsetttingController.scenes));
      });
    }
  }

  _updataList() async {
    _vrfsetttingController.setScenes(scenes);
  }

  _addproduct() async {
    await Get.to(senceEditPage(editItemIndex: scenes.length));
    _initList();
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
    return scenes.isNotEmpty
        ? SizedBox(
            height: contentHeight,
            child: Column(
              children: [
                SizedBox(
                  height: contentHeight - 98 - 23,
                  child: ListView.builder(
                      itemCount: scenes.isEmpty ? 1 : scenes.length,
                      itemBuilder: (BuildContext context, int index) {
                        // ignore: prefer_is_empty
                        if (scenes.length == 0) {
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
                                  onPressed: () {
                                    _addproduct();
                                  },
                                  icon: const Icon(Icons.add_circle_outline,
                                      color: Color.fromRGBO(51, 51, 51, 1)),
                                  label: const Text(
                                    'addScence',
                                    style: TextStyle(
                                        color: Color.fromRGBO(51, 51, 51, 1),
                                        fontSize: 16),
                                  ).tr()));
                        } else {
                          return SizedBox(
                              width: double.infinity,
                              child: Column(
                                children: [
                                  Container(
                                    width: double.infinity,
                                    height: 90,
                                    decoration: const BoxDecoration(
                                        color: Colors.white),
                                    child: Center(
                                      child: Column(
                                        children: [
                                          SizedBox(
                                            width: 270.w,
                                            height: 89,
                                            child: Flex(
                                              direction: Axis.horizontal,
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                Expanded(
                                                  child: Row(
                                                    children: [
                                                      if(index < 3)Image.asset(
                                                        'images/icon/ic_scence${index+1}.png',
                                                        width: 36,
                                                      ),
                                                      if(index >= 3)Image.asset(
                                                        'images/icon/ic_scence4.png',
                                                        width: 36,
                                                      ),
                                                      const SizedBox(
                                                        width: 18,
                                                      ),
                                                      Column(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .center,
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Row(
                                                        children: [
                                                          GestureDetector(
                                                              onTap: () {},
                                                              child: Row(
                                                                children: [
                                                                  Text(
                                                                      scenes[index]
                                                                              [
                                                                              'n']
                                                                          .toString(),
                                                                      style: deviceCardTitle(
                                                                          context))
                                                                ],
                                                              )),
                                                          const SizedBox(
                                                            width: 10,
                                                          )
                                                        ],
                                                      ),
                                                      const Padding(
                                                        padding:
                                                            EdgeInsets.all(8),
                                                      ),
                                                      Text(
                                                          scenes[index]
                                                                  ['des'] ??
                                                              '',
                                                          style:
                                                              deviceCardDescription(
                                                                  context)),
                                                    ],
                                                  )
                                                    ],
                                                  ),
                                                ),
                                                IconButton(
                                                    padding:
                                                        const EdgeInsets.all(0),
                                                    alignment:
                                                        Alignment.centerRight,
                                                    onPressed: () async {
                                                      await Get.to(
                                                          senceEditPage(
                                                              editItemIndex:
                                                                  index));
                                                      _initList();
                                                    },
                                                    icon: const Icon(
                                                      MyIcons.icon_edit,
                                                      // ignore: unnecessary_const
                                                      color:
                                                          const Color.fromRGBO(
                                                              143, 143, 143, 1),
                                                      size: 16,
                                                    ))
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
                                  if(index == 2) const Padding(padding: EdgeInsets.all(16))
                                ],
                              ));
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
                          'addScence',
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
                  'addScence',
                  style: TextStyle(
                      color: Color.fromRGBO(51, 51, 51, 1), fontSize: 16),
                ).tr()),
          );
  }
}
