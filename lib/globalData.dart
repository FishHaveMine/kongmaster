/*
 * @Author: FishHaveMine 751174479@qq.com
 * @Date: 2023-03-01 16:27:06
 * @LastEditors: FishHaveMine 751174479@qq.com
 * @LastEditTime: 2023-11-02 15:33:01
 * @FilePath: /kong_matser/lib/globalData.dart
 * @Description: 这是默认设置,请设置`customMade`, 打开koroFileHeader查看配置 进行设置: https://github.com/OBKoro1/koro1FileHeader/wiki/%E9%85%8D%E7%BD%AE
 */
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
String version = '1.0.3';
class GlobalData with ChangeNotifier, DiagnosticableTreeMixin {
  //是否已经登录
  bool _hasLogin = false;
  bool get isLogin => this._hasLogin;
  Future<void> initLogin() async {
    final prefs = await SharedPreferences.getInstance();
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
}
