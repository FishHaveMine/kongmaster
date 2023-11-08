import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:app_settings/app_settings.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:kong/unit/confirm.dart';
import 'package:kong/views/page/NFC/page/ddssettting/index.dart';
import 'package:wifi_iot/wifi_iot.dart';

import '../../nfcConfig/nfcConfigForm.dart';
import 'com/resultConfirm.dart';
import 'com/sending.dart';
import 'package:flutter/services.dart';
import 'package:flutter_nfc_kit/flutter_nfc_kit.dart';
import './connect.dart';
import 'unit.dart';

/**
 * 提示弹框：
 * bool back = ResultConfirm.show(context, false);
   if (back) {
     NFCConnectPage().reset();
   }
 * 
 * ErrorTime    NFC下发检测错误次数
 * dataBack     NFC WiFi配置页面返回数据
 */
int ErrorTime = 0;
String dataBack = "";
bool isInAppUseingNFC = false;

/// 数组合并方法
_memcpy(toArry, toArryStart, fromArry, fromStart, length) {
  for (var i = 0; i < length; i++) {
    toArry[toArryStart + i] = fromArry[fromStart + i];
  }
}

/**
 * -----------------------  NFC 读取 / 下发  -----------------------
 */

/// NFC读取JSON
Future<Uint8List> _Ultra_ReadAll() async {
  int startTime = DateTime.now().millisecondsSinceEpoch;
  Uint8List send_buff = Uint8List(2);
  int blocknum = 222;
  int maxNum = (blocknum.toInt() * 16).toInt();
  Uint8List back = Uint8List(888);
  int k = 0;
  int Address = 4;
  // try {
  //   //获取头部信息
  //   send_buff[0] = 0x30;
  //   send_buff[1] = 0;
  //   Uint8List BACKAWAIT = await FlutterNfcKit.transceive(send_buff,
  //       timeout: const Duration(milliseconds: 150));
  //   String datLenHex = '';
  //   if (BACKAWAIT[1] == 0xff) {
  //     Uint8List datLen = Uint8List(1);
  //     datLen[0] = BACKAWAIT[3] == 0xff ? BACKAWAIT[4] : BACKAWAIT[3];
  //     blocknum = datLen[0];
  //   } else {
  //     Uint8List datLen = Uint8List(1);
  //     datLen[0] = BACKAWAIT[1];
  //     blocknum = datLen[0];
  //   }
  // } catch (e) {}
  Future.delayed(const Duration(milliseconds: 150), () {
    print('One second has passed.'); // Prints after 1 second.
  });
  // String result = "";
  try {
    int finishBlock = 0;
    for (int i = 0; i < 220; i += 4) {
      send_buff[0] = 0x30;
      send_buff[1] = Address;
      int startTimekid = DateTime.now().millisecondsSinceEpoch;
      //[3, 255, 2, 193, 193, 1, 0, 0, 2, 186, 84, 2, 99, 110, 123, 34]
      // 0   1   2  3    4
      Uint8List BACKAWAIT = await FlutterNfcKit.transceive(send_buff,
          timeout: const Duration(milliseconds: 150));
      print('开始读取Address: ${Address} 返回:${BACKAWAIT.length} 返回:${BACKAWAIT}');
      String s = new String.fromCharCodes(BACKAWAIT.sublist(0, 4));
      // print("Address:${Address}    ${BACKAWAIT}   ${s}");
      // result = result + s;
      print(
          '开始读取Address: ${Address} 完成  耗时（${(DateTime.now().millisecondsSinceEpoch - startTimekid)}）');
      finishBlock++;
      sendingPresent.changePresent(((i / 220) * 100).toInt());
      for (int start = 0; start < 16; start++) {
        back[i * 4 + start] = BACKAWAIT[start];
      }
      Address += 4;
    }
  } catch (e) {
    ErrorTime++;
    throw 'NFC read error';
  }
  print(
      '耗时统计 NFC读取JSON ErrorTime:${ErrorTime}:  耗时（${(DateTime.now().millisecondsSinceEpoch - startTime) / 1000}）s');
  return Uint8List.fromList(back);
}

Future<Uint8List> Ultra_ReadAll() async {
  print('NFC读取JSON');
  Uint8List back = await _Ultra_ReadAll();
  return Uint8List.fromList(back);
}

/// NFC读取单条指令
Future<List<int>> _Ultra_Read(int blockAddress, int length) async {
  print('NFC读取单条指令');
  Uint8List send_buff = Uint8List(2);
  double blocknum = (length + 15) / 16;
  int maxNum = (blocknum.toInt() * 16).toInt();
  List<int> back = [];
  int k = 0;
  int Address = blockAddress;
  try {
    for (int i = 0; i < blocknum.toInt(); i++) {
      // print("Address:${Address}");
      send_buff[0] = 0x30;
      send_buff[1] = Address;
      Uint8List BACKAWAIT = await FlutterNfcKit.transceive(send_buff);
      back = [...back, ...BACKAWAIT];
      Address += 0x04;
    }
  } catch (e) {
    print(
        '---------------- _Ultra_Read blockAddress: ${blockAddress} error ----------------');
    print(e);
  }
  return back;
}

/// NFC读取解析
String _NFC_data_read(Uint8List arry) {
  // print('NFC读取解析');
  Uint8List nfc_header = arry.sublist(0, 16);
  print('nfc_header : ${nfc_header}');
  int i = 0;
  int dataLength = 0;
  int payload_len = 0;
  int payload = 0;
  int ID = 0;
  if (nfc_header[i++] == 0x003) {
    if (nfc_header[i] == 0xff) {
      Uint8List datLen = Uint8List(2);
      i++;
      datLen[0] = nfc_header[i++];
      datLen[1] = nfc_header[i++];
      String datLenHex = HexUtils.uint8ToHex(datLen);
      dataLength = HexUtils.hexToInt(datLenHex);
      // print("datLenHex(${datLenHex}):${HexUtils.hexToInt(datLenHex)}");
    } else {
      Uint8List datLen = Uint8List(1);
      datLen[0] = nfc_header[i++];
      String datLenHex = HexUtils.uint8ToHex(datLen);
      dataLength = HexUtils.hexToInt(datLenHex);
    }
    int TNF = nfc_header[i++];
    String TNFbinary = TNF.toRadixString(2);
    if (TNFbinary[3] == "0") {
      payload_len = 4;
    } else {
      payload_len = 1;
    }
    // print(
    //     "TNF(${TNF})(${TNFbinary}): sr:${TNFbinary[3]} -------> payload_len:${payload_len}");

    Uint8List Record_type_len = Uint8List(1);
    Record_type_len[0] = nfc_header[i++];
    // print("Record_type_len:${Record_type_len}");

    Uint8List payloadUint8 = Uint8List(payload_len);
    for (int payload_bty = 0; payload_bty < payload_len; payload_bty++) {
      payloadUint8[payload_bty] = nfc_header[i++];
    }
    String payloadHex = HexUtils.uint8ToHex(payloadUint8);
    payload = HexUtils.hexToInt(payloadHex);
    // print("payload:${payload}");

    Uint8List ID_len = Uint8List(1);
    ID_len[0] = nfc_header[i++];
    String IDHex = HexUtils.uint8ToHex(ID_len);
    ID = HexUtils.hexToInt(IDHex);
    // print("ID_len:${ID_len}  ID:${ID}");
  }
  String jsonString = "";
  try {
    print(
        "i: ${i}  arry:${arry.length}  dataLength: ${dataLength} ~   payload:${payload}");
    Uint8List payloadData = arry.sublist(i + 3, i + payload);
    int randomByte = payloadData[0];
    // 遍历数组并将数组元素和随机字节进行异或运算
    for (int i = 1; i < payloadData.length; i++) {
      payloadData[i] = payloadData[i] ^ randomByte;
    }
    Uint8List allArrybuff = Uint8List.fromList(payloadData.sublist(1));
    jsonString = String.fromCharCodes(allArrybuff).trim();
    print('_NFC_data_read （${jsonString.length}） success ${jsonString}');
  } catch (e) {
    print('_NFC_data_read error ${e}');
  }
  return jsonString;
}

/// NFC写入编辑头部信息
Uint8List _NFC_data_write(Uint8List arr) {
  // print('NFC写入编辑头部信息');
  Uint8List buf = Uint8List(16);
  int i = 0;
  buf[i++] = 0x03;
  int payload_lenBytes = arr.length + 3;
  print("payload:${payload_lenBytes}");

  /** 头部各参数长度参数 */
  int datLenAll = payload_lenBytes > 254 ? 3 : 1; //datlen
  int TNFLen = 1;
  int Record_type_len = 1;
  int payload_len = payload_lenBytes > 254 ? 4 : 1;
  int all_data_len =
      TNFLen + Record_type_len + payload_len + 1 + payload_lenBytes;
  print('all_data_len: ${all_data_len}');

  int sr = arr.length > 254 ? 1 : 0;
  if (arr.length > 254) {
    Uint8List datLen = Uint8List(2);
    buf[i++] = 0xff;
    datLen[0] = buf[i++] = (all_data_len >> 8) & 0xff;
    datLen[1] = buf[i++] = all_data_len & 0xff;

    String datLenHex = HexUtils.uint8ToHex(datLen);
    // print(
    //     "_NFC_data_write datLenHex(${datLenHex}):${HexUtils.hexToInt(datLenHex)}");
  } else {
    buf[i++] = all_data_len & 0xff;
  }

  String srString = payload_lenBytes > 254 ? "0" : "1";
  String TNFString = "110" + srString + "0001";
  buf[i] = int.parse(TNFString);

  i++;
  buf[i++] = 1;
  if (sr != 1) {
    buf[i++] = payload_lenBytes & 0x00ff;
  } else {
    buf[i++] = (payload_lenBytes >> 24) & 0x00ff;
    buf[i++] = (payload_lenBytes >> 16) & 0x00ff;
    buf[i++] = (payload_lenBytes >> 8) & 0x00ff;
    buf[i++] = payload_lenBytes & 0x00ff;
  }
  buf[i++] = 'T'.codeUnits[0]; /*0x54*/

  buf[i++] = 2; //lang_len
  buf[i++] = 'c'.codeUnits[0];
  buf[i++] = 'n'.codeUnits[0];
  print('_NFC_data_write header: ${buf}');
  return buf.sublist(0, i);
}

/// NFC写入JSON
Future<List<int>> Ultra_WriteAll(Uint8List arrybuff) async {
  int startTime = DateTime.now().millisecondsSinceEpoch;
  print('NFC写入JSON ：${startTime}');
  Uint8List send_buff = Uint8List(6);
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
  Uint8List headerBuff = _NFC_data_write(allArrybuff);
  List<int> buff = [...headerBuff, ...allArrybuff];
  int blocknum = ((buff.length + 3)! / 4).toInt();
  int Address = 4;
  List<int> receBitlen = [];
  int finishBlock = 0;
  if (blocknum > 255) blocknum = 255;
  try {
    for (int i = 0; i < blocknum; i++) {
      send_buff[0] = 0xA2;
      send_buff[1] = Address++;
      int buffStart = i * 4;
      for (int buffSet = 0; buffSet < 4; buffSet++) {
        send_buff[buffSet + 2] =
            buff.length <= buffStart + buffSet ? 0 : buff[buffStart + buffSet];
      }
      Uint8List receBuff = await FlutterNfcKit.transceive(send_buff,
          timeout: const Duration(milliseconds: 150));
      receBitlen = [...receBitlen, ...receBuff];
      finishBlock++;
      sendingPresent.changePresent((((finishBlock / blocknum) * 100)).toInt());
    }
  } catch (e) {
    print(e);
    return [];
  }
  print(
      'NFC写入JSON:  耗时（ ${(DateTime.now().millisecondsSinceEpoch - startTime) / 1000}）');
  return receBitlen;
}

/// NFC写入优先级
Future<List<int>> setCTorCL() async {
  print('NFC写入优先级');
  Uint8List send_buff = Uint8List(6);
  send_buff[0] = 0xA2;
  send_buff[1] = 228;
  send_buff[2] = 0x98;
  send_buff[3] = 0x80;
  send_buff[4] = 0x21;
  send_buff[5] = 0xC6;
  Uint8List receBuff = await FlutterNfcKit.transceive(send_buff,
      timeout: const Duration(milliseconds: 150));
  return receBuff;
}

/// NFC写入单条指令
Future<List<int>> _Ultra_Write(
    int blockAddress, int length, Uint8List buff) async {
  print('NFC写入单条指令');
  Uint8List sendBuff = Uint8List(450);
  List<int> receBitlen = [];
  int k = 0, i, j = 0;
  double blocknum = (length + 3) / 4;
  if (blockAddress < 0x04 || blockAddress > 0xFF) return receBitlen;
  try {
    for (i = 0; i < blocknum.toInt(); i++) {
      sendBuff[k++] = 0xA2;
      sendBuff[k++] = blockAddress++;
      int one_1 = j++;
      int one_2 = j++;
      int one_3 = j++;
      int one_4 = j++;
      sendBuff[k++] = buff.length <= one_1 ? 0x00 : buff[one_1];
      sendBuff[k++] = buff.length <= one_2 ? 0x00 : buff[one_2];
      sendBuff[k++] = buff.length <= one_3 ? 0x00 : buff[one_3];
      sendBuff[k++] = buff.length <= one_4 ? 0x00 : buff[one_4];
      Uint8List receBuff = await FlutterNfcKit.transceive(
          sendBuff.sublist(0, 6),
          timeout: Duration(milliseconds: 150));
      receBitlen = [...receBitlen, ...receBuff];
    }
  } catch (e) {
    print(
        '---------------- Ultra_Write blockAddress: ${blockAddress} error ----------------');
    print(receBitlen);
  }
  return receBitlen;
}

/// 通用校验token方法
/// PWD：通用密码
Uint8List PWD = Uint8List.fromList([0, 0, 0, 0, 0, 0, 0, 0, 0, 0]);
Uint8List retPWD = Uint8List.fromList([0, 0, 0, 0, 0, 0, 0, 0, 0, 0]);
void clear() {}

Future<void> _finish() async {
  // print('释放NFC资源');
  // try {
  //   await FlutterNfcKit.finish();
  //   // iOS only: show alert/error message on finish
  //   await FlutterNfcKit.finish(iosAlertMessage: "Success");
  //   // or
  //   await FlutterNfcKit.finish(iosErrorMessage: "Failed");
  // } catch (e) {
  //   print('释放NFC资源失败：${e}');
  // }
  isInAppUseingNFC = false;
}

/// 重置密码 / 设置密码方法
toSetThePassWord() async {
  try {
    // print("retPWD: ${retPWD}");
    print("============== E8 ==============");
    List<int> readSN_E8 = await _Ultra_Read(0xE8, 4);
    // print("读取到E8：${readSN_E8}");
    List<int> passSet_E8 = await _Ultra_Write(0xE8, 4, retPWD);
    // print("passSet：${passSet_E8}");
    List<int> readSNafter_E8 = await _Ultra_Read(0xE8, 4);
    // print("读取到E8：${readSNafter_E8}");

    // print("============== E9 ==============");
    List<int> readSN_E9 = await _Ultra_Read(0xE9, 4);
    // print("读取到E9：${readSN_E9}");
    List<int> passSet_E9 = await _Ultra_Write(0xE9, 4, retPWD.sublist(4, 8));
    // print("passSet：${passSet_E9}");
    List<int> readSNafter_E9 = await _Ultra_Read(0xE9, 4);
    // print("读取到E9：${readSNafter_E9}");

    // print("============== EA ==============");
    List<int> readSN_EA = await _Ultra_Read(0xEA, 4);
    // print("读取到EA：${readSN_EA}");
    List<int> passSet_EA = await _Ultra_Write(0xEA, 4, retPWD.sublist(8, 10));
    // print("passSet：${passSet_EA}");
    List<int> readSNafter_EA = await _Ultra_Read(0xEA, 4);
    // print("读取到EA：${readSNafter_EA}");

    // print("============== E8 ==============");
    List<int> readSN_End = await _Ultra_Read(0xE8, 4);
    // print("密码：${readSN_End}");
  } catch (e) {}
}

_checkPromission() async {
  return true;
  try {
    // print('PWD: ${PWD}');
    Uint8List AUTHADDRESS = Uint8List.fromList([0, 0, 0, 4]);
    // print('AUTHADDRESS: ${AUTHADDRESS}');
    try {
      List<int> readSN = await _Ultra_Read(0x00, 4); // 读标签SN,如果正常再执行下面的操作
      List<int> readProtect = await _Ultra_Read(0xE3, 4);
      // print('标签保护区域 : ${readProtect}');
      if (readProtect[3] != AUTHADDRESS[3] && readProtect[3] == 0) {
        await toSetThePassWord(); //设置密码
        await _Ultra_Write(0xE3, 4, AUTHADDRESS); //设置标签保护区域
      }
    } catch (e) {
      throw e;
    }

    List<int> PWD_key = List.generate(10, (i) => 0, growable: false);
    for (int i = 0; i < 10; i++) {
      PWD_key[i] = PWD[9 - i]; // 需要把PWD倒顺序一下,做下反向
    }
    Uint8List PWDKey = Uint8List.fromList(PWD_key); // 密码处理过程缓冲区
    // print('需要把PWD倒顺序一下,做下反向 PWDKey: ${PWDKey}');

    Uint8List PICCRandom = Uint8List(6); // 因为接收数据的过程中还有CRC所以这边赋值的长度暂时定为6
    Uint8List PCDPICCRandom =
        Uint8List.fromList([0x11, 0x11, 0x11, 0x11, 0x11, 0x11]);
    Uint8List PCDRandom = Uint8List(4);
    Uint8List longKey = Uint8List(6); // 长key
    Uint8List shortKey = Uint8List(4); // 短key，注意短key的最后一个字节是整个key的第一个字节
    Uint8List plaintext = Uint8List(6);
    Uint8List token = Uint8List(6);

    _memcpy(longKey, 0, PWDKey, 0, 6);
    if (kDebugMode) {
      // print('longKey : ${longKey}');
    }
    _memcpy(shortKey, 0, PWDKey, 6, 4);
    if (kDebugMode) {
      // print('shortKey : ${shortKey}');
    }

    Uint8List sendBuff = new Uint8List(1);
    sendBuff[0] = 0xB0;
    PICCRandom = await FlutterNfcKit.transceive(sendBuff);
    for (int i = 0; i < 4; i++) {
      PCDPICCRandom[i] =
          PICCRandom[3 - i] == 0 ? 1 : PICCRandom[3 - i]; // 需要把收到的卡片随机数反向一下
    }
    _memcpy(PCDPICCRandom, 4, PICCRandom, 0, 2);
    if (kDebugMode) {
      // print('3.生成 longKey : ${longKey}   shortKey : ${shortKey}');
    }

    // token = await _decode_printcipher(PCDPICCRandom, longKey, shortKey);
    // print("token: ${token}");

    token = decode_printcipher(PCDPICCRandom, longKey, shortKey);

    if (kDebugMode) {
      // print('4.调用 getDecrypt 生成 encrypt，并转换成 byte 数组 ${token}');
    }

    Uint8List sendToken = new Uint8List(7);
    sendToken[0] = 0xB1;
    sendToken[1] = token[0];
    sendToken[2] = token[1];
    sendToken[3] = token[2];
    sendToken[4] = token[3];
    sendToken[5] = token[4];
    sendToken[6] = token[5];
    Uint8List result = await FlutterNfcKit.transceive(sendToken);
    print('发命令认证 ${HexUtils.uint8ToHex(result)}');
    if ("AAAA" == HexUtils.uint8ToHex(result)) {
      // print(
      //     '通过校验，进行下一步处理: 耗时（ ${(DateTime.now().millisecondsSinceEpoch - startTime) / 1000}）');
      return true;
    } else {
      // bool? back = await ResultConfirm.show<bool>(context, false);
      //   if (back != null) {
      //     ErrorTime = 0;
      //     NFCConnectPageState.reset();
      //     _finish();
      //   }
      // NFCConnectPageState.reset();
      // _finish();
      return false;
    }
  } catch (e) {
    isInAppUseingNFC = false;
    return false;
  }
}

checkPromission(context) async {
  int startTime = DateTime.now().millisecondsSinceEpoch;
  print(
      '获取NFC资源：  startTime:${startTime}  isInAppUseingNFC:${isInAppUseingNFC}');
  if (!isInAppUseingNFC) {
    isInAppUseingNFC = true;
    if (Platform.isAndroid) {
      try {
        var availability = await FlutterNfcKit.nfcAvailability;
        if (availability != NFCAvailability.available) {
          // oh-no
        }
      } catch (e) {
        throw 'nfcAvailability error : ${e}';
      }
    } else {}
    try {
      var tag = await FlutterNfcKit.poll(
          timeout: Duration(seconds: 120),
          iosMultipleTagMessage: "Multiple tags found!",
          iosAlertMessage: "Scan your tag");
      print('tag :${tag}');
    } catch (e) {
      print('FlutterNfcKit.poll error ${e}');
      throw e;
    }
  }
  bool isPass = await _checkPromission();
  if (!isPass) {
    // if (!isInAppUseingNFC) {
    //   try {
    //     var availability = await FlutterNfcKit.nfcAvailability;
    //     if (availability != NFCAvailability.available) {
    //       // oh-no
    //     }
    //   } catch (e) {
    //     throw 'nfcAvailability error : ${e}';
    //   }

    //   try {
    //     var tag = await FlutterNfcKit.poll(
    //         timeout: Duration(seconds: 120),
    //         iosMultipleTagMessage: "Multiple tags found!",
    //         iosAlertMessage: "Scan your tag");
    //   } catch (e) {
    //     throw e;
    //   }
    // }
    isPass = await _checkPromission();
  }
  if (!isPass) {
    NFCConnectPageState.reset();
    _finish();
  }
  return isPass;
}

/**
 * -----------------------  NFC 读取 / 下发  -----------------------
 */

/// -----------------------  WIFI  -----------------------
bool _isEnabled = false;
bool _isConnected = false;
int scanTime = 0; // 扫描WiFi参数
Future<List<WifiNetwork>> _loadWifiList() async {
  List<WifiNetwork> htResultNetwork;
  try {
    htResultNetwork = await WiFiForIoTPlugin.loadWifiList();
  } on PlatformException {
    htResultNetwork = <WifiNetwork>[];
  }

  return htResultNetwork;
}

Future<bool> _toConnect(wifiConfig) async {
  if (scanTime > 10) {
    return false;
  }
  // try {
  //   WiFiForIoTPlugin.forceWifiUsage(true);
  // } catch (e) {
  //   print(e);
  // }
  try {
    bool connect = await WiFiForIoTPlugin.connect(wifiConfig['ssid'],
        password: wifiConfig['password'], joinOnce: true);
    if (kDebugMode) {
      print('connect: ${connect}');
    }
    return connect;
  } catch (e) {
    print(e);
    return false;
  }
}

var _udp = null;
bool isUdpBack = false;
int _sendUPDTime = 0;
Future<void> _sendUPD(context, Setting) async {
  if (kDebugMode) {
    print("发送UDP");
  }
  String sendString = "Who is DDS?";
  /**发送UDP */
  await Future.delayed(const Duration(milliseconds: 1000), () {
    _udp.send(sendString.codeUnits, InternetAddress("192.168.4.255"), 47808);
  });

  await Future.delayed(const Duration(milliseconds: 5000), () {
    if (!isUdpBack && _sendUPDTime < 2) {
      if (kDebugMode) {
        print('5秒后尚未接受到返回  重新发送UDP消息${_sendUPDTime}');
      }
      _sendUPDTime++;
      _sendUPD(context, Setting);
    } else if (_sendUPDTime >= 5) {
      ResultConfirm.show<bool>(context, false,
              tip_Title: tr("connectError"),
              tip_Description: tr("connectErrorUDP"))
          .then((value) => {
                // NFCConnectPageState.reset()
                Setting['httpAddress'] = "192.168.4.1",
                Get.offAll(ddssettting(
                  Setting: json.encode(Setting),
                ))
              });
    }
  });
}

Future<void> _createUDP(context, Setting) async {
  //使用移动网络创建UDP监听服务
  try {
    await FlutterNfcKit.finish();
// iOS only: show alert/error message on finish
    await FlutterNfcKit.finish(iosAlertMessage: "Success");
// or
    await FlutterNfcKit.finish(iosErrorMessage: "Failed");
  } catch (e) {
    print(e);
  }

  try {
    WiFiForIoTPlugin.forceWifiUsage(false);
  } catch (e) {}
  if (kDebugMode) {
    print('监听UDP广播:${InternetAddress.anyIPv4}');
  }
  // SmartDialog.showToast('发送UDP广播');
  try {
    RawDatagramSocket.bind(InternetAddress.anyIPv4, 8061,
            reuseAddress: true, reusePort: false, ttl: 1)
        .then((RawDatagramSocket socket) {
      _udp = socket;
      //就是这一句，不然会提示错误
      socket.broadcastEnabled = true;
      isUdpBack = false;
      _sendUPDTime = 0;
      if (kDebugMode) {
        print("开始监听UDP");
      }
      _sendUPD(context, Setting);

      /**接收UDP */
      socket.listen((RawSocketEvent e) {
        Datagram? d = socket.receive();
        if (kDebugMode) {
          print("UDP返回${d}");
        }
        if (d == null) return;
        String message = Utf8Decoder().convert(d.data);
        if (kDebugMode) {
          print(
              'Datagram from ${d.address.address}:${d.port}: ${message} : ${'http://' + d.address.address.toString()}');
        }

        var messagaJson = json.decode(message);
        if (messagaJson['SN'] == Setting['sn'] && isUdpBack == false) {
          isUdpBack = true;
          //切换网络类型  使用WiFi网格并跳转到配置页面
          try {
            WiFiForIoTPlugin.forceWifiUsage(true);
          } catch (e) {
            print(e);
          }
          Setting['httpAddress'] = d.address.address.toString();
          Get.offAll(ddssettting(
            Setting: json.encode(Setting),
          ));
        }
      });
    });
  } catch (e) {
    print("udp error ${e}");
    SmartDialog.showToast(tr('openServeErrorUDP'));
    NFCConnectPageState.reset();
    _finish();
  }
}

bool isOnOpenWIFISettings = false;
bool wifiCanScarn = false;
void startListeningToScannedResults(context, wifiConfig) async {
  if (kDebugMode) {
    print('扫描WiFi:${scanTime} wifiConfig:${wifiConfig}');
  }
  if (scanTime > 10) {
    return;
  }
  _isEnabled = await WiFiForIoTPlugin.isEnabled();
  _isConnected = await WiFiForIoTPlugin.isConnected();
  bool needScan = false;
  if (_isEnabled) {
    isOnOpenWIFISettings = false;
    NFCConnectPageState.connectStatus.value = 3;
    List<WifiNetwork> htResultNetwork = await _loadWifiList();
    bool isOpen = false;
    htResultNetwork.forEach((element) async {
      if (element.ssid != null && element.ssid != '') {
        if (wifiConfig['wifi']['ap']['ssid'] != null &&
            wifiConfig['wifi']['ap']['ssid'] == element.ssid) {
          isOpen = true; //返回是否连接设备WiFi状态：true 成功链接     false 失败
        }
      }
    });
    if (isOpen) {
      _toConnect(wifiConfig['wifi']['ap']).then((value) =>
          {needScan = value, _doNext(context, needScan, wifiConfig)});
    } else {
      _doNext(context, needScan, wifiConfig);
    }
  } else {
    // 提示开启WiFi
    scanTime = 0;
    bool? back = await ResultConfirm.show<bool>(context, false,
        tip_Title: tr("nfcban"), tip_Description: tr("nfcbantio"));
    isOnOpenWIFISettings = true;
    sendingPresent.changePresent(0);
    NFCConnectPageState.connectStatus.value = 4;
    AppSettings.openWIFISettings();
  }
}

// ignore: prefer_typing_uninitialized_variables
var startListening;
_doNext(context, needScan, wifiConfig) async {
  if (!needScan) {
    // 设置5秒后再扫描，设备WiFi 3分钟内没有连接自动关闭
    scanTime++;
    if (scanTime > 10) {
      // 超时处理
      if (scanTime != 100) {
        bool? back = await ResultConfirm.show<bool>(context, false,
            tip_Title: tr("nfcscanouttime"),
            tip_Description: tr("nfcscanouttimetip"));
      }
      ErrorTime = 0;
      NFCConnectPageState.reset();
      _finish();
    } else {
      startListening = Future.delayed(const Duration(seconds: 5), () {
        // ignore: unrelated_type_equality_checks
        if (NFCConnectPageState.connectStatus == 0) {
          return;
        }
        startListeningToScannedResults(context, wifiConfig);
      });
      await startListening();
    }
  } else {
    scanTime = 0;
    // 跳转到配置页面
    String? ssid = await WiFiForIoTPlugin.getBSSID();
    print('ssid:${ssid}');
    _createUDP(context, wifiConfig);
  }
}

/// 交互流程方法
_toCompletedWriteTheJSON(jsonString, context) async {
  bool isCompleted = false;
  try {
    /**
   * 写入配置
   */
    List<int> result =
        await Ultra_WriteAll(Uint8List.fromList(jsonString.codeUnits));
    print('_toCompletedWriteTheJSON back : ${result}');
    if (result.isNotEmpty) {
      isCompleted = true;
      return isCompleted;
    }
  } catch (e) {}
  return isCompleted;
}

toComplectWrite(String jsonString, bool isShowConfirm, context) async {
  sendingPresent.changePresent(0);
  sendingPresent.changeTip(ErrorTime == 0
      ? tr("sendingStatus2")
      : tr("nfcwriting") + (ErrorTime + 1).toString() + tr("nfcwritingtip"));
  bool isPass = await checkPromission(context);
  bool isCompleted = await _toCompletedWriteTheJSON(jsonString, context);
  var wifiConfig = json.decode(jsonString);
  if (isCompleted) {
    try {
      if (isShowConfirm) {
        if (wifiConfig['wifi']['on'] == 1) {
          /** 配置成功 扫描连接 WiFi */
          bool? back = await ResultConfirm.show<bool>(context, true);
          ErrorTime = 0;
          scanTime = 0;
          wifiCanScarn = true;
          startListeningToScannedResults(context, wifiConfig);
          return true;
        } else {
          ErrorTime = 0;
          NFCConnectPageState.reset();
          _finish();
          bool? back = await ResultConfirm.show<bool>(context, true,
              tip_Title: '写入成功', tip_Description: '');
          return true;
        }
      } else {
        return true;
      }
    } catch (e) {
      return true;
    }
  } else {
    ErrorTime++;
    return false;
  }
}

toWriteTheJSON(String jsonString, context) async {
  int startTime = DateTime.now().millisecondsSinceEpoch;
  print('toWriteTheJSON enter : ${startTime}');
  ErrorTime = 0;

  await Future.doWhile(() async {
    await Future.delayed(const Duration(seconds: 1));
    await _finish();
    bool isFinsh = await toComplectWrite(jsonString, true, context);
    if (ErrorTime > 5) {
      bool? back = await ResultConfirm.show<bool>(context, false,
          tip_Title: '写入失败', tip_Description: '');
      ErrorTime = 0;
      NFCConnectPageState.reset();
      return false;
    }
    if (isFinsh) {
      return false;
    }
    return true;
  });
  print(
      'toWriteTheJSON 耗时（ ${(DateTime.now().millisecondsSinceEpoch - startTime) / 1000}）');
}

_toConfigEdit(context, {bool neeedPromission = true}) async {
  bool isPass = await checkPromission(context);
  Uint8List result = await Ultra_ReadAll();
  return _NFC_data_read(result);
}

/** @detail  获取NFC芯片权限-》读取配置文件-》解析配置JSON并且返回 */
// ignore: slash_for_doc_comments
/**	序号	名称	型号
	1	主模块（有屏）	MKG616-P1-FW11e
	2	主模块（无屏）	MKG616-P1-FW11
	3	DDS温湿度传感器（壁挂）	MKS-TH-NK2W1
	4	温湿度传感器（风管道）	MKS-TH-FK2W1-180-B
	5	小IO	MK0011-P1-FM
	6	大IO	MK4511-P1
   */
Future<String> toConfigEdit(context, isAutoComply) async {
  String jsonString = "";
  dataBack = "";
  await Future.doWhile(() async {
    print('toConfigEdit 开始读取配置 ErrorTime:${ErrorTime}');
    // await Future.delayed(const Duration(seconds: 1));
    try {
      jsonString = await _toConfigEdit(context, neeedPromission: ErrorTime > 2);
    } catch (e) {
      print(e);
      ErrorTime++;
    }
    if (ErrorTime > 10) {
      NFCConnectPageState.reset();
      _finish();
      return false;
    }
    if (jsonString != '') {
      ErrorTime = 0;
      return false;
    }
    await Future.delayed(const Duration(seconds: 2));
    return true;
  });

  if (jsonString != '') {
    try {
      json.decode(jsonString);
    } catch (e) {
      print(e);
      NFCConnectPageState.reset();
      _finish();
      bool? back = await ResultConfirm.show<bool>(context, false,
          tip_Title: '数据解析失败', tip_Description: '');
    }
    var data = json.decode(jsonString);
    print('数据解析 第一次读取:${data}');
    /**添加JSON类型分流  主体继续下一步   其他跳转到 toReadTheSensor */
    try {
      String model = data['model'] ?? '';
      const toReadTheSensorType = [
        'MKS-TH-NK2W1',
        'MKS-TH-FK2W1-180-B',
        'MK0011-P1-FM',
        'MK4511-P1',
      ];
      if (toReadTheSensorType.contains(model)) {
        toReadTheSensor(context, jsonString: jsonString);

        // 获取当前时间对象
        // DateTime now = DateTime.now();
        // //获取当前时间的年
        // int year = now.year;
        // //获取当前时间的月
        // String month = TimeCheck(now.month);
        // //获取当前时间的日
        // String day = TimeCheck(now.day);
        // //获取当前时间的时
        // String hour = TimeCheck(now.hour);
        // //获取当前时间的分
        // String minute = TimeCheck(now.minute);
        // //获取当前时间的秒
        // String millisecond = TimeCheck(now.millisecond);
        // data['uptime'] = "$year$month$day$hour$minute$millisecond";

        // String send = json.encode(data);
        // await Future.delayed(const Duration(milliseconds: 200));

        // print('toReadTheSensor 开始写入 ${send}');
        //   bool isFinsh = await _toCompletedWriteTheJSON(send, context);
        return jsonString;
      }
    } catch (e) {}
    if (isAutoComply) {
      var data = json.decode(jsonString);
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
      dataBack = send;
      await toWriteTheJSON(send, context);
    } else {
      bool? back = await ResultConfirm.show<bool>(context, true);
      NFCConnectPageState.reset();
      dataBack = await Get.to(nfcConfigEditForm(JsonString: jsonString));
      if (dataBack != null) {
        ErrorTime = 0;
        NFCConnectPageState.connectStatus.value = 1;
        toWriteTheJSON(dataBack, context);
      }
    }
  }
  return jsonString;
}

//  {model: MKS-TH-NP1W1-B, SN: 1234567890, version: 1, slaveAddr: 1, humi: 100, temp: 28.356606, upflag: 10, uptime: 2023371419423, kongbus: {baud: 9600, parity: 0, stopbit: 1, reqDelay: 10, respTimeout: 100}}
var future;
Future<void> toReadTheSensor(context, {String jsonString = ""}) async {
  ErrorTime = 0;
  String getFirstString = jsonString;
  String getSetAfterString = "";
  String send = "";
  String sendUptime = "";
  int upflag = 0;
  bool isWriteFinsh = false;
  var finallyData;
  _toWriteSensor(send) async {
    sendingPresent.changePresent(0);
    sendingPresent.changeTip(ErrorTime == 0
        ? tr("sendingStatus2")
        : tr("nfcwriting") + (ErrorTime + 1).toString() + tr("nfcwritingtip"));
    // bool isPass = await checkPromission(context);
    bool isFinsh = await _toCompletedWriteTheJSON(send, context);
    print('toReadTheSensor 开始写入 isFinsh:${isFinsh}');
    if (ErrorTime > 5) {
      bool? back = await ResultConfirm.show<bool>(
        context,
        false,
        tip_Title: '写入失败',
      );
      ErrorTime = 0;
      NFCConnectPageState.reset();
      return false;
    }
    return isFinsh;
  }

  await Future.delayed(const Duration(milliseconds: 200));
  try {
    if (future != null) {
      await future.cancel();
      future = null;
    }
  } catch (e) {
    print('future 未定义');
  }

  future = await Future.doWhile(() async {
    print('context: ${context}');
    await Future.delayed(const Duration(milliseconds: 200));
    if (ErrorTime > 10) {
      AwesomeDialog(
        context: context,
        animType: AnimType.SCALE,
        dialogType: DialogType.ERROR,
        dismissOnTouchOutside: false,
        body: const Padding(
          padding: EdgeInsets.all(15),
          child: Center(
            child: Text('数据异常，请将设备重新上电后再尝试'),
          ),
        ),
        title: '',
        desc: '',
        btnOkOnPress: () => {},
      ).show();
      NFCConnectPageState.reset();
      _finish();
      return false;
    }
    if (getFirstString == "") {
      try {
        getFirstString = await _toConfigEdit(context);
        sendingPresent.changeTip("成功读取配置信息，开始写入");
        print('toReadTheSensor 开始第一次读取返回 ${getFirstString}');
        await Future.delayed(const Duration(seconds: 1));
      } catch (e) {
        print('toReadTheSensor error ${e}');
        sendingPresent.changeTip("读取配置信息失败，重新读取");
        ErrorTime++;
        await Future.delayed(const Duration(seconds: 1));
        return true;
      }
    } else {
      sendingPresent.changeTip("开始数据解析");
    }

    if (getFirstString != '' && !isWriteFinsh) {
      try {
        var data = json.decode(getFirstString);
      } catch (e) {
        sendingPresent.changeTip("数据解析失败,尝试重新读取");
        ErrorTime++;
        getFirstString = '';
        return true;
      }
      var data = json.decode(getFirstString);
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
      sendUptime = "$year$month$day$hour$minute$millisecond";
      // data['upflag'] = int.parse(data['upflag']) + 1;

      // 保存下次读取需要判断的 upflag
      upflag = data['upflag'];
      send = json.encode(data);
      await Future.delayed(const Duration(milliseconds: 200));
      ErrorTime = 0;
      print('toReadTheSensor 开始写入 ${send}');

      isWriteFinsh = await _toWriteSensor(send);
      if (!isWriteFinsh) {
        // getFirstString = '';
        return true;
      }
    }

    await Future.delayed(const Duration(milliseconds: 500));
    sendingPresent.changePresent(0);
    sendingPresent.changeTip("尝试获取实时环境值第（${ErrorTime + 1}）次");

    if (ErrorTime > 10) {
      NFCConnectPageState.reset();
      _finish();
      return false;
    } else {
      try {
        sendingPresent.changePresent(0);
        await Future.delayed(const Duration(milliseconds: 500));
        getSetAfterString =
            await _toConfigEdit(context, neeedPromission: false);
        finallyData = json.decode(getSetAfterString);
        if (ErrorTime > 10) {
          NFCConnectPageState.reset();
          _finish();
          return false;
        }
        if (finallyData == '' || finallyData == null || finallyData.isEmpty) {
          ErrorTime++;
          return true;
        }
        if (finallyData['uptime'] == sendUptime &&
            finallyData['upflag'] != upflag) {
          return false;
        } else {
          ErrorTime++;
          return true;
        }
      } catch (e) {
        print('toReadTheSensor error ${e}');
        ErrorTime++;
        return true;
      }
    }
  });

  print('finallyData : ${finallyData}');
  if (finallyData != null &&
      finallyData['uptime'] == sendUptime &&
      finallyData['upflag'] != upflag) {
    bool? back = await ResultConfirm.show<bool>(context, true);
    NFCConnectPageState.reset();
  } else {
    // ResultConfirm.show<bool>(context, false,
    //         tip_Title: '更新失败', tip_Description: '获取实时环境值失败，请重试。')
    //     .then((value) => {NFCConnectPageState.reset()});
  }

  dataBack = await Get.to(nfcConfigEditForm(JsonString: getSetAfterString));
  if (dataBack != null) {
    NFCConnectPageState.connectStatus.value = 1;
    ErrorTime = 0;
    await toWriteTheJSON(dataBack, context);

    SmartDialog.showToast('写入成功');
    NFCConnectPageState.reset();
  }
}

Future<void> toSensor(context) async {
  SmartDialog.dismiss();
  String jsonString = "";
  try {
    Uint8List result = await Ultra_ReadAll();
    jsonString = _NFC_data_read(result);
    print(jsonString);

    NFCConnectPageState.reset();
    showDialog<void>(
        context: context,
        barrierDismissible: false, // user must tap button!
        builder: (BuildContext context) {
          return AlertDialog(
              title: Text('传感器数据'),
              content: SingleChildScrollView(child: Text(jsonString)),
              actions: <Widget>[
                TextButton(
                  child: const Text('Approve'),
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                ),
              ]);
        });
  } catch (e) {}
}
