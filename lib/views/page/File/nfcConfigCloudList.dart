import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart' hide FormData;
import 'package:kong/unit/confirm.dart';
import 'package:kong/unit/promise.dart';
import 'package:kong/views/api/Api.dart';
import 'package:kong/views/api/custom_Interceptors.dart';
import 'package:kong/views/mockData/nfcWifiMockDate.dart';
import 'package:kong/views/page/Bluetooth/wukong/model/deviceConfig_viewModel.dart';
import 'package:kong/views/page/NFC/nfcConfig/nfcConfigForm.dart';
import 'package:kong/views/public/bottomSelectSheet.dart';
import 'package:path_provider/path_provider.dart';
import 'package:roundcheckbox/roundcheckbox.dart';
import 'package:shared_preferences/shared_preferences.dart';

class nfcCloudConfigListWidget extends StatefulWidget {
  nfcCloudConfigListWidget({super.key, required this.streamController});
  StreamController streamController;
  @override
  State<nfcCloudConfigListWidget> createState() =>
      nfcCloudConfigListWidgetState();
}

class nfcCloudConfigListWidgetState extends State<nfcCloudConfigListWidget> {
  RxInt showingType = 1.obs; //显示效果  1.卡片  2.列表
  RxBool editing = false.obs; //是否开启编辑模式
  RxString searchFile = "".obs;
  late StreamSubscription streamSubscription;
  List<Map<String, dynamic>> _options = [
    {'label': tr('allProject'), 'name': tr('allProject'), 'value': 'all'},
  ];
  List<String> chooseProject = ['all'];
  Future<void> initProject() async {
    final prefs = await SharedPreferences.getInstance();
    final String? projectListString = prefs.getString('projectList');
    if (projectListString != null) {
      for (var projectItem in json.decode(projectListString)) {
        if (projectItem != null) {
          _options.add(
            {
              'label': projectItem['name'],
              'name': projectItem['name'],
              'value': projectItem['id']
            },
          );
          // chooseProject.add(projectItem['id'].toString());
        }
      }
    }
  }

  HttpUtil HttpUtildio =
      HttpUtil();

  // HttpUtil HttpPostUtildio =
  //     HttpUtil(addHeader: {'Content-Type': 'multipart/form-data'});
      
  var KeyID = "";
  var configList = [];
  var chooseIndexList = [];
  late Directory documentsDirectory;
  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    streamSubscription.cancel();
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    initProject();
    streamSubscription = widget.streamController.stream.listen((value) {
      var command = value.toString().split(':');
      switch (command[0]) {
        case 'editing':
          editing.value = command[1] == 'true';
          break;
        case 'searchFile':
          setState(() {
            chooseIndexList = [];
          });
          searchFile.value = command[1];
          break;
        case 'delectFile':
          delectAllChoose();
          break;
        default:
      }
    });
    KeyID = DateTime.now().toString();
    _createDir();
    _dirList();
  }

  void refreshKey() {
    setState(() {
      KeyID = DateTime.now().toString();
    });
  }

  void refreshList(value) {
    List<dynamic> w =
        value.where((item) => item['creator']['id'] != 1).toList();
    setState(() {
      chooseIndexList = [];
      configList = w;
    });
  }

  void chooseIndex(int index) {
    if (editing.value) {
      setState(() {
        if (!chooseIndexList.contains(index)) {
          chooseIndexList.add(index);
        } else {
          chooseIndexList.remove(index);
        }
      });
    }
  }

  /**判断文件夹是否存在，不存在则创建 */
  _createDir() async {
    documentsDirectory = await getApplicationDocumentsDirectory();
    String path =
        documentsDirectory.path + '${Platform.pathSeparator}NFCCONFIG';
    var dir = Directory(path);
    var exist = dir.existsSync();
    if (exist) {
      print('当前文件夹已经存在');
    } else {
      // var result = await dir.create();
    }
  }

  /**删除选中文件 */
  Future<void> delectAllChoose() async {
    if (chooseIndexList.length > 0) {
      bool isback = await divConfirmDialog(context,
          confirmDescription: tr('delectConfig'));
      if (isback) {
        SmartDialog.showLoading(msg: tr("delectConfigTipCloud"));
        try {
          final prefs = await SharedPreferences.getInstance();
          String? userId = await prefs.getString('userId');
          for (var indexKey in chooseIndexList) {
            FormData formData = FormData.fromMap({
              'fileId': int.parse(configList[indexKey]['id'].toString()),
            });

            final response = await HttpUtildio.postFormData(Api.FILEDELETE,
                parameters: formData);
          }
          SmartDialog.dismiss();
          _dirList();
        } catch (e) {
          SmartDialog.dismiss();
          _dirList();
        }
      }
    } else {
      SmartDialog.showToast(tr('delectConfigTip'));
    }
  }

  _dirList() async {
    var list = [];
    SmartDialog.showLoading(msg: tr("loadCloundConfig"));
    try {
      final prefs = await SharedPreferences.getInstance();
      // String? userId = await prefs.getString('userId');
      var parametersSend = {
        "product": 262,
        "fileClass": 5,
      };
      if (chooseProject.isNotEmpty && chooseProject[0] != 'all') {
        parametersSend['project'] = int.parse(chooseProject[0]);
      }
      final response =
          await HttpUtildio.get(Api.USERFILELIST, parameters: parametersSend);
      if (response.data['success'] && response.data['data'] != null) {
        list = response.data['data'];
      } else {
        SmartDialog.showToast(tr('cloundConfigNull'));
      }
      refreshList(list);
    } catch (e) {
      print(e);
    }
  }

  _downloadChoose() async {
    SmartDialog.showLoading(msg: tr("loadCloundConfigTip"));
    try {
      final prefs = await SharedPreferences.getInstance();
      String? userId = await prefs.getString('userId');
      int successItem = 0;
      for (var indexKey in chooseIndexList) {
        SmartDialog.showLoading(
            msg: tr('download') +
                (indexKey + 1).toString() +
                tr('configUnit') +
                tr('config') +
                "...");
        final response = await HttpUtildio.get(Api.FILEDOWN, parameters: {
          'id': configList[indexKey]['id']
          // 'downloader': userId
        });
        if (response.toString().contains('"data":null,"success":false')) {
          // SmartDialog.showToast("加载配置失败");
        } else {
          String loaclfileName =
              await _createFile(configList[indexKey]['filename']);
          await _writeFile(loaclfileName, json.encode(response.data));
          // SmartDialog.showToast("已下载配置到本地");
          successItem = successItem + 1;
        }
      }
      SmartDialog.dismiss();
      SmartDialog.showToast(tr("downloaded") +
          successItem.toString() +
          "/" +
          chooseIndexList.length.toString() +
          tr('config'));
    } catch (e) {
      SmartDialog.dismiss();
      SmartDialog.showToast(tr("downloaderror"));
    }
  }

/**根据文件名创建文件 */
  _createFile(fileName) async {
    try {
      documentsDirectory = await getApplicationDocumentsDirectory();
      String localFlieName = fileName;
      String path = documentsDirectory.path +
          '${Platform.pathSeparator}NFCCONFIG${Platform.pathSeparator}${localFlieName}';

      final parentDir = await getApplicationSupportDirectory();
      File? file = File(path);
      bool exist = file.existsSync();
      if (exist) {
        DateTime now = DateTime.now();
        //获取当前时间的年
        int year = now.year;
        //获取当前时间的月
        int month = now.month;
        //获取当前时间的日
        int day = now.day;
        //获取当前时间的时
        int hour = now.hour;
        //获取当前时间的分
        int minute = now.minute;
        //获取当前时间的秒
        int millisecond = now.millisecond;
        String SendingTime = "$year$month$day$hour$minute$millisecond";
        localFlieName = localFlieName.split('.')[0] +
            '_' +
            SendingTime +
            '.' +
            localFlieName.split('.')[1];
        path = documentsDirectory.path +
            '${Platform.pathSeparator}NFCCONFIG${Platform.pathSeparator}${localFlieName}';
      }
      file = await File(path).create(recursive: true);

      file = null;
      return localFlieName;
    } catch (e) {}
  }

/**写入文件 */
  _writeFile(FileName, nfcMock) async {
    try {
      documentsDirectory = await getApplicationDocumentsDirectory();
      String path = documentsDirectory.path +
          '${Platform.pathSeparator}NFCCONFIG${Platform.pathSeparator}${FileName}';
      File? file = File(path);
      String sendFileData = json.encode((nfcMock));
      if (file.existsSync()) {
        file.writeAsString(sendFileData); //写入字符串
        _dirList();
      }
      file = null;
    } catch (e) {}
  }

  List<Widget> _initlistdata() {
    List<Widget> tmplist = []; //创建一个存储widget的列表
    if (configList.isEmpty) {
      return tmplist;
    }
    for (var index = 0; index < configList.length; index++) {
      String fileName = configList[index]['filename'] != null
          ? configList[index]['filename'].replaceAll('.json', '')
          : '';
      bool isShowItem = false;
      if (searchFile.value == "") {
        isShowItem = true;
      } else if (fileName.contains(searchFile.value)) {
        isShowItem = true;
      }
      //list为接收到的数据,在头文件引入
      if (isShowItem) {
        tmplist.add(GestureDetector(
            onTap: () => {chooseIndex(index)},
            child: Container(
              decoration: BoxDecoration(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(8),
              ),
              margin: const EdgeInsets.all(0),
              padding: const EdgeInsets.all(0),
              child: Center(
                  child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(
                    'images/flieIcon.png',
                    fit: BoxFit.cover,
                    width: 55.w,
                  ),
                  SizedBox(height: 5.w),
                  Text(fileName,
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        // 文字颜色
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        color: Color.fromRGBO(51, 51, 51, 1),
                      )),
                  if (!editing.value) SizedBox(height: 10.w),
                  if (editing.value) SizedBox(height: 8.w),
                  if (editing.value)
                    RoundCheckBox(
                      isChecked: chooseIndexList.contains(index),
                      onTap: (selected) {
                        chooseIndex(index);
                      },
                      size: 15,
                      checkedWidget: const Icon(
                        Icons.check,
                        color: Colors.white,
                        size: 10,
                      ),
                      checkedColor: Theme.of(context).colorScheme.secondary,
                      border: Border.all(
                          // width: 1,
                          color: Theme.of(context).colorScheme.secondary),
                    ),
                ],
              )),
            )));
      }
    }
    return tmplist;
  }

  Widget _ListView(index) {
    String fileName = '';
    try {
      fileName = configList[index]['filename'].replaceAll('.json', '');
    } catch (e) {}
    return ListTile(
        onTap: () {
          chooseIndex(index);
        },
        leading: editing.value
            ? RoundCheckBox(
                isChecked: chooseIndexList.contains(index),
                onTap: (selected) {
                  chooseIndex(index);
                },
                size: 15,
                checkedWidget: const Icon(
                  Icons.check,
                  color: Colors.white,
                  size: 10,
                ),
                checkedColor: Theme.of(context).colorScheme.secondary,
                border: Border.all(
                    // width: 1,
                    color: Theme.of(context).colorScheme.secondary),
              )
            : null,
        title: Text(fileName));
  }

  ///根据不同状态来显示不同的视图
  Widget _buildWidget() {
    double contextHeight = 560.h - (60 + 40 + 28 + 175 + 90 + 68);
    List<Widget> flieList = _initlistdata();
    if (flieList.length > 0) {
      return Container(
        width: 375.w,
        height: contextHeight,
        child: Scaffold(
            backgroundColor: Colors.white,
            body: showingType.value == 1
                ? GridView.count(
                    //设置滚动方向
                    scrollDirection: Axis.vertical,
                    //设置列数
                    crossAxisCount: 3,
                    //设置内边距
                    padding: const EdgeInsets.all(10),
                    //设置横向间距
                    crossAxisSpacing: 10,
                    //设置主轴间距
                    mainAxisSpacing: 10,
                    children: _initlistdata())
                : ListView.separated(
                    itemCount: configList.length,
                    //列表项构造器
                    itemBuilder: (BuildContext context, int index) {
                      return _ListView(index);
                    },
                    separatorBuilder: (BuildContext context, int index) {
                      return const Divider(
                          indent: 15, // 分割线左侧间距
                          endIndent: 15, // 分割线右侧间距
                          color: Color.fromRGBO(162, 159, 159, 1));
                    },
                  )),
      );
    } else {
      return Container(
        width: 375.w,
        height: contextHeight,
        child: Center(
          child: const Text("nulldata",
              style: TextStyle(
                fontSize: 16,
                // 文字颜色
                color: Color(0xFF999999),
              )).tr(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() => Stack(
          children: [
            Positioned(
                left: 0,
                top: 0,
                child: Container(
                  width: 375.w,
                  color: Colors.white,
                  child: Column(
                    children: [
                      Container(
                          color: Theme.of(context).backgroundColor,
                          padding: const EdgeInsets.all(15),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text("fileInfo",
                                  style: TextStyle(
                                    fontSize: 16,
                                    // 文字颜色
                                    color: Color(0xFF999999),
                                  )).tr(),
                              Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Wrap(
                                  children: [
                                    GestureDetector(
                                        onTap: () {
                                          showingType.value = 2;
                                        },
                                        child: Container(
                                          decoration: BoxDecoration(
                                            borderRadius:
                                                const BorderRadius.only(
                                              topLeft: Radius.circular(8.0),
                                              bottomLeft: Radius.circular(8.0),
                                            ),
                                            color: showingType.value != 1
                                                ? const Color(0xFFE1EFFC)
                                                : Colors.white,
                                          ),
                                          padding: const EdgeInsets.all(10),
                                          child: Icon(
                                            Icons.format_list_bulleted_rounded,
                                            size: 16,
                                            color: showingType.value != 1
                                                ? Theme.of(context)
                                                    .colorScheme
                                                    .secondary
                                                : const Color(0xFF999999),
                                          ),
                                        )),
                                    GestureDetector(
                                        onTap: () {
                                          showingType.value = 1;
                                        },
                                        child: Container(
                                          decoration: BoxDecoration(
                                            borderRadius:
                                                const BorderRadius.only(
                                              topRight: Radius.circular(8.0),
                                              bottomRight: Radius.circular(8.0),
                                            ),
                                            color: showingType.value == 1
                                                ? const Color(0xFFE1EFFC)
                                                : Colors.white,
                                          ),
                                          padding: const EdgeInsets.all(10),
                                          child: Icon(
                                            Icons.apps,
                                            size: 16,
                                            color: showingType.value == 1
                                                ? Theme.of(context)
                                                    .colorScheme
                                                    .secondary
                                                : const Color(0xFF999999),
                                          ),
                                        ))
                                  ],
                                ),
                              )
                            ],
                          )),
                      Container(
                          color: Colors.white,
                          padding: const EdgeInsets.fromLTRB(35, 10, 35, 10),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                  // "${tr('allProject')}(" +
                                  //     chooseProject.length.toString() +
                                  //     "/" +
                                  //     (_options.length - 1).toString() +
                                  //     ")",
                                  "",
                                  style: const TextStyle(
                                    fontSize: 16,
                                    // 文字颜色
                                    color: Color(0xFF999999),
                                  )),
                              Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: TextButton(
                                    onPressed: () async {
                                      Future<sheetBack?> selectedIndex =
                                          await showCustomModalBottomSheet(
                                              isMultiple: false,
                                              context,
                                              _options,
                                              baseValue: chooseProject,
                                              titleName: tr('chooseProject'));
                                      int choose = 0;
                                      List<String> projectID;
                                      selectedIndex.then((value) => {
                                            if (value != null)
                                              {
                                                projectID = [],
                                                value?.indexValue!
                                                    .asMap()
                                                    .forEach((key, value) {
                                                  if (_options[value!]['value']
                                                          .toString() !=
                                                      'all')
                                                    projectID.add(
                                                        _options[value!]
                                                                ['value']
                                                            .toString());
                                                }),
                                                setState(() {
                                                  chooseProject = projectID;
                                                }),
                                                _dirList()
                                              }
                                          });
                                    },
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          "screening",
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: Theme.of(context)
                                                .colorScheme
                                                .secondary,
                                          ),
                                        ).tr(),
                                        const Padding(
                                            padding: EdgeInsets.all(2.5)),
                                        Image.asset(
                                          'images/filtration.png',
                                          width: 16,
                                        ),
                                      ],
                                    )),
                              )
                            ],
                          )),
                      Container(
                        child: Scrollbar(
                          child: Container(
                            width: double.infinity,
                            child: SingleChildScrollView(
                                key: ValueKey(searchFile.value),
                                physics: const BouncingScrollPhysics(),
                                padding: const EdgeInsets.all(10),
                                child: _buildWidget()),
                          ),
                        ),
                      )
                    ],
                  ),
                )),
            if (editing.value)
              Positioned(
                  left: 0,
                  bottom: 0,
                  child: Container(
                    width: 375.w,
                    height: 90,
                    padding: const EdgeInsets.all(15),
                    color: Colors.white,
                    child: Column(
                      children: [
                        if (editing.value)
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              SizedBox(
                                  width: 375.w - 30,
                                  child: ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                        backgroundColor: Theme.of(context)
                                            .colorScheme
                                            .secondary,
                                        padding: const EdgeInsets.all(15),
                                        shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(15))),
                                    icon: const Icon(
                                        Icons.file_download_outlined),
                                    label: Text(
                                        "${tr('download')}${tr('config')}"),
                                    onPressed: () async {
                                      if (chooseIndexList.length > 0) {
                                        _downloadChoose();
                                      } else {
                                        SmartDialog.showToast(
                                            tr('downloadTip'));
                                      }
                                    },
                                  )),
                            ],
                          ),
                      ],
                    ),
                  ))
          ],
        ));
  }
}

TextStyle getTitleStyle(context) {
  TextStyle titleStyle = TextStyle(
      // 文字颜色
      color: Theme.of(context).colorScheme.secondary,
      // none 不显示装饰线条，underline 字体下方，overline 字体上方，lineThrough穿过文字
      decoration: TextDecoration.none,
      // solid 直线，double 双下划线，dotted 虚线，dashed 点下划线，wavy 波浪线
      decorationStyle: TextDecorationStyle.solid,
      // 装饰线的颜色
      decorationColor: Theme.of(context).colorScheme.secondary,
      // 文字大小
      fontSize: 16.0,
      // normal 正常，italic 斜体
      fontStyle: FontStyle.normal,
      // 字体的粗细
      fontWeight: FontWeight.normal,
      // 文字间的宽度
      letterSpacing: 1.0,
      // 文本行与行的高度，作为字体大小的倍数（取值1~2，如1.2）
      height: 1,
      //对齐文本的水平线:
      //TextBaseline.alphabetic：文本基线是标准的字母基线
      //TextBaseline.ideographic：文字基线是表意字基线；
      //如果字符本身超出了alphabetic 基线，那么ideograhpic基线位置在字符本身的底部。
      textBaseline: TextBaseline.alphabetic);
  return titleStyle;
}
