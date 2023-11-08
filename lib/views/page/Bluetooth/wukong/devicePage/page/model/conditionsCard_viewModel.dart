import 'package:flutter/material.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:kong/views/page/Class/deviceTypeList.dart';
import 'sceneCard_viewModel.dart';
List<Map<String, dynamic>> triggerOp = [
  {'text': '与', 'label': '与', 'value': 'all'},
  {'text': '或', 'label': '或', 'value': 'any'}
];
List<Map<String, dynamic>> judgmentOp = [
  {'text': '等于', 'label': '等于', 'value': '=='},
  {'text': '不等于', 'label': '不等于', 'value': '!='},
  {'text': '大于', 'label': '大于', 'value': '>'},
  {'text': '小于', 'label': '小于', 'value': '<'},
  {'text': '大于等于', 'label': '大于等于', 'value': '>='},
  {'text': '小于等于', 'label': '小于等于', 'value': '=<'},
];
/**
 * 初始化条件数组
 */
List<dynamic> iniTheConditions() {
  if (conditionsList.isEmpty && configJson['conditions'] != null) {
    for (int i = 0; i < configJson['conditions'].length; i++) {
      var element = configJson['conditions'][i];
      var addScene = element[1] as Map<String, dynamic>;
      addScene['index'] = i;
      addScene['id'] = element[0];
      conditionsList.add(addScene);
    }
  }
  return conditionsList;
}
List<Map<String, dynamic>> getDeviceProperty(id) {
  var DeviceById = DeviceMap[id] ?? null;
  List<Map<String, dynamic>> back = [];
  if (DeviceById != null) {
    if (DeviceById['channel'] == 'Zigbee') {
      List<String> opList = [];
      for (var iterator in configJson['Zigbee-List']) {
        opList = iterator['properties'][int.parse(DeviceById['endpoint']) - 1];
      }
      if (opList.length > 0) {
        for (var element in opList) {
          back.add({'text': element, 'label': element, 'value': element});
        }
      } else {
        SmartDialog.showToast("该条件设备可配置属性为空");
      }
    } else {
      DeviceConfig base =
          configJson['deviceTypeList'][DeviceById['type']]['baseObject'];
      for (DeviceConfigItem element in base.getrequiredList()) {
          back.add({
            'text': element.key,
            'label': element.name,
            'value': element.key
          });
      }
      for (DeviceConfigItem element in base.getNotRequiredList()) {
        if (DeviceById[element.key] == null) {
          back.add({
            'text': element.key,
            'label': element.name,
            'value': element.key
          });
        }
      }
    }
  }
  return back;
}
