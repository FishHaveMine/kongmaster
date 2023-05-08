import 'package:get/get.dart';

class deviceConfigController extends GetxController {
  late Map<String, dynamic> deviceConfig = Map<String, dynamic>();

  @override
  void onInit() {
    // TODO: implement onInit
    super.onInit();
    print('deviceConfigController onInit');
  }

  @override
  void onClose() {
    // TODO: implement onInit
    super.onClose();
    print('deviceConfigController onClose');
  }

  void saveTheConfig(Map<String, dynamic> config) {
    print('---------- saveTheConfig ----------');
    print(config);
    deviceConfig = config;
    update();
  }
}
