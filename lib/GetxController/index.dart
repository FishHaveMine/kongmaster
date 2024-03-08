/*
 * @Author: FishHaveMine 751174479@qq.com
 * @Date: 2022-09-06 15:49:31
 * @LastEditors: FishHaveMine 751174479@qq.com
 * @LastEditTime: 2024-03-07 14:32:34
 * @FilePath: /kong_matser/lib/GetxController/index.dart
 * @Description: 这是默认设置,请设置`customMade`, 打开koroFileHeader查看配置 进行设置: https://github.com/OBKoro1/koro1FileHeader/wiki/%E9%85%8D%E7%BD%AE
 */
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

  void clearTheConfig() {
    deviceConfig = {};
    update();
  }

  Map<String, dynamic> getConfigBase() {
    return new Map.from(deviceConfigBase);
  }

  void saveTheConfigBase(Map<String, dynamic> config) {
    deviceConfigBase = json.decode(json.encode(config));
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
