/*
 * @Author: FishHaveMine 751174479@qq.com
 * @Date: 2023-03-01 16:27:06
 * @LastEditors: hanlf2 751174479@qq.com
 * @LastEditTime: 2024-11-25 17:21:26
 * @FilePath: /kong_matser/lib/globalData.dart
 * @Description: 这是默认设置,请设置`customMade`, 打开koroFileHeader查看配置 进行设置: https://github.com/OBKoro1/koro1FileHeader/wiki/%E9%85%8D%E7%BD%AE
 */
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:kong/unit/confirm.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:get/get.dart' hide Response;

String version = '1.0.13';
String versionTime = '_0424';

class GlobalData with ChangeNotifier, DiagnosticableTreeMixin {
  //是否已经登录
  bool _hasLogin = false;
  bool get isLogin => _hasLogin;
  String kongclubeusername = '';
  String get UserNmae => kongclubeusername.replaceAll('bearer ', '');

  Future<void> initLogin() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getString('kongclubeusername') != null)
      kongclubeusername = prefs.getString('kongclubeusername')!;
    _hasLogin = prefs.getString('token') != null &&
        prefs.getString('kongLogName') != null;
    notifyListeners();
  }

  void userIsLogin(value) {
    _hasLogin = value;
    notifyListeners();
  }

  // NFC连接状态
  int NFCStatus = 0;
  void increment(value) {
    NFCStatus = value;
    notifyListeners();
  }

  String _deviceToken = "";
  String get deviceToken => this._deviceToken;
  void setTheDeviceToken(value) {
    _deviceToken = value;
    notifyListeners();
  }

  //缓存设备配置JSON
  late Map<String, dynamic> _deviceConfig;
  void UpdateDeviceConfig(Map<String, dynamic> config) {
    _deviceConfig = config;
    notifyListeners();
  }

  //dds编辑中的设备 对应的 config 地址对象
  late Map<String, dynamic> _ddsDeviceConfigMap;
  Map<String, dynamic> get ddsDeviceConfigMap => this._ddsDeviceConfigMap;
  void saveDDSDeviceConfig(Map<String, dynamic> config) {
    print("缓存设备配置");
    _ddsDeviceConfigMap = config;
  }

  Map<String, dynamic> get deviceConfig => this._deviceConfig;

  var vrf_common = [];
  var vrf_devices = [];
  var vrf_scenes = [];
  var vrf_schedule = [];
  List get vrfCommon => this.vrf_common;
  List get vrfDevices => this.vrf_devices;
  List get vrfScenes => this.vrf_scenes;
  List get vrfSchedule => this.vrf_schedule;

  void setCommon(val) {
    vrf_common = val;
    notifyListeners();
  }

  void setDevices(val) {
    vrf_devices = val;
    notifyListeners();
  }

  void setScenes(val) {
    vrf_scenes = val;
    notifyListeners();
  }

  void setSchedules(val) {
    vrf_schedule = val;
    notifyListeners();
  }
}

String apiHost = "btri-dev.midea.com";
String file_Url = '';
String externalVersion = '';
String internalVersion = '';
bool istoupdata = true;
final options = BaseOptions(
  baseUrl: 'https://${apiHost}/api/apps-version-manager/',
  connectTimeout: const Duration(seconds: 30),
  receiveTimeout: const Duration(seconds: 60),
);
final dio = Dio(options);

Future<bool> checkNet() async {
  try {
    bool isnetconnecd = true;
    final response = await Dio().get('https://${apiHost}/');
    print("response: ${response.statusCode}");
    isnetconnecd = response.statusCode == 200;

    return isnetconnecd;
  } catch (e) {
    print(e);

    return false;
  }
}

void _launchURL(String url) async {
  await launch(url);
}

checkversion(context) async {
  if (externalVersion == "" || internalVersion == "") {
    return;
  }
  bool isAndroid = Platform.isAndroid;
  try {
    Response response = await dio.post('/v1/app/use/getLatest', data: {
      "appId": "com.midea.kong",
      "channelId": isAndroid ? "4" : "2",
    });
    if (response.data['success']) {
      if (response.data['data'] == null) {
        return;
      }
      file_Url = isAndroid
          ? response.data['data']['fileUrl']
          : response.data['data']['appStoreUrl'];
      String external_Version = response.data['data']['externalVersion'];
      String internal_Version = response.data['data']['internalVersion'];
      String upgrade = response.data['data']['upgrade'].toString();
      if (external_Version != externalVersion ||
          internal_Version != internalVersion) {
        if (upgrade == "1") {
          /**
             * 强制更新
             */
          _launchURL(file_Url);
          return;
        } else {
          if (istoupdata) {
            divConfirmDialog(context,
                confirmTitle: "提示",
                confirmWidget: Container(
                  width: 560.w,
                  height: response.data['data']["msg"] != null &&
                          response.data['data']["msg"] != ""
                      ? 220
                      : 100,
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        Padding(
                            padding: const EdgeInsets.all(15),
                            child: RichText(
                              text: TextSpan(
                                style: const TextStyle(
                                    color: Colors.black,
                                    height: 1.5,
                                    fontSize: 16.0),
                                text: "发现新版本可更新，是否下载？",
                              ),
                            )),
                        if (response.data['data']["msg"] != null &&
                            response.data['data']["msg"] != "")
                          Padding(
                              padding: const EdgeInsets.all(15),
                              child: RichText(
                                text: TextSpan(
                                  style: const TextStyle(
                                      color: Colors.black,
                                      height: 1.5,
                                      fontSize: 16.0),
                                  text: response.data['data']["msg"],
                                ),
                              ))
                      ],
                    ),
                  ),
                )).then((value) => {
                  istoupdata = value,
                  if (value)
                    {
                      _launchURL(file_Url)
                      // Get.off(() => UpdateInProgressPage())
                      // UpdateManager.downloadAndInstall(file_Url)
                    }
                });
          }
        }
      }
    }
  } catch (e) {
    print(e);
  }
}

class publicController extends GetxController {
  RxInt showingdevicetype = 1.obs;
  void setshowingdevicetype(val) {
    showingdevicetype.value = val;
    update();
  }
}
