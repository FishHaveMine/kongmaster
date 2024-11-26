/*
 * @Author: hanlf2 751174479@qq.com
 * @Date: 2023-02-23 15:23:11
 * @LastEditors: hanlf2 751174479@qq.com
 * @LastEditTime: 2024-11-25 17:22:57
 * @FilePath: /kong-master/lib/views/public/otpInput.dart
 * @Description: 这是默认设置,请设置`customMade`, 打开koroFileHeader查看配置 进行设置: https://github.com/OBKoro1/koro1FileHeader/wiki/%E9%85%8D%E7%BD%AE
 */
// Create an input widget that takes only one digit
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class OtpInput extends StatelessWidget {
  final TextEditingController controller;
  final bool autoFocus;
  const OtpInput(this.controller, this.autoFocus, {Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 60,
      width: 50,
      child: TextFormField(
        autofocus: autoFocus,
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        controller: controller,
        maxLength: 1,
        cursorColor: Theme.of(context).primaryColor,
        decoration: const InputDecoration(
            border: OutlineInputBorder(),
            counterText: '',
            hintStyle: TextStyle(color: Colors.black, fontSize: 20.0)),
         validator: (String? value) {
            if (value == null || value.isEmpty) {
              return tr('inpttip');
            } else {
              int changeValue = int.parse(value);
              return changeValue > 0 && changeValue < 256 ? null : tr('inpttipnumber');
            }
          },
        onChanged: (value) {
          if (value.length == 1) {
            FocusScope.of(context).nextFocus();
          }
        },
      ),
    );
  }
}
