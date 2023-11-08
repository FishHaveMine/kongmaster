/*
 * @Author: FishHaveMine 751174479@qq.com
 * @Date: 2022-12-15 17:02:00
 * @LastEditors: FishHaveMine 751174479@qq.com
 * @LastEditTime: 2023-04-18 16:18:13
 * @FilePath: /kong_matser/lib/views/page/Bluetooth/wukong/devicePage/page/model/IFTTTCard_viewModel.dart
 * @Description: 这是默认设置,请设置`customMade`, 打开koroFileHeader查看配置 进行设置: https://github.com/OBKoro1/koro1FileHeader/wiki/%E9%85%8D%E7%BD%AE
 */


import 'package:kong/views/page/Class/deviceTypeList.dart';

List<Map<String, dynamic>> conditionstOp = [];
void initConditionstOp() {
  if (conditionsList.isNotEmpty) {
    for (int i = 0; i < conditionsList.length; i++) {
      var element = conditionsList[i];
      conditionstOp.add(
          {'text': element['name'], 'label': element['name'], 'value': element['id']});
    }
  } else if (configJson['conditions'] != null) {
    for (int i = 0; i < configJson['conditions'].length; i++) {
      var element = configJson['conditions'][i];
      conditionstOp.add(
          {'text': element[1]['name'], 'label': element[1]['name'], 'value': element[0]});
    }
  }
}
