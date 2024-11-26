/*
 * @Author: FishHaveMine 751174479@qq.com
 * @Date: 2023-05-05 14:11:23
 * @LastEditors: hanlf2 751174479@qq.com
 * @LastEditTime: 2024-11-25 11:16:42
 * @FilePath: /kong_matser/lib/views/page/NFC/page/ddssettting/page/deviceConfig/index.dart
 * @Description: 设备配置页面  首先打开硬件信息配置，硬件配置完成后才能继续下一步操作
 */
import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:kong/unit/confirm.dart';
import 'package:kong/views/page/NFC/page/ddssettting/share.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../inddexModel.dart';
import '../svgPrint/svgDemo.dart';
import 'debug.dart';
import 'parameterinfo.dart';
import 'unit.dart';

class dds_debugDetail extends StatefulWidget {
  dds_debugDetail(
      {super.key, required this.editItemIndex, required this.configBase});
  var configBase;
  int editItemIndex;
  @override
  State<dds_debugDetail> createState() => _dds_debugDetailState();
}

class _dds_debugDetailState extends State<dds_debugDetail>
    with SingleTickerProviderStateMixin {
  final iscomplyController _iscomplycontroller = Get.find();
  var KeyID = "";
  int _showIndex = 0;
  int _toTap = 0;
  final List<String> _tabs = [tr("ddsSettingType3"), tr("ddsSettingType2")];
  bool showToTopBtn = false; //是否显示“返回到顶部”按钮
  ScrollController scrollmController = new ScrollController();
  bool needSendBin = true;

  late TabController _tabController = TabController(length: 2, vsync: this);
  late StreamController streamController;
  var editingDevice; //编辑的设备对象

  late final WebViewController _controller; //加载webview运行生成流程bin数组方法
  bool isJsLoadComply = false;

  @override
  void initState() {
    super.initState();
    scrollmController.addListener(() {
      if (scrollmController.offset < 200 && showToTopBtn) {
        setState(() {
          showToTopBtn = false;
        });
      } else if (scrollmController.offset >= 200 && showToTopBtn == false) {
        setState(() {
          showToTopBtn = true;
        });
      }
    });

    _initWebView();

    //创建子组件间事件监听
    streamController = StreamController.broadcast();
    streamController.stream.listen((value) {
      var command = value.toString().split(':');
      //command[1] 返回状态 0：硬件配置没完成   1：硬件配置以完成   2：配置存在修改，需要重新下发bin
      switch (command[0]) {
        case 'FormEditBack':
          {
            //完成硬件配置
            if (command[1] == '1') {
              //同时不需要重新下发 或者 是去参数配置页面
              if (!needSendBin || _toTap == 1) {
                setState(() {
                  _tabController.index = _toTap;
                  _showIndex = _toTap;
                });
              } else {
                // _toDebug();
              }
            }
            if (command[1] == '2') {
              _iscomplycontroller.switchiscomply(false);
              setState(() {
                needSendBin = true;
              });
            }
          }
          break;
        default:
      }
    });

    setState(() {
      KeyID = DateTime.now().toString();
      editingDevice = widget.configBase['devices'][widget.editItemIndex];
    });

    //初始化流程点位配置列表
    if (editingDevice['json_str'] != null && editingDevice['json_str'] != "") {
      initDeviceConifg(editingDevice['json_str']);
    }

    //tab控制器
    _tabController = TabController(length: _tabs.length, vsync: this);
  }

  _initWebView() async {
    SmartDialog.showLoading(msg: tr("loadingWebView"));
    String jsResult = await rootBundle.loadString("assets/index.html");
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..addJavaScriptChannel('Report', onMessageReceived: (message) {})
      ..loadHtmlString(jsResult);
    setState(() {
      SmartDialog.dismiss();
      isJsLoadComply = true;
    });
  }

  _toDebug() async {
    postConfigBin(
        context,
        widget.configBase,
        _controller,
        () => {
              needSendBin = false,
              setState(() {
                _tabController.index = 1;
                _showIndex = 1;
              })
            });
  }

  @override
  void dispose() {
    _tabController.dispose();
    streamController.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Get MediaQueryData object for current context
    MediaQueryData mediaQueryData = MediaQuery.of(context);

    // Get screen height in logical pixels
    double screenHeight = mediaQueryData.size.height;

    // Get height of app bar
    double appBarHeight = AppBar().preferredSize.height;

    // Calculate remaining height for page content
    double contextHeight = MediaQuery.of(context).size.height -
        appBarHeight -
        MediaQuery.of(context).padding.top -
        MediaQuery.of(context).padding.bottom;
    // double contextHeight = 575.h - 56 - 30;

    return WillPopScope(
        onWillPop: () async {
          bool isback = await divConfirmDialog(context,
              confirmDescription: tr('leaveTip'));

          return isback;
        },
        child: Scaffold(
          appBar: AppBar(
              title: Text(tr("device") + (widget.editItemIndex + 1).toString()),
              centerTitle: true,
              actions: [
                TextButton(
                    onPressed: () async {
                                var back = await Get.to(() => svgPrint(
                                      editingDevice: editingDevice,
                                    ));
                    },
                    child: const Text(
                      "ddssettting.svgPrint",
                      style: TextStyle(color: Colors.white),
                    ).tr())
              ]),
          floatingActionButton: !showToTopBtn
              ? null
              : FloatingActionButton(
                  child: const Icon(Icons.arrow_upward),
                  onPressed: () {
                    //返回到顶部时执行动画
                    scrollmController.animateTo(.0,
                        duration: const Duration(milliseconds: 1000),
                        curve: Curves.ease);
                  }),
          body: SafeArea(
              child: Container(
                  width: 375.w,
                  key: ValueKey(KeyID),
                  height: contextHeight,
                  color: Theme.of(context).backgroundColor,
                  child: Scrollbar(
                      child: SingleChildScrollView(
                          controller: scrollmController,
                          child: Column(children: [
                            if (isJsLoadComply)
                              SizedBox(
                                width: 1,
                                height: 1,
                                child: WebViewWidget(controller: _controller),
                              ),
                            SizedBox(
                                width: double.infinity,
                                height: 60,
                                child: Center(
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      GestureDetector(
                                        onTap: () {
                                          setState(() {
                                            _showIndex = 0;
                                          });
                                        },
                                        child: ConstrainedBox(
                                          constraints: const BoxConstraints(
                                              minWidth: 60, minHeight: 50),
                                          child: Stack(
                                            alignment: Alignment.center,
                                            children: [
                                              Positioned(
                                                  child: Text(
                                                _tabs[0],
                                                style: const TextStyle(
                                                  fontFamily: 'APPLE MID',
                                                    color: Color.fromRGBO(
                                                        51, 51, 51, 1),
                                                    fontSize: 16,
                                                    fontWeight:
                                                        FontWeight.w600),
                                              )),
                                              Positioned(
                                                  bottom: 5,
                                                  child: Container(
                                                    width: 13,
                                                    height: 2,
                                                    decoration: BoxDecoration(
                                                        color: _showIndex == 0
                                                            ? const Color
                                                                    .fromRGBO(
                                                                18, 80, 123, 1)
                                                            : Colors
                                                                .transparent,
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(8)),
                                                  ))
                                            ],
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 50),
                                      GestureDetector(
                                        onTap: () {
                                          setState(() {
                                            _showIndex = 1;
                                          });
                                          // if (!needSendBin) {
                                          //   setState(() {
                                          //     _showIndex = 1;
                                          //   });
                                          // } else {
                                          //   _toDebug();
                                          // }
                                        },
                                        child: ConstrainedBox(
                                          constraints: const BoxConstraints(
                                              minWidth: 60, minHeight: 50),
                                          child: Stack(
                                            alignment: Alignment.center,
                                            children: [
                                              Positioned(
                                                  child: Text(
                                                _tabs[1],
                                                style: const TextStyle(
                                                  fontFamily: 'APPLE MID',
                                                    color: Color.fromRGBO(
                                                        51, 51, 51, 1),
                                                    fontSize: 16,
                                                    fontWeight:
                                                        FontWeight.w600),
                                              )),
                                              Positioned(
                                                  bottom: 5,
                                                  child: Container(
                                                    width: 13,
                                                    height: 2,
                                                    decoration: BoxDecoration(
                                                        color: _showIndex == 1
                                                            ? const Color
                                                                    .fromRGBO(
                                                                18, 80, 123, 1)
                                                            : Colors
                                                                .transparent,
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(8)),
                                                  ))
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                )),
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 0),
                              key: ValueKey(_showIndex),
                              child: _showIndex == 1
                                  ? parameterinfo(
                                      streamController: streamController,
                                      editItemIndex: widget.editItemIndex,
                                      configBase: widget.configBase)
                                  : debugpage(
                                      editItemIndex: widget.editItemIndex,
                                      configBase: widget.configBase),
                            )
                          ]))))),
        ));
  }
}
