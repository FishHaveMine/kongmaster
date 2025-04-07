import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart' hide MultipartFile, Response, FormData;
import 'package:kong/unit/confirm.dart';
import 'package:kong/views/api/Api.dart';
import 'package:kong/views/login.dart';
import 'package:kong/views/mockData/nfcWifiMockDate.dart';
import 'package:kong/views/page/File/nfcConfigLocalListModel.dart';
import 'package:kong/views/page/NFC/nfcConfig/nfcConfigForm.dart';
import 'package:kong/views/public/bottomSelectSheet.dart';
import 'package:kong/views/public/loading.dart';
import 'package:path_provider/path_provider.dart';
import 'package:roundcheckbox/roundcheckbox.dart';
import 'package:share_extend/share_extend.dart';
import 'package:shared_preferences/shared_preferences.dart';

class nfcLocalConfigListWidget extends StatefulWidget {
  nfcLocalConfigListWidget(
      {super.key,
      required this.streamController,
      required this.isSelectImport,
      required this.deviceType});
  StreamController streamController;

  String deviceType = ''; //设备类型  VRF DDS 等
  bool isSelectImport = false; //是否导入模式
  @override
  State<nfcLocalConfigListWidget> createState() =>
      nfcLocalConfigListWidgetState();
}

class nfcLocalConfigListWidgetState extends State<nfcLocalConfigListWidget> {
  RxInt showingType = 1.obs; //显示效果  1.卡片  2.列表
  RxBool editing = false.obs; //是否开启编辑模式
  RxString searchFile = "".obs;
  late StreamSubscription streamSubscription;

  var KeyID = "";
  var configList = [];
  var chooseIndexList = [];
  late Directory documentsDirectory;
  @override
  void dispose() {
    super.dispose();
    streamSubscription.cancel();
  }

  @override
  void initState() {
    super.initState();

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

  void refreshList(value) {
    setState(() {
      chooseIndexList = [];
      configList = value;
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
    if (widget.isSelectImport) {
      setState(() {
        chooseIndexList = [index];
      });
    }
  }

  Future<void> addConfigFile() async {
    var text = await SendCommentPage.show2<String>(context);
    String fileName = text!;
    _createFile(fileName);
  }

/**删除选中文件 */
  void delectAllChoose() async {
    if (chooseIndexList.length > 0) {
      bool isback = await divConfirmDialog(context,
          confirmDescription: tr('delectConfig'));
      if (isback) {
        for (var index in chooseIndexList) {
          _deleteFile(configList[index]['fileName']);
        }
        _dirList();
      }
    } else {
      SmartDialog.showToast(tr('delectConfigTip'));
    }
  }

/**根据文件名创建文件 */
  _createFile(fileName) async {
    try {
      documentsDirectory = await getApplicationDocumentsDirectory();
      String path =
          '${documentsDirectory.path}${Platform.pathSeparator}NFCCONFIG${widget.deviceType}${Platform.pathSeparator}${fileName}.json';
      var file = await File(path).create(recursive: true);
      _writeFile(fileName);
    } catch (e) {}
  }

/**写入文件 */
  _writeFile(FileName) async {
    try {
      documentsDirectory = await getApplicationDocumentsDirectory();
      String path =
          '${documentsDirectory.path}${Platform.pathSeparator}NFCCONFIG${widget.deviceType}${Platform.pathSeparator}${FileName}.json';
      var file = File(path);
      String sendFileData = json.encode((nfcMock));
      if (file.existsSync()) {
        file.writeAsString(sendFileData); //写入字符串
        _dirList();
      }
    } catch (e) {}
  }

/**判断文件夹是否存在，不存在则创建 */
  _createDir() async {
    documentsDirectory = await getApplicationDocumentsDirectory();
    String path =
        '${documentsDirectory.path}${Platform.pathSeparator}NFCCONFIG${widget.deviceType}';
    var dir = Directory(path);
    var exist = dir.existsSync();
    if (exist) {
      print('当前文件夹已经存在');
    } else {
      var result = await dir.create();
    }
    _dirList();
  }

/**遍历文件夹，获取文件列表 */
  _dirList() async {
    documentsDirectory = await getApplicationDocumentsDirectory();
    String path =
        '${documentsDirectory.path}${Platform.pathSeparator}NFCCONFIG${widget.deviceType}';
    Stream fileList = Directory(path).list();
    var list = [];
    await for (FileSystemEntity fileSystemEntity in fileList) {
      String fileName = fileSystemEntity.path.split('/').last;
      list.add({'fileName': fileName, 'path': fileSystemEntity.path});
    }
    refreshList(list);
  }

/**删除文件 */
  _deleteFile(FileName) async {
    try {
      documentsDirectory = await getApplicationDocumentsDirectory();
      String path =
          '${documentsDirectory.path}${Platform.pathSeparator}NFCCONFIG${widget.deviceType}${Platform.pathSeparator}${FileName}';
      var file = File(path);
      if (file.existsSync()) {
        file.delete();
      }
    } catch (e) {}
  }

/**文件上传到服务器 */
  _upFile() async {
    ///创建Dio
    final prefs = await SharedPreferences.getInstance();
    final String token = prefs.getString('token') ?? '';
    final String userId = prefs.getString('userId') ?? '';
    if (token == "") {
      // Navigator.of(context).pushNamed('/login');
      // Navigator.of(context).pushReplacementNamed('/login');
      Get.off(const loginWeb());
    } else {
      List<Map<String, dynamic>> _options = [
        {'label': tr('baseProject'), 'name': tr('baseProject'), 'value': ''},
      ];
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
          }
        }
      }
      Future<sheetBack?> selectedIndex = await showCustomModalBottomSheet(
          isMultiple: false,
          context,
          _options,
          baseValue: [],
          titleName: tr('uploadConfig'));
      int choose = 0;
      String projectID;
      selectedIndex.then((value) => {
            if (value != null)
              {
                projectID = '',
                value?.indexValue!.asMap().forEach((key, value) {
                  projectID = _options[value!]['value'].toString();
                }),
                doUpFile(projectID)
              }
          });
      // SmartDialog.dismiss();
      // SmartDialog.showToast("上传成功");
    }
  }

  doUpFile(projectID) async {
    final prefs = await SharedPreferences.getInstance();
    final String token = prefs.getString('token') ?? '';
    final String userId = prefs.getString('userId') ?? '';
    var headerBack = {
      'Accept': 'application/json, text/plain, */*',
      'Content-Type': 'multipart/form-data',
      'Authorization': 'bearer $token',
      'User-Aagent': "4.1.0;android;6.0.1;default;A001",
      "HZUID": "2",
      "Access-Control-Allow-Origin": "*",
      "Access-Control-Allow-Headers": true
    };
    Dio dio = Dio();
    dio.options
      ..baseUrl = Api.FILECENTER_URL
      ..sendTimeout = const Duration(seconds: 60)
      ..receiveTimeout = const Duration(seconds: 60)
      ..validateStatus = (int? status) {
        return status != null && status > 0;
      }
      ..headers = headerBack;
    dio.interceptors
        .add(InterceptorsWrapper(onRequest: (options, handler) async {
      /**添加token */
      String back = token;
      if (back != '') {
        options.headers['authorization'] = 'bearer $back';
        // print('bearer ' + back);
      }
      return handler.next(options);
    }, onResponse: (response, handler) {
      handler.next(response);
    }, onError: (DioError e, handler) {
      SmartDialog.dismiss();
      if (e.error.toString().contains('timed out')) {
        SmartDialog.show(
            clickMaskDismiss: false,
            builder: (_) {
              return Container(
                height: 80,
                width: 180,
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(tr('timedOut'),
                        style: const TextStyle(color: Colors.white)),
                  ],
                ),
              );
            });
      }
      const timeout = Duration(seconds: 2);
      Timer(timeout, () {
        //callback function
        SmartDialog.dismiss();
      });
      return handler.next(e);
    }));

    for (var indexKey in chooseIndexList) {
      try {
        Map<String, dynamic> map = Map();
        // map["creator"] = userId;
        // map["class"] = 5;
        // map["path"] = 'DDSCONFIG/DDS_$userId';
        map["product"] = 262;
        map["customName"] = configList[indexKey]['fileName'];
        if (projectID != '') {
          map["projectId"] = projectID;
        }

        map["file"] = await MultipartFile.fromFile(configList[indexKey]['path'],
            filename: configList[indexKey]['fileName']);

        ///通过FormData
        FormData formData = FormData.fromMap(map);

        ///发送post
        showTheLoadingTip(tip: tr('uploading'));
        Response response = await dio.post(
          Api.FILEUP,
          data: formData,
          onSendProgress: (int progress, int total) {
            double pre = (progress / total) * 100;
            loadingPresent.changePresent(pre.truncate());
          },
        );
        SmartDialog.dismiss();

        ///服务器响应结果
        var data = response.data;
      } catch (e) {
        SmartDialog.dismiss();
        SmartDialog.showToast(
            "${tr('upload')}$indexKey${tr('configUnit')}${tr('failure')}");
        return;
      }
    }
    SmartDialog.dismiss();
    SmartDialog.showToast("${tr('upload')}${tr('success')}");
  }

/**读取文件 */
  _readFile(FileName) async {
    documentsDirectory = await getApplicationDocumentsDirectory();
    String path =
        '${documentsDirectory.path}${Platform.pathSeparator}NFCCONFIG${widget.deviceType}${Platform.pathSeparator}${FileName}';
    ;
    var file = File(path);
    if (file.existsSync()) {
      String Code = '';
      List lines = await file.readAsLines();
      lines.forEach((element) {
        Code = Code + element;
      });
      var send = json.decode(Code);
      var dataBack = await Get.to(nfcConfigEditForm(
        JsonString: json.encode((send)),
        isOnLine: true,
      ));
    }
  }

  List<Widget> _initlistdata() {
    List<Widget> tmplist = []; //创建一个存储widget的列表
    for (var index = 0; index < configList.length; index++) {
      String fileName = configList[index]['fileName'].replaceAll('.json', '');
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
                borderRadius: BorderRadius.circular(4),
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
                  Center(
                    child: Text(fileName,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          // 文字颜色
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          color: Color.fromRGBO(51, 51, 51, 1),
                        )),
                  ),
                  SizedBox(height: 8.w),
                  if (editing.value || widget.isSelectImport)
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

  // ignore: non_constant_identifier_names
  Widget _ListView(index) {
    String fileName = configList[index]['fileName'].replaceAll('.json', '');
    return ListTile(
        onTap: () {
          chooseIndex(index);
        },
        leading: editing.value || widget.isSelectImport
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
    // ignore: non_constant_identifier_names
    double WidgetHeight = 560.h - (60 + 40 + 28 + 175 + 80);
    if (widget.isSelectImport) {
      WidgetHeight = WidgetHeight + 40;
    }
    List<Widget> flieList = _initlistdata();
    if (flieList.length > 0) {
      return SizedBox(
        width: 375.w,
        height: WidgetHeight,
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
                    //分割器构造器
                    separatorBuilder: (BuildContext context, int index) {
                      return const Divider(
                          indent: 15, // 分割线左侧间距
                          endIndent: 15, // 分割线右侧间距
                          color: Color.fromRGBO(162, 159, 159, 1));
                    },
                  )),
      );
    } else {
      return SizedBox(
        width: 375.w,
        height: WidgetHeight,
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

  _exportFile() async {
    for (var indexKey in chooseIndexList) {
      try {
        // var file = await MultipartFile.fromFile(configList[indexKey]['path'],
        //     filename: configList[indexKey]['fileName']);
        documentsDirectory = await getApplicationDocumentsDirectory();
        String path =
            '${documentsDirectory.path}${Platform.pathSeparator}NFCCONFIG${widget.deviceType}${Platform.pathSeparator}${configList[indexKey]['fileName']}';
        ;
        var file = File(path);
        if (file.existsSync()) {
          String Code = '';
          List lines = await file.readAsLines();
          lines.forEach((element) {
            Code = Code + element;
          });
          var send = json.decode(Code);
          Get.back(result: send);
        }
      } catch (e) {
        print(e);
        return;
      }
    }
  }

  _importFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['text', 'json'],
    );
    if (result != null) {
      File file = File(result.files.single.path!);
      Directory cacheDir = await getTemporaryDirectory();
      String fileName = result.files.single.name.contains('.text')
          ? result.files.single.name.replaceAll(RegExp(r'.text'), '.json')
          : result.files.single.name;
      documentsDirectory = await getApplicationDocumentsDirectory();
      String path =
          '${documentsDirectory.path}${Platform.pathSeparator}NFCCONFIG${widget.deviceType}${Platform.pathSeparator}';
      File newFile = File('${path}/$fileName');
      await newFile.writeAsBytes(file.readAsBytesSync(), flush: true);
      _dirList();
      return newFile;
    } else {
      return null;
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
                          padding: const EdgeInsets.all(15),
                          decoration: BoxDecoration(
                            color: Theme.of(context).backgroundColor,
                            // borderRadius: BorderRadius.circular(10)
                          ),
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
                                  borderRadius: BorderRadius.circular(10),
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
                      Scrollbar(
                        child: SizedBox(
                          width: double.infinity,
                          child: SingleChildScrollView(
                              key: ValueKey(searchFile.value),
                              physics: const BouncingScrollPhysics(),
                              padding: const EdgeInsets.all(10),
                              child: _buildWidget()),
                        ),
                      )
                    ],
                  ),
                )),
            if (editing.value || widget.isSelectImport)
              Positioned(
                  right: 10,
                  bottom: 100,
                  child: FloatingActionButton(
                      child: const Icon(Icons.file_open),
                      onPressed: () {
                        _importFile();
                      })),
            if (editing.value || widget.isSelectImport)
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
                                  width: 180.w,
                                  child: ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                        backgroundColor: Theme.of(context)
                                            .colorScheme
                                            .secondary,
                                        padding: const EdgeInsets.all(15),
                                        shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(15))),
                                    icon:
                                        const Icon(Icons.file_upload_outlined),
                                    label:
                                        Text("${tr('upload')}${tr('config')}"),
                                    onPressed: () async {
                                      if (chooseIndexList.length > 0) {
                                        _upFile();
                                      } else {
                                        SmartDialog.showToast(
                                            tr('uploadConfigTip'));
                                      }
                                    },
                                  )),
                              SizedBox(
                                  width: 150.w,
                                  child: ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                        backgroundColor: Theme.of(context)
                                            .colorScheme
                                            .secondary,
                                        padding: const EdgeInsets.all(15),
                                        shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(15))),
                                    icon: const Icon(Icons.share),
                                    label:
                                        Text("${tr('share')}${tr('config')}"),
                                    onPressed: () async {
                                      if (chooseIndexList.length > 0) {
                                        Directory? dir = Platform.isAndroid
                                            ? await getExternalStorageDirectory()
                                            : await getApplicationDocumentsDirectory();
                                        ShareExtend.share(
                                            configList[chooseIndexList[0]]
                                                ['path'],
                                            "file");
                                      } else {
                                        SmartDialog.showToast(
                                            tr('uploadConfigTip'));
                                      }
                                    },
                                  )),
                            ],
                          ),
                        if (widget.isSelectImport)
                          SizedBox(
                              width: 345.w,
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                    backgroundColor:
                                        Theme.of(context).colorScheme.secondary,
                                    padding: const EdgeInsets.all(15),
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(15))),
                                icon: const Icon(Icons.file_upload_outlined),
                                label: const Text("exportConfig").tr(),
                                onPressed: () async {
                                  if (chooseIndexList.length > 0) {
                                    _exportFile();
                                  } else {
                                    SmartDialog.showToast(
                                        tr("exportConfigTip"));
                                  }
                                },
                              ))
                      ],
                    ),
                  ))
          ],
        ));
  }
}
