import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
// 引入Socket.io
import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:udp/udp.dart';
class SocketPage extends StatefulWidget {
  const SocketPage({super.key});
  @override
  _SocketPageState createState() => _SocketPageState();
}
// Future initUdp() {
//   // 加载配置项
//   // HttpClient _httpClient = HttpClient();
//   // var url = 'http://' + d.address.address.toString() + ':3002/getJson';
//   // var httpClient = HttpClient();
//   // try {
//   //   var request = await httpClient.getUrl(Uri.parse(url));
//   //   var response = await request.close();
//   //   if (response.statusCode == HttpStatus.ok) {
//   //     var json = await response.transform(utf8.decoder).join();
//   //     var data = jsonDecode(json);
//   //     print(data);
//   //   }
//   // } catch (exception) {
//   //   print(exception.toString());
//   // }
//   // RawDatagramSocket.bind(InternetAddress.anyIPv4, 8061)
//   //     .then((RawDatagramSocket socket) {
//   //   //就是这一句，不然会提示错误
//   //   socket.broadcastEnabled = true;
//   //   /**发送UDP */
//   //   Future.delayed(const Duration(milliseconds: 1000), () {
//   //     socket.send(
//   //         [0x44, 0x48, 0x01, 0x01], InternetAddress("192.168.100.255"), 8060);
//   //   });
//   //   /**接收UDP */
//   //   socket.listen((RawSocketEvent e) {
//   //     Datagram? d = socket.receive();
//   //     if (d == null) return;
//   //     String message = Utf8Decoder().convert(d.data);
//   //     print(
//   //         'Datagram from ${d.address.address}:${d.port}: ${message} : ${'http://' + d.address.address.toString()}');
//   //   });
//   // });
// }
class _SocketPageState extends State<SocketPage> {
  ScrollController _scrollController = new ScrollController();
  late IO.Socket socket;
  List messageList = [];
  var _udp = null;
  @override
  void initState() {
    super.initState();
    print(InternetAddress.anyIPv4);
    RawDatagramSocket.bind(InternetAddress.anyIPv4, 8061)
        .then((RawDatagramSocket socket) {
      _udp = socket;
      //就是这一句，不然会提示错误
      socket.broadcastEnabled = true;
      String sendString = "Who is DDS?";
      /**发送UDP */
      Future.delayed(const Duration(milliseconds: 1000), () {
        socket.send(
            sendString.codeUnits, InternetAddress("192.168.100.255"), 8060);
      });
      /**接收UDP */
      socket.listen((RawSocketEvent e) {
        Datagram? d = socket.receive();
        if (d == null) return;
        String message = Utf8Decoder().convert(d.data);
        print(
            'Datagram from ${d.address.address}:${d.port}: ${message} : ${'http://' + d.address.address.toString()}');
      });
    });
    // 和 socket服务器端建立连接
    // this.socket = IO.io('http://192.168.100.150:3002', <String, dynamic>{
    //   'transports': ['websocket'],
    // });
    // // 连接事件
    // this.socket.on('connect', (_) {
    //   print('connect..');
    //   // const timeout = const Duration(seconds: 1);
    //   // Timer.periodic(timeout, (timer) {
    //   //   //callback function
    //   //   //1s 回调一次
    //   //   this.socket.emit('send', DateTime.now().toString());
    //   //   // timer.cancel();  // 取消定时器
    //   // });
    // });
    // // 接受来自服务端的数据
    // this.socket.on('resend', (data) {
    //   print(data);
    //   setState(() {
    //     this.messageList.add(data);
    //   });
    //   // 改变滚动条的位置
    //   this
    //       ._scrollController
    //       .jumpTo(_scrollController.position.maxScrollExtent + 80);
    // });
    // // 断开连接
    // this.socket.on('disconnect', (_) {
    //   print('disconnect');
    // });
  }
  @override
  deactivate() {
    print('deactivate');
    super.deactivate();
    if (_udp != null) {
      _udp.close();
      _udp = null;
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.add),
        onPressed: () {
          // 发送数据到服务端
          this.socket.emit('toServer', {"username": 'aiguangyuan', "age": 18});
        },
      ),
      body: ListView.builder(
        // 滚动控制器
        controller: this._scrollController,
        itemCount: this.messageList.length,
        itemBuilder: (context, index) {
          return ListTile(
            title: Text("${this.messageList[index]}"),
          );
        },
      ),
    );
  }
}
