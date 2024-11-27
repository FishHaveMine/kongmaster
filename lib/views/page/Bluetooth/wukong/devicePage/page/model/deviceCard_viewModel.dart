import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:kong/views/page/Class/deviceTypeList.dart';

Map<String, List<Map<String, dynamic>>> ZigbeeByType = new Map();
// Map<String, List<Map<String, dynamic>>> Serial485ByType = new Map();
List<Map<String, dynamic>> Serial485ByType = [];
List<Map<String, dynamic>> Serial485ByModel = [];
Map<String, List<Map<String, dynamic>>> Serial485ByModel_properties = new Map();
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
  AlertDialog alert = AlertDialog(
    title:
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: const [
      Text('提示'),
    ]),
    titlePadding: const EdgeInsets.fromLTRB(15, 15, 0, 0), // 标题外间距
    // 标题样式 TextStyle
    titleTextStyle: const TextStyle(
      color: Color.fromRGBO(38, 38, 38, 1),
      fontSize: 18,
    ),
    contentPadding: const EdgeInsets.all(15), // 内容外间距
    // 内容样式 TextStyle
    contentTextStyle: const TextStyle(
      color: Color.fromRGBO(38, 38, 38, 1),
      fontSize: 16,
    ),
    elevation: 0,
    // 内容控件
    content: SizedBox(
      width: 320.w,
      height: 50,
      child: const Center(
        child: Text('确定删除该设备？'),
      ),
    ),

    backgroundColor: Colors.white, // 背景色

    actionsPadding: const EdgeInsets.fromLTRB(15, 15, 15, 15), // 事件子控件间距
    // 事件子控件
    actions: [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          SizedBox(
              width: 130.w - 10, // 宽度值必须设置为double.infinity
              height: 48,
              child: ElevatedButton(
                  style: ButtonStyle(
                      backgroundColor: MaterialStateProperty.all(Colors.white),
                      side: MaterialStateProperty.all(BorderSide(
                          width: 1,
                          color: Theme.of(context).colorScheme.secondary)),
                      //定义文本的样式 这里设置的文本颜色，但是是不会起作用的
                      textStyle: MaterialStateProperty.all(const TextStyle(
                          fontSize: 16, color: Color(0xFF12507B))),
                      foregroundColor: MaterialStateProperty.all(
                          Theme.of(context).colorScheme.secondary),
                      // 设置按钮圆角大小
                      shape: MaterialStateProperty.all(
                          const RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.all(Radius.circular(8))))),
                  onPressed: () {
                    Navigator.of(context).pop(false);
                  },
                  child: Text(tr('cancel').toUpperCase()))),
          SizedBox(
              width: 130.w - 10, // 宽度值必须设置为double.infinity
              height: 48,
              child: ElevatedButton(
                  style: ButtonStyle(
                      backgroundColor: MaterialStateProperty.all(
                          Theme.of(context).colorScheme.secondary),
                      //定义文本的样式 这里设置的文本颜色，但是是不会起作用的
                      textStyle: MaterialStateProperty.all(
                          const TextStyle(fontSize: 14)),
                      // 设置按钮圆角大小
                      shape: MaterialStateProperty.all(
                          const RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.all(Radius.circular(8))))),
                  onPressed: () {
                    confirmBack();
                    Navigator.of(context).pop(true);
                  },
                  child: Text(tr('determine').toUpperCase())))
        ],
      )
    ],
    // shape 形状
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(15),
      side: const BorderSide(
        color: Colors.transparent,
        width: 1,
      ),
    ),
  );
  ;
  return showDialog<void>(
    context: context,
    barrierDismissible: false, // user must tap button!
    builder: (BuildContext context) {
      return alert;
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
  Serial485ByType = [];
  Serial485ByModel = [];
  Serial485EnableByType = new Map();
  Serial485ByModel_properties = new Map();
  if (!configJson['Serial485'].isEmpty) {
    for (var i = 0; i < configJson['Serial485'].length; i++) {
      var element = configJson['Serial485'][i];
      Serial485ByType.add({'label': element['Name'], 'value': i});
      // if(Serial485ByType[element['type']] != null)
      // {List<Map<String, dynamic>> typeArry =
      //     Serial485ByType[element['type']] ?? [];
      // typeArry.add({'label': element['Name'], 'value': i.toString()});
      // Serial485ByType[element['type']] = typeArry;
      List<Map<String, dynamic>> EnableArry =
          Serial485EnableByType[i.toString()] ?? [];
      for (var EnableItem in element['Enable']) {
        EnableArry.add({'label': EnableItem, 'value': EnableItem});
      }
      Serial485EnableByType[i.toString()] = EnableArry;
    }
  }
  if (!configJson['Serial485-Model'].isEmpty) {
    for (var i = 0; i < configJson['Serial485-Model'].length; i++) {
      var elementModel = configJson['Serial485-Model'][i];
      Serial485ByModel.add({
        'label': elementModel['label'],
        'type': elementModel['type'],
        'value': elementModel['value']
      });

      List<Map<String, dynamic>> properties =
          Serial485ByModel_properties[elementModel['value']] ?? [];
      for (var ModelItem in elementModel['properties']) {
        properties.add({'label': ModelItem, 'value': ModelItem});
      }
      Serial485ByModel_properties[elementModel['value']] = properties;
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
  List<Map<String, dynamic>> back = Serial485ByType ?? [];
  return back;
}

List<Map<String, dynamic>> getTheSerial485Properties(type) {
  List<Map<String, dynamic>> back = Serial485ByModel_properties[type] ?? [];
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
