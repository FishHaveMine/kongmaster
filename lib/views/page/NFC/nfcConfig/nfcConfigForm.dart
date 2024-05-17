/*
 * @Author: FishHaveMine 751174479@qq.com
 * @Date: 2023-09-26 09:44:41
 * @LastEditors: FishHaveMine 751174479@qq.com
 * @LastEditTime: 2024-04-11 09:21:06
 * @FilePath: /kong_matser/lib/views/page/NFC/nfcConfig/nfcConfigForm.dart
 * @Description: 这是默认设置,请设置`customMade`, 打开koroFileHeader查看配置 进行设置: https://github.com/OBKoro1/koro1FileHeader/wiki/%E9%85%8D%E7%BD%AE
 */
/*
 * @Author: FishHaveMine 751174479@qq.com
 * @Date: 2023-09-26 09:44:41
 * @LastEditors: FishHaveMine 751174479@qq.com
 * @LastEditTime: 2023-11-29 15:04:19
 * @FilePath: /kong_matser/lib/views/page/NFC/nfcConfig/nfcConfigForm.dart
 * @Description: 这是默认设置,请设置`customMade`, 打开koroFileHeader查看配置 进行设置: https://github.com/OBKoro1/koro1FileHeader/wiki/%E9%85%8D%E7%BD%AE
 */
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:kong/unit/confirm.dart';
import 'package:kong/views/api/Api.dart';
import 'package:kong/views/api/custom_Interceptors.dart';
import 'package:kong/views/page/Bluetooth/wukong/devicePage/page/deviceCard.dart';
import 'package:kong/views/page/NFC/nfcConfig/tyepLimit.dart';
import 'package:kong/views/public/DropdownList.dart';
import 'package:path_provider/path_provider.dart';
import 'package:kong/views/page/NFC/ddsHome.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../unit/style.dart';
import 'page/ethConfig.dart';
import 'page/unit.dart';
import 'share.dart';

class nfcConfigEditForm extends StatefulWidget {
  nfcConfigEditForm({super.key, required this.JsonString, required this.isOnLine});
  String JsonString;
  bool isOnLine;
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

  Map<String, dynamic> NFC_APConfig = {};
  @override
  void dispose() {
    super.dispose();
    streamController.close();
    NFC_APConfig = {};
  }

  @override
  void initState() {
    super.initState();
    setState(() {
      KeyID = DateTime.now().toString();
      NFC_APConfig = json.decode(widget.JsonString);
    });
    //创建子组件间事件监听
    streamController = StreamController.broadcast();
    streamController.stream.listen((value) {
      var command = value.toString().split(':');
      //command[1] 返回状态 0：硬件配置没完成   1：硬件配置以完成   2：配置存在修改，需要重新下发bin
      switch (command[0]) {
        case 'isHaveEdit':
          {
            if (_formKey.currentState!.validate()) {
              isHaveEdit.value = true;
            } else {
              isHaveEdit.value = false;
            }
          }
          break;

        case 'refreshForm':
          {
            currentIndex.value++;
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

  void convert(dynamic object, List<String> intKeys, List<String> doubleKeys) {
    if (object is String) {
      if (intKeys.contains(object)) {
        object = int.tryParse(object);
      } else if (doubleKeys.contains(object) ||
          object.startsWith('AI') ||
          object.startsWith('AO')) {
        object = double.tryParse(object);
      }
    } else if (object is List) {
      object.forEach((item) {
        convert(item, intKeys, doubleKeys);
      });
    } else if (object is Map) {
      object.forEach((key, value) {
        if (key is String) {
          if (intKeys.contains(key) ||
              key.startsWith('DI') ||
              key.startsWith('DO')) {
            object[key] = int.tryParse(value.toString());
          } else if (doubleKeys.contains(key) ||
              key.startsWith('AI') ||
              key.startsWith('AO')) {
            object[key] = double.tryParse(value.toString());
          } else {
            convert(value, intKeys, doubleKeys);
          }
        }
      });
    }
  }

  final configController configset = Get.put(configController());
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
                  // if (_formKey.currentState!.validate()) {
                  //   _formKey.currentState?.save();
                  // }
                  // // 获取当前时间对象
                  // DateTime now = DateTime.now();
                  // //获取当前时间的年
                  // int year = now.year;
                  // //获取当前时间的月
                  // String month = TimeCheck(now.month);
                  // //获取当前时间的日
                  // String day = TimeCheck(now.day);
                  // //获取当前时间的时
                  // String hour = TimeCheck(now.hour);
                  // //获取当前时间的分
                  // String minute = TimeCheck(now.minute);
                  // //获取当前时间的秒
                  // String millisecond = TimeCheck(now.millisecond);
                  // NFC_APConfig['uptime'] =
                  //     "$year$month$day$hour$minute$millisecond";

                  // convert(NFC_APConfig, intSetKeys, doubleSetKeys);
                  // Get.back(result: jsonEncode(NFC_APConfig));
                  Get.back(result: 'ddsHome');
                  return true;
                } else {
                  return false;
                }
              } else {
                Get.back(result: 'ddsHome');
                return true;
              }
            },
            child: Scaffold(
                key: ValueKey(KeyID),
                floatingActionButton: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        FloatingActionButton(
                            child: const Icon(Icons.cloud_upload),
                            onPressed: () async {
                              final prefs =
                                  await SharedPreferences.getInstance();

                              List<Map<String, dynamic>> _options = [
                                // {
                                //   'label': tr('baseProject'),
                                //   'name': tr('baseProject'),
                                //   'value': ''
                                // },
                              ];
                              final String? projectListString =
                                  prefs.getString('projectList');
                              if (projectListString != null) {
                                for (var projectItem
                                    in json.decode(projectListString)) {
                                  if (projectItem != null) {
                                    _options.add(
                                      {
                                        'label': projectItem['name'],
                                        'name': projectItem['name'],
                                        'value': projectItem['code']
                                      },
                                    );
                                  }
                                }
                              }

                              final _formModalKey = GlobalKey<FormState>();
                              var editItem = {
                                'deviceName': '',
                                'projectID': '',
                                'description': ''
                              };
                              bool? isChaneg = await showModalBottomSheet<bool>(
                                backgroundColor:
                                    const Color.fromARGB(0, 107, 107, 107),
                                isScrollControlled: true,
                                isDismissible: true,
                                context: context,
                                builder: (BuildContext context) {
                                  return SingleChildScrollView(
                                      // !important
                                      child:Container(
                                          padding: EdgeInsets.only(
                                              bottom: MediaQuery.of(context)
                                                  .viewInsets
                                                  .bottom), // !important
                                          child: Container(
                                            clipBehavior: Clip.antiAlias,
                                            decoration: const BoxDecoration(
                                              color: Colors.white,
                                              borderRadius: BorderRadius.only(
                                                topLeft: Radius.circular(20.0),
                                                topRight: Radius.circular(20.0),
                                              ),
                                            ),
                                            child: Column(children: [
                                              SizedBox(
                                                height: 250,
                                                child: SingleChildScrollView(
                                                    child: Container(
                                                  padding: const EdgeInsets.all(
                                                      25.0),
                                                  child: Form(
                                                    key: _formModalKey,
                                                    autovalidateMode:
                                                        AutovalidateMode
                                                            .onUserInteraction,
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: <Widget>[
                                                        SizedBox(
                                                          height: 50,
                                                          child: Row(
                                                            mainAxisAlignment:
                                                                MainAxisAlignment
                                                                    .spaceBetween,
                                                            children: [
                                                              Container(
                                                                width: 24,
                                                              ),
                                                              Center(
                                                                child: Text(
                                                                  tr('cloudUpload'),
                                                                  style: getBottomSheetTitleStyle(
                                                                      context),
                                                                ),
                                                              ),
                                                              Container()
                                                            ],
                                                          ),
                                                        ),
                                                        const Divider(
                                                            height: 1.0),
                                                        MyDropdownButtonFormField(
                                                          optionsList: _options,
                                                          isRequired: true,
                                                          initValue: '',
                                                          changeCallBack:
                                                              (value) => {
                                                            if (value != null)
                                                              {editItem['projectID'] = value}
                                                          },
                                                          title: tr(
                                                              'configTableTitle1'),
                                                        ),
                                                        Padding(
                                                            padding:
                                                                const EdgeInsets
                                                                        .fromLTRB(
                                                                    0,
                                                                    0,
                                                                    0,
                                                                    15),
                                                            child:
                                                                TextFormField(
                                                                    validator: (value) {if (value == null || value.isEmpty) {return '输入不能为空';}return null;},
                                                                    decoration:
                                                                        InputDecoration(
                                                                      labelText:
                                                                          tr('deviceName'),
                                                                      hintText:
                                                                          tr("deviceNameTip"),
                                                                      focusedBorder:
                                                                          const UnderlineInputBorder(
                                                                              borderSide: BorderSide(color: Color.fromRGBO(0, 0, 0, 0.06))),
                                                                      enabledBorder:
                                                                          const UnderlineInputBorder(
                                                                              borderSide: BorderSide(color: Color.fromRGBO(0, 0, 0, 0.06))),
                                                                    ),
                                                                    onSaved:
                                                                        (value) {
                                                                          editItem['deviceName'] = value!;
                                                                        },
                                                                    onChanged:
                                                                        (value) {
                                                                          editItem['deviceName'] = value!;
                                                                        })),
                                                        Padding(
                                                            padding:
                                                                const EdgeInsets
                                                                        .fromLTRB(
                                                                    0,
                                                                    0,
                                                                    0,
                                                                    15),
                                                            child:
                                                                TextFormField(
                                                                    validator: (value) {if (value == null || value.isEmpty) {return '输入不能为空';}return null;},
                                                                    decoration:
                                                                        InputDecoration(
                                                                      labelText:
                                                                          tr('description'),
                                                                      hintText:
                                                                          tr("description"),
                                                                      focusedBorder:
                                                                          const UnderlineInputBorder(
                                                                              borderSide: BorderSide(color: Color.fromRGBO(0, 0, 0, 0.06))),
                                                                      enabledBorder:
                                                                          const UnderlineInputBorder(
                                                                              borderSide: BorderSide(color: Color.fromRGBO(0, 0, 0, 0.06))),
                                                                    ),
                                                                    onSaved:
                                                                        (value) {
                                                                          editItem['description'] = value!;
                                                                        },
                                                                    onChanged:
                                                                        (value) {
                                                                          editItem['description'] = value!;
                                                                        })),
                                                      ],
                                                    ),
                                                  ),
                                                )),
                                              ),
                                              Padding(
                                                  padding:
                                                      const EdgeInsets.all(15),
                                                  child: Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceBetween,
                                                    children: [
                                                      SizedBox(
                                                          width: 155
                                                              .w, // 宽度值必须设置为double.infinity
                                                          height: 48,
                                                          child: ElevatedButton(
                                                              style:
                                                                  ButtonStyle(
                                                                      backgroundColor:
                                                                          MaterialStateProperty.all(Colors
                                                                              .white),
                                                                      side: MaterialStateProperty.all(BorderSide(
                                                                          width:
                                                                              1,
                                                                          color: Theme.of(context)
                                                                              .colorScheme
                                                                              .secondary)),
                                                                      //定义文本的样式 这里设置的文本颜色，但是是不会起作用的
                                                                      textStyle: MaterialStateProperty.all(const TextStyle(
                                                                          fontSize:
                                                                              16,
                                                                          color: Color(
                                                                              0xFF12507B))),
                                                                      foregroundColor: MaterialStateProperty.all(Theme.of(context)
                                                                          .colorScheme
                                                                          .secondary),
                                                                      // 设置按钮圆角大小
                                                                      shape: MaterialStateProperty.all(const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(8))))),
                                                              onPressed: () {
                                                                Navigator.of(
                                                                        context)
                                                                    .pop(false);
                                                              },
                                                              child: const Text('cancel').tr())),
                                                      SizedBox(
                                                          width: 155
                                                              .w, // 宽度值必须设置为double.infinity
                                                          height: 48,
                                                          child: ElevatedButton(
                                                              style:
                                                                  ButtonStyle(
                                                                      backgroundColor: MaterialStateProperty.all(Theme.of(
                                                                              context)
                                                                          .colorScheme
                                                                          .secondary),
                                                                      //定义文本的样式 这里设置的文本颜色，但是是不会起作用的
                                                                      textStyle: MaterialStateProperty.all(const TextStyle(
                                                                          fontSize:
                                                                              16)),
                                                                      // 设置按钮圆角大小
                                                                      shape: MaterialStateProperty.all(const RoundedRectangleBorder(
                                                                          borderRadius: BorderRadius.all(Radius.circular(
                                                                              8))))),
                                                              onPressed: () {
                                                                if (_formModalKey
                                                                    .currentState!
                                                                    .validate()) {
                                                                  _formModalKey
                                                                      .currentState
                                                                      ?.save();
                                                                  Navigator.of(
                                                                          context)
                                                                      .pop(
                                                                          true);
                                                                }
                                                              },
                                                              child: const Text(
                                                                      'determine')
                                                                  .tr()))
                                                    ],
                                                  ))
                                            ]),
                                          )));
                                 },
                              );
                              
                              if(isChaneg!) {
                                var postData = {
                                  'projectId':editItem['projectID'],
                                  'deviceName':editItem['deviceName'],
                                  'deviceSn':NFC_APConfig['sn'] ?? '',
                                  'deviceVersion':NFC_APConfig['ver'] ?? '',
                                  'deviceModel':NFC_APConfig['model'] ?? '',
                                  'description': editItem['description'],
                                };

                                HttpUtil HttpUtildio = new HttpUtil();
                                var response = await HttpUtildio.post(Api.ADDDSDevice,parameters: postData);
                                if (response.data['success']) {
                                  await divTipConfirmDialog(context,confirmDescription:'上传云端成功');
                                } else {
                                  await divTipConfirmDialog(context,confirmDescription:'该设备已同步云端');
                                }
                              }
                            }),
                        // Padding(
                        //   padding: EdgeInsets.all(0.h),
                        // ),
                      ],
                    ),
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
                body: Obx(
                      () =>
                      SizedBox(
                        height: 818,
                        child: 
                      
                      SingleChildScrollView(
                              child: Container(
                            padding: const EdgeInsets.fromLTRB(25, 25, 25, 25),
                            key: ValueKey('body$KeyID'),
                            color: Theme.of(context).backgroundColor,
                            child: Form(
                              key: _formKey,
                              autovalidateMode:
                                  AutovalidateMode.onUserInteraction,
                              child: Column(
                                  key: ValueKey(currentIndex.value),
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (NFC_APConfig != null)
                                      ...eth_page(NFC_APConfig, context,
                                          streamController, configset,widget.isOnLine),
                                    Container(
                                        padding: const EdgeInsets.fromLTRB(
                                            0, 36, 0, 0),
                                        width: 375.w - 30 - 30,
                                        child: SizedBox(
                                            width: 375.w - 30 - 30,
                                            child: SizedBox(
                                              height: 48,
                                              child: ElevatedButton(
                                                  style: ButtonStyle(
                                                      backgroundColor: isHaveEdit
                                                              .value
                                                          ? MaterialStateProperty
                                                              .all(
                                                              Theme.of(context)
                                                                  .colorScheme
                                                                  .secondary,
                                                            )
                                                          : MaterialStateProperty.all(
                                                              Theme.of(context)
                                                                  .disabledColor),
                                                      //定义文本的样式 这里设置的文本颜色，但是是不会起作用的
                                                      textStyle:
                                                          MaterialStateProperty
                                                              .all(const TextStyle(
                                                                  fontSize:
                                                                      16)),
                                                      // 设置按钮圆角大小
                                                      shape: MaterialStateProperty.all(
                                                          const RoundedRectangleBorder(
                                                              borderRadius:
                                                                  BorderRadius.all(
                                                                      Radius.circular(
                                                                          8))))),
                                                  onPressed: () async {
                                                    if (!isHaveEdit.value) {
                                                      return;
                                                    }
                                                    if (_formKey.currentState!
                                                        .validate()) {
                                                      _formKey.currentState
                                                          ?.save();

                                                      //判断是否编辑过
                                                      if (isHaveEdit.value) {
                                                        AlertDialog alert =
                                                            AlertDialog(
                                                          title: const Text(
                                                              ""), // 标题
                                                          titlePadding:
                                                              const EdgeInsets
                                                                      .fromLTRB(
                                                                  0,
                                                                  0,
                                                                  0,
                                                                  0), // 标题外间距
                                                          // 标题样式 TextStyle
                                                          titleTextStyle:
                                                              const TextStyle(
                                                            color: Colors.blue,
                                                            fontSize: 25,
                                                          ),
                                                          contentPadding:
                                                              const EdgeInsets
                                                                      .all(
                                                                  15), // 内容外间距
                                                          // 内容样式 TextStyle
                                                          contentTextStyle:
                                                              const TextStyle(
                                                            color:
                                                                Color.fromRGBO(
                                                                    38,
                                                                    38,
                                                                    38,
                                                                    1),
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
                                                                      EdgeInsets
                                                                          .all(
                                                                              15),
                                                                ),
                                                                Text("是否完成编辑？"),
                                                              ],
                                                            ),
                                                          ),
                                                          elevation: 0,
                                                          backgroundColor:
                                                              Colors
                                                                  .white, // 背景色

                                                          actionsPadding:
                                                              const EdgeInsets
                                                                      .all(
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
                                                                    height:
                                                                        40.h,
                                                                    child: ElevatedButton(
                                                                        style: ButtonStyle(
                                                                            backgroundColor: MaterialStateProperty.all(Colors.white),
                                                                            side: MaterialStateProperty.all(BorderSide(width: 1, color: Theme.of(context).colorScheme.secondary)),
                                                                            //定义文本的样式 这里设置的文本颜色，但是是不会起作用的
                                                                            textStyle: MaterialStateProperty.all(const TextStyle(fontSize: 16, color: Color(0xFF12507B))),
                                                                            foregroundColor: MaterialStateProperty.all(Theme.of(context).colorScheme.secondary),
                                                                            // 设置按钮圆角大小
                                                                            shape: MaterialStateProperty.all(const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(8))))),
                                                                        onPressed: () {
                                                                          Navigator.of(context)
                                                                              .pop(false);
                                                                        },
                                                                        child: const Text("取消"))),
                                                                SizedBox(
                                                                    width: 120
                                                                        .w, // 宽度值必须设置为double.infinity
                                                                    height:
                                                                        40.h,
                                                                    child: ElevatedButton(
                                                                        style: ButtonStyle(
                                                                            backgroundColor: MaterialStateProperty.all(Theme.of(context).colorScheme.secondary),
                                                                            //定义文本的样式 这里设置的文本颜色，但是是不会起作用的
                                                                            textStyle: MaterialStateProperty.all(const TextStyle(fontSize: 16)),
                                                                            // 设置按钮圆角大小
                                                                            shape: MaterialStateProperty.all(const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(8))))),
                                                                        onPressed: () {
                                                                          Navigator.of(context)
                                                                              .pop(true);
                                                                        },
                                                                        child: const Text("确定")))
                                                              ],
                                                            )
                                                          ],
                                                          // shape 形状
                                                          shape:
                                                              RoundedRectangleBorder(
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        15),
                                                            side:
                                                                const BorderSide(
                                                              color: Colors
                                                                  .transparent,
                                                              width: 1,
                                                            ),
                                                          ),
                                                        );

                                                        // 获取当前时间对象
                                                        DateTime now =
                                                            DateTime.now();
                                                        //获取当前时间的年
                                                        int year = now.year;
                                                        //获取当前时间的月
                                                        String month =
                                                            TimeCheck(
                                                                now.month);
                                                        //获取当前时间的日
                                                        String day =
                                                            TimeCheck(now.day);
                                                        //获取当前时间的时
                                                        String hour =
                                                            TimeCheck(now.hour);
                                                        //获取当前时间的分
                                                        String minute =
                                                            TimeCheck(
                                                                now.minute);
                                                        //获取当前时间的秒
                                                        String millisecond =
                                                            TimeCheck(now
                                                                .millisecond);
                                                        NFC_APConfig['uptime'] =
                                                            "$year$month$day$hour$minute$millisecond";

                                                        convert(
                                                            NFC_APConfig,
                                                            intSetKeys,
                                                            doubleSetKeys);
                                                        if(NFC_APConfig['stepMotorStep'] != null) {
                                                          NFC_APConfig['stepMotorStep'] = NFC_APConfig['stepMotorStep'].toString();
                                                        }
                                                        Get.back(
                                                            result: jsonEncode(
                                                                NFC_APConfig));
                                                      }
                                                    }
                                                  },
                                                  child: const Text("写入配置")),
                                            )))
                                  ]),
                            ),
                          ))),
                    )))
    ;
  }
}

// ignore: non_constant_identifier_names
String TimeCheck(value) {
  return value < 10 ? '0$value' : value.toString();
}
