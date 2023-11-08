/*
 * @Author: FishHaveMine 751174479@qq.com
 * @Date: 2023-09-20 17:17:31
 * @LastEditors: FishHaveMine 751174479@qq.com
 * @LastEditTime: 2023-11-02 15:39:52
 * @FilePath: /kong_matser/lib/views/testPage/NFCIocTest.dart
 * @Description: 这是默认设置,请设置`customMade`, 打开koroFileHeader查看配置 进行设置: https://github.com/OBKoro1/koro1FileHeader/wiki/%E9%85%8D%E7%BD%AE
 */
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_nfc_kit/flutter_nfc_kit.dart';
class NFCPage extends StatefulWidget {
  @override
  _NFCPageState createState() => _NFCPageState();
}
class _NFCPageState extends State<NFCPage> {
  String _data = '';
  List<int> back = [];
  /// NFC读取单条指令
  Future<List<int>> _Ultra_Read(int blockAddress, int length) async {
    var availability = await FlutterNfcKit.nfcAvailability;
    if (availability != NFCAvailability.available) {
      // oh-no
    }
// timeout only works on Android, while the latter two messages are only for iOS
    var tag = await FlutterNfcKit.poll(
        timeout: const Duration(seconds: 10),
        iosMultipleTagMessage: "Multiple tags found!",
        iosAlertMessage: "Scan your tag");
// iOS only: set alert message on-the-fly
// this will persist until finish()
    // await FlutterNfcKit.setIosAlertMessage("hi there!");
    // print('NFC读取单条指令');
    // Uint8List send_buff = Uint8List(2);
    // double blocknum = (length + 15) / 16;
    // int maxNum = (blocknum.toInt() * 16).toInt();
    // int k = 0;
    // int Address = blockAddress;
    // try {
    //   for (int i = 0; i < blocknum.toInt(); i++) {
    //     // print("Address:${Address}");
    //     send_buff[0] = 0x30;
    //     send_buff[1] = Address;
    //     Uint8List BACKAWAIT = await FlutterNfcKit.transceive(send_buff);
    //     back = [...back, ...BACKAWAIT];
    //     Address += 0x04;
    //   }
    // } catch (e) {
    //   print(
    //       '---------------- _Ultra_Read blockAddress: ${blockAddress} error ----------------');
    //   print(e);
    // }
    return back;
  }
  Future<void> _readNFC() async {
    try {
      List<int> readSN = await _Ultra_Read(0x00, 4); // 读标签SN,如果正常再执行下面的操作
      print(readSN);
    } on PlatformException catch (e) {
      setState(() {
        _data = 'Error: ${e.message}';
      });
    }
  }
  Future<void> _writeNFC() async {}
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('NFC Page'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'NFC Data:',
              style: TextStyle(fontSize: 24),
            ),
            SizedBox(height: 10),
            Text(
              _data,
              style: TextStyle(fontSize: 18),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: _readNFC,
              child: Text('Read NFC'),
            ),
            SizedBox(height: 10),
            ElevatedButton(
              onPressed: _writeNFC,
              child: Text('Write NFC'),
            ),
          ],
        ),
      ),
    );
  }
}
