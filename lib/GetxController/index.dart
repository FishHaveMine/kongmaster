import 'dart:convert';

import 'package:get/get.dart';

class deviceConfigController extends GetxController {
  late Map<String, dynamic> deviceConfig = Map<String, dynamic>();
  Map<String, dynamic> deviceConfigBase = Map<String, dynamic>();
  RxMap dds_config = {}.obs;
  @override
  void onInit() {
    // TODO: implement onInit
    super.onInit();
    print('deviceConfigController onInit');

    // TODO: implement onInit

    // 监听count的值,当它发生改变的时候调用
    ever(dds_config, (callback) => print("ever----$dds_config"));

    super.onInit();
  }

  @override
  void onClose() {
    // TODO: implement onInit
    super.onClose();
    print('deviceConfigController onClose');
  }

  Map<String, dynamic> getConfigBase() {
    return new Map.from(deviceConfigBase);
  }

  void saveTheConfigBase(Map<String, dynamic> config) {
    deviceConfigBase = jsonDecode(jsonEncode(config));
    update();
  }

  void saveTheConfig(Map<String, dynamic> config) {
    deviceConfig = config;
    update();
  }

  void saveDDS(Map<String, dynamic> config) {
    dds_config.value = config;
    update();
  }
}
