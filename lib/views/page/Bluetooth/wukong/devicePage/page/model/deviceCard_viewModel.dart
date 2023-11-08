import 'package:flutter/material.dart';
import 'package:kong/views/page/Class/deviceTypeList.dart';
Map<String, List<Map<String, dynamic>>> ZigbeeByType = new Map();
Map<String, List<Map<String, dynamic>>> Serial485ByType = new Map();
Map<String, List<Map<String, dynamic>>> Serial485EnableByType = new Map();
List<Map<String, dynamic>> IOEnable = [];
List<Map<String, dynamic>> outputType = [
  {'label': 'BO', 'value': 'BO'},
  {'label': 'BI', 'value': 'BI'},
  {'label': 'AO', 'value': 'AO'}
];
List<Map<String, dynamic>> BACneType = [
  {'label': 'AI', 'value': 'AI'},
  {'label': 'AO', 'value': 'AO'},
  {'label': 'AV', 'value': 'AV'},
  {'label': 'BI', 'value': 'BI'},
  {'label': 'BO', 'value': 'BO'},
  {'label': 'BV', 'value': 'BV'},
  {'label': 'MI', 'value': 'MI'},
  {'label': 'MO', 'value': 'MO'},
  {'label': 'MV', 'value': 'MV'},
];
List<Map<String, dynamic>> BOList = [
  {'label': '端口1', 'value': 1},
  {'label': '端口2', 'value': 2},
  {'label': '端口3', 'value': 3},
  {'label': '端口4', 'value': 4},
  {'label': '端口5', 'value': 5},
  {'label': '端口6', 'value': 6}
];
List<Map<String, dynamic>> AOList = [
  {'label': '端口1', 'value': 1},
  {'label': '端口2', 'value': 2}
];
Map<String, String> ProxyNameMap = new Map();
Future<void> showMyDialog(context, confirmBack) async {
  return showDialog<void>(
    context: context,
    barrierDismissible: false, // user must tap button!
    builder: (BuildContext context) {
      return AlertDialog(
        title: Text('提示'),
        content: SingleChildScrollView(
          child: Column(
            children: <Widget>[
              Text('确定删除该设备?'),
            ],
          ),
        ),
        actions: <Widget>[
          TextButton(
            child: Text('确定'),
            onPressed: () {
              confirmBack();
              Navigator.of(context).pop();
            },
          ),
          TextButton(
            child: Text('取消'),
            onPressed: () {
              Navigator.of(context).pop();
            },
          ),
        ],
      );
    },
  );
}
bool setTheZigbeeByType() {
  ZigbeeByType = new Map();
  if (!configJson['Zigbee-List'].isEmpty) {
    for (var element in configJson['Zigbee-List']) {
      List<Map<String, dynamic>> typeArry = ZigbeeByType[element['type']] ?? [];
      typeArry.add({'label': element['Name'], 'value': element['Mac']});
      ZigbeeByType[element['type']] = typeArry;
    }
  }
  return true;
}
bool setTheSerial485ByType() {
  Serial485ByType = new Map();
  Serial485EnableByType = new Map();
  if (!configJson['Serial485'].isEmpty) {
    for (var i = 0; i < configJson['Serial485'].length; i++) {
      var element = configJson['Serial485'][i];
      List<Map<String, dynamic>> typeArry =
          Serial485ByType[element['type']] ?? [];
      typeArry.add({'label': element['Name'], 'value': i.toString()});
      Serial485ByType[element['type']] = typeArry;
      List<Map<String, dynamic>> EnableArry =
          Serial485EnableByType[i.toString()] ?? [];
      for (var EnableItem in element['Enable']) {
        EnableArry.add({'label': EnableItem, 'value': EnableItem});
      }
      Serial485EnableByType[i.toString()] = EnableArry;
    }
  }
  return true;
}
bool setTheIOEnable() {
  IOEnable = [];
  for (var element in configJson['IO']) {
    if (element['enable']) {
      IOEnable.add({
        'label': '模块' + element['device'].toString(),
        'value': element['device'].toString()
      });
    }
  }
  return true;
}
bool setTheTypeProxyNameMap(type) {
  DeviceConfig base = configJson['deviceTypeList'][type]['baseObject'];
  for (DeviceConfigItem element in base.getNotRequiredList()) {
    ProxyNameMap[element.key] = element.name;
  }
  return true;
}
List<Map<String, dynamic>> getTheZigbeeByType(type) {
  List<Map<String, dynamic>> back = ZigbeeByType[type] ?? [];
  return back;
}
List<Map<String, dynamic>> getTheSerial485ByType(type) {
  print('getTheSerial485ByType : =======> ' + type);
  List<Map<String, dynamic>> back = Serial485ByType[type] ?? [];
  return back;
}
List<Map<String, dynamic>> getTheSerial485bus(type) {
  if (type == null) {
    return [];
  } else {
    List<Map<String, dynamic>> back = Serial485EnableByType[type] ?? [];
    return back;
  }
}
int isPassTheEndpoint(item, value) {
  if (value.isEmpty) {
    return 999;
  }
  int isPass = -1;
  if (!configJson['Zigbee-List'].isEmpty) {
    for (var element in configJson['Zigbee-List']) {
      if (element['Mac'] == item['Mac']) {
        isPass = int.parse(element['endpoints'].toString()) >= int.parse(value)
            ? -1
            : int.parse(element['endpoints'].toString());
      }
    }
  }
  return isPass;
}
