/*
 * @Author: FishHaveMine 751174479@qq.com
 * @Date: 2023-10-24 10:18:14
 * @LastEditors: FishHaveMine 751174479@qq.com
 * @LastEditTime: 2023-10-25 14:20:50
 * @FilePath: /kong_matser/lib/views/testPage/com/unit.dart
 * @Description: 这是默认设置,请设置`customMade`, 打开koroFileHeader查看配置 进行设置: https://github.com/OBKoro1/koro1FileHeader/wiki/%E9%85%8D%E7%BD%AE
 */
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class MyScrollNotification extends Notification {
  final double scrollOffset;

  MyScrollNotification(this.scrollOffset);
}

class MyEvent {
  final String message;

  MyEvent(this.message);
}

class MyInheritedWidget extends InheritedWidget {
  final List<VoidCallback> _listeners = [];

  final int value;
  final Map<String, String> nodeValue = {};
  MyInheritedWidget(
      {Key? key,
      required Widget child,
      required Map<String, String> nodeValue,
      required this.value})
      : super(key: key, child: child);

  void addListener(VoidCallback listener) {
    _listeners.add(listener);
  }

  void removeListener(VoidCallback listener) {
    _listeners.remove(listener);
  }

  void notify(MyEvent event) {
    _listeners.forEach((listener) => listener());
  }

  @override
  bool updateShouldNotify(MyInheritedWidget oldWidget) {
    return true;
  }

  static MyInheritedWidget? of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<MyInheritedWidget>();
  }
}

class nodeValueController extends GetxController {
  var nodeValue = {}.obs;
  var hidenTooptip = false.obs;

  final _count = 0.0.obs;

  double get count => _count.value;

  void updataNodeValue(val) {
    nodeValue.value = val;
    update();
  }

  void updataScoll(double newValue) {
    final oldValue = _count.value;
    bool isChange = newValue != oldValue;
    print('isChange: $isChange');
    if (isChange) {
      hidenTooptip.value = true;
      _count.value = newValue;
      update();
    } else {
      hidenTooptip.value = false;
      update();
    }
  }

  void hidenAll(){
    hidenTooptip.value = true;
    update();
  }
}
