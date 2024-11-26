/*
 * @Author: FishHaveMine 751174479@qq.com
 * @Date: 2023-04-26 11:09:27
 * @LastEditors: hanlf2 751174479@qq.com
 * @LastEditTime: 2024-11-25 10:49:37
 * @FilePath: /kong_matser/lib/views/page/NFC/page/ddssettting/inddexModel.dart
 * @Description: 这是默认设置,请设置`customMade`, 打开koroFileHeader查看配置 进行设置: https://github.com/OBKoro1/koro1FileHeader/wiki/%E9%85%8D%E7%BD%AE
 * 
 * 后续功能点：
 * 1.按设备类型生产主模块，然后其他过滤主模块 不能新增
 * 2.导入判断是否同类型的设备
 */
import 'dart:async';
import 'dart:convert';
import 'dart:ffi';
import 'dart:io';

import 'package:app_settings/app_settings.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:kong/unit/confirm.dart';
import 'package:kong/views/page/File/nfcConfigLocalListModel.dart';
import 'package:kong/views/public/function/index.dart';
import 'package:kong/views/public/loading.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:wifi_iot/wifi_iot.dart';

import '../connect/com/resultConfirm.dart';

// var NFC_APConfig; //NFC配置对象
var Product_ModelBase;
var mainModelv;
bool isMockConfig = false;
List<Map<String, dynamic>> Product_Model = []; //可选模块对象
String deviceToken = "";
String mainMode = 'MKG616-P1-FW11E';

/// @description
/// _dio: https请求对接
/// deviceToken: 设备登录token
/// allFlowList: 云端应用列表 (index加载维护生成)
Dio _dio = Dio();
List<Map<String, dynamic>> allFlowList = [
  // {
  //   'id': 0,
  //   'name': "ddsflow_20230424135150.json",
  //   'json_str': '',
  //   'text': "ddsflow_20230424135150.json",
  //   'label': 'ddsflow_20230424135150.json',
  //   'value': 0
  // }
];

/**读取文件 */
_readFile(FileName) async {
  print('读取APP内存文件：${FileName}');
  var documentsDirectory = await getApplicationDocumentsDirectory();
  String path =
      '${documentsDirectory.path}${Platform.pathSeparator}NFCCONFIGDDSBase${Platform.pathSeparator}${FileName}';
  ;
  var send;
  var file = File(path);
  if (file.existsSync()) {
    String Code = '';
    List lines = await file.readAsLines();
    lines.forEach((element) {
      Code = Code + element;
    });
    try {
      send = Code;
    } catch (e) {
      print('读取APP内存文件：${FileName} 失败${e}');
    }
    return send;
  } else {
    return null;
  }
}

initAllFlowList(context) async {
  allFlowList = [];
  final prefs = await SharedPreferences.getInstance();
  String? projectListString = prefs.getString('adminProjectList');
  if (projectListString == null) {
    await loadTheBaseMsg(context);
  }
  projectListString = prefs.getString('adminProjectList');
  if (projectListString != null) {
    for (var projectItem in json.decode(projectListString)) {
      if (projectItem != null &&
          projectItem['filename'].indexOf('Product_Model') == -1 &&
          projectItem['filename'].indexOf('.json') != -1) {
        var ddsflow = await _readFile("${projectItem['filename']}");
        allFlowList.add(
          {
            'id': projectItem['id'],
            'name': projectItem['filename'],
            'json_str': json.decode(ddsflow),
            'text': projectItem['filename'],
            'label': projectItem['filename'], //ddsflow_20230424135150
            'value': projectItem['id']
          },
        );
      }
    }
    print('allFlowList:${allFlowList}');
  } else {}
}

Future<String> _evalJS(javascriptRuntime) async {
  String jsResult = await rootBundle.loadString("assets/js/unit.js");
  javascriptRuntime.evaluate("$jsResult");
  return jsResult;
}

Future<bool> toConnectWifi(wifiConfig, context) async {
  try {
    await WiFiForIoTPlugin.forceWifiUsage(true);
    bool connect = await WiFiForIoTPlugin.connect(wifiConfig['ap']['ssid'],
        password: wifiConfig['ap']['password'], joinOnce: true);
    return connect;
  } catch (e) {
    print(e);
    return false;
  }
}

Timer? _debounceTimer;
int _debounceDelay = 3000; // 3 seconds
bool _isRequesting = false;
int loginTime = 0;
String hostUrl = '';
loginDevice() async {
  _dio.options.baseUrl = hostUrl;
  deviceToken = '';
  try {
    Response back = await _dio.post('/auth/token',
        data: {"username": "admin", "password": "123AB@ab"});

    var _data = json.decode(back.data);
    if (_data['access_token'] != null) {
      deviceToken = _data['access_token'];
    }
    return deviceToken;
  } catch (e) {
    return deviceToken;
  }
}

void fetchData() {
  if (_isRequesting) {
    return;
  }
  _isRequesting = true;
  // TODO: Add your code here to make the request
  _debounceTimer = Timer(Duration(milliseconds: _debounceDelay), () {
    loginTime++;
    loginDevice();
    _isRequesting = false;
  });
}

// 初始化配置HTTPS
void initHttps(baseUrl) {
  hostUrl = baseUrl;
  _dio.options.connectTimeout = const Duration(seconds: 5);
  _dio.options.sendTimeout = const Duration(seconds: 10);
  _dio.options.receiveTimeout = const Duration(seconds: 10);
  _dio.options.baseUrl = baseUrl;
  _dio.options.headers = {
    'Accept': 'application/json, text/plain, */*',
    'Content-Type': 'application/json; charset=UTF-8',
  };
  //忽略Https校验
  (_dio.httpClientAdapter as DefaultHttpClientAdapter).onHttpClientCreate =
      (HttpClient client) {
    client.badCertificateCallback =
        (X509Certificate cert, String host, int port) {
      return true;
    };
  };

  _dio.interceptors
      .add(InterceptorsWrapper(onRequest: (options, handler) async {
    /**添加token */
    if (deviceToken != '') {
      options.headers['Authorization'] = "Bearer $deviceToken";
    }
    return handler.next(options);
  }, onResponse: (response, handler) {
    SmartDialog.dismiss();
    loginTime = 0;
    if (response.toString().indexOf('Not Authenticated') != -1) {
    } else {
      handler.next(response);
    }
  }, onError: (DioError e, handler) {
    SmartDialog.dismiss();
    if (loginTime < 10) {
      fetchData();
    }
    return handler.next(e);
  }));
}

// 登录设备
Future<bool> toLoginDDS(context) async {
  print('2.登录设备');
  bool islogin = false;
  SmartDialog.showLoading(msg: tr("loginDDS"));
  try {
    Response back = await _dio.post('/auth/token',
        data: {"username": "admin", "password": "123AB@ab"});

    var _data = json.decode(back.data);
    if (_data['access_token'] != null) {
      deviceToken = _data['access_token'];
    }
    islogin = true;
    SmartDialog.dismiss();
  } catch (e) {
    SmartDialog.showToast(tr('logindeviceerror'));
    if (deviceToken == "") {
      SmartDialog.dismiss();
      bool? back = await ResultConfirm.show<bool>(context, false,
          tip_Title: tr("loginDDSError"),
          tip_Description: tr("loginDDSErrorTip"),
          tapClose: false);
      if (back != null) {
        AppSettings.openWIFISettings();
      }
    }
  }
  return islogin;
}

/**
 * 获取设备类型生成对应的主模块
 */
getAbout() async {
  try {
    Response back = await _dio.get('/about');
    mainMode = jsonDecode(back.data)['Model'];
  } catch (e) {
    print('getAbout mainModelv error: $e');
  }
}

// 获取设备内文件
toGetDeviceConfig() async {
  print('3.获取设备内文件');
  try {
    SmartDialog.showLoading(msg: tr("loadingDDSConfig"));
    var back;
    if (!isMockConfig) {
      try {
        var backDio = await _dio.get('/user/file');
        back = backDio.data;
        back ??= json.encode({
          "productAddList":
              mainModelv != null ? [json.decode(json.encode(mainModelv))] : [],
          "devices": [], "ispostBin": false, //是否部署过
          "iscomply": false
        });
      } catch (e) {
        back = json.encode({
          "productAddList":
              mainModelv != null ? [json.decode(json.encode(mainModelv))] : [],
          "devices": [], "ispostBin": false, //是否部署过
          "iscomply": false
        });
      }
    } else {
      back = json.encode({
        "productAddList":
            mainModelv != null ? [json.decode(json.encode(mainModelv))] : [],
        "devices": [], "ispostBin": false, //是否部署过
        "iscomply": false
      });
    }
    SmartDialog.dismiss();
    print(back);
    return back;
  } catch (e) {
    SmartDialog.dismiss();
    return json.encode({
      "productAddList":
          mainModelv != null ? [json.decode(json.encode(mainModelv))] : [],
      "devices": [], "ispostBin": false, //是否部署过
      "iscomply": false
    });
  }
}

//缓存设备配置到DDS中
toPostDDSConfig(List<int> bin_u8_arr, context) async {
  try {
    SmartDialog.showLoading(msg: tr("saveingDDSConfig"));
    if (!isMockConfig) {
      var back = await _dio.post('/user/file',
          data: Stream.fromIterable(bin_u8_arr.map((e) => [e])),
          options: Options(headers: {
            Headers.contentLengthHeader: bin_u8_arr.length,
            "Accept": "application/json",
            "Content-Type": "application/octet-stream",
            'Authorization': "Bearer $deviceToken"
          }));
      SmartDialog.dismiss();
      bool isPass = json.decode(back.data)['status'] == 'OK';
      if (isPass) {
        // await AwesomeDialog(
        //   context: context,
        //   animType: AnimType.SCALE,
        //   dialogType: DialogType.SUCCES,
        //   dismissOnTouchOutside: false,
        //   body: const Padding(
        //     padding: EdgeInsets.all(15),
        //     child: Center(
        //       child: Text('缓存配置成功'),
        //     ),
        //   ),
        //   title: '',
        //   desc: '',
        //   btnOkOnPress: () => {},
        // ).show();
      }
      return json.decode(back.data)['status'] == 'ok';
    } else {
      await Future.delayed(const Duration(seconds: 2));
      SmartDialog.dismiss();
      return true;
    }
  } catch (e) {
    SmartDialog.dismiss();
    await divTipConfirmDialog(context, confirmDescription: tr('saveconfigerror',namedArgs: {
      "val":"$e"
    }));

    return false;
  }
}

//下发流程数组
toPostBin(List<int> bin_u8_arr) async {
  try {
    SmartDialog.showLoading(msg: tr("sendingDDSConfig"));
    var back;
    if (!isMockConfig) {
      back = await _dio.post('/flows/bin',
          data: Stream.fromIterable(bin_u8_arr.map((e) => [e])),
          options: Options(headers: {
            Headers.contentLengthHeader: bin_u8_arr.length,
            "Accept": "application/json",
            "Content-Type": "application/octet-stream",
            'Authorization': "Bearer $deviceToken"
          }));
    } else {
      await Future.delayed(const Duration(seconds: 2));
      back = true;
    }
    SmartDialog.dismiss();
    return back;
  } catch (e) {
    SmartDialog.dismiss();
    print('toPostBin error ${e}');
    return null;
  }
}

todebug() async {
  var back;
  if (!isMockConfig) {
    back = await _dio.get('/debug',
        options: Options(headers: {
          "Accept": "application/json",
          "Content-Type": "application/octet-stream"
        }));
  }
  return back;
}

toSetDebug(queryParameters, context) async {
  var back;
  if (!isMockConfig) {
    try {
      queryParameters['devid'] = int.parse(queryParameters['devid'].toString());
      queryParameters['outofs'] =
          int.parse(queryParameters['outofs'].toString());
      queryParameters['value'] =
          double.parse(queryParameters['value'].toString());
      SmartDialog.showLoading(msg: tr("debugDDSConfig"));
      back = await _dio.post('/debug',
          data: queryParameters,
          options: Options(headers: {
            "Accept": "application/json",
            // "Content-Type": "application/octet-stream",
            'Authorization': "Bearer $deviceToken"
          }));
      var status = json.decode(back.data);
      if (status['status'] == 'OK') {
        divTipConfirmDialog(context, confirmDescription: tr('sendconsuccess'));
        //  queryParameters['outofs'] = 0;
        //   _dio.post('/debug',
        //     data: queryParameters,
        //     options: Options(headers: {
        //       "Accept": "application/json",
        //       'Authorization': "Bearer $deviceToken"
        //   }));
      } else {
        divTipConfirmDialog(context, confirmDescription: tr('sendconerror',namedArgs: {
          "val":""
        }));
      }
      SmartDialog.dismiss();
    } catch (e) {
      divTipConfirmDialog(context, confirmDescription: tr('sendconerror',namedArgs: {
          "val":':$e'
        }));
      // AwesomeDialog(
      //   context: context,
      //   animType: AnimType.SCALE,
      //   dialogType: DialogType.NO_HEADER,
      //   btnOkColor: Theme.of(context).toggleableActiveColor,
      //   btnOkText: '确认',
      //   buttonsBorderRadius: const BorderRadius.all(
      //     Radius.circular(8),
      //   ),
      //   dismissOnTouchOutside: false,
      //   body: const Padding(
      //     padding: EdgeInsets.fromLTRB(15, 15, 15, 0),
      //     child: Center(
      //       child: Text('下发指令失败'),
      //     ),
      //   ),
      //   title: '',
      //   desc: '',
      //   btnOkOnPress: () => {},
      // ).show();
    }
  } else {
    // divTipConfirmDialog(context,confirmDescription:'下发指令成功');
  }
  return back;
}

/**根据文件名创建文件 */
createFile(fileName, data, {type = ''}) async {
  print('/**根据文件名创建文件 ${fileName}*/');
  _createDir(type: type);
  if (isMockConfig) {
    fileName = fileName + tr("configfile");
  }
  try {
    Directory documentsDirectory = await getApplicationDocumentsDirectory();

    String filepath =
        '${documentsDirectory.path}${Platform.pathSeparator}NFCCONFIG$type';
    print(filepath);
    Stream fileList = Directory(filepath).list();
    var list = [];
    await for (FileSystemEntity fileSystemEntity in fileList) {
      String fileName =
          fileSystemEntity.path.split('/').last.replaceAll('.json', '');
      if (fileName == fileName) {
        fileName = fileName + DateTime.now().millisecondsSinceEpoch.toString();
      }
    }

    String path =
        '${documentsDirectory.path}${Platform.pathSeparator}NFCCONFIG$type${Platform.pathSeparator}${fileName}.json';
    var file = await File(path).create(recursive: true);
    writeFile(fileName, data, type: type);
  } catch (e) {
    print(e);
  }
}

/**遍历文件夹，获取文件列表 */
void dirList() async {
  Directory documentsDirectory = await getApplicationDocumentsDirectory();
  String path = '${documentsDirectory.path}${Platform.pathSeparator}NFCCONFIG';
  Stream fileList = Directory(path).list();
  var list = [];
  await for (FileSystemEntity fileSystemEntity in fileList) {
    String fileName = fileSystemEntity.path.split('/').last;
    list.add({'fileName': fileName, 'path': fileSystemEntity.path});
  }

  var headerBack = {
    'Accept': 'application/json, text/plain, */*',
    'Content-Type': 'multipart/form-data',
    'User-Aagent': "4.1.0;android;6.0.1;default;A001",
    "HZUID": "2",
    "Access-Control-Allow-Origin": "*",
    "Access-Control-Allow-Headers": true
  };
  Dio filedio = new Dio();
  filedio.options
    ..baseUrl = 'http://192.168.100.150:3000/'
    ..sendTimeout = const Duration(seconds: 60)
    ..receiveTimeout = const Duration(seconds: 60)
    ..validateStatus = (int? status) {
      return status != null && status > 0;
    }
    ..headers = headerBack;

  for (var element in list) {
    Map<String, dynamic> map = Map();
    map["file"] = await MultipartFile.fromFile(element['path'],
        filename: element['fileName']);

    ///通过FormData
    FormData formData = FormData.fromMap(map);

    ///发送post
    Response response = await filedio.post(
      "/file/upload",
      data: formData,
      onSendProgress: (int progress, int total) {},
    );

    ///服务器响应结果
    var data = response.data;
  }
}

_createDir({type = ''}) async {
  Directory documentsDirectory = await getApplicationDocumentsDirectory();
  String path =
      '${documentsDirectory.path}${Platform.pathSeparator}NFCCONFIG$type';
  var dir = Directory(path);
  var exist = dir.existsSync();
  if (exist) {
    print('${path}      当前文件夹已经存在');
  } else {
    var result = await dir.create();
    print(result);
  }
}

/**写入文件 */
writeFile(FileName, nfcMock, {type = ''}) async {
  try {
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    String path =
        '${documentsDirectory.path}${Platform.pathSeparator}NFCCONFIG$type${Platform.pathSeparator}${FileName}.json';
    var file = File(path);
    String sendFileData =
        nfcMock.runtimeType == String ? nfcMock : json.encode((nfcMock));
    if (file.existsSync()) {
      file.writeAsString(sendFileData); //写入字符串
    }
    SmartDialog.showToast(tr("fileCreateSuccess"));
  } catch (e) {
    print(e);
  }
}

const inputNeeedExpansion = ['2', '3', '4', '10'];
const outputNeeedExpansion = ['2', '3', '4', '5'];
int postErrorTime = 0;
postConfigBin(context, configBase, WebViewController controller, doNext) async {
  SmartDialog.showLoading(msg: tr("createrBinEx"));
  try {
    //生成bin_ex数组
    List<dynamic> sendDevice = [];
    for (var sendDeviceItem in configBase['devices']) {
      List<String> nodeNameList = [];
      for (var element in sendDeviceItem['json_str']) {
        if (element["fields"] != null) {
          for (var fields in element["fields"]) {
            nodeNameList.add("${element["name"]}.${fields["name"]}");
          }
        }
      }

      List config = List.from(sendDeviceItem['config']);
      /** 处理 当存在 hwInputMode 时，去掉  hwChannelIndex  hwInputConvertHightLimit */
      print(nodeNameList);

      // 按 nodeName 分组
      Map<String, List<Map<String, dynamic>>> groupedData = {};
      for (var item in config) {
        String nodeName = item['nodeName'];
        if (!groupedData.containsKey(nodeName)) {
          groupedData[nodeName] = [];
        }
        groupedData[nodeName]!.add(item);
      }

      // 处理分组数据
      List<Map<String, dynamic>> processedData = [];
      for (var entry in groupedData.entries) {
        List<Map<String, dynamic>> items = entry.value;

        // 检查是否存在 property 为 hwInputMode 的项
        bool hasHwInputMode =
            items.any((item) => item['property'] == 'hwInputMode');

        bool hasHwhwOutputMode =
            items.any((item) => item['property'] == 'hwOutputMode');
        // 如果存在 hwInputMode，则过滤掉 hwInputConvert 和 hwInputConvertHightLimit
        if (hasHwInputMode) {
          print("${items[0]["nodeName"]}.hwInputConvert ---------- ${nodeNameList.contains("${items[0]["nodeName"]}.hwInputConvert")}" );
          if (nodeNameList.contains("${items[0]["nodeName"]}.hwInputConvert")) {
            int hwInputModeSet = 0;
            bool settingInputConvert = false;
            for (var item in items) {
              if (item['property'] == 'hwInputConvert') {
                settingInputConvert = true;
              }
              if (item['property'] == 'hwInputMode') {
                hwInputModeSet = item['value'];
              }
            }
            if (!settingInputConvert) {
              items.add({
                "nodeName": items[0]["nodeName"],
                "property": "hwInputConvert",
                "value": inputNeeedExpansion.contains(hwInputModeSet.toString())
                    ? 1
                    : 0,
              });
            }
          } else {
              items = items
              .where((item) => 
                  item['property'] != 'hwInputConvert')
              .toList();
          }
        }

        if (hasHwhwOutputMode) {
          if (nodeNameList
              .contains("${items[0]["nodeName"]}.hwOutputConvert")) {
            int hwOutModeSet = 0;
            bool settingOutConvert = false;
            for (var item in items) {
              if (item['property'] == 'hwOutputConvert') {
                settingOutConvert = true;
              }
              if (item['property'] == 'hwOutputMode') {
                hwOutModeSet = item['value'];
              }
            }
            if (!settingOutConvert) {
              items.add({
                "nodeName": items[0]["nodeName"],
                "property": "hwOutputConvert",
                "value": outputNeeedExpansion.contains(hwOutModeSet.toString())
                    ? 1
                    : 0,
              });
            }
          }else {
              items = items
              .where((item) =>
                  item['property'] != 'hwOutputConvert')
              .toList();
          }
        }


        // 将处理后的项添加到最终结果中
  items = items
              .where((item) => nodeNameList.contains("${item["nodeName"]}.${item['property']}"))
              .toList();
        // 将处理后的项添加到最终结果中
        processedData.addAll(items);
      }
      // 保存补全后的配置
      sendDeviceItem['config'] = processedData;
      sendDevice.add({
        'name': sendDeviceItem['name'],
        'dev_name': sendDeviceItem['name'],
        "description": sendDeviceItem['description'],
        "dev_idx": sendDeviceItem['dev_idx'],
        // "app_idx": sendDeviceItem['app_idx'],
        "app_idx": "${sendDevice.length}",
        "config": processedData
            .where((item) => item['value'] != -1 && item['value'] != null)
            .toList(),
        "json_str": sendDeviceItem['json_str'],
      });
    }
    String objectString = json.encode(sendDevice);

    // createFile(
    //     "sendDevice_${DateTime.now().hour}${DateTime.now().minute}${DateTime.now().second}",
    //     json.encode(sendDevice));
    final expression = "getbin_ex(${objectString})";
    var message;
    if (Platform.isAndroid) {
      message = await controller
          .runJavaScriptReturningResult('getbin_ex(${objectString})') as String;
      var backCheck = json.decode(message);
      if (!backCheck['scuccess']) {
        SmartDialog.dismiss();
        divTipConfirmDialog(context,
            confirmDescription: '${tr("binerror")}:${backCheck['msg']}');
        // AwesomeDialog(
        //   context: context,
        //   animType: AnimType.SCALE,
        //   dialogType: DialogType.NO_HEADER,
        //   btnOkColor: Theme.of(context).toggleableActiveColor,
        //   btnOkText: '确认',
        //   buttonsBorderRadius: const BorderRadius.all(
        //     Radius.circular(8),
        //   ),
        //   dismissOnTouchOutside: false,
        //   body: Padding(
        //     padding: const EdgeInsets.fromLTRB(15, 15, 15, 0),
        //     child: Center(
        //       child: Text('生成数据包失败:${backCheck['msg']}'),
        //     ),
        //   ),
        //   title: '',
        //   desc: '',
        //   btnOkOnPress: () => {},
        // ).show();
        return false;
      }
    } else {
      String iosBack;
      iosBack = await controller.runJavaScriptReturningResult(
          'getbin_exIOS(${objectString})') as String;
      try {
        var backCheck = json.decode(iosBack);
        message = json.encode({'scuccess': true, 'bin_ex': iosBack});
      } catch (e) {
        message = json.encode({'scuccess': false, 'bin_ex': ''});
        SmartDialog.dismiss();
        divTipConfirmDialog(context, confirmDescription: tr('binerror'));
        // AwesomeDialog(
        //   context: context,
        //   animType: AnimType.SCALE,
        //   dialogType: DialogType.NO_HEADER,
        //   btnOkColor: Theme.of(context).toggleableActiveColor,
        //   btnOkText: '确认',
        //   buttonsBorderRadius: const BorderRadius.all(
        //     Radius.circular(8),
        //   ),
        //   dismissOnTouchOutside: false,
        //   body: const Padding(
        //     padding: EdgeInsets.fromLTRB(15, 15, 15, 0),
        //     child: Center(
        //       child: Text('生成数据包失败'),
        //     ),
        //   ),
        //   title: '',
        //   desc: '',
        //   btnOkOnPress: () => {},
        // ).show();
        return false;
      }
    }
    if (message.runtimeType == String) {
      var back = json.decode(message);
      if (back['scuccess']) {
        List<int> bin_ex = [];
        var bin_exObject = json.decode(back['bin_ex']);
        print("bin_exObject: $bin_exObject");
        bin_exObject.forEach((key, value) => {bin_ex.add(value)});
        //保存配置的时候要将json_str解读成对象
        String ddsConfig = configBase.toString();
        Uint8List bytes = Uint8List.fromList(ddsConfig.codeUnits);
        //下发bin数组
        var backPost = await toPostBin(bin_ex);
        // bool isPass = json.decode(backPost.data)['status'] == 'OK';
        // if (isPass) {
        //   AwesomeDialog(
        //     context: context,
        //     animType: AnimType.SCALE,
        //     dialogType: DialogType.SUCCES,
        //     dismissOnTouchOutside: false,
        //     body:  const Padding(
        //       padding: EdgeInsets.all(15),
        //       child: Center(
        //         child: Text('下发Bin配置成功'),
        //       ),
        //     ),
        //     title: '',
        //     desc: '',
        //     btnOkOnPress: () => {},
        //   ).show();
        // }
        if (backPost != null) {
          await divTipConfirmDialog(context, confirmDescription: tr('sendbinsuccess'));
          postErrorTime = 0;
          // createFile("BIN_${DateTime.now().millisecondsSinceEpoch}",
          //     json.encode(bin_exObject));
          doNext();
        } else {
          print('下发bin数组 失败: ${postErrorTime}');
          await Future.delayed(const Duration(seconds: 1));
          postErrorTime = postErrorTime + 1;
          if (postErrorTime < 5) {
            postConfigBin(context, configBase, controller, doNext);
          } else {
            postErrorTime = 0;
            await divTipConfirmDialog(context,
                confirmDescription: tr('sendbinerror'));
          }
        }
      } else {
        SmartDialog.showToast(back);
      }
      SmartDialog.dismiss();
    }
  } catch (e) {
    SmartDialog.dismiss();
    divTipConfirmDialog(context, confirmDescription: '${tr("sendbinerror1")} ($e)');
    // AwesomeDialog(
    //   context: context,
    //   animType: AnimType.SCALE,
    //   dialogType: DialogType.ERROR,
    //   dismissOnTouchOutside: false,
    //   body: Padding(
    //     padding: const EdgeInsets.all(15),
    //     child: Center(
    //       child: Text('下发Bin数据失败，请重新尝试。($e)'),
    //     ),
    //   ),
    //   title: '',
    //   desc: '',
    //   btnOkOnPress: () => {},
    // ).show();
  }
}

postConfigToTheDevice(context, configBase) async {
  String ddsConfig = json.encode(configBase);
  List<int> bytes = utf8.encode(ddsConfig);
  var backSave = await toPostDDSConfig(bytes, context);
  if (backSave) {
    bool isback = await divConfirmDialog(context,
        confirmTitle: "", confirmDescription: tr("createLocalConfigTip"));
    if (isback) {
      var text = await SendCommentPage.show2<String>(context);
      String fileName = text!;
      createFile(fileName, ddsConfig);
    }
  } else {
    // bool isLogin = await toLoginDDS(context);
    // if (isLogin) {
    //   var backSave = await toPostDDSConfig(bytes);
    //   if (backSave != null) {
    //     SmartDialog.showToast(tr("saveDDSSuccess"));
    //   }
    // }
  }
}

//结束配置  -》先下发bin数组 -》等待10秒下发配置文件
int _timerColock = 0;
_toFinish(context, configBase, iscomply, doNext) async {
  showTheLoadingTip(tip: tr("reStarDDS"));
  await Future.delayed(const Duration(seconds: 1));
  AwesomeDialog predia = AwesomeDialog(
    context: context,
    animType: AnimType.SCALE,
    dialogType: DialogType.NO_HEADER,
    btnOkColor: Theme.of(context).toggleableActiveColor,
    btnOkText: tr('exportConfig'),
    buttonsBorderRadius: const BorderRadius.all(
      Radius.circular(8),
    ),
    dismissOnTouchOutside: false,
    body: Padding(
      padding: const EdgeInsets.fromLTRB(15, 15, 15, 0),
      child: Center(
        child: loadingPresent(),
      ),
    ),
    title: tr('serverestart'),
    desc: '',
  );
  loadingPresent.changePresent(0);
  predia.show();
  _timerColock = 0;
  Timer timer = Timer.periodic(const Duration(microseconds: 1), (timer) {
    _timerColock++;
    loadingPresent.changePresent(((_timerColock / 10) * 100).round());
    if (_timerColock > 9) {
      if (timer != null && timer!.isActive) {
        timer.cancel();
      }
      predia.dismiss();
      SmartDialog.dismiss();
      configBase['iscomply'] = iscomply;
      doNext();
      SmartDialog.showToast(tr("saveDDSSuccess"));
    }
  });
}

finishConfig(
    context, configBase, WebViewController controller, doNext, iscomply) async {
  await postConfigToTheDevice(context, configBase);
  postConfigBin(context, configBase, controller, () {
    _toFinish(context, configBase, iscomply, doNext);
  });
}

setDeviceTime() async {
  DateTime now = DateTime.now();
  String formattedDate = "${now.year.toString().padLeft(4, '0')}-"
      "${now.month.toString().padLeft(2, '0')}-"
      "${now.day.toString().padLeft(2, '0')}";
  String formattedDateTime = "${now.hour.toString().padLeft(2, '0')}:"
      "${now.minute.toString().padLeft(2, '0')}:"
      "${now.second.toString().padLeft(2, '0')}";
  try {
    Response back = await _dio.post('/datetime',
        data: {"date": formattedDate, "time": formattedDateTime});
    SmartDialog.showToast(tr("setDDSTimeSuccess"));
  } catch (e) {
    SmartDialog.showToast(tr("setDDSTimeError"));
  }
}
