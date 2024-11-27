import 'dart:convert';
import 'dart:ui';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:kong/views/page/Class/deviceTypeList.dart';

showAlertDialog(BuildContext context, VoidCallback submitFunction) {
  // set up the buttons
  Widget cancelButton = TextButton(
    child: const Text("determine").tr(),
    onPressed: () {
      submitFunction();
      Navigator.pop(context);
    },
  );
  Widget continueButton = TextButton(
    child: const Text("cancel").tr(),
    onPressed: () {
      Navigator.pop(context);
    },
  );

  AlertDialog alert = AlertDialog(
    title: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text('resetconfig').tr(),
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
      child: Center(
        child: Text('resetconfig.tip').tr(),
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
                    submitFunction();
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
        "=======================================>>>>>>>>>>>>>>>>> jsonEncode $Key start");
    jsonEncode(setArr);
    print(
        "=======================================>>>>>>>>>>>>>>>>> jsonEncode $Key end");
  } catch (e) {
    print(e);
  }
}

showDIvToast(text) {
  SmartDialog.show(
      builder: (_) {
        return Container(
          height: 80,
          width: 180,
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: Color.fromRGBO(0, 0, 0, 0.6),
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: Text(
            text,
            style: const TextStyle(color: Colors.white),
          ),
        );
      },
      displayTime: const Duration(seconds: 5),
      animationType: SmartAnimationType.fade);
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
      showDIvToast(element['name'] + '尚未配置设备通道');
      return pass;
    }
    if (itemType == 'IO' || itemType == 'bacnet') {
      for (var requiredelement in base.getrequiredList()) {
        pass = element[requiredelement.key]['device'] == '' ||
            element[requiredelement.key]['type'] == '' ||
            element[requiredelement.key]['address'] == '';
        if (pass) {
          showDIvToast(element['name'] + '属性配置错误');
          return pass;
        }
      }
    }
    if (itemType == 'Zigbee') {
      pass = element['Mac'] == '' || element['endpoint'] == '';
      if (pass) {
        showDIvToast(element['name'] + '地址配置错误');
        return pass;
      }
    }
    if (itemType == 'Serial485') {
      pass = element['bus'] == '' ||
          element['address'] == '' ||
          element['Model'] == '' ||
          element['Model'] == '-';
      if (pass) {
        showDIvToast(element['name'] + '属性配置错误');
        return pass;
      }
      if (element['relay'] != null) {
        pass = element['relay']['property'] == '' ||
            element['relay']['property'] == '-';
        if (pass) {
          showDIvToast(element['name'] + '属性配置错误');
          return pass;
        }
      }
    }
    passDeviceIDs.add(element['id']);
    passDeviceList.add([element['id'], element]);
  }
  return pass;
}

bool sceneListConfigCheck(typeItem) {
  bool pass = false;
  if (typeItem['name'] == '' || typeItem['targets'].isEmpty) {
    showDIvToast(typeItem['name'] + '场景配置错误');
    return true;
  }
  for (var element in typeItem['targets']) {
    if (!passDeviceIDs.contains(element['name'])) {
      pass = true;
      showDIvToast(typeItem['name'] + '场景配置错误');
      return pass;
    }
  }
  return pass;
}

bool inputListConfigCheck(typeItem) {
  bool pass = false;
  if (typeItem['funtion'] == '' ||
      typeItem['input'].isEmpty ||
      typeItem['output'].isEmpty) {
    showDIvToast('面板配置错误');
    return true;
  }
  for (var element in typeItem['input']) {
    if (element['channel'] == 'Zigbee') {
      if (element['Mac'] == '' ||
          element['endpoint'] == '' ||
          element['Mac'] == null ||
          element['endpoint'] == null) {
        showDIvToast('面板属性配置缺失');
        return true;
      }
    }

    if (element['channel'] == 'IO') {
      if (element['device'].toString() == '0' ||
          element['address'].toString() == '0') {
        showDIvToast('面板输入属性配置缺失');
        return true;
      }
    }

    if (element['channel'] == 'Serial485') {
      if (element['device'].toString() == '0' ||
          element['address'].toString() == '0' ||
          element['Model'].toString() == '' ||
          element['property'].toString() == '') {
        showDIvToast('面板输入属性配置缺失');
        return true;
      }
    }
  }
  for (var element in typeItem['output']) {
    if (element['name'].isEmpty) {
      showDIvToast('面板输出配置错误');
      return true;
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
        title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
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
          child: Center(
            child: Text(tip),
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
                          backgroundColor:
                              MaterialStateProperty.all(Colors.white),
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
    },
  );
}
