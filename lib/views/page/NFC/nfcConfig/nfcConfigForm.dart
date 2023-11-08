import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:kong/unit/confirm.dart';
import 'package:path_provider/path_provider.dart';
import 'package:kong/views/ddsHome.dart';
import 'page/ethConfig.dart';
import 'page/unit.dart';

class nfcConfigEditForm extends StatefulWidget {
  nfcConfigEditForm({super.key, required this.JsonString});
  String JsonString;
  @override
  State<nfcConfigEditForm> createState() => _nfcConfigEditFormState();
}

class _nfcConfigEditFormState extends State<nfcConfigEditForm> {
  final _formKey = GlobalKey<FormState>();
  var KeyID = "";
  var currentIndex = 0.obs; //展示的模块
  var isHaveEdit = false.obs; //是否编辑过
  late StreamController streamController;

  final List<BottomNavigationBarItem> _barItem = [
    //底部选项列表
    const BottomNavigationBarItem(
        icon: Icon(Icons.settings_applications), label: '配置'),
  ];

  @override
  void dispose() {
    super.dispose();
    streamController.close();
    NFC_APConfig = {};
  }

  @override
  void initState() {
    super.initState();
    KeyID = DateTime.now().toString();
    //创建子组件间事件监听
    streamController = StreamController.broadcast();
    streamController.stream.listen((value) {
      var command = value.toString().split(':');
      //command[1] 返回状态 0：硬件配置没完成   1：硬件配置以完成   2：配置存在修改，需要重新下发bin
      switch (command[0]) {
        case 'isHaveEdit':
          {
            isHaveEdit.value = true;
          }
          break;
        default:
      }
    });

    /**
     * 判断缓存文件夹是否存在
     */
    _createDir();
  }

  void refreshKey() {
    setState(() {
      KeyID = DateTime.now().toString();
    });
  }

  _createDir() async {
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    String path =
        '${documentsDirectory.path}${Platform.pathSeparator}NFCCONFIG';
    var dir = Directory(path);
    var exist = dir.existsSync();
    if (exist) {
      if (kDebugMode) {
        print('当前文件夹已经存在');
      }
    } else {
      var result = await dir.create();
    }
  }

  List<String> intSetKeys = [
    "upflag",
    "slaveAddr",
    "TR",
    "bd",
    "py",
    "sb",
    "rD",
    "rT",
    "forceTime",
    "forceEn",
    "enable",
    "intv",
    "mode"
  ];
  List<String> doubleSetKeys = [
    "temp",
    "humi",
    "ai",
    "ao",
    "kp",
    "ki",
    "kd",
    "UL",
    "LL",
    "DB"
  ];
  void convert(dynamic object, List<String> intKeys, List<String> doubleKeys) {
    if (object is String) {
      if (intKeys.contains(object)) {
        object = int.parse(object);
      } else if (doubleKeys.contains(object)) {
        object = double.parse(object);
      }
    } else if (object is List) {
      object.forEach((item) {
        convert(item, intKeys, doubleKeys);
      });
    } else if (object is Map) {
      object.forEach((key, value) {
        if (key is String) {
          if (intKeys.contains(key)) {
            object[key] =
                value.runtimeType == String ? int.parse(value) : value;
          } else if (doubleKeys.contains(key)) {
            object[key] =
                value.runtimeType == String ? double.parse(value) : value;
          } else {
            convert(value, intKeys, doubleKeys);
          }
        }
      });
    }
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
    double contentHeight = screenHeight - appBarHeight;

    var start = DateTime.now();
    NFC_APConfig = json.decode(widget.JsonString);

    // 将配置分类组成对应的模块
    var listFromLength = 0;
    var listFrom = Map<int, dynamic>();
    _barItem.forEach((element) => {
          if (listFromLength == 0)
            {listFrom[listFromLength] = <Widget>[], listFromLength++}
        });
    var end = DateTime.now();
    Duration duration = start.difference(end);

    return WillPopScope(
        onWillPop: () async {
          //判断是否编辑过
          if (isHaveEdit.value) {
            bool isback = await divConfirmDialog(context,
                confirmDescription: '是否退出当前配置？');
            if (isback) {
              if (_formKey.currentState!.validate()) {
                _formKey.currentState?.save();
              }
              // 获取当前时间对象
              DateTime now = DateTime.now();
              //获取当前时间的年
              int year = now.year;
              //获取当前时间的月
              String month = TimeCheck(now.month);
              //获取当前时间的日
              String day = TimeCheck(now.day);
              //获取当前时间的时
              String hour = TimeCheck(now.hour);
              //获取当前时间的分
              String minute = TimeCheck(now.minute);
              //获取当前时间的秒
              String millisecond = TimeCheck(now.millisecond);
              NFC_APConfig['uptime'] =
                  "$year$month$day$hour$minute$millisecond";
              convert(NFC_APConfig, intSetKeys, doubleSetKeys);
              Get.back(result: jsonEncode(NFC_APConfig));
            } else {
              Get.offAll(ddsHome());
            }
          } else {
            Get.offAll(ddsHome());
          }
          //拦截
          return false;
        },
        child: Scaffold(
            key: ValueKey(KeyID),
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
                title: const Text('NFC_Config_ListPageAppBar').tr(),
                centerTitle: true,
                actions: []),
            body: Scaffold(
                floatingActionButton: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    FloatingActionButton(
                      heroTag: 'Confirm',
                      onPressed: () async {},
                      backgroundColor: Colors.white,
                      child: const Icon(
                        Icons.question_mark,
                        color: Colors.black,
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.all(30.h),
                    ),
                  ],
                ),
                body: Obx(() => Container(
                            height: contentHeight,
                            child: SingleChildScrollView(
                                child: Container(
                              padding: EdgeInsets.fromLTRB(25, 25, 25, 25),
                              key: ValueKey('body$KeyID'),
                              color: Theme.of(context).backgroundColor,
                              child: Form(
                                key: _formKey,
                                autovalidateMode:
                                    AutovalidateMode.onUserInteraction,
                                child: Column(
                                  key: ValueKey(currentIndex.value),
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [...eth_page(
                                      NFC_APConfig, context, streamController),
                                      Container(
                                        padding: EdgeInsets.fromLTRB(0, 36, 0, 0),
                              width: 375.w - 30 - 30,
                              child: SizedBox(
                                  width: 375.w - 30 - 30,
                                  child: SizedBox(
                                    height: 48,
                                    child: ElevatedButton(
                                        style: ButtonStyle(
                                            backgroundColor: isHaveEdit.value
                                                ? MaterialStateProperty.all(
                                                    Theme.of(context)
                                                        .colorScheme
                                                        .secondary,
                                                  )
                                                : MaterialStateProperty.all(
                                                    Theme.of(context)
                                                        .disabledColor),
                                            //定义文本的样式 这里设置的文本颜色，但是是不会起作用的
                                            textStyle:
                                                MaterialStateProperty.all(
                                                    const TextStyle(
                                                        fontSize: 16)),
                                            // 设置按钮圆角大小
                                            shape: MaterialStateProperty.all(
                                                const RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.all(
                                                            Radius.circular(
                                                                8))))),
                                        onPressed: () async {
                                          //判断是否编辑过
                                          if (isHaveEdit.value) {
                                            AlertDialog alert = AlertDialog(
                                              title: const Text(""), // 标题
                                              titlePadding:
                                                  const EdgeInsets.fromLTRB(
                                                      0, 0, 0, 0), // 标题外间距
                                              // 标题样式 TextStyle
                                              titleTextStyle: const TextStyle(
                                                color: Colors.blue,
                                                fontSize: 25,
                                              ),
                                              contentPadding:
                                                  const EdgeInsets.all(
                                                      15), // 内容外间距
                                              // 内容样式 TextStyle
                                              contentTextStyle: const TextStyle(
                                                color: Color.fromRGBO(
                                                    38, 38, 38, 1),
                                                fontSize: 16,
                                              ),
                                              // 内容控件
                                              content: SizedBox(
                                                width: 320.w,
                                                height: 50.h,
                                                child: Column(
                                                  children: const [
                                                    Padding(
                                                      padding:
                                                          EdgeInsets.all(15),
                                                    ),
                                                    Text("是否完成编辑？"),
                                                  ],
                                                ),
                                              ),

                                              backgroundColor:
                                                  Colors.white, // 背景色

                                              actionsPadding:
                                                  const EdgeInsets.all(
                                                      15), // 事件子控件间距
                                              // 事件子控件
                                              actions: [
                                                Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceBetween,
                                                  children: [
                                                    SizedBox(
                                                        width: 120
                                                            .w, // 宽度值必须设置为double.infinity
                                                        height: 40.h,
                                                        child: ElevatedButton(
                                                            style: ButtonStyle(
                                                                backgroundColor:
                                                                    MaterialStateProperty.all(Colors
                                                                        .white),
                                                                side: MaterialStateProperty.all(BorderSide(
                                                                    width: 1,
                                                                    color: Theme.of(context)
                                                                        .colorScheme
                                                                        .secondary)),
                                                                //定义文本的样式 这里设置的文本颜色，但是是不会起作用的
                                                                textStyle: MaterialStateProperty.all(const TextStyle(
                                                                    fontSize:
                                                                        16,
                                                                    color: Color(
                                                                        0xFF12507B))),
                                                                foregroundColor:
                                                                    MaterialStateProperty.all(Theme.of(context)
                                                                        .colorScheme
                                                                        .secondary),
                                                                // 设置按钮圆角大小
                                                                shape: MaterialStateProperty.all(const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(8))))),
                                                            onPressed: () {
                                                              Navigator.of(
                                                                      context)
                                                                  .pop(false);
                                                            },
                                                            child: const Text("取消"))),
                                                    SizedBox(
                                                        width: 120
                                                            .w, // 宽度值必须设置为double.infinity
                                                        height: 40.h,
                                                        child: ElevatedButton(
                                                            style: ButtonStyle(
                                                                backgroundColor:
                                                                    MaterialStateProperty.all(Theme.of(
                                                                            context)
                                                                        .colorScheme
                                                                        .secondary),
                                                                //定义文本的样式 这里设置的文本颜色，但是是不会起作用的
                                                                textStyle: MaterialStateProperty.all(
                                                                    const TextStyle(
                                                                        fontSize:
                                                                            16)),
                                                                // 设置按钮圆角大小
                                                                shape: MaterialStateProperty.all(const RoundedRectangleBorder(
                                                                    borderRadius:
                                                                        BorderRadius.all(Radius.circular(
                                                                            8))))),
                                                            onPressed: () {
                                                              Navigator.of(
                                                                      context)
                                                                  .pop(true);
                                                            },
                                                            child: const Text(
                                                                "确定")))
                                                  ],
                                                )
                                              ],
                                              // shape 形状
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(15),
                                                side: const BorderSide(
                                                  color: Colors.transparent,
                                                  width: 1,
                                                ),
                                              ),
                                            );
                                            ;
                                            if (_formKey.currentState!
                                                .validate()) {
                                              _formKey.currentState?.save();
                                            }
                                            // 获取当前时间对象
                                            DateTime now = DateTime.now();
                                            //获取当前时间的年
                                            int year = now.year;
                                            //获取当前时间的月
                                            String month = TimeCheck(now.month);
                                            //获取当前时间的日
                                            String day = TimeCheck(now.day);
                                            //获取当前时间的时
                                            String hour = TimeCheck(now.hour);
                                            //获取当前时间的分
                                            String minute =
                                                TimeCheck(now.minute);
                                            //获取当前时间的秒
                                            String millisecond =
                                                TimeCheck(now.millisecond);
                                            NFC_APConfig['uptime'] =
                                                "$year$month$day$hour$minute$millisecond";

                                            convert(NFC_APConfig, intSetKeys,
                                                doubleSetKeys);
                                            Get.back(
                                                result:
                                                    jsonEncode(NFC_APConfig));
                                          }
                                        },
                                        child: const Text("写入配置")),
                                  )))
                                ]),
                              ),
                            ))),
                      )
                    )));
  }
}

// ignore: non_constant_identifier_names
String TimeCheck(value) {
  return value < 10 ? '0$value' : value.toString();
}
