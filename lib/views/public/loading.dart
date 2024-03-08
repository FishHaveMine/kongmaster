/*
 * @Author: FishHaveMine 751174479@qq.com
 * @Date: 2022-09-04 09:33:56
 * @LastEditors: FishHaveMine 751174479@qq.com
 * @LastEditTime: 2023-12-28 16:34:42
 * @FilePath: /kong_matser/lib/views/public/loading.dart
 * @Description: 这是默认设置,请设置`customMade`, 打开koroFileHeader查看配置 进行设置: https://github.com/OBKoro1/koro1FileHeader/wiki/%E9%85%8D%E7%BD%AE
 */

import 'package:flutter/material.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';

void showTheLoadingTip({String tip = ''}) {
  // SmartDialog.dismiss();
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
            style: TextStyle(color: Colors.black),
          ),
        ));
  }

  static void changePresent(int present) {
    _present.value = present;
  }
}
