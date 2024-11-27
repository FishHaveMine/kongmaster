/*
 * @Author: FishHaveMine 751174479@qq.com
 * @Date: 2023-09-07 14:16:43
 * @LastEditors: FishHaveMine 751174479@qq.com
 * @LastEditTime: 2023-09-07 14:24:36
 * @FilePath: /kong_matser/lib/views/public/kongButton.dart
 * @Description: 这是默认设置,请设置`customMade`, 打开koroFileHeader查看配置 进行设置: https://github.com/OBKoro1/koro1FileHeader/wiki/%E9%85%8D%E7%BD%AE
 */
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class kongButton extends StatefulWidget {
  String label;
  Size buttonSize;
  late final VoidCallback onPress;
  bool isSubmit;
  kongButton(
      {super.key,
      required this.label,
      required this.buttonSize,
      required this.onPress,
      required this.isSubmit});

  @override
  State<kongButton> createState() => _kongButtonState();
}

class _kongButtonState extends State<kongButton> {
  @override
  Widget build(BuildContext context) {
    // 获取当前的语言
    Locale currentLocale = context.locale;

    // 获取语言代码和国家代码
    String languageCode = currentLocale.languageCode ?? "";
    return TextButton(
        style: ButtonStyle(
          minimumSize: MaterialStateProperty.all<Size>(widget.buttonSize),
          backgroundColor: MaterialStateProperty.all<Color>(widget.isSubmit
              ? Color.fromRGBO(18, 80, 123, 1)
              : Colors.transparent),
          shape: MaterialStateProperty.all<RoundedRectangleBorder>(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
              side: const BorderSide(color: Color.fromRGBO(18, 80, 123, 1)),
            ),
          ),
        ),
        onPressed: () {
          widget.onPress();
        },
        child: Text(
          widget.label.toUpperCase(),
          style: TextStyle(
              fontSize: languageCode == "en" ? 13 : 16,
              fontWeight: FontWeight.w500,
              color: widget.isSubmit
                  ? Colors.white
                  : const Color.fromRGBO(18, 80, 123, 1)),
        ));
  }
}
