/*
 * @Author: FishHaveMine 751174479@qq.com
 * @Date: 2023-11-29 15:11:26
 * @LastEditors: FishHaveMine 751174479@qq.com
 * @LastEditTime: 2023-11-29 15:35:11
 * @FilePath: /kong_matser/lib/views/page/NFC/nfcConfig/share.dart
 * @Description: 这是默认设置,请设置`customMade`, 打开koroFileHeader查看配置 进行设置: https://github.com/OBKoro1/koro1FileHeader/wiki/%E9%85%8D%E7%BD%AE
 */
import 'package:get/get.dart';

class configController extends GetxController {
  var config = {}.obs;

  void setConfig(val) {
    config.value = config;
    update();
  }
}