/*
 * @Author: hanlifeng 
 * @Date: 2024-05-Tu 04:25:45 
 * @Last Modified by:   hanlifeng 
 * @Last Modified time: 2024-05-Tu 04:25:45 
 * 
 * 封装的UDP交互包，下发UDP控制后，返回收到的返回包，有超时判断
 * 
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

// gettoken	获取token
// get_device_status	获取设备状态
// device_control	控制设备
// set_config_common	设置common配置
// set_config_deviceList	设置设备列表
// set_config_sceneList	设置情景配置
// set_config_scheduleList	设置日程配置
// get_config_common	获取common配置
// get_config_deviceList	获取设备列表
// get_config_sceneList	获取情景配置
// get_config_scheduleList	获取日程配置
// get_ac_list	获取空调列表
// search_ac_bus	搜索空调总线

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:kong/unit/style.dart';

int seq = 0;
String token = '';
String ipAddress = ''; // 搜索并链接的VRF设备IP

toMd5(str) {
  final bytes = utf8.encode(str);
  final md5Hash = md5.convert(bytes);

  final md5Str = md5Hash.toString();
  return md5Str.toUpperCase();
}

class UdpService {
  final InternetAddress address;
  final int port;

  UdpService({required this.address, required this.port});

  Future<dynamic> post(Map<String, dynamic> data) async {
    // 比如seq=123456, token=tttttt,user=uuuuuu,password=pppppp,
    // sign=md5(123456ttttttuuuuuupppppp)
    seq++;
    String user = 'admin';
    String password = '123AB@ab';
    data["seq"] = seq;
    data["isAck"] = 0;
    data["token"] = token;
    data["sign"] = toMd5('$seq$token$user$password${data['op']}' + '0');
    final String message = jsonEncode(data);
    final RawDatagramSocket socket =
        await RawDatagramSocket.bind(InternetAddress.anyIPv4, 41800);

    socket.send(utf8.encode(message), address, 8101);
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
          var back = jsonDecode(message);
          if (back['errorCode'] != null &&
              (back['errorCode'] == 3 || back['errorCode'] == 4)) {
            errorStatusTime = 0;
            refreshToken(() => {completer.completeError(back['errorMsg'])});
          } else {
            completer.complete(jsonDecode(message));
          }
          socket.close();
        }
      }
    });

    return completer.future;
  }
}

UdpService? udpService;

int errorStatusTime = 0;
refreshToken(callBaek) async {
  try {
    var back = await udpService?.post({
      "op": "gettoken",
      "seq": seq,
      "isAck": 0,
      "data": {},
      "token": "",
      "sign": ""
    });
    errorStatusTime = 0;
    token = back['token'];
    callBaek();
  } catch (e) {
    print(e);
    errorStatusTime++;
    if (errorStatusTime < 20) {
      refreshToken(callBaek);
    }
  }
}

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
