import 'dart:async';
import 'dart:convert';
import 'dart:ffi';
import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_nfc_kit/flutter_nfc_kit.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:ndef/ndef.dart' as ndef;

class HexUtils {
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

/**
 * NFC  token 校验方法：
 * 
 * */
List<int> ciphertext_to_binary = List.generate(48, (i) => 0, growable: false);
Future<Uint8List> decode_printcipher(
    Uint8List ciphertext, Uint8List longKey, Uint8List shortKey) // 解密函数
async {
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

memcpy(toArry, toArryStart, fromArry, fromStart, length) {
  for (var i = 0; i < length; i++) {
    toArry[toArryStart + i] = fromArry[fromStart + i];
  }
}

/**
 * 流程处理方法
 * */
void showPresent({String tip = 'scarn'}) {
  SmartDialog.dismiss();
  loadingPresent.changePresent(10);
  SmartDialog.show(
      clickMaskDismiss: false,
      builder: (_) {
        return Container(
          height: 80,
          width: 180,
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(tip, style: const TextStyle(color: Colors.white)).tr(),
              loadingPresent(),
            ],
          ),
        );
      });
}

class loadingPresent extends StatelessWidget {
  loadingPresent({super.key});
  
  static var _unit = 's'.obs;
  static var _present = 10.obs;

  @override
  Widget build(BuildContext context) {
    return Obx(() => Container(
          child: Text(
            '${_present}${_unit}',
            style: const TextStyle(color: Colors.white),
          ).tr(),
        ));
  }

  static void changePresent(int present) {
    _present.value = present;
  }
  static void setunit(String present) {
    _unit.value = present;
  }
}

/**
 * 通用校验token方法
 * 
 * PWD：通用密码
 * 
 * */
Uint8List PWD = Uint8List.fromList([0, 0, 0, 0, 0, 0, 0, 0, 0, 0]);
Uint8List retPWD = Uint8List.fromList([0, 0, 0, 0, 0, 0, 0, 0, 0, 0]);
/**
 * 重置密码 / 设置密码方法
 */
toSetThePassWord() async {
  try {
    print("retPWD: ${retPWD}");
    print("============== E8 ==============");
    List<int> readSN_E8 = await Ultra_Read(0xE8, 4);
    print("读取到E8：${readSN_E8}");
    List<int> passSet_E8 = await Ultra_Write(0xE8, 4, retPWD);
    print("passSet：${passSet_E8}");
    List<int> readSNafter_E8 = await Ultra_Read(0xE8, 4);
    print("读取到E8：${readSNafter_E8}");

    print("============== E9 ==============");
    List<int> readSN_E9 = await Ultra_Read(0xE9, 4);
    print("读取到E9：${readSN_E9}");
    List<int> passSet_E9 = await Ultra_Write(0xE9, 4, retPWD.sublist(4, 8));
    print("passSet：${passSet_E9}");
    List<int> readSNafter_E9 = await Ultra_Read(0xE9, 4);
    print("读取到E9：${readSNafter_E9}");

    print("============== EA ==============");
    List<int> readSN_EA = await Ultra_Read(0xEA, 4);
    print("读取到EA：${readSN_EA}");
    List<int> passSet_EA = await Ultra_Write(0xEA, 4, retPWD.sublist(8, 10));
    print("passSet：${passSet_EA}");
    List<int> readSNafter_EA = await Ultra_Read(0xEA, 4);
    print("读取到EA：${readSNafter_EA}");

    print("============== E8 ==============");
    List<int> readSN_End = await Ultra_Read(0xE8, 4);
    print("密码：${readSN_End}");
  } catch (e) {}
}

toPass(doNext) async {
  var availability = await FlutterNfcKit.nfcAvailability;
  if (availability != NFCAvailability.available) {
    // oh-no
  }
  SmartDialog.showLoading(msg: "${tr('nfc.closetip')}...");
  showPresent();
  int timeValue = 30;
  loadingPresent.setunit('s');
  loadingPresent.changePresent(timeValue);
  const period = const Duration(seconds: 1);
  var _timer = null;
  _timer = Timer.periodic(period, (timer) {
    loadingPresent.changePresent(timeValue--);
    if (timeValue == 0) {
      SmartDialog.dismiss();
      _timer.cancel();
    }
  });
  try {
    // timeout only works on Android, while the latter two messages are only for iOS
    var tag = await FlutterNfcKit.poll(
        timeout: const Duration(seconds: 30),
        iosMultipleTagMessage: "Multiple tags found!",
        iosAlertMessage: "Scan your tag");
    print('PWD: ${PWD}');

    Uint8List AUTHADDRESS = Uint8List.fromList([0, 0, 0, 4]);
    print('AUTHADDRESS: ${AUTHADDRESS}');
    // try {
    //   List<int> readSN = await Ultra_Read(0x00, 4); // 读标签SN,如果正常再执行下面的操作
    //   List<int> readProtect = await Ultra_Read(0xE3, 4);
    //   print('标签保护区域 : ${readProtect}');
    //   if (readProtect[3] != AUTHADDRESS[3] && readProtect[3] == 0) {
    //     await toSetThePassWord(); //设置密码
    //     await Ultra_Write(0xE3, 4, AUTHADDRESS); //设置标签保护区域
    //   }
    // } catch (e) {
    //   print(e);
    // }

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

    memcpy(longKey, 0, PWDKey, 0, 6);
    print('longKey : ${longKey}');
    memcpy(shortKey, 0, PWDKey, 6, 4);
    print('shortKey : ${shortKey}');

    Uint8List sendBuff = new Uint8List(1);
    sendBuff[0] = 0xB0;
    PICCRandom = await FlutterNfcKit.transceive(sendBuff);
    for (int i = 0; i < 4; i++) {
      PCDPICCRandom[i] =
          PICCRandom[3 - i] == 0 ? 1 : PICCRandom[3 - i]; // 需要把收到的卡片随机数反向一下
    }
    memcpy(PCDPICCRandom, 4, PICCRandom, 0, 2);
    print('3.生成 longKey : ${longKey}   shortKey : ${shortKey}');

    token = await decode_printcipher(PCDPICCRandom, longKey, shortKey);
    print('4.调用 getDecrypt 生成 encrypt，并转换成 byte 数组 ${token}');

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
    SmartDialog.dismiss();
    _timer.cancel();
    if ("AAAA" == HexUtils.uint8ToHex(result)) {
      await doNext();
    }

    await FlutterNfcKit.finish();
// iOS only: show alert/error message on finish
    await FlutterNfcKit.finish(iosAlertMessage: "Success");
// or
    await FlutterNfcKit.finish(iosErrorMessage: "Failed");
  } catch (e) {
    print(e);
    SmartDialog.dismiss();
    _timer.cancel();
    // launch('https://kong.midea.com/');
  }
}

Future<Uint8List> ACT_AUTH(Uint8List buff) async {
  Uint8List send_buff = Uint8List(5);
  send_buff[0] = 0xB2;
  send_buff[1] = buff[0];
  send_buff[2] = buff[1];
  send_buff[3] = buff[2];
  send_buff[4] = buff[3];
  Uint8List BACKAWAIT = await FlutterNfcKit.transceive(send_buff);
  return BACKAWAIT;
}

void cert_set() {}

Future<Uint8List> Ultra_ReadAll() async {
  Uint8List send_buff = Uint8List(2);
  int blocknum = 222;
  int maxNum = (blocknum.toInt() * 16).toInt();
  Uint8List back = Uint8List(888);
  int k = 0;
  int Address = 4;
  String result = "";
  try {
    for (int i = 0; i < blocknum; i++) {
      send_buff[0] = 0x30;
      send_buff[1] = Address;
      Uint8List BACKAWAIT = await FlutterNfcKit.transceive(send_buff);
      String s = new String.fromCharCodes(BACKAWAIT.sublist(0, 4));
      result = result + s;
      print("Address:${Address}    ${BACKAWAIT}   ${s}");
      for (int start = 0; start < 4; start++) {
        back[i * 4 + start] = BACKAWAIT[start];
      }
      Address += 1;
    }
  } catch (e) {
    print(e);
  }
  print(result);
  return Uint8List.fromList(back);
}

Future<List<int>> Ultra_Read(int blockAddress, int length) async {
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
        '---------------- Ultra_Read blockAddress: ${blockAddress} error ----------------');
    print(e);
  }
  return back;
}

Future<List<int>> Ultra_WriteAll(Uint8List buff) async {
  Uint8List send_buff = Uint8List(6);
  int blocknum = ((buff.length + 3)! / 4).toInt();
  int Address = 4;
  List<int> receBitlen = [];
  if (blocknum > 255) blocknum = 255;
  for (int i = 0; i < blocknum; i++) {
    send_buff[0] = 0xA2;
    send_buff[1] = Address++;
    int buffStart = i * 4;
    for (int buffSet = 0; buffSet < 4; buffSet++) {
      send_buff[buffSet + 2] =
          buff.length <= buffStart + buffSet ? 0 : buff[buffStart + buffSet];
    }
    String s = new String.fromCharCodes(send_buff.sublist(2, 6));
    print(s);
    Uint8List receBuff = await FlutterNfcKit.transceive(send_buff,
        timeout: const Duration(milliseconds: 150));
  }
  return receBitlen;
}

Future<List<int>> Ultra_Write(
    int blockAddress, int length, Uint8List buff) async {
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
      Uint8List receBuff =
          await FlutterNfcKit.transceive(sendBuff.sublist(0, 6));
      receBitlen = [...receBitlen, ...receBuff];
      if (blocknum.toInt() > 1) {
        sleep(const Duration(seconds: 1));
      }
    }
  } catch (e) {
    print(
        '---------------- Ultra_Write blockAddress: ${blockAddress} error ----------------');
    print(receBitlen);
  }
  return receBitlen;
}

/**
 * 通用下发 NFC 方法
 * */
int errorTime = 0;
void addError() {
  errorTime = errorTime + 1;
}

void clearError() {
  errorTime = 0;
}

void sendCodeToNfc(configItem) async {
  try {
    DateTime now = DateTime.now();
    //获取当前时间的年
    int year = now.year;
    //获取当前时间的月
    int month = now.month;
    //获取当前时间的日
    int day = now.day;
    //获取当前时间的时
    int hour = now.hour;
    //获取当前时间的分
    int minute = now.minute;
    //获取当前时间的秒
    int millisecond = now.millisecond;
    String SendingTime = "$year$month$day$hour$minute$millisecond";
    configItem['uptime'] = SendingTime;
    bool isSendSuccess = true;

    SmartDialog.showLoading(msg: tr("nfc.sendtip"));
    /**下发配置 */
    String send = jsonEncode(configItem);
    print("send: ${send}");
    print("/**下发配置 */${send.length}");

    var result = await Ultra_WriteAll(new Uint8List.fromList(send.codeUnits));
    print('Ultra_WriteAll result: ${result}');

    print("/**下发后读取配置 */");
// // Call finish() only once
//     await FlutterNfcKit.finish();
// // iOS only: show alert/error message on finish
//     await FlutterNfcKit.finish(iosAlertMessage: "Success");
// // or
//     await FlutterNfcKit.finish(iosErrorMessage: "Failed");

    // if (isSendSuccess) {
    //   toPass(() => checkConfigIsPass(SendingTime, configItem));
    // }
  } catch (e) {
    SmartDialog.dismiss();
  }
}

checkConfigIsPass(SendingTime, configItem) async {
  /**下发后读取配置 */
  bool isSendSuccess = false;
  for (var record in await FlutterNfcKit.readNDEFRecords(cached: false)) {
    var value = record as ndef.TextRecord;
    var data = json.decode(value.text as String);
    if (data['uptime'] == SendingTime) {
      isSendSuccess = true;
      SmartDialog.dismiss();
      SmartDialog.showToast(tr('nfc.sendsuccess'));
    } else {
      isSendSuccess = false;
      SmartDialog.dismiss();
      SmartDialog.showToast(tr('nfc.senderror'));
    }
  }
  if (!isSendSuccess && errorTime < 5) {
    addError();
    sendCodeToNfc(configItem);
  }
}
