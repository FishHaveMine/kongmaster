import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:convert';
import 'package:flutter/material.dart';

class GlobalData with ChangeNotifier, DiagnosticableTreeMixin {

  //是否已经登录
  bool _hasLogin = false;

  //测试，记录点击次数
  int count = 0;
  void increment() {
    count++;
    notifyListeners();
  }

  //缓存设备配置JSON
  late Map<String, dynamic> _deviceConfig;

  void UpdateDeviceConfig(Map<String, dynamic> config){
    _deviceConfig = config;
    notifyListeners();
  }

   Map<String, dynamic> get deviceConfig => this._deviceConfig;
}
