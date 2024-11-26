import 'dart:convert';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:kong/views/page/Class/deviceTypeList.dart';
import 'package:kong/views/public/bottomSelectSheet.dart';

List<Map<String, dynamic>> nullOptionsList = [
  {'label': '--', 'name': '--', 'value': '--'},
];
List<Map<String, dynamic>> baseOptionsList = [
  ...nullOptionsList,
  {'label': '开启', 'name': '开启', 'value': 'on'},
  {'label': '关闭', 'name': '关闭', 'value': 'off'}
];
List<Map<String, dynamic>> caOptionsList = [
  ...nullOptionsList,
  {'label': '开启', 'name': '开启', 'value': 'open'},
  {'label': '关闭', 'name': '关闭', 'value': 'close'}
];
List<Map<String, dynamic>> airOptionsList = [
  ...nullOptionsList,
  {'label': '开启', 'name': '开启', 'value': 'on'},
  {'label': '关闭', 'name': '关闭', 'value': 'off'}
];
List<Map<String, dynamic>> airmodeOptionsList = [
  ...nullOptionsList,
  {'label': '制热', 'name': '制热', 'value': 'heat'},
  {'label': '制冷', 'name': '制冷', 'value': 'cool'},
  {'label': '送风', 'name': '送风', 'value': 'fan'},
  {'label': '除湿', 'name': '除湿', 'value': 'dry'},
  {'label': '自动', 'name': '自动', 'value': 'auto'}
];
List<Map<String, dynamic>> airfanspeedOptionsList = [
  ...nullOptionsList,
  {'label': '低风', 'name': '低风', 'value': 'low'},
  {'label': '中风', 'name': '中风', 'value': 'medium'},
  {'label': '高风', 'name': '高风', 'value': 'high'},
  {'label': '自动风', 'name': '自动风', 'value': 'auto'}
];
List<Map<String, dynamic>> dimmerAbleOptionsList = [
  ...nullOptionsList,
  {'label': '关闭', 'name': '关闭', 'value': '0'},
  {'label': '一档', 'name': '一档', 'value': '20'},
  {'label': '二档', 'name': '二档', 'value': '40'},
  {'label': '三档', 'name': '三档', 'value': '60'},
  {'label': '四档', 'name': '四档', 'value': '80'},
  {'label': '五档', 'name': '五档', 'value': '100'},
];
List<String> dimmerDeviceIDs = [];
Map<String, String> DeviceTypeMap = new Map();
Map<String, dynamic> DeviceMap = new Map();
List<Map<String, dynamic>> DeviceOptionsList = [];
Map<String, List<Map<String, dynamic>>> customizedDeviceOptionsList = new Map();
List<dynamic> checkTheDevice() {
  dimmerDeviceIDs = [];
  DeviceOptionsList = [];
  customizedDeviceOptionsList = new Map();
  DeviceMap = new Map();
  if (configJson['deviceTypeList'] == null) {
    return dimmerDeviceIDs;
  }
  var deviceTypeList = Map.from(configJson['deviceTypeList']);
  for (var typeItem in deviceTypeList.values) {
    for (var element in typeItem['list']) {
      if (DeviceMap[element['id']] == null) {
        DeviceTypeMap[element['id']] = element['type'];
        DeviceMap[element['id']] = element;
        DeviceOptionsList.add({
          'label': element['name'],
          'name': element['name'],
          'value': element['id']
        });
        if (element['type'] == 'customizedDevice') {
          List<Map<String, dynamic>> stateTextsList = [];
          for (var element in element['serialCommand']['stateTexts']) {
            stateTextsList.add({
              'label': element['name'],
              'name': element['name'],
              'value': element['value']
            });
          }
          customizedDeviceOptionsList[element['id']] = stateTextsList;
        }
        if (element['dimmer'] != null && ( element['dimmer']['enable'] == true || element['dimmer']['enable'] == null)) {
          dimmerDeviceIDs.add(element['id']);
        }
      }
    }
  }
  return dimmerDeviceIDs;
}

/**
 * 初始化化场景列表时，先遍历一次设备、生成可调关设备ID列表（  dimmerDeviceIDs ） 及 设备ID-设备类型 关联对象（  DeviceTypeMap ）、设备选项列表 （  DeviceOptionsList  ）
 */
List<dynamic> iniTheSceneList() {
  checkTheDevice();
  if (sceneList.isEmpty && configJson['scene'] != null) {
    for (int i = 0; i < configJson['scene'].length; i++) {
      var element = configJson['scene'][i];
      var addScene = element[1] as Map<String, dynamic>;
      addScene['index'] = i;
      addScene['id'] = element[0];
      sceneList.add(addScene);
    }
  }
  return sceneList;
}

List<dynamic> iniTheTargetsList(index) {
  if (sceneList[index].isEmpty) {
    return [];
  }
  for (int i = 0; i < sceneList[index]['targets'].length; i++) {
    var element = sceneList[index]['targets'][i] as Map<String, dynamic>;
    element["target"] = element["target"] ?? "";
    element["onoff"] = element["onoff"] ?? "";
    element["mode"] = element["mode"] ?? "";
    element["fanspeed"] = element["fanspeed"] ?? "";
    element["setTemperature"] = element["setTemperature"] ?? "26";
    element['DimmerAble'] =
        dimmerDeviceIDs.contains(element['name']).toString();
  }
  return sceneList[index]['targets'];
}

List<String> IconList = [];
void initTheIconList() async {
  final manifestJson = await rootBundle.loadString('AssetManifest.json');
  IconList = json
      .decode(manifestJson)
      .keys
      .where((String key) => key.startsWith('images/wukongIcon/') && key.endsWith('svg'))
      .toList();
}

Future<Future<sheetBack?>> showIconSelectBottomSheet(context,
    {String titleName = '选择列表', required String baseValue}) async {
  return showModalBottomSheet<sheetBack>(
    backgroundColor: Color.fromARGB(0, 107, 107, 107),
    isDismissible: true,
    context: context,
    builder: (BuildContext context) {
      return iconSelectBottom(
        baseValue: baseValue,
      );
    },
  );
}

class iconSelectBottom extends StatefulWidget {
  const iconSelectBottom({super.key, required this.baseValue});
  final String baseValue;
  @override
  State<iconSelectBottom> createState() => _iconSelectBottomState();
}

class _iconSelectBottomState extends State<iconSelectBottom> {
  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      padding: EdgeInsets.fromLTRB(0, 0, 0, 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(20.0),
          topRight: const Radius.circular(20.0),
        ),
      ),
      height: MediaQuery.of(context).size.height / 2.0,
      child: Column(children: [
        SizedBox(
          height: 50,
          child: Stack(
            textDirection: TextDirection.rtl,
            children: [
              Center(
                child: Text(
                  'iconselect',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16.0),
                ).tr(),
              ),
            ],
          ),
        ),
        Divider(height: 1.0),
        Expanded(
          child: SingleChildScrollView(
            child: Wrap(
            spacing: 2, //主轴上子控件的间距
            runSpacing: 5, //交叉轴上子控件之间的间距
            children: [
              ...IconList.map<Widget>((e) {
                return GestureDetector(
                  onTap: () {
                    Navigator.of(context).pop(new sheetBack([e], [0]));
                  },
                  child: Padding(
                      padding: EdgeInsets.all(15),
                      child: SvgPicture.asset(e,
                          width: 30.w,
                          height: 30.w,
                          color: Colors.black,
                          semanticsLabel: 'A red up arrow')),
                );
              })
            ], //要显示的子控件集合
          ),
          )
        ),
      ]),
    );
  }
}
