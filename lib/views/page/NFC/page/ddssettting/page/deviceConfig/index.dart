/*
 * @Author: FishHaveMine 751174479@qq.com
 * @Date: 2023-05-05 14:11:23
 * @LastEditors: hanlf2 751174479@qq.com
 * @LastEditTime: 2024-11-25 11:22:42
 * @FilePath: /kong_matser/lib/views/page/NFC/page/ddssettting/page/deviceConfig/index.dart
 * @Description: 设备配置页面
 * ---- 20230915>原设置为 tab切换页面 分为 硬件、参数、调试，布局流程优化后仅保留硬件页面，参数、调试页整合成一页，新整合的页面通过流程部署之后切换到”调试“页面点击对应的设备进入
 */
import 'dart:async';
import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:kong/globalData.dart';
import 'package:kong/unit/confirm.dart';
import 'package:kong/unit/style.dart';
import 'package:kong/views/page/FormValidate/unit.dart';
import 'package:kong/views/page/NFC/page/ddssettting/page/unit.dart';
import 'package:kong/views/page/NFC/page/ddssettting/share.dart';
import 'package:kong/views/public/inputSelect.dart';
import 'package:provider/provider.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../inddexModel.dart';
import 'debug.dart';
import 'hardwareinfo.dart';
import 'parameterinfo.dart';
import 'unit.dart';

class ddsDeviceConfigSetting extends StatefulWidget {
  ddsDeviceConfigSetting(
      {super.key, required this.editItemIndex, required this.configBase});
  var configBase;
  int editItemIndex;
  @override
  State<ddsDeviceConfigSetting> createState() => _ddsDeviceConfigSettingState();
}

class _ddsDeviceConfigSettingState extends State<ddsDeviceConfigSetting>
    with SingleTickerProviderStateMixin {
  final iscomplyController _iscomplycontroller = Get.find();
  bool stwitchChange = true;
  var KeyID = "";
  int _showIndex = 0;
  int _toTap = 0;
  final List<String> _tabs = [
    tr("ddsSettingType1"),
    tr("ddsSettingType2"),
    tr("ddsSettingType3")
  ];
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
                _toDebug();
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
                _tabController.index = 2;
                _showIndex = 2;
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
    double contextHeight = 575.h - 56 - 30;

    return WillPopScope(
      onWillPop: () async {
        bool? isbackpass = globalKey.currentState?.isPassSetting();
        editingDevice['isCompleted'] = isbackpass;
        if (isbackpass != null && !isbackpass) {
          bool isback = await divConfirmDialog(context,
              confirmDescription: tr('deviceConfigleaveTip'));
          if (isback) {
            Get.back(result: jsonEncode(editingDevice));
          }
          return isback;
        } else {
          Get.back(result: jsonEncode(editingDevice));
          return true;
        }
      },
      child: Scaffold(
          appBar: AppBar(
              title: Text(tr("device") + (widget.editItemIndex + 1).toString()),
              centerTitle: true,
              actions: [
                TextButton(
                    onLongPress: () {
                      divConfirmDialog(
                        context,
                        confirmWidget: Container(
                          width: 560.w,
                          height: 300,
                          child: ListView.builder(
                            itemCount: editingDevice['config'].length,
                            itemBuilder: (BuildContext context, int index) {
                              return Text(
                                  "${tr(editingDevice['config'][index]['nodeName'])} (${editingDevice['config'][index]['property']}): ${editingDevice['config'][index]['value']}");
                            },
                          ),
                        ),
                      );
                    },
                    onPressed: () {
                      bool? isbackpass =
                          globalKey.currentState?.isPassSetting();
                      editingDevice['isCompleted'] =
                          editingDevice['isCompleted'];
                    },
                    child: const Text(
                      "isCompleted",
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
          body: Container(
              width: 375.w,
              key: ValueKey(KeyID),
              height: contextHeight,
              color: Theme.of(context).backgroundColor,
              child: Scrollbar(
                  child: SingleChildScrollView(
                      controller: scrollmController,
                      child: Column(
                        key: ValueKey(KeyID),
                        children: [
                          Container(
                            padding: const EdgeInsets.all(15),
                            color: Colors.white,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding:
                                      const EdgeInsets.fromLTRB(0, 23, 0, 10),
                                  child: Text(
                                    "deviceName",
                                    style: getTipTitle(context),
                                  ).tr(),
                                ),
                                Container(
                                  height: 48,
                                  decoration: BoxDecoration(
                                      color: Theme.of(context).backgroundColor,
                                      borderRadius: BorderRadius.circular(8)),
                                  child: TextFormField(
                                      initialValue: editingDevice['name'],
                                      keyboardType: TextInputType.text,
                                      decoration: InputDecoration(
                                        // filled: true,
                                        // fillColor:
                                        //     Theme.of(context).backgroundColor,
                                        labelText: '',
                                        labelStyle: getTipTitle(context),
                                        hintText: tr("deviceNameTip"),
                                        border: InputBorder.none,
                                        contentPadding:
                                            const EdgeInsets.all(12),
                                      ),
                                      validator: (v) {
                                        return validateLength(v, 10);
                                      },
                                      onSaved: (value) {
                                        editingDevice['name'] = value;
                                      },
                                      onChanged: (value) {
                                        editingDevice['name'] = value;
                                      }),
                                ),
                                Padding(
                                    padding:
                                        const EdgeInsets.fromLTRB(0, 23, 0, 10),
                                    child: Text(
                                      "appidx",
                                      style: getTipTitle(context),
                                    ).tr()),
                                Container(
                                    height: 48,
                                    decoration: BoxDecoration(
                                        color:
                                            Theme.of(context).backgroundColor,
                                        borderRadius: BorderRadius.circular(8)),
                                    padding:
                                        const EdgeInsets.fromLTRB(12, 0, 0, 0),
                                    margin:
                                        const EdgeInsets.fromLTRB(0, 0, 0, 16),
                                    child: inputSelect(
                                      isMultiple: false,
                                      showBorder: false,
                                      isDismissible: false,
                                      // isDisable: true,
                                      title: '',
                                      borderColor: Colors.transparent,
                                      optionsList: allFlowList,
                                      initValue: [editingDevice['app_idx']],
                                      changeCallBack: (value) => {
                                        if (value != null)
                                          {
                                            editingDevice['app_idx'] = value,
                                            editingDevice['config'] = {},
                                            allFlowList.forEach((element) {
                                              if (element['id'].toString() ==
                                                  value.toString())
                                                editingDevice['json_str'] =
                                                    element['json_str'];
                                            }),
                                            editingDevice['config'] =
                                                initDeviceConifg(
                                                    editingDevice['json_str']),
                                            print(editingDevice),
                                            setState(() {
                                              _tabController.index = 0;
                                              _showIndex = 0;
                                              KeyID = DateTime.now().toString();
                                              globalKey.currentState
                                                  ?.refreshForm();
                                            }),
                                          }
                                      },
                                    ))
                              ],
                            ),
                          ),
                          if (isJsLoadComply)
                            Container(
                              width: 1,
                              height: 1,
                              child: WebViewWidget(controller: _controller),
                            ),
                          hardwareinfo(
                              key: globalKey,
                              streamController: streamController,
                              editItemIndex: widget.editItemIndex,
                              configBase: widget.configBase)
                          // Container(
                          //   color: Colors.white,
                          //   child: TabBar(
                          //     onTap: (index) async {
                          //       _toTap = index; //设置下一步跳转页面
                          //       setState(() {
                          //         _tabController.index = index;
                          //         _showIndex = index;
                          //       });
                          //       // if (_tabController.previousIndex == 0) {
                          //       //   setState(() {
                          //       //     _tabController.index = 0;
                          //       //     _showIndex = 0;
                          //       //   });
                          //       //   streamController.sink.add('checkForm:true');
                          //       // } else if (index == 2 &&
                          //       //     needSendBin &&
                          //       //     isJsLoadComply) {
                          //       //   //下发bin数组并跳转调试页面
                          //       //   setState(() {
                          //       //     _tabController.index =
                          //       //         _tabController.previousIndex;
                          //       //   });
                          //       //   _toDebug();
                          //       // } else if (_tabController.previousIndex == 2 ||
                          //       //     (_tabController.previousIndex == 1 &&
                          //       //         index == 0) ||
                          //       //     (_tabController.previousIndex == 1 &&
                          //       //         !needSendBin)) {
                          //       //   setState(() {
                          //       //     _tabController.index = index;
                          //       //     _showIndex = index;
                          //       //   });
                          //       // }
                          //     },
                          //     splashFactory: NoSplash.splashFactory,
                          //     overlayColor:
                          //         MaterialStateProperty.resolveWith<Color?>(
                          //             (Set<MaterialState> states) {
                          //       // Use the default focused overlay color
                          //       return states.contains(MaterialState.focused)
                          //           ? null
                          //           : Colors.transparent;
                          //     }),
                          //     indicatorWeight: 2,
                          //     indicatorSize: TabBarIndicatorSize.label,
                          //     indicatorColor: Theme.of(context)
                          //         .colorScheme
                          //         .secondary, //选中下划线颜色,如果使用了indicator这里设置无效
                          //     controller: _tabController,

                          //     labelColor:
                          //         Theme.of(context).colorScheme.secondary,
                          //     unselectedLabelColor:
                          //         Theme.of(context).disabledColor,
                          //     tabs: _tabs
                          //         .map((item) => Tab(
                          //               text: item,
                          //             ))
                          //         .toList(),
                          //   ),
                          // ),
                          // if (_showIndex == 0)
                          //   hardwareinfo(
                          //       streamController: streamController,
                          //       editItemIndex: widget.editItemIndex,
                          //       configBase: widget.configBase),
                          // if (_showIndex == 1)
                          //   parameterinfo(
                          //       streamController: streamController,
                          //       editItemIndex: widget.editItemIndex,
                          //       configBase: widget.configBase),
                          // if (_showIndex == 2)
                          //   debugpage(
                          //       editItemIndex: widget.editItemIndex,
                          //       configBase: widget.configBase),
                        ],
                      ))))),
    );
  }
}
