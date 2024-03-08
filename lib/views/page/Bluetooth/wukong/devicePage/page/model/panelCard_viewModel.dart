import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:kong/views/page/Class/deviceTypeList.dart';
// functionType 面板的基本属性配置对象
// • toggleLight 切换灯光
// • triggerScene 触发场景
// • toggleScene 切换场景
// • dimming1Gang 单复位调光
// • dimming2Gang 双复位调光
// • curtain1Gang 单复位窗帘
// curtain2Gang 双复位窗帘
List<dynamic> functionType = [
  {
    "funtion": "toggleLight",
    "label":"切换灯光",
    "input": [
      {
        "device": 0,
        "channel": "IO",
        "endpoint": 1,
        "Mac": "",
        "type": "BI",
        "address": 1,
        "Model": "",
        "property": ""
      }
    ],
    "output": [
      {"type": "output", "name": []}
    ]
  },
  {
    "funtion": "triggerScene","label":"触发场景",
    "input": [
      {
        "device": 0,
        "channel": "IO",
        "endpoint": 1,
        "Mac": "",
        "type": "BI",
        "address": 1,
        "Model": "",
        "property": ""
      }
    ],
    "output": [
      {"type": "scene", "name": "", "comments": ""}
    ]
  },
  {
    "funtion": "toggleScene","label":"切换场景",
    "input": [
      {
        "device": 0,
        "channel": "IO",
        "endpoint": 1,
        "Mac": "",
        "type": "BI",
        "address": 1,
        "comments": "",
        "Model": "",
        "property": ""
      }
    ],
    "output": [
      {"type": "scene", "name": "", "comments": ""},
      {"type": "scene", "name": "", "comments": ""}
    ]
  },
  {
    "funtion": "dimming1Gang","label":"单复位调光",
    "input": [
      {
        "device": 0,
        "type": "BI",
        "channel": "IO",
        "endpoint": 1,
        "Mac": "",
        "address": 1,
        "comments": "",
        "Model": "",
        "property": ""
      }
    ],
    "output": [
      {"type": "output", "name": ""}
    ]
  },
  {
    "funtion": "dimming2Gang","label":"双复位调光",
    "input": [
      {
        "device": 0,
        "type": "BI",
        "channel": "IO",
        "endpoint": 1,
        "Mac": "",
        "address": 1,
        "Model": "",
        "property": ""
      },
      {"device": 0, "type": "BI", "address": 0}
    ],
    "output": [
      {"type": "output", "name": ""}
    ]
  },
  {
    "funtion": "curtain1Gang","label":"单复位窗帘",
    "input": [
      {
        "device": 0,
        "type": "BI",
        "channel": "IO",
        "endpoint": 1,
        "Mac": "",
        "address": 1,
        "Model": "",
        "property": ""
      }
    ],
    "output": [
      {"type": "output", "name": ""}
    ]
  },
  {
    "funtion": "curtain2Gang","label":"双复位窗帘",
    "input": [
      {
        "device": 0,
        "type": "BI",
        "channel": "IO",
        "endpoint": 1,
        "Mac": "",
        "address": 1,
        "Model": "",
        "property": ""
      },
      {"device": 0, "type": "BI", "address": 0}
    ],
    "output": [
      {"type": "output", "name": ""}
    ]
  }
];
List<Map<String, dynamic>> functionTypOp = [];
Map<String, dynamic> functionTypeMap = {};
List<Map<String, dynamic>> channelOp = [
  {'label': "IO", 'value': "IO"},
  {'label': "Zigbee", 'value': "Zigbee"},
  {'label': "Serial485", 'value': "Serial485"}
];
void initFunctionType() {
  if (functionTypOp.isNotEmpty) {
    return null;
  }
  for (var element in functionType) {
    functionTypeMap[element['funtion']] = element;
    functionTypOp
        .add({'label': element['label'], 'value': element['funtion']});
  }
}
/**
 * 遍历 Zigbee-List 生成对应的 Zigbee-List ，一个JSON只需遍历一次
 */
Map<String, dynamic> zigbeeOb = {};
List<Map<String, dynamic>> lightZigbee = [];
List<Map<String, dynamic>> curtainZigbee = [];
List<Map<String, dynamic>> airZigbee = [];
List<Map<String, dynamic>> switchZigbee = [];
void initZigbeeDeviceOp() {
  if (zigbeeOb.isNotEmpty) {
    return null;
  }
  if (!configJson['Zigbee-List'].isEmpty) {
    for (var element in configJson['Zigbee-List']) {
      zigbeeOb[element['Name']] = element;
      var opItem = element;
      opItem['value'] = element['Mac'];
      opItem['label'] = element['Name'];
      switch (element['type']) {
        case 'curtain':
          curtainZigbee.add(opItem);
          break;
        case 'ac':
          airZigbee.add(opItem);
          break;
        case 'switch':
          switchZigbee.add(opItem);
          break;
        default:
          lightZigbee.add(opItem);
          break;
      }
      ;
    }
  }
}
/**
 * 遍历 设备列表、场景列表 生成对应的下拉选项对象，每次打开配置都需要更新
 *  lightList 灯设备列表
 *  dimmerList 可调光灯设备列表
 *  curtainList 窗帘设备列表
 */
List<Map<String, dynamic>> lightListOp = [];
List<Map<String, dynamic>> dimmerListOp = [];
List<Map<String, dynamic>> curtainListOp = [];
List<Map<String, dynamic>> sceneListOp = [];
void initDeviceOp() {
  lightListOp = [];
  dimmerListOp = [];
  curtainListOp = [];
  sceneListOp = [];
  Map deviceTypeList = {...configJson['deviceTypeList']};
  if (deviceTypeList['light']['list'].isNotEmpty) {
    for (var element in deviceTypeList['light']['list']) {
      var opItem = element;
      opItem['label'] = element['name'];
      opItem['value'] = element['id'];
      lightListOp.add(opItem);
      if (opItem['dimmer'] != null && opItem['dimmer']['enable']  != null && opItem['dimmer']['enable']) {
        dimmerListOp.add(opItem);
      }
    }
  }
  if (deviceTypeList['curtain']['list'].isNotEmpty) {
    for (var element in deviceTypeList['curtain']['list']) {
      var opItem = element;
      opItem['label'] = element['name'];
      opItem['value'] = element['id'];
      curtainListOp.add(opItem);
    }
  }
  if (sceneList.isNotEmpty) {
    for (var element in sceneList) {
      var opItem = element;
      opItem['label'] = element['name'];
      opItem['value'] = element['id'];
      sceneListOp.add(opItem);
    }
  }
}
List<Map<String, dynamic>> getFunctionOutputOp(type) {
  if (type == 'dimming1Gang' || type == 'dimming2Gang') {
    return dimmerListOp.toSet().toList();
  }
  if (type == 'curtain1Gang' || type == 'curtain2Gang') {
    return curtainListOp.toSet().toList();
  }
  return lightListOp.toSet().toList();
}
