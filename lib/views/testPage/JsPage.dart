// /*
//  * @Author: FishHaveMine 751174479@qq.com
//  * @Date: 2023-03-01 09:02:25
//  * @LastEditors: FishHaveMine 751174479@qq.com
//  * @LastEditTime: 2023-11-02 15:38:55
//  * @FilePath: /kong_matser/lib/views/testPage/JsPage.dart
//  * @Description: 这是默认设置,请设置`customMade`, 打开koroFileHeader查看配置 进行设置: https://github.com/OBKoro1/koro1FileHeader/wiki/%E9%85%8D%E7%BD%AE
//  */
// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_js/flutter_js.dart';
// class FlutterJsHomeScreen extends StatefulWidget {
//   final JavascriptRuntime javascriptRuntime = getJavascriptRuntime();
//   @override
//   _FlutterJsHomeScreenState createState() => _FlutterJsHomeScreenState();
// }
// class _FlutterJsHomeScreenState extends State<FlutterJsHomeScreen> {
//   String _jsResult = '';
//   final JavascriptRuntime javascriptRuntime = getJavascriptRuntime();
//   String? _quickjsVersion;
//   Process? _process;
//   final bool _processInitialized = false;
//   Future<String> evalJS() async {
//     String jsResult = await rootBundle.loadString("assets/js/unit.js");
//     widget.javascriptRuntime.evaluate(jsResult + "");
//     return jsResult;
//   }
//   @override
//   void initState() {
//     super.initState();
//     // widget.javascriptRuntime.onMessage('ConsoleLog2', (args) {
//     //   print('ConsoleLog2 (Dart Side): $args');
//     //   return json.encode(args);
//     // });
//   }
//   @override
//   dispose() {
//     super.dispose();
//     //widget.javascriptRuntime.dispose();
//     javascriptRuntime.dispose();
//   }
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('FlutterJS Example'),
//       ),
//       body: Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: <Widget>[
//             Text(
//               'JS Evaluate Result:\n\n$_jsResult\n',
//               textAlign: TextAlign.center,
//             ),
//             const SizedBox(
//               height: 20,
//             ),
//             const Padding(
//               padding: EdgeInsets.all(10),
//               child: Text(
//                   'Click on the big JS Yellow Button to evaluate the expression bellow using the flutter_js plugin'),
//             ),
//             const Padding(
//               padding: EdgeInsets.all(8.0),
//               child: Text(
//                 "Math.trunc(Math.random() * 100).toString();",
//                 style: TextStyle(
//                     fontSize: 12,
//                     fontStyle: FontStyle.italic,
//                     fontWeight: FontWeight.bold),
//               ),
//             ),
//             Text(
//               'QuickJS Version\n${_quickjsVersion ?? '<NULL>'}',
//               textAlign: TextAlign.center,
//             )
//           ],
//         ),
//       ),
//       floatingActionButton: FloatingActionButton(
//         //backgroundColor: Colors.transparent,
//         onPressed: () async {
//            await evalJS();
//             final expression = """getUTF8StringBytes(
//                          "obj1"
//                          )
//                          """;
//             String jsResult =
//                 widget.javascriptRuntime.evaluate(expression).stringResult;
//             print(jsResult);
//         },
//       ),
//     );
//   }
// }
