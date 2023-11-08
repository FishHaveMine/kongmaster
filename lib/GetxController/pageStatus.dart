import 'package:get/get.dart';

class pageStatusController extends GetxController {
  RxInt pageStatus = 0.obs;
  @override
  void onInit() {
    // TODO: implement onInit
    super.onInit();
    print('pageStatusController onInit');

    // TODO: implement onInit

    // 监听count的值,当它发生改变的时候调用
    ever(pageStatus, (callback) => print("ever----$pageStatus"));

    super.onInit();
  }

  @override
  void onClose() {
    // TODO: implement onInit
    super.onClose();
    print('pageStatusController onClose');
  }

  int getPageStatus() {
    return pageStatus.value;
  }

  void setPageStatus(int config) {
    pageStatus.value = config;
    update();
  }
}
