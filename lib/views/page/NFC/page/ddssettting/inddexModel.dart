/*
 * @Author: FishHaveMine 751174479@qq.com
 * @Date: 2023-04-26 11:09:27
 * @LastEditors: FishHaveMine 751174479@qq.com
 * @LastEditTime: 2023-10-27 11:17:02
 * @FilePath: /kong_matser/lib/views/page/NFC/page/ddssettting/inddexModel.dart
 * @Description: 这是默认设置,请设置`customMade`, 打开koroFileHeader查看配置 进行设置: https://github.com/OBKoro1/koro1FileHeader/wiki/%E9%85%8D%E7%BD%AE
 */
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:app_settings/app_settings.dart';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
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
   print(projectListString);
  if(projectListString == null) {
 await loadTheBaseMsg(context);
  }
  projectListString = prefs.getString('adminProjectList');
  if (projectListString != null) {
    for (var projectItem in json.decode(projectListString)) {
      if (projectItem != null &&
          projectItem['filename'].indexOf('ddsflow_') != -1 &&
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
  } else {
   
  }
}

Future<String> _evalJS(javascriptRuntime) async {
  String jsResult = await rootBundle.loadString("assets/js/unit.js");
  javascriptRuntime.evaluate(jsResult + "");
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

// 初始化配置HTTPS
void initHttps(context, baseUrl) {
  print('1.初始化配置HTTPS:${baseUrl}');
  _dio.options.sendTimeout = Duration(seconds: 30);
  _dio.options.receiveTimeout = Duration(seconds: 30);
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
      options.headers['Authorization'] = "Bearer " + deviceToken;
    }
    return handler.next(options);
  }, onResponse: (response, handler) {
    SmartDialog.dismiss();
    if (response.toString().indexOf('Not Authenticated') != -1) {
    } else {
      handler.next(response);
    }
  }, onError: (DioError e, handler) {
    SmartDialog.dismiss();
    print(e);
    return handler.next(e);
  }));
}

// 登录设备
int loginTime = 0;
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
    SmartDialog.showToast('登录设备失败，请重新尝试。');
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

// 获取设备内文件
toGetDeviceConfig() async {
  print('3.获取设备内文件');
  try {
    SmartDialog.showLoading(msg: tr("loadingDDSConfig"));
    var back;
    if (!isMockConfig) {
      back = await _dio.get('/user/file');
      if (back == null) {
        back = json.encode({
          "productAddList":
              mainModelv != null ? [json.decode(json.encode(mainModelv))] : [],
          "devices": [],
          "iscomply": false
        });
      }
    } else {
      back = json.encode({
        "productAddList":
            mainModelv != null ? [json.decode(json.encode(mainModelv))] : [],
        "devices": [],
        "iscomply": false
      });
    }
    if (kDebugMode) {
      print(back);
    }
    SmartDialog.dismiss();
    return back;
  } catch (e) {
    SmartDialog.dismiss();
    return json.encode({
      "productAddList":
          mainModelv != null ? [json.decode(json.encode(mainModelv))] : [],
      "devices": [],
      "iscomply": false
    });
  }
}

//缓存设备配置到DDS中
toPostDDSConfig(List<int> bin_u8_arr) async {
  try {
    SmartDialog.showLoading(msg: tr("saveingDDSConfig"));
    if (!isMockConfig) {
      var back = await _dio.post('/user/file',
          data: Stream.fromIterable(bin_u8_arr.map((e) => [e])),
          options: Options(headers: {
            Headers.contentLengthHeader: bin_u8_arr.length,
            "Accept": "application/json",
            "Content-Type": "application/octet-stream",
            'Authorization': "Bearer " + deviceToken
          }));
      SmartDialog.dismiss();
      return back;
    } else {
      await Future.delayed(const Duration(seconds: 2));
      SmartDialog.dismiss();
      return true;
    }
  } catch (e) {
    SmartDialog.dismiss();
    print("toPostDDSConfig error ${e}");
    return null;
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
            'Authorization': "Bearer " + deviceToken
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

toSetDebug(queryParameters) async {
  var back;
  if (!isMockConfig) {
    try {
      SmartDialog.showLoading(msg: tr("debugDDSConfig"));
      back = await _dio.post('/debug',
          queryParameters: queryParameters,
          options: Options(headers: {
            "Accept": "application/json",
            "Content-Type": "application/octet-stream"
          }));
      SmartDialog.dismiss();
    } catch (e) {}
  }
  return back;
}

/**根据文件名创建文件 */
createFile(fileName, data) async {
  print('/**根据文件名创建文件 ${fileName}*/');
  _createDir();
  if (isMockConfig) {
    fileName = fileName + "(模拟配置)";
  }
  try {
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    String path = documentsDirectory.path +
        '${Platform.pathSeparator}NFCCONFIG${Platform.pathSeparator}${fileName}.json';
    var file = await File(path).create(recursive: true);
    writeFile(fileName, data);
  } catch (e) {
    print(e);
  }
}

/**遍历文件夹，获取文件列表 */
void dirList() async {
  Directory documentsDirectory = await getApplicationDocumentsDirectory();
  String path = documentsDirectory.path + '${Platform.pathSeparator}NFCCONFIG';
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
    ..sendTimeout = Duration(seconds: 60)
    ..receiveTimeout = Duration(seconds: 60)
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
      onSendProgress: (int progress, int total) {
      },
    );

    ///服务器响应结果
    var data = response.data;
  }
}

_createDir() async {
  Directory documentsDirectory = await getApplicationDocumentsDirectory();
  String path = documentsDirectory.path + '${Platform.pathSeparator}NFCCONFIG';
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
writeFile(FileName, nfcMock) async {
  try {
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    String path = documentsDirectory.path +
        '${Platform.pathSeparator}NFCCONFIG${Platform.pathSeparator}${FileName}.json';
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

int postErrorTime = 0;
postConfigBin(context, configBase, WebViewController controller, doNext) async {
  SmartDialog.showLoading(msg: tr("createrBinEx"));
  try {
    //生成bin_ex数组
    List<dynamic> sendDevice = [];
    configBase['devices'].forEach((sendDeviceItem) => {
          sendDevice.add({
            'name': sendDeviceItem['name'],
            'dev_name': sendDeviceItem['name'],
            "description": sendDeviceItem['description'],
            "dev_idx": sendDeviceItem['dev_idx'],
            "app_idx": sendDeviceItem['app_idx'],
            "config": sendDeviceItem['config'],
            "json_str": sendDeviceItem['json_str'],
          })
        });
    String objectString = json.encode(sendDevice);
    final expression = "getbin_ex(${objectString})";
    var message;
    if(Platform.isAndroid) {
       message = await controller
        .runJavaScriptReturningResult('getbin_ex(${objectString})') as String;
    } else {
      String iosBack;
      iosBack = await controller
        .runJavaScriptReturningResult('getbin_exIOS(${objectString})') as String;
      try {
        var backCheck = json.decode(iosBack);
        message = json.encode({
          'scuccess':true,
          'bin_ex' : iosBack
        });
      } catch (e) {
        message = json.encode({
          'scuccess':false,
          'bin_ex' : ''
        });
      }
    }
    if (message.runtimeType == String) {
      var back = json.decode(message);
      if (back['scuccess']) {
        List<int> bin_ex = [];
        var bin_exObject = json.decode(back['bin_ex']);
        bin_exObject.forEach((key, value) => {bin_ex.add(value)});
        //保存配置的时候要将json_str解读成对象
        String ddsConfig = configBase.toString();
        Uint8List bytes = Uint8List.fromList(ddsConfig.codeUnits);
        //下发bin数组
        var backPost = await toPostBin(bin_ex);
        print('下发bin数组 backPost: ${backPost}');
        if (backPost != null) {
          //下发bin
          postErrorTime = 0;
          doNext();
        } else {
          postErrorTime = postErrorTime + 1;
          if (postErrorTime < 2) {
            bool isLogin = await toLoginDDS(context);
            if (isLogin) {
              postConfigBin(context, configBase, controller, doNext);
            }
          }
        }
      } else {
        SmartDialog.showToast(back);
      }
      SmartDialog.dismiss();
    }
  } catch (e) {
    print(e);
    SmartDialog.dismiss();
    SmartDialog.showToast('连接设备失败，请重新尝试。');
  }
}

postConfigToTheDevice(context, configBase) async {
  String ddsConfig = json.encode(configBase);
  List<int> bytes = utf8.encode(ddsConfig);
  var backSave = await toPostDDSConfig(bytes);
  if (backSave != null) {
    bool isback = await divConfirmDialog(context,
        confirmTitle: "", confirmDescription: tr("createLocalConfigTip"));
    if (isback) {
      var text = await SendCommentPage.show2<String>(context);
      String fileName = text!;
      createFile(fileName, ddsConfig);
    }
  } else {
    bool isLogin = await toLoginDDS(context);
    if (isLogin) {
      var backSave = await toPostDDSConfig(bytes);
      if (backSave != null) {
        SmartDialog.showToast(tr("saveDDSSuccess"));
      }
    }
  }
}

//结束配置  -》先下发bin数组 -》等待10秒下发配置文件
int _timerColock = 0;
_toFinish(context, configBase,iscomply,doNext) {
  showTheLoadingTip(tip: tr("reStarDDS"));
  _timerColock = 0;
  Timer timer = Timer.periodic(const Duration(seconds: 1), (timer) {
    _timerColock++;
    loadingPresent.changePresent(((_timerColock / 10) * 100).round());
    if (_timerColock > 9) {
      if (timer != null && timer!.isActive) {
        timer.cancel();
      }
      SmartDialog.dismiss();
      configBase['iscomply'] = iscomply;
      doNext();
      SmartDialog.showToast(tr("saveDDSSuccess"));
    }
  });
}

finishConfig(context, configBase, WebViewController controller, doNext,iscomply) async {
  await postConfigToTheDevice(context, configBase);
  postConfigBin(context, configBase, controller, () {
    _toFinish(context, configBase,iscomply,doNext);
  });
}
