import 'dart:async';
import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_nfc_kit/flutter_nfc_kit.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:kong/views/page/NFC/page/connect/connectModel.dart';
import 'package:kong/views/page/NFC/page/connect/unit.dart';

import '../../nfcConfig/nfcConfigForm.dart';
import 'connect.dart';

String iosOnly_nfcBackConfig = '';
bool iosOnly_isWriteFinsh = false;
String iosOnly_sendUptime = '';
int iosOnly_getConfigTime = 0;
var iosOnly_upflag;
initiosStatus() {
  iosOnly_nfcBackConfig = '';
  iosOnly_isWriteFinsh = false;
  iosOnly_sendUptime = '';
  iosOnly_getConfigTime = 0;
  iosOnly_upflag = null;

  NFCConnectPageState.connectStatus.value = 1;
  NFCConnectPageState.reset();
}

Future<void> iosOnlyReadSensorios(context, isAutoComply) async {
  if (ErrorTime == 100) {
    return;
  }
  if (iosOnly_getConfigTime > 10) {
    initiosStatus();
    return;
  }
  NFCConnectPageState.connectStatus.value = 99;
  try {
    String backString = '';
    if (iosOnly_nfcBackConfig == '') {
      print("开始读取");

      NFCAvailability isNFCAvailability = await FlutterNfcKit.nfcAvailability;
      print("isNFCAvailability: $isNFCAvailability");

      await FlutterNfcKit.poll(
          iosAlertMessage: tr("nfcreadtitle"),
          timeout: const Duration(seconds: 60 * 5));

      // List tag = await FlutterNfcKit.readNDEFRecords();
      // print("tag:  $tag");

      Uint8List back = await iosOnly_Ultra_ReadAll();
      backString = iosOnly_NFC_data_read(back);
      print(back);
      iosOnly_nfcBackConfig = backString;

      try {
        var data = json.decode(backString);
        String model = data['model'] ?? '';

        if (!toReadTheSensorType.contains(model)) {
          FlutterNfcKit.finish(iosAlertMessage: tr('nfc.readsuccess'));
          if (isAutoComply) {
            data['eth']['dhcp'] = 0;
            data['wifi']['on'] = 1;
            data['wifi']['ap']['authmode'] = 0; //修改WiFi加密模式

            // 获取当前时间对象
            DateTime now = DateTime.now();
            //获取当前时间的年
            int year = now.year;
            //获取当前时间的月
            String month = TimeCheck(now.month);
            //获取当前时间的日
            String day = TimeCheck(now.day);
            //获取当前时间的时
            String hour = TimeCheck(now.hour);
            //获取当前时间的分
            String minute = TimeCheck(now.minute);
            //获取当前时间的秒
            String millisecond = TimeCheck(now.millisecond);
            data['uptime'] = "$year$month$day$hour$minute$millisecond";
            String send = json.encode(data);
            bool isWriteFinsh = await iosOnly_toCompletedWriteTheJSON(send);
            print("isWriteFinsh: $isWriteFinsh");
            if (!isWriteFinsh) {
              if (iosOnly_getConfigTime < 10) {
                iosOnly_getConfigTime++;
                FlutterNfcKit.finish(iosAlertMessage: tr('writererror'));
                await Future.delayed(const Duration(seconds: 1), () {
                  print('获取环境值间隔');
                });
                await iosOnlyReadSensorios(context, isAutoComply);
              } else {
                initiosStatus();
                await FlutterNfcKit.finish(iosErrorMessage: tr('writererror'));
              }
            } else {
              await FlutterNfcKit.finish(
                  iosAlertMessage: tr("nfcupdatasuccess"));
              Navigator.of(context).pop();
            }
          } else {
            // await FlutterNfcKit.finish(iosAlertMessage: tr("nfcrgetconfig"));
            print("backString: $backString");
            NFCConnectPageState.reset();
            var dataBack = await Get.to(nfcConfigEditForm(
              JsonString: backString,
              isOnLine: true,
            ));
            if (dataBack != null) {
              NFCConnectPageState.connectStatus.value = 7;
              iosOnlytryToWirteJsonTime = 0;
              iosOnlytryToWirteJson(dataBack, context);
            }
          }
          return;
        } else {
          SmartDialog.showLoading(msg: tr("loading"));
          await Future.delayed(const Duration(seconds: 10), () {});

          await FlutterNfcKit.finish(iosAlertMessage: tr('nfcrgetenvironment'));

          await Future.delayed(const Duration(seconds: 4), () {
            SmartDialog.dismiss();
          });
        }
      } catch (e) {}
    } else {
      backString = iosOnly_nfcBackConfig;
    }

    if (!iosOnly_isWriteFinsh) {
      await FlutterNfcKit.poll(
          iosAlertMessage: tr("nfcrupconfig"),
          timeout: const Duration(seconds: 2));
      var data = json.decode(backString);
      // 获取当前时间对象
      DateTime now = DateTime.now();
      //获取当前时间的年
      int year = now.year;
      //获取当前时间的月
      String month = TimeCheck(now.month);
      //获取当前时间的日
      String day = TimeCheck(now.day);
      //获取当前时间的时
      String hour = TimeCheck(now.hour);
      //获取当前时间的分
      String minute = TimeCheck(now.minute);
      //获取当前时间的秒
      String millisecond = TimeCheck(now.millisecond);
      data['uptime'] = "$year$month$day$hour$minute$millisecond".toString();
      iosOnly_sendUptime = "$year$month$day$hour$minute$millisecond".toString();
      data['WR'] = 0;
      iosOnly_upflag = data['upflag'].toString();
      data['upflag'] = int.parse(data['upflag'].toString()) + 1;

      String send = json.encode(data);
      iosOnly_isWriteFinsh = await iosOnly_toCompletedWriteTheJSON(send);
      print('iosOnly_isWriteFinsh: $iosOnly_isWriteFinsh');
      if (iosOnly_isWriteFinsh) {
        FlutterNfcKit.finish(iosAlertMessage: tr('writersuccess'));
      } else {
        iosOnly_getConfigTime++;
        FlutterNfcKit.finish(iosAlertMessage: tr('writererror'));
        SmartDialog.showLoading(msg: tr("loading"));
        await Future.delayed(const Duration(seconds: 2), () {
          SmartDialog.dismiss();
        });
        await iosOnlyReadSensorios(context, isAutoComply);
      }
      await Future.delayed(const Duration(seconds: 2), () {
        print('写入成功间隔');
      });
    }

    await FlutterNfcKit.poll(
        iosAlertMessage: tr("nfcrgetenvironmentpoll"),
        timeout: const Duration(seconds: 1));
    Uint8List back = await iosOnly_Ultra_ReadAll();
    String tillNowString = iosOnly_NFC_data_read(back);
    var tillNowdata = json.decode(tillNowString);
    if (tillNowdata['uptime'].toString() != iosOnly_sendUptime ||
        tillNowdata['upflag'].toString() != iosOnly_upflag) {
      await Future.delayed(const Duration(seconds: 1), () {});
      FlutterNfcKit.finish(iosAlertMessage: tr('nfcrgetenvironmentsuccess'));
      iosEditConfig(tillNowdata, context);
      return;
    } else {
      if (iosOnly_getConfigTime < 10) {
        iosOnly_getConfigTime++;
        FlutterNfcKit.finish(iosAlertMessage: tr('nfcrgetenvironmentempty'));
        await Future.delayed(const Duration(seconds: 2), () {
          print('获取环境值间隔');
        });
        await iosOnlyReadSensorios(context, isAutoComply);
      } else {
        FlutterNfcKit.finish();
        iosEditConfig(tillNowdata, context);
      }
    }
  } catch (e) {
    print('$e'); // Prints after 1 second.

    await FlutterNfcKit.finish();
    SmartDialog.showLoading(
        clickMaskDismiss: true, builder: (_) => const secondscount());
    iosOnly_getConfigTime++;
    print(
        'iosOnly_nfcBackConfig : $iosOnly_nfcBackConfig'); // Prints after 1 second.
    iosOnly_nfcBackConfig = "";
    print("FlutterNfcKit.finish");
    await Future.delayed(const Duration(seconds: 10), () async {
      print('One second has passed.'); // Prints after 1 second.
      iosOnly_nfcBackConfig = "";
      SmartDialog.dismiss();
      // await iosOnlyReadSensorios(context, isAutoComply);
      NFCConnectPageState.connectStatus.value = 1;
    });

    print("iosOnlyReadSensorios");
  }
}

class secondscount extends StatefulWidget {
  const secondscount({super.key});

  @override
  State<secondscount> createState() => _MyWidgetState();
}

class _MyWidgetState extends State<secondscount> {
  late Timer _timer;
  int _countdown = 10;

  @override
  void initState() {
    super.initState();
    startCountdown();
  }

  void startCountdown() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_countdown > 0) {
        setState(() {
          _countdown--;
        });
      } else {
        _timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 120,
      height: 120,
      decoration: new BoxDecoration(
        color: Colors.black,
        //设置四周圆角 角度
        borderRadius: BorderRadius.all(Radius.circular(15.0)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            "$_countdown s",
            style: const TextStyle(color: Colors.white),
          ),
          const Text("等待服务重启", style: TextStyle(color: Colors.white))
        ],
      ),
    );
  }
}

int iosOnlytryToWirteJsonTime = 0;

iosEditConfig(finallyData, context) async {
  ErrorTime = 100;
  finallyData['WR'] = 1;
  var dataBack = await Get.to(nfcConfigEditForm(
    JsonString: json.encode(finallyData),
    isOnLine: iosOnly_getConfigTime < 10,
  ));
  if (dataBack != null) {
    NFCConnectPageState.connectStatus.value = 7;
    iosOnlytryToWirteJsonTime = 0;
    iosOnlytryToWirteJson(dataBack, context);
  }
}

String needSend = '';
iosOnlytryToWirteJsonRe(context) async {
  iosOnlytryToWirteJson(needSend, context);
}

iosOnlytryToWirteJson(send, context) async {
  needSend = send;
  SmartDialog.showLoading(msg: tr("nfclogining"));
  await Future.delayed(const Duration(seconds: 2), () {
    SmartDialog.dismiss();
  });
  try {
    await FlutterNfcKit.poll(
        iosMultipleTagMessage: tr("nfctipiosMultipleTagMessage"),
        iosAlertMessage: tr("nfctipiosAlertMessage"));
    bool isWriteFinsh = false;
    if (send != '') {
      isWriteFinsh = await iosOnly_toCompletedWriteTheJSON(send);
      if (!isWriteFinsh) {
        try {
          if (iosOnlytryToWirteJsonTime < 10) {
            iosOnlytryToWirteJsonTime++;
            FlutterNfcKit.finish();
            await Future.delayed(const Duration(seconds: 1), () {});
            await iosOnlytryToWirteJson(send, context);
          } else {
            await FlutterNfcKit.finish(iosAlertMessage: tr("nfcupdataerror"));
          }
          return;
        } catch (e) {
          print('释放NFC资源失败：${e}');
        }
        await Future.delayed(const Duration(seconds: 2));
      } else {
        await FlutterNfcKit.finish(iosAlertMessage: tr("nfcupdatasuccess"));
        Navigator.of(context).pop();
      }
    }
  } catch (e) {
    await FlutterNfcKit.finish();
    print(e);
  }
}

// ignore: non_constant_identifier_names
String TimeCheck(value) {
  return value < 10 ? '0$value' : value.toString();
}

/// 交互流程方法
iosOnly_toCompletedWriteTheJSON(jsonString) async {
  bool isCompleted = false;
  try {
    /**
   * 写入配置
   */
    FlutterNfcKit.setIosAlertMessage(tr('nfctipiosAlertMessage'));
    List<int> result =
        await iosOnly_Ultra_WriteAll(Uint8List.fromList(jsonString.codeUnits));
    if (result.isNotEmpty) {
      isCompleted = true;
      return isCompleted;
    }
    ;
  } catch (e) {}
  return isCompleted;
}

/// NFC写入JSON
Future<List<int>> iosOnly_Ultra_WriteAll(Uint8List arrybuff) async {
  int startTime = DateTime.now().millisecondsSinceEpoch;
  print('NFC写入JSON ：${startTime}');
  Uint8List sendBuff = Uint8List(6);
  //添加混淆
  // print(arrybuff.length.toString() + '添加混淆: $arrybuff');
  List<int> i = arrybuff;
  print(i.toString());
  int randomByte = 18;
  // 遍历数组并将数组元素和随机字节进行异或运算
  for (int i = 0; i < arrybuff.length; i++) {
    arrybuff[i] = arrybuff[i] ^ randomByte;
  }
  Uint8List allArrybuff = Uint8List.fromList([randomByte, ...arrybuff]);
  // print('添加混淆后: $allArrybuff');
  List<int> ia = allArrybuff;
  print(ia.toString());
  /**
   * 组装NFC——heard
   */
  Uint8List headerBuff = iosOnly_NFC_data_write(allArrybuff);
  List<int> buff = [...headerBuff, ...allArrybuff];
  int blocknum = ((buff.length + 3)! / 4).toInt();
  int Address = 4;
  List<int> receBitlen = [];
  int finishBlock = 0;
  if (blocknum > 255) blocknum = 255;
  try {
    for (int i = 0; i < blocknum; i++) {
      sendBuff[0] = 0xA2;
      sendBuff[1] = Address++;
      int buffStart = i * 4;
      for (int buffSet = 0; buffSet < 4; buffSet++) {
        sendBuff[buffSet + 2] =
            buff.length <= buffStart + buffSet ? 0 : buff[buffStart + buffSet];
      }
      Uint8List receBuff = await FlutterNfcKit.transceive(sendBuff,
          timeout: const Duration(milliseconds: 150));
      receBitlen = [...receBitlen, ...receBuff];
      finishBlock++;
    }
  } catch (e) {
    print(e);
    return [];
  }
  print(
      'NFC写入JSON:  耗时（ ${(DateTime.now().millisecondsSinceEpoch - startTime) / 1000}）');
  return receBitlen;
}

/// NFC写入编辑头部信息
Uint8List iosOnly_NFC_data_write(Uint8List arr) {
  // print('NFC写入编辑头部信息');
  Uint8List buf = Uint8List(16);
  int i = 0;
  buf[i++] = 0x03;
  int payloadLenBytes = arr.length + 3;

  /** 头部各参数长度参数 */
  int datLenAll = payloadLenBytes > 254 ? 3 : 1; //datlen
  int TNFLen = 1;
  int RecordTypeLen = 1;
  int payloadLen = payloadLenBytes > 254 ? 4 : 1;
  int allDataLen = TNFLen + RecordTypeLen + payloadLen + 1 + payloadLenBytes;

  int sr = arr.length > 254 ? 1 : 0;
  if (arr.length > 254) {
    Uint8List datLen = Uint8List(2);
    buf[i++] = 0xff;
    datLen[0] = buf[i++] = (allDataLen >> 8) & 0xff;
    datLen[1] = buf[i++] = allDataLen & 0xff;

    String datLenHex = HexUtils.uint8ToHex(datLen);
  } else {
    buf[i++] = allDataLen & 0xff;
  }

  String srString = payloadLenBytes > 254 ? "0" : "1";
  String TNFString = "110${srString}0001";
  buf[i] = int.parse(TNFString);

  i++;
  buf[i++] = 1;
  if (sr != 1) {
    buf[i++] = payloadLenBytes & 0x00ff;
  } else {
    buf[i++] = (payloadLenBytes >> 24) & 0x00ff;
    buf[i++] = (payloadLenBytes >> 16) & 0x00ff;
    buf[i++] = (payloadLenBytes >> 8) & 0x00ff;
    buf[i++] = payloadLenBytes & 0x00ff;
  }
  buf[i++] = 'T'.codeUnits[0]; /*0x54*/

  buf[i++] = 2; //lang_len
  buf[i++] = 'c'.codeUnits[0];
  buf[i++] = 'n'.codeUnits[0];
  return buf.sublist(0, i);
}

/// NFC读取JSON
Future<Uint8List> iosOnly_Ultra_ReadAll() async {
  int startTime = DateTime.now().millisecondsSinceEpoch;
  Uint8List sendBuff = Uint8List(2);
  int blocknum = 222;
  Uint8List back = Uint8List(888);
  int k = 0;
  int Address = 4;
  try {
    for (int i = 0; i <= 216; i += 4) {
      sendBuff[0] = 0x30;
      sendBuff[1] = Address;
      Uint8List BACKAWAIT = await FlutterNfcKit.transceive(sendBuff,
          timeout: const Duration(milliseconds: 100));
      for (int start = 0; start < 16; start++) {
        back[i * 4 + start] = BACKAWAIT[start];
      }
      print(BACKAWAIT);
      Address += 4;
    }
  } catch (e) {
    throw 'NFC read error $e';
  }

  return Uint8List.fromList(back);
}

/// NFC读取解析
String iosOnly_NFC_data_read(Uint8List arry) {
  Uint8List nfcHeader = arry.sublist(0, 16);
  int i = 0;
  int dataLength = 0;
  int payloadLen = 0;
  int payload = 0;
  int ID = 0;
  if (nfcHeader[i++] == 0x003) {
    if (nfcHeader[i] == 0xff) {
      Uint8List datLen = Uint8List(2);
      i++;
      datLen[0] = nfcHeader[i++];
      datLen[1] = nfcHeader[i++];
      String datLenHex = HexUtils.uint8ToHex(datLen);
      dataLength = HexUtils.hexToInt(datLenHex);
    } else {
      Uint8List datLen = Uint8List(1);
      datLen[0] = nfcHeader[i++];
      String datLenHex = HexUtils.uint8ToHex(datLen);
      dataLength = HexUtils.hexToInt(datLenHex);
    }
    int TNF = nfcHeader[i++];
    String TNFbinary = TNF.toRadixString(2);
    if (TNFbinary[3] == "0") {
      payloadLen = 4;
    } else {
      payloadLen = 1;
    }
    Uint8List RecordTypeLen = Uint8List(1);
    RecordTypeLen[0] = nfcHeader[i++];

    Uint8List payloadUint8 = Uint8List(payloadLen);
    for (int payloadBty = 0; payloadBty < payloadLen; payloadBty++) {
      payloadUint8[payloadBty] = nfcHeader[i++];
    }
    String payloadHex = HexUtils.uint8ToHex(payloadUint8);
    payload = HexUtils.hexToInt(payloadHex);

    Uint8List IDLen = Uint8List(1);
    IDLen[0] = nfcHeader[i++];
    String IDHex = HexUtils.uint8ToHex(IDLen);
    ID = HexUtils.hexToInt(IDHex);
  }
  String jsonString = "";
  try {
    Uint8List payloadData = arry.sublist(i + 3, i + payload);
    int randomByte = payloadData[0];
    for (int i = 1; i < payloadData.length; i++) {
      payloadData[i] = payloadData[i] ^ randomByte;
    }
    Uint8List allArrybuff = Uint8List.fromList(payloadData.sublist(1));
    jsonString = String.fromCharCodes(allArrybuff).trim();
  } catch (e) {
    print('iosOnly_NFC_data_read error ${e}');
  }
  return jsonString;
}
