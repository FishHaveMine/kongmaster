import 'dart:async';
import 'dart:convert';
import 'dart:ffi';
import 'dart:typed_data';

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_nfc_kit/flutter_nfc_kit.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:kong/views/page/File/index.dart';
import 'package:kong/views/page/File/nfcConfigLocalList.dart';
import 'package:ndef/ndef.dart' as ndef;
import 'package:url_launcher/url_launcher.dart';

import '../../mockData/nfcWifiMockDate.dart';
import 'nfcConfig/nfcConfigForm.dart';
import 'unit.dart';

class nfcDemo extends StatefulWidget {
  const nfcDemo({super.key});
  @override
  State<nfcDemo> createState() => _nfcDemoState();
}

class _nfcDemoState extends State<nfcDemo> {
  Map<String, int> JosnStringMap = {};
  late Timer _timer;
  List<String> JosnString = [];

  void readNfc() async {
    print('start readNfc');
    try {
      Uint8List readSN_0x04 = await Ultra_ReadAll();
      print("读取到0x04：${readSN_0x04}");
      String s = new String.fromCharCodes(readSN_0x04);
      print(s);
    } catch (e) {
      print(e);
    }
  }

  @override
  void initState() {
    super.initState();
  }

  void addList(Json_String) {
    SmartDialog.dismiss();
    setState(() {
      try {
        var data = json.decode(Json_String);
        String MAC = getTaskScreen(data!['eth']['mac']);
        if (JosnStringMap.containsKey(MAC)) {
          int index = JosnStringMap[MAC]!;
          JosnString[index - 1] = Json_String.toString();
        } else {
          JosnString.add(Json_String.toString());
          JosnStringMap[MAC] = JosnString.length;
        }
        SmartDialog.showToast(tr('nfc.readsuccess'));
      } catch (e) {
        SmartDialog.showToast(tr('nfc.readerror'));
      }
    });
  }

  void deleteList(index) {
    var data = json.decode(this.JosnString[index]);
    String MAC = getTaskScreen(data!['eth']['mac']);
    setState(() {
      JosnString.removeAt(index);
      JosnStringMap.remove(MAC);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: Scaffold(
            body: this.JosnString.length == 0
                ? Container(
                    child: Center(
                      child: Text('nfc.clicktip').tr(),
                    ),
                  )
                : ListView.builder(
                    itemCount: this.JosnString.length,
                    itemBuilder: (BuildContext context, int index) {
                      return ListTile(
                        title: NFCcard(
                            JsonString: this.JosnString[index],
                            onDelect: () => deleteList(index)),
                      );
                    },
                  ),
            floatingActionButton:
                Column(mainAxisAlignment: MainAxisAlignment.end, children: [
              FloatingActionButton(
                heroTag: 'ConfirmNFC',
                tooltip: tr('nfc.read'),
                onPressed: () async {
                  toPass(() => readNfc());
                },
                child: Icon(Icons.reply_all_rounded),
                backgroundColor: Colors.green,
              ),
              SizedBox(
                width: 20,
                height: 20,
              ),
              FloatingActionButton(
                heroTag: 'ConfirmTest',
                tooltip: tr('nfc.toSetThePassWord'),
                onPressed: () async {
                  // clearError();
                  toPass(() => toSetThePassWord());
                  // toPass(() => readNfc());
                },
                child: Icon(Icons.password_outlined),
                backgroundColor: Colors.yellow,
              ),
              SizedBox(
                width: 20,
                height: 20,
              ),
              FloatingActionButton(
                heroTag: 'ConfirmTest',
                tooltip: tr('nfc.sendCodeToNfc'),
                onPressed: () async {
                  // clearError();
                  toPass(() => sendCodeToNfc(nfcMock));
                  // toPass(() => readNfc());
                },
                child: Icon(Icons.send_to_mobile_rounded),
                backgroundColor: Colors.red,
              ),
              SizedBox(
                width: 20,
                height: 20,
              ),
              FloatingActionButton(
                heroTag: 'ConfigListShow',
                tooltip: tr('nfc.nfcConfigList'),
                onPressed: () async {
                  var dataBack = await Get.to(nfcConfigList());
                  print(dataBack);
                },
                child: Icon(Icons.contact_page_outlined),
                backgroundColor: Theme.of(context).colorScheme.secondary,
              )
            ])));
  }
}

class NFCcard extends StatefulWidget {
  NFCcard({
    super.key,
    required this.JsonString,
    required this.onDelect,
  });
  late final VoidCallback onDelect;
  String JsonString;
  @override
  State<NFCcard> createState() => _NFCcardState();
}

class _NFCcardState extends State<NFCcard> {
  late Map<String, dynamic> configItem;
  @override
  void initState() {
    super.initState();
    configItem = json.decode(widget.JsonString);
  }

  void refreshJson(value) {
    setState(() {
      configItem = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Card(
        elevation: 10,
        margin: EdgeInsets.fromLTRB(15, 10, 15, 15),
        child: Padding(
            padding: EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              verticalDirection: VerticalDirection.down,
              textDirection: TextDirection.ltr,
              children: [
                Text('MAC:' + getTaskScreen(configItem['eth']['mac'])),
                Padding(padding: EdgeInsets.all(5)),
                Text('IP:' + getTaskScreen(configItem['eth']['ip'])),
                Padding(padding: EdgeInsets.all(5)),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  alignment: WrapAlignment.center,
                  runAlignment: WrapAlignment.center,
                  children: [
                    Container(
                      width: 120.w,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30))),
                        icon: Icon(Icons.edit),
                        label: Text("nfc.edit").tr(),
                        onPressed: () async {
                          var dataBack = await Get.to(nfcConfigEditForm(
                              JsonString: json.encode((configItem)),isOnLine: true,));
                          if (dataBack != null) {
                            refreshJson(json.decode(dataBack));
                          }
                        },
                      ),
                    ),
                    Container(
                      width: 120.w,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30))),
                        icon: Icon(Icons.delete_forever),
                        label: Text("nfc.delete").tr(),
                        onPressed: () {
                          widget.onDelect();
                        },
                      ),
                    ),
                    Container(
                      width: 340.w,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30))),
                        icon: Icon(Icons.send),
                        label: Text("nfc.send").tr(),
                        onPressed: () {
                          clearError();
                          toPass(() => sendCodeToNfc(configItem));
                        },
                      ),
                    ),
                  ],
                )
              ],
            )));
  }
}

///数组转字符串
String getTaskScreen(List list) {
  String str = '';
  list.forEach((f) {
    if (str == '') {
      str = "$f";
    } else {
      str = "$str" "," "$f";
    }
  });
  return str;
}
