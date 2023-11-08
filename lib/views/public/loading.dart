
import 'package:flutter/material.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';

void showTheLoadingTip({String tip = ''}) {
  SmartDialog.dismiss();
  loadingPresent.changePresent(0);
  SmartDialog.show(
      clickMaskDismiss: false,
      builder: (_) {
        return Container(
          height: 80,
          width: 180,
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(tip, style: TextStyle(color: Colors.white)),
              loadingPresent(),
            ],
          ),
        );
      });
}

class loadingPresent extends StatelessWidget {
  loadingPresent({super.key});
  static var _present = 0.obs;

  @override
  Widget build(BuildContext context) {
    return Obx(() => Container(
          child: Text(
            '' + _present.toString() + '%',
            style: TextStyle(color: Colors.white),
          ),
        ));
  }

  static void changePresent(int present) {
    _present.value = present;
  }
}
