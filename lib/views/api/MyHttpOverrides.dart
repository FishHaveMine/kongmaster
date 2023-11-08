/*
 * @Author: FishHaveMine 751174479@qq.com
 * @Date: 2023-04-28 17:57:13
 * @LastEditors: FishHaveMine 751174479@qq.com
 * @LastEditTime: 2023-05-03 16:16:38
 * @FilePath: /kong_matser/lib/views/api/MyHttpOverrides.dart
 * @Description: 这是默认设置,请设置`customMade`, 打开koroFileHeader查看配置 进行设置: https://github.com/OBKoro1/koro1FileHeader/wiki/%E9%85%8D%E7%BD%AE
 */
import 'dart:io';

class MyHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    // TODO: implement createHttpClient
    return super.createHttpClient(context)
      ..badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
  }
}
