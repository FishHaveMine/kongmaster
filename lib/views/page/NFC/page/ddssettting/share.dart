import 'package:get/get.dart';

class iscomplyController extends GetxController {
  var iscomply = false.obs;
  var isToMonitor = false.obs;
  var test = 0.obs;
  
  void switchiscomply(val) {
    test.value = test.value +1;
    iscomply.value = val;
    update();
    print('switchiscomply:${test.value} ${iscomply.value }');
  }

  void switchisToMonitor(val) {
    test.value = test.value +1;
    isToMonitor.value = val;
    update();
    print('switchisToMonitor:${test.value} ${isToMonitor.value }');
  }
}