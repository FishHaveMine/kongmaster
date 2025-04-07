/*
 * @Author: hanlifeng 
 * @Date: 2024-05-Tu 04:16:52 
 * @Last Modified by:   hanlifeng 
 * @Last Modified time: 2024-05-Tu 04:16:52 
 * 
 * APP缓存、处理设备的配置信息：
 *  setDevices：缓存设备信息，并根据设备的idx生成对应的 t \ a \ a2 属性
 *  setSchedules： 将不可语义化的 wdays 转换成 weekdays （ 重复的周期，如： “1234567” 代表 周一到周日 ）
 */
import 'dart:convert';
import 'package:get/get.dart';

Map<int, String> deviceType = {
  1: 'devtype_xye_idu',
  2: 'devtype_x1x2_idu',
  3: 'devtype_wenkongqi_idu',
  5: 'devtype_wkq_86m_idu',
  4: 'devtype_demry_modbus_idu',
  8: 'devtype_pocket_lynk_modbus_idus',
  6: 'devtype_x1x2ToRtu',
  7: 'devtype_xye_v6_idu',
  10: 'devtype_awm2611_sensor',
  9: 'devtype_dds_sensor',
  11: 'devtype_ksm_sensor',
  12: 'devtype_mk3200',
  13: 'devtype_mkb2',
};
Map<String, List> deviceTypeLimit = {
  'deviceType-ac': [1, 2, 3, 5, 6, 7, 8, 4],
  'deviceType-light': [12, 13],
  'deviceType-sensor': [10, 11, 9]
};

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
    common.value = {"isAutoLock": 0, "bgColor": 0};
    devices.value = [];
    scenes.value = [];
    schedule.value = [];
    update();
  }

  void setCommon(val) {
    if (common.value.isNotEmpty) {
      isEdit.value = true;
    }

    if (val == null || (val != null && val.isEmpty)) {
      common_Loaded.value = true;
      common.value = {"isAutoLock": 0, "bgColor": 0};

      update();
      return;
    }
    common_Loaded.value = true;

    try {
      common.value = {
        "isAutoLock": val["isAutoLock"] ?? 0,
        "bgColor": val["bgColor"] ?? 0
      };
    } catch (e) {}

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
      List baseData = jsonDecode(jsonEncode(val));
      // idx=devtype*100000+a1*100+a2,
      if (baseData.isNotEmpty) {
        for (var element in baseData) {
          if (element['idx'] != null) {
            int idx = int.parse(element['idx'].toString());
            element['t'] = idx ~/ 100000;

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

      const sortLimit = ['AC', 'Light', 'Sensor'];
      devices_Loaded.value = true;
      baseData.sort((a, b) =>
          sortLimit.indexOf(a['type']) - sortLimit.indexOf(b['type']));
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
