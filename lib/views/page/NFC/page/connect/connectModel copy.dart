import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:app_settings/app_settings.dart';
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

/// 转换工具
class HexUtils {
  static int hexToInt(String hex) {
    int val;
    if (hex.toUpperCase().contains("0X")) {
      String desString = hex.substring(2);
      val = int.tryParse("0x$desString")!;
    } else {
      val = int.tryParse("0x$hex")!;
    }
    return val;
  }

  static String uint8ToHex(Uint8List byteArr) {
    if (byteArr == null || byteArr.length == 0) {
      return "";
    }
    Uint8List result = Uint8List(byteArr.length << 1);
    var hexTable = [
      '0',
      '1',
      '2',
      '3',
      '4',
      '5',
      '6',
      '7',
      '8',
      '9',
      'A',
      'B',
      'C',
      'D',
      'E',
      'F'
    ]; //16进制字符表
    for (var i = 0; i < byteArr.length; i++) {
      var bit = byteArr[i]; //取传入的byteArr的每一位
      var index = bit >> 4 & 15; //右移4位,取剩下四位
      var i2 = i << 1; //byteArr的每一位对应结果的两位,所以对于结果的操作位数要乘2
      result[i2] = hexTable[index].codeUnitAt(0); //左边的值取字符表,转为Unicode放进resut数组
      index = bit & 15; //取右边四位
      result[i2 + 1] =
          hexTable[index].codeUnitAt(0); //右边的值取字符表,转为Unicode放进resut数组
    }
    return String.fromCharCodes(result); //Unicode转回为对应字符,生成字符串返回
  }
}

/// NFC  token 校验方法：
List<int> ciphertext_to_binary = List.generate(48, (i) => 0, growable: false);

/// NFC校验获取token方法
Future<Uint8List> _decode_printcipher(
    Uint8List ciphertext, Uint8List longKey, Uint8List shortKey) async {
  Uint8List back = Uint8List(6);
  const platform = MethodChannel('samples.flutter.dev/battery');

  int ciphertext_Send = 0;
  ciphertext.forEach((b) {
    ciphertext_Send = (ciphertext_Send << 8) + (b & 0xFF);
  });

  int longKey_Send = 0;
  longKey.forEach((b) {
    longKey_Send = (longKey_Send << 8) + (b & 0xFF);
  });

  int shortKey_Send = 0;
  shortKey.forEach((b) {
    shortKey_Send = (shortKey_Send << 8) + (b & 0xFF);
  });

  back = await platform.invokeMethod('PrintCipherDecrypt', {
    'ciphertext': ciphertext_Send.toString(),
    'longKey': longKey_Send.toString(),
    'shortKey': shortKey_Send.toString()
  });
  return back;
}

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
Future<Uint8List> Ultra_ReadAll() async {
  print('NFC读取JSON');
  Uint8List send_buff = Uint8List(2);
  int blocknum = 222;
  int maxNum = (blocknum.toInt() * 16).toInt();
  Uint8List back = Uint8List(888);
  int k = 0;
  int Address = 4;
  // String result = "";
  try {
    int finishBlock = 0;
    for (int i = 0; i < blocknum; i++) {
      send_buff[0] = 0x30;
      send_buff[1] = Address;
      Uint8List BACKAWAIT = await FlutterNfcKit.transceive(send_buff,
          timeout: const Duration(milliseconds: 150));
      String s = new String.fromCharCodes(BACKAWAIT.sublist(0, 4));
      // print("Address:${Address}    ${BACKAWAIT}   ${s}");
      // result = result + s;
      finishBlock++;
      sendingPresent.changePresent(((finishBlock / 222) * 100).toInt());
      for (int start = 0; start < 4; start++) {
        back[i * 4 + start] = BACKAWAIT[start];
      }
      Address += 1;
    }
  } catch (e) {
    print('NFC读取JSON 错误:${e}');
    throw tr("readNfcError");
  }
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
      print("Address:${Address}");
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
  print('NFC读取解析');
  Uint8List nfc_header = arry.sublist(0, 16);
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
      print("datLenHex(${datLenHex}):${HexUtils.hexToInt(datLenHex)}");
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
    print(
        "TNF(${TNF})(${TNFbinary}): sr:${TNFbinary[3]} -------> payload_len:${payload_len}");

    Uint8List Record_type_len = Uint8List(1);
    Record_type_len[0] = nfc_header[i++];
    print("Record_type_len:${Record_type_len}");

    Uint8List payloadUint8 = Uint8List(payload_len);
    for (int payload_bty = 0; payload_bty < payload_len; payload_bty++) {
      payloadUint8[payload_bty] = nfc_header[i++];
    }
    String payloadHex = HexUtils.uint8ToHex(payloadUint8);
    payload = HexUtils.hexToInt(payloadHex);
    print("payload:${payload}");

    Uint8List ID_len = Uint8List(1);
    ID_len[0] = nfc_header[i++];
    String IDHex = HexUtils.uint8ToHex(ID_len);
    ID = HexUtils.hexToInt(IDHex);
    print("ID_len:${ID_len}  ID:${ID}");
  }
  print("from ${i + 3} ~ ${i + payload}");
  Uint8List payloadData = arry.sublist(i + 3, i + payload);
  String jsonString = new String.fromCharCodes(payloadData);
  return jsonString;
}

/// NFC写入编辑头部信息
Uint8List _NFC_data_write(Uint8List arr) {
  print('NFC写入编辑头部信息');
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
  int all_data_len = TNFLen + Record_type_len + payload_len + payload_lenBytes;
  print('all_data_len: ${all_data_len}');

  int sr = arr.length > 254 ? 1 : 0;
  if (arr.length > 254) {
    Uint8List datLen = Uint8List(2);
    buf[i++] = 0xff;
    datLen[0] = buf[i++] = (all_data_len >> 8) & 0xff;
    datLen[1] = buf[i++] = all_data_len & 0xff;

    String datLenHex = HexUtils.uint8ToHex(datLen);
    print(
        "_NFC_data_write datLenHex(${datLenHex}):${HexUtils.hexToInt(datLenHex)}");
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
  return buf.sublist(0, i);
}

/// NFC写入JSON
Future<List<int>> Ultra_WriteAll(Uint8List allArrybuff) async {
  print('NFC写入JSON');
  Uint8List send_buff = Uint8List(6);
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
    ErrorTime++;
    return [];
  }
  return [];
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

/// 重置密码 / 设置密码方法
toSetThePassWord() async {
  try {
    print("retPWD: ${retPWD}");
    print("============== E8 ==============");
    List<int> readSN_E8 = await _Ultra_Read(0xE8, 4);
    print("读取到E8：${readSN_E8}");
    List<int> passSet_E8 = await _Ultra_Write(0xE8, 4, retPWD);
    print("passSet：${passSet_E8}");
    List<int> readSNafter_E8 = await _Ultra_Read(0xE8, 4);
    print("读取到E8：${readSNafter_E8}");

    print("============== E9 ==============");
    List<int> readSN_E9 = await _Ultra_Read(0xE9, 4);
    print("读取到E9：${readSN_E9}");
    List<int> passSet_E9 = await _Ultra_Write(0xE9, 4, retPWD.sublist(4, 8));
    print("passSet：${passSet_E9}");
    List<int> readSNafter_E9 = await _Ultra_Read(0xE9, 4);
    print("读取到E9：${readSNafter_E9}");

    print("============== EA ==============");
    List<int> readSN_EA = await _Ultra_Read(0xEA, 4);
    print("读取到EA：${readSN_EA}");
    List<int> passSet_EA = await _Ultra_Write(0xEA, 4, retPWD.sublist(8, 10));
    print("passSet：${passSet_EA}");
    List<int> readSNafter_EA = await _Ultra_Read(0xEA, 4);
    print("读取到EA：${readSNafter_EA}");

    print("============== E8 ==============");
    List<int> readSN_End = await _Ultra_Read(0xE8, 4);
    print("密码：${readSN_End}");
  } catch (e) {}
}

toPass(context, doNext) async {
  print('获取NFC资源');
  try {
    var availability = await FlutterNfcKit.nfcAvailability;
    if (availability != NFCAvailability.available) {
      // oh-no
    }
  } catch (e) {
    print('nfcAvailability error : ${e}');
  }

  try {
    var tag = await FlutterNfcKit.poll(
        timeout: Duration(seconds: 120),
        iosMultipleTagMessage: "Multiple tags found!",
        iosAlertMessage: "Scan your tag");
  } catch (e) {
    print(e);
  }
  try {
    print('PWD: ${PWD}');
    Uint8List AUTHADDRESS = Uint8List.fromList([0, 0, 0, 4]);
    print('AUTHADDRESS: ${AUTHADDRESS}');
    try {
      List<int> readSN = await _Ultra_Read(0x00, 4); // 读标签SN,如果正常再执行下面的操作
      List<int> readProtect = await _Ultra_Read(0xE3, 4);
      print('标签保护区域 : ${readProtect}');
      if (readProtect[3] != AUTHADDRESS[3] && readProtect[3] == 0) {
        await toSetThePassWord(); //设置密码
        await _Ultra_Write(0xE3, 4, AUTHADDRESS); //设置标签保护区域
      }
    } catch (e) {
      print(e);
    }

    List<int> PWD_key = List.generate(10, (i) => 0, growable: false);
    for (int i = 0; i < 10; i++) {
      PWD_key[i] = PWD[9 - i]; // 需要把PWD倒顺序一下,做下反向
    }
    Uint8List PWDKey = Uint8List.fromList(PWD_key); // 密码处理过程缓冲区
    print('需要把PWD倒顺序一下,做下反向 PWDKey: ${PWDKey}');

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
      print('longKey : ${longKey}');
    }
    _memcpy(shortKey, 0, PWDKey, 6, 4);
    if (kDebugMode) {
      print('shortKey : ${shortKey}');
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
      print('3.生成 longKey : ${longKey}   shortKey : ${shortKey}');
    }

    // token = await _decode_printcipher(PCDPICCRandom, longKey, shortKey);
    // print("token: ${token}");

    token = decode_printcipher(PCDPICCRandom, longKey, shortKey);

    if (kDebugMode) {
      print('4.调用 getDecrypt 生成 encrypt，并转换成 byte 数组 ${token}');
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
    // print('发命令认证 ${HexUtils.uint8ToHex(result)}');
    if ("AAAA" == HexUtils.uint8ToHex(result)) {
      print('通过校验，进行下一步处理');
      await doNext();
    } else {
      ErrorTime = ErrorTime + 1;
      print('通讯错误:${ErrorTime}');
      if (ErrorTime < 4) {
        Future.delayed(const Duration(milliseconds: 2000), () {
          toPass(context, doNext);
        });
      } else {
        bool? back = await ResultConfirm.show<bool>(context, false);
        if (back != null) {
          ErrorTime = 0;
          NFCConnectPageState.reset();
          _finish();
        }
      }
    }

//     await FlutterNfcKit.finish();
// // iOS only: show alert/error message on finish
//     await FlutterNfcKit.finish(iosAlertMessage: "Success");
// // or
//     await FlutterNfcKit.finish(iosErrorMessage: "Failed");
  } catch (e) {
    ErrorTime = ErrorTime + 1;
    print('加密校验 通讯错误:${ErrorTime}');
    if (ErrorTime < 4) {
      Future.delayed(const Duration(milliseconds: 2000), () {
        toPass(context, doNext);
      });
    } else {
      bool? back = await ResultConfirm.show<bool>(context, false,
          tip_Title: tr("connectError"), tip_Description: tr("connectErrorNfc"));
      if (back != null) {
        ErrorTime = 0;
        NFCConnectPageState.reset();
        _finish();
      }
    }
  }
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
  if (kDebugMode) {
    print("尝试连接WiFi");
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
void _sendUPD(context, Setting) {
  if (kDebugMode) {
    print("发送UDP");
  }
  String sendString = "Who is DDS?";
  /**发送UDP */
  Future.delayed(const Duration(milliseconds: 1000), () {
    _udp.send(sendString.codeUnits, InternetAddress("192.168.4.255"), 47808);
  });

  Future.delayed(const Duration(milliseconds: 5000), () {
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
  // if (!wifiCanScarn) {
  //   return;
  // }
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
    if (back != null) {
      isOnOpenWIFISettings = true;
      sendingPresent.changePresent(0);
      NFCConnectPageState.connectStatus.value = 4;
      AppSettings.openWIFISettings();
    }
  }
}

_doNext(context, needScan, wifiConfig) async {
  if (!needScan) {
    // 设置5秒后再扫描，设备WiFi 3分钟内没有连接自动关闭
    scanTime++;
    if (scanTime > 10) {
      // 超时处理
      bool? back = await ResultConfirm.show<bool>(context, false,
          tip_Title: tr("nfcscanouttime"),
          tip_Description: tr("nfcscanouttimetip"));
      if (back != null) {
        ErrorTime = 0;
        NFCConnectPageState.reset();
        _finish();
      }
    } else {
      // 再次扫描
      await Future.delayed(const Duration(seconds: 5));
      // ignore: unrelated_type_equality_checks
      if (NFCConnectPageState.connectStatus == 0) {
        return;
      }
      startListeningToScannedResults(context, wifiConfig);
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
toWriteTheJSON(String jsonString, context) async {
  print('toWriteTheJSON enter');
  sendingPresent.changePresent(0);
  sendingPresent.changeTip(ErrorTime == 0
      ? tr("sendingStatus2")
      : tr("nfcwriting") + (ErrorTime + 1).toString() + tr("nfcwritingtip"));
  List<int> result =
      await Ultra_WriteAll(Uint8List.fromList(jsonString.codeUnits));
  if (result.length > 0) {
    sendingPresent.changePresent(0);
    sendingPresent.changeTip(tr('sendingStatus3'));
    Uint8List result = await Ultra_ReadAll();
    String jsonStringBack = _NFC_data_read(result);
    var wifiConfig = json.decode(jsonStringBack);
    if (jsonStringBack == jsonString) {
      if (wifiConfig['wifi']['on'] == 1) {
        /** 配置成功 扫描连接 WiFi */
        bool? back = await ResultConfirm.show<bool>(context, true);
        if (back != null) {
          ErrorTime = 0;
          scanTime = 0;
          wifiCanScarn = true;
          startListeningToScannedResults(context, wifiConfig);
        }
      } else {
        SmartDialog.showToast(tr('nfcsuccess'));
        NFCConnectPageState.reset();
        _finish();
      }
    } else if (ErrorTime < 4) {
      sendingPresent.changePresent(0);
      sendingPresent.changeTip(tr('sendingStatus4'));
      sleep(Duration(seconds: 1));
      ErrorTime++;
      Future.delayed(const Duration(milliseconds: 2000), () {
          toPass(context, () => toWriteTheJSON(jsonString, context));
      });
        
    } else {
      bool? back = await ResultConfirm.show<bool>(context, false);
      if (back != null) {
        ErrorTime = 0;
        NFCConnectPageState.reset(status: 2);
      }
    }
  } else {
    if (ErrorTime != 1) {
      if (ErrorTime < 4) {
        print('通讯冲突  重新写入: ${ErrorTime}');
        Future.delayed(const Duration(milliseconds: 2000), () {
          toWriteTheJSON(jsonString, context);
        });
      } else {
        bool? back = await ResultConfirm.show<bool>(context, false);
        if (back != null) {
          ErrorTime = 0;
          NFCConnectPageState.reset(status: 2);
        }
      }
      // else {
      //   ErrorTime = 0;
      //   NFCConnectPageState.reset();
      //   _finish();
      // }
    }
  }
}

Future<String> toConfigEdit(context, isAutoComply) async {
  print('toConfigEdit 开始读取配置');
  String jsonString = "";
  dataBack = "";
  try {
    Uint8List result = await Ultra_ReadAll();
    jsonString = _NFC_data_read(result);
    var data = json.decode(jsonString);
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
      if (back != null) {
        NFCConnectPageState.reset();
        dataBack = await Get.to(nfcConfigEditForm(JsonString: jsonString,isOnLine: true,));
        if (dataBack != null) {
          NFCConnectPageState.connectStatus.value = 2;
          await toWriteTheJSON(dataBack, context);
        }
      }
    }
  } catch (e) {
    ErrorTime = ErrorTime + 1;
    print('toConfigEdit 通讯错误:${ErrorTime}');
    if (ErrorTime < 4) {
      toPass(context, () => toConfigEdit(context, isAutoComply));
    } else {
      bool? back = await ResultConfirm.show<bool>(context, false);
      if (back != null) {
        ErrorTime = 0;
        NFCConnectPageState.reset();
        _finish();
      }
    }
  }
  return jsonString;
}

void clear() {}

Future<void> _finish() async {
  print('释放NFC资源');
  try {
    // await FlutterNfcKit.finish();
    // // iOS only: show alert/error message on finish
    // await FlutterNfcKit.finish(iosAlertMessage: "Success");
    // // or
    // await FlutterNfcKit.finish(iosErrorMessage: "Failed");
  } catch (e) {
    print('释放NFC资源失败：${e}');
  }
}

//  {model: MKS-TH-NP1W1-B, SN: 1234567890, version: 1, slaveAddr: 1, humi: 100, temp: 28.356606, upflag: 10, uptime: 2023371419423, kongbus: {baud: 9600, parity: 0, stopbit: 1, reqDelay: 10, respTimeout: 100}}
Future<void> toReadTheSensor(context) async {
  String jsonString = "";
  try {
    print('传感器读取');

    List<int> setCTorCLresult = await setCTorCL();
    print(setCTorCLresult);

    Uint8List result = await Ultra_ReadAll();
    jsonString = _NFC_data_read(result);
    var data = json.decode(jsonString);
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
    data['upflag'] = data['upflag'] + 1;
    String send = json.encode(data);
    print('写入并释放NFC资源');
    await Ultra_WriteAll(Uint8List.fromList(send.codeUnits));
    SmartDialog.showLoading(msg: tr("nfcloading"));
    /**发送UDP */
    Future.delayed(const Duration(milliseconds: 2000), () {
      toSensor(context);
    });
  } catch (e) {}
}

Future<void> toSensor(context) async {
  print('重新获取传感器数据');
  SmartDialog.dismiss();
  String jsonString = "";
  try {
    Uint8List result = await Ultra_ReadAll();
    jsonString = _NFC_data_read(result);

    NFCConnectPageState.reset();
    showDialog<void>(
        context: context,
        barrierDismissible: false, // user must tap button!
        builder: (BuildContext context) {
          return AlertDialog(
              title: Text('sensortitle').tr(),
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
