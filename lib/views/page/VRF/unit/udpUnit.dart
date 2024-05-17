/*
 * @Author: FishHaveMine 751174479@qq.com
 * @Date: 2024-04-22 11:09:19
 * @LastEditors: FishHaveMine 751174479@qq.com
 * @LastEditTime: 2024-05-17 09:22:10
 * @FilePath: /kong_matser/lib/views/page/VRF/unit/udpUnit.dart
 * @Description: 这是默认设置,请设置`customMade`, 打开koroFileHeader查看配置 进行设置: https://github.com/OBKoro1/koro1FileHeader/wiki/%E9%85%8D%E7%BD%AE
 */

// 字段	数据类型	备注
// op	字符串	命令
// seq	整数	数据包序号, 配对请求/响应
// isAck	整数	请求=0, 响应=1
// data	Json对象	数据体, 比如为操作所需的各种参数
// errorCode	整数	0-无错误, 其它-错误代码, 响应包才有
// errorMsg	字符串	错误代码字符串, 响应包才有
// token	字符串	服务端返回的token,需要跟服务端内部一致,
// gettoken命令除外,
// sign	字符串	seq+token+user+password组成的字符串的md签名,
// 签名正确才给予响应.

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:kong/unit/style.dart';
import 'package:kong/views/page/VRF/share.dart';
import 'package:provider/provider.dart';
import 'package:kong/globalData.dart';
import '../page/index.dart';

int seq = 0;
String token = '';
String ipAddress = '';

class UdpService {
  final InternetAddress address;
  final int port;

  UdpService({required this.address, required this.port});

  Future<dynamic> post(Map<String, dynamic> data) async {
    seq++;
    data["seq"] = seq;
    data["isAck"] = 0;
    data["token"] = token;
    data["sign"] = '$seq$token';
    final String message = jsonEncode(data);
    final RawDatagramSocket socket =
        await RawDatagramSocket.bind(InternetAddress.anyIPv4, 0);

    socket.send(utf8.encode(message), address, port);
    socket.readEventsEnabled = true; // 允许读取事件
    socket.writeEventsEnabled = true; // 允许写入事件次接收相同的广播数据包
    final Completer<dynamic> completer = Completer<dynamic>();
    Timer timer = Timer(const Duration(seconds: 5), () {
      completer.completeError('Timeout');
      socket.close();
    });
    socket.listen((RawSocketEvent event) {
      if (event == RawSocketEvent.read) {
        Datagram? datagram = socket.receive();
        if (datagram != null) {
          timer.cancel();
          String message = utf8.decode(datagram.data);
          completer.complete(jsonDecode(message));
          socket.close();
        }
      }
    });

    return completer.future;
  }
}

UdpService? udpService;




class weekShow extends StatelessWidget {
  String week;
  weekShow({super.key, required this.week});

  @override
  Widget build(BuildContext context) {
    List weeks = week.split('');
    return ListView.builder(
      itemCount: weeks.length,
      scrollDirection: Axis.horizontal,
      itemBuilder: (BuildContext context, int index) {
        return Center(
          child: Text(
            tr('wdays${weeks[index]}') + (weeks.length - 1 != index ? '、' : ''),
            style: deviceCardDescription(context),
          ),
        );
      },
    );
  }
}
