/*
 * @Author: FishHaveMine 751174479@qq.com
 * @Date: 2024-04-22 17:05:56
 * @LastEditors: FishHaveMine 751174479@qq.com
 * @LastEditTime: 2024-05-16 16:04:31
 * @FilePath: /kong_matser/lib/views/page/VRF/share.dart
 * @Description: 这是默认设置,请设置`customMade`, 打开koroFileHeader查看配置 进行设置: https://github.com/OBKoro1/koro1FileHeader/wiki/%E9%85%8D%E7%BD%AE
 */
import 'dart:convert';

import 'package:get/get.dart';

class vrfsetttingController extends GetxController {
  var isEdit = false.obs; //配置编辑状态
  var common = {}.obs;
  var common_Loaded = false.obs;
  var devices = [].obs;
  var devices_Loaded = false.obs;
  var scenes = [].obs;
  var scenes_Loaded = false.obs;
  var schedule = [].obs;
  var schedule_Loaded = false.obs;
  RxMap acBus = {}.obs;

  void set_acBus(val) {
    print('set_acBus:$val');
    acBus.value = jsonDecode(jsonEncode(val));
    update();
  }

  void setIsEdit() {
    isEdit.value = true;
    update();
  }

  void resetIsEdit() {
    isEdit.value = false;
    update();
  }

  void cleanHistory() {
    isEdit.value = false;
    acBus.value = {};
    common.value = {};
    devices.value = [];
    scenes.value = [];
    schedule.value = [];
    update();
  }

  void setCommon(val) {
    if (common.value.isNotEmpty) {
      isEdit.value = true;
    }

    if (val == null) {
      common_Loaded.value = true;
      common.value = {};
      update();
      return;
    }
    common_Loaded.value = true;
    common.value = jsonDecode(jsonEncode(val));

    print('setCommon: ${val}');
    update();
  }

  void setDevices(val) {
    if (devices.value.isNotEmpty) {
      isEdit.value = true;
    }
    if (val == null) {
      devices_Loaded.value = true;
      devices.value = [];
      update();
      return;
    }
    try {
      Map<String, List> deviceTypeLimit = {
        'deviceType-ac': [1, 2, 3],
        'deviceType-light': [12, 13],
        'deviceType-sensor': [10, 11]
      };
      List baseData = jsonDecode(jsonEncode(val));
      // idx=devtype*100000+a1*100+a2,
      if (baseData.isNotEmpty) {
        for (var element in baseData) {
          if (element['idx'] != null) {
            int idx = int.parse(element['idx'].toString());
            element['t'] = (idx ~/ 100000) % 10;
            int a2 = int.parse(idx
                .toString()
                .substring(idx.toString().length - 1, idx.toString().length));
            double a = ((idx - element['t'] * 100000) - a2) / 100;
            element['a'] = a.toInt();
            if (element['t'] == 12) element['a2'] = a2;

            element['type'] = '--';
            int tKey = int.parse(element['t'].toString());
            if (deviceTypeLimit['deviceType-ac']!.contains(tKey)) {
              element['type'] = 'AC';
            }
            if (deviceTypeLimit['deviceType-light']!.contains(tKey)) {
              element['type'] = 'Light';
            }
            if (deviceTypeLimit['deviceType-sensor']!.contains(tKey)) {
              element['type'] = 'Sensor';
            }
          }
        }
      }
      devices_Loaded.value = true;
      devices.value = jsonDecode(jsonEncode(baseData));

      update();
    } catch (e) {
      print(e);
    }
  }

  void setScenes(val) {
    if (scenes.value.isNotEmpty) {
      isEdit.value = true;
    }
    if (val == null) {
      scenes_Loaded.value = true;
      scenes.value = [];
      update();
      return;
    }
    List baseData = jsonDecode(jsonEncode(val));
    scenes_Loaded.value = true;
    scenes.value = jsonDecode(jsonEncode(baseData));

    update();
  }

  void setSchedules(val) {
    if (schedule.value.isNotEmpty) {
      isEdit.value = true;
    }
    if (val == null) {
      schedule_Loaded.value = true;
      schedule.value = [];
      update();
      return;
    }
    List baseData = jsonDecode(jsonEncode(val));
    // BIT 0 1 2 3 4 5 6 7
    //     0 6 5 7 3 2 1 7
    List weekIN = [0, 6, 5, 4, 3, 2, 1, 7];
    if (baseData.isNotEmpty) {
      for (var element in baseData) {
        if (element['weekdays'] != null) {
          //                  0  6  5  4  3  2  1  7
          List wdaysString = [0, 0, 0, 0, 0, 0, 0, 0];
          for (int days = 1; days < weekIN.length; days++) {
            if (element['weekdays'].contains(weekIN[days].toString())) {
              wdaysString[days] = 1;
            }
          }

          int wdays = int.parse(wdaysString.join(), radix: 2);
          element['wdays'] = wdays;
        } else if (element['weekdays'] == null && element['wdays'] != null) {
          String binary =
              int.parse(element['wdays'].toString()).toRadixString(2);
          if (binary.length < 8) binary = binary.padLeft(8, '0');
          List week = binary.split('');
          element['weekdays'] = '';
          for (int days = 1; days < weekIN.length; days++) {
            if (week[days] == '1') {
              element['weekdays'] =
                  element['weekdays'] + weekIN[days].toString();
            }
          }
        }
      }
    }

    schedule_Loaded.value = true;
    schedule.value = jsonDecode(jsonEncode(baseData));

    print('setSchedules: ${baseData}');
    update();
  }
}
