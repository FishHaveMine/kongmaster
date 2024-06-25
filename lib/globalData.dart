/*
 * @Author: FishHaveMine 751174479@qq.com
 * @Date: 2023-03-01 16:27:06
 * @LastEditors: FishHaveMine 751174479@qq.com
 * @LastEditTime: 2024-06-25 09:58:36
 * @FilePath: /kong_matser/lib/globalData.dart
 * @Description: 这是默认设置,请设置`customMade`, 打开koroFileHeader查看配置 进行设置: https://github.com/OBKoro1/koro1FileHeader/wiki/%E9%85%8D%E7%BD%AE
 */
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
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
    if(prefs.getString('kongclubeusername') != null)kongclubeusername = prefs.getString('kongclubeusername')!;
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
