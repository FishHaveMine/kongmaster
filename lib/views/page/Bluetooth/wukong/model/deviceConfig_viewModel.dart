import 'dart:convert';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:kong/views/page/Class/deviceTypeList.dart';


showAlertDialog(BuildContext context, VoidCallback submitFunction) {
  // set up the buttons
  Widget cancelButton = TextButton(
    child: Text("确定"),
    onPressed: () {
      submitFunction();
      Navigator.pop(context);
    },
  );
  Widget continueButton = TextButton(
    child: Text("取消"),
    onPressed: () {
      Navigator.pop(context);
    },
  );

  // set up the AlertDialog
  AlertDialog alert = AlertDialog(
    title: Text("是否重置配置"),
    content: Text("重置配置会讲已经修改的配置恢复到默认配置，是否重置?"),
    actions: [
      cancelButton,
      continueButton,
    ],
  );

  // show the dialog
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return alert;
    },
  );
}

void handleArrayByID(
    List<dynamic> arr, Map<String, dynamic> setArr, String Key) {
  var BASLIST = [];
  if (arr.isNotEmpty) {
    for (var element in arr) {
      BASLIST.add([element['id'], element]);
    }
  }
  setArr[Key.toString()] = BASLIST;

  try {
    print(
        "=======================================>>>>>>>>>>>>>>>>> jsonEncode " +
            Key +
            " start");
    jsonEncode(setArr);
    print(
        "=======================================>>>>>>>>>>>>>>>>> jsonEncode " +
            Key +
            " end");
  } catch (e) {
    print(e);
  }
}

List<String> passDeviceIDs = [];
var passDeviceList = [];
bool deviceConfigCheck(typeItem) {
  bool pass = false;
  DeviceConfig base = typeItem['baseObject'];
  for (var element in typeItem['list']) {
    element.removeWhere((key, value) => key == 'comments');
    var itemType = element['channel'];
    if (itemType == '') {
      pass = true;
      SmartDialog.showToast(element['name'] + '属性配置错误');
      return pass;
    }
    if (itemType == 'IO' || itemType == 'bacnet') {
      for (var requiredelement in base.getrequiredList()) {
        pass = element[requiredelement.key]['device'] == '' ||
            element[requiredelement.key]['type'] == '' ||
            element[requiredelement.key]['address'] == '';
        if (pass) {
          SmartDialog.showToast(element['name'] + '属性配置错误');
          return pass;
        }
      }
    }
    if (itemType == 'Zigbee') {
      pass = element['Mac'] == '' || element['endpoint'] == '';
      if (pass) {
        SmartDialog.showToast(element['name'] + '地址配置错误');
        return pass;
      }
    }
    if (itemType == 'Serial485') {
      pass = element['bus'] == '' || element['address'] == '';
      if (pass) {
        SmartDialog.showToast(element['name'] + '地址配置错误');
        return pass;
      }
    }
    passDeviceIDs.add(element['id']);
    passDeviceList.add([element['id'], element]);
  }
  return pass;
}

bool sceneListConfigCheck(typeItem) {
  bool pass = false;
  for (var element in typeItem['targets']) {
    if (passDeviceIDs.indexOf(element['name']) == -1) {
      pass = true;
      SmartDialog.showToast(typeItem['name'] + '场景配置错误');
      return pass;
    }
  }
  return pass;
}

Future<bool?> showConfirm(context, tip) async {
  return await showDialog<bool>(
    context: context,
    barrierDismissible: false, // user must tap button!
    builder: (BuildContext context) {
      return AlertDialog(
        title: Text('提示'),
        content: SingleChildScrollView(
          child: Column(
            children: <Widget>[
              Text(tip),
            ],
          ),
        ),
        actions: <Widget>[
          TextButton(
            child: Text('确定'),
            onPressed: () {
              Navigator.of(context).pop(true);
            },
          ),
          TextButton(
            child: Text('取消'),
            onPressed: () {
              Navigator.of(context).pop(false);
            },
          ),
        ],
      );
    },
  );
}
