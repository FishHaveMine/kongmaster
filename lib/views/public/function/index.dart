/*
 * @Author: FishHaveMine 751174479@qq.com
 * @Date: 2023-04-23 18:01:55
 * @LastEditors: FishHaveMine 751174479@qq.com
 * @LastEditTime: 2024-04-09 11:18:17
 * @FilePath: /kong_matser/lib/views/public/function/index.dart
 * @Description: 这是默认设置,请设置`customMade`, 打开koroFileHeader查看配置 进行设置: https://github.com/OBKoro1/koro1FileHeader/wiki/%E9%85%8D%E7%BD%AE
 */
import 'dart:convert';
import 'dart:io';

import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:kong/globalData.dart';
import 'package:kong/unit/confirm.dart';
import 'package:kong/views/api/Api.dart';
import 'package:kong/views/api/custom_Interceptors.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';

late Directory documentsDirectory;
String fileBase = 'NFCCONFIGDDSBase';
_createDir() async {
  String path =
      '${documentsDirectory.path}${Platform.pathSeparator}${fileBase}';
  var dir = Directory(path);
  var exist = dir.existsSync();
  if (exist) {
    print('当前文件夹已经存在');
  } else {
    var result = await dir.create();
  }
}

Future<void> deleteDirectory(String path) async {
  Directory directory = Directory(path);
  if (await directory.exists()) {
    directory.listSync().forEach((entity) {
      if (entity is File) {
        entity.deleteSync();
      } else if (entity is Directory) {
        deleteDirectory(entity.path);
        entity.deleteSync();
      }
    });
  }
}

clearLocalDir() async {
  documentsDirectory = await getApplicationDocumentsDirectory();
  String path =
      '${documentsDirectory.path}${Platform.pathSeparator}${fileBase}';
  var dir = Directory(path);
  var exist = dir.existsSync();
  if (exist) {
    print('当前文件夹已经存在');
    try {
      await deleteDirectory(path);
      print('当前文件夹已经删除');
    } catch (e) {
      print('当前文件夹删除失败 $e');
    }
  } else {}
}

/**根据文件名创建文件 */
_createFile(fileName, {addPath = ''}) async {
  try {
    // print('/**根据文件名创建文件 ${fileName}*/');
    String localFlieName = fileName;
    String path =
        '${documentsDirectory.path}${Platform.pathSeparator}${addPath != '' ? addPath : fileBase}${Platform.pathSeparator}${localFlieName}';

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
      localFlieName =
          '${localFlieName.split('.')[0]}_$SendingTime.${localFlieName.split('.')[1]}';
      path =
          '${documentsDirectory.path}${Platform.pathSeparator}${fileBase}${Platform.pathSeparator}${localFlieName}';
    } else {
      file = await File(path).create(recursive: true);
    }

    file = null;
    return localFlieName;
  } catch (e) {}
}

/**写入文件 */
_writeFile(FileName, data, {addPath = ''}) async {
  try {
    print('/**写入文件 ${FileName} ${data.runtimeType}*/');
    String path =
        '${documentsDirectory.path}${Platform.pathSeparator}${addPath != '' ? addPath : fileBase}${Platform.pathSeparator}${FileName}';
    File? file = File(path);
    String sendFileData = FileName.indexOf('.xml') != -1
        ? data + ''
        : json
            .encode((data))
            .replaceAll('\r', '')
            .replaceAll('\n', '')
            .replaceAll(' ', '');
    // print('sendFileData:${sendFileData}');
    if (file.existsSync()) {
      print('/**写入文件 ${path} 成功*/');
      file.writeAsString(sendFileData); //写入字符串
    }

    file = null;

    return '${path}';
  } catch (e) {
    print('/**写入文件 ${FileName} 失败：${e}*/');
  }
}

isExistsSync(FileName) async {
  try {
    String path =
        '${documentsDirectory.path}${Platform.pathSeparator}${fileBase}${Platform.pathSeparator}${FileName}';
    var file = File(path);
    return file.existsSync();
  } catch (e) {
    return false;
  }
}

/**
   * 判断是否连接外网，如果已连接  加载工程信息、默认流程
   */
Future<void> loadTheBaseMsg(context) async {
  try {
    // SmartDialog.showLoading(msg: "检测服务状态");
    final result = await InternetAddress.lookup(Api.KONGHOST);
    if (result.isNotEmpty && result[0].rawAddress.isNotEmpty) {
      final prefs = await SharedPreferences.getInstance();
      final String token = prefs.getString('token') ?? '';
      String? userId = await prefs.getString('userId');
      HttpUtil HttpUtildio = new HttpUtil(addHeader: null, autodismiss: false);
      if (token != '') {
        // print('token : ${token}');
        /**
           * 1.加载用户工程信息
           */
        // await getAppVersion(context);

        final projec_response = await HttpUtildio.get(Api.PROJECTLIST,
            parameters: {'size': 50, 'current': 1});
        /**
               * 请求失败，用户未登录，清空缓存的登录信息
               */
        if (!projec_response.data['success']) {
          await prefs.remove('token');
          await prefs.remove('otaToken');
          await prefs.remove('userId');
        } else {
          /**
             * 请求成功，缓存用户工程信息
             */
          await prefs.setString(
              'projectList', json.encode(projec_response.data['data']));
        }

        /**
           * 2.加载官方默认流程
           */
        final response = await HttpUtildio.get(Api.FILELIST);
        // print('加载官方默认流程:$response');
        if (response.data['success']) {
          var dataList = response.data['data'] != null
              ? response.data['data']
                  .where((f) => f.toString() != 'Null')
                  .toList()
              : [];
          if (dataList.length == 0) {
            SmartDialog.showToast("官方配置加载异常，请稍后尝试");
            return;
          }
          await clearLocalDir();
          // documentsDirectory = await getApplicationDocumentsDirectory();
          await _createDir();
          await prefs.setString('adminProjectList', json.encode(dataList));
          SmartDialog.showLoading(msg: "加载最新配置信息中");
          for (var flieIndex in response.data['data']) {
            if (flieIndex['filename'].indexOf('.xml') == -1) {
              // SmartDialog.showLoading(msg: "开始加载${flieIndex['filename']}");
              final responseBack = await HttpUtildio.get(Api.FILEDOWN,
                  parameters: {'id': flieIndex['id']});
              if (responseBack
                      .toString()
                      .contains('"data":null,"success":false') ||
                  responseBack.toString().contains('"error":"invalid_token"')) {
                SmartDialog.dismiss();
                SmartDialog.showToast("登录失效，请重新登陆");
                await prefs.remove('token');
                await prefs.remove('otaToken');
                break;
              } else {
                // print('responseBack ${responseBack.runtimeType}:$responseBack');
                 print('/**开始解析 ${flieIndex['filename']}*/');
                String loaclfileName = await _createFile(flieIndex['filename']);
                await _writeFile(flieIndex['filename'], responseBack.data);
              }
            } else {
              String path =
                  '${documentsDirectory.path}${Platform.pathSeparator}${fileBase}${Platform.pathSeparator}${flieIndex['filename']}';
              final response = await HttpUtildio.download(
                  '${Api.FILEDOWN}?id=${flieIndex['id']}', path);
              print(response);
            }
          }
          SmartDialog.dismiss();
        } else {
          SmartDialog.dismiss();
          divTipConfirmDialog(context,confirmDescription:'加载官方默认流程失败');
        }
      }
    }
  } on SocketException catch (_) {
    SmartDialog.dismiss();
    divTipConfirmDialog(context,confirmDescription:'加载官方默认流程失败');
  }
}

class loadingTip extends StatelessWidget {
  loadingTip({super.key});
  static var _present = ''.obs;

  @override
  Widget build(BuildContext context) {
    return Obx(() => Container(
          child: Text(
            '' + _present.toString() + '',
            style: TextStyle(color: Colors.white),
          ).tr(),
        ));
  }

  static void changeLoadingTip(String present) {
    _present.value = present;
  }
}

Future<void> getAppVersion(context) async {
  // final prefs = await SharedPreferences.getInstance();
  // final String token = prefs.getString('token') ?? '';
  // if (Platform.isAndroid && token != '') {
  //     HttpUtil HttpUtildio = HttpUtil(addHeader: {"auth": '167'});
  //     final appStatus = await HttpUtildio.get(Api.APPSTATUS);
  //     if (appStatus.data['success']) {
  //       if (appStatus.data['data']['remark'] != version) {
  //         SmartDialog.dismiss();
  //         await AwesomeDialog(
  //           context: context,
  //           animType: AnimType.SCALE,
  //           dialogType: DialogType.INFO,
  //           dismissOnTouchOutside: false,
  //           body: const Padding(
  //             padding: EdgeInsets.all(15),
  //             child: Center(
  //               child: Text('APP有新版本发布，是否更新？'),
  //             ),
  //           ),
  //           title: '',
  //           desc: '',
  //           btnCancelText: '取消',
  //           btnCancelOnPress: () => {},
  //           btnOkText: '确认',
  //           btnOkOnPress: () => {doloadApp()},
  //         ).show();
  //       }
  //     }
  // }
}

doloadApp() async {
  try {
    String filePath =
        'https://${Api.KONGHOST}/files/kongcube2/Guide/262/Kong_Master.apk';
    if (await canLaunch(filePath)) {
      await launch(filePath);
    } else {
      print('无法打开文件：$filePath');
    }
  } catch (e) {}
}
