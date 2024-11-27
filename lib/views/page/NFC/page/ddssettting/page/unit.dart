import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:kong/unit/style.dart';

class Validation {
  final bool? required;
  final int? minLength;
  final int? maxLength;
  final bool? email;
  final bool? cannotContainSpace;

  const Validation(
      {this.required,
      this.minLength,
      this.maxLength,
      this.email,
      this.cannotContainSpace});

  @override
  String? _validate(value) {
    if ((required != null && required != false) &&
        (value == null || value.isEmpty)) {
      return tr('validateTip');
    } else if (minLength != null && value.length < minLength) {
      return "${tr('validateTip1')}$minLength${tr('validateTip5')}";
    } else if (maxLength != null && value.length > maxLength) {
      return "${tr('validateTip2')}$maxLength${tr('validateTip5')}";
    } else if (cannotContainSpace != null && cannotContainSpace != false) {
      RegExp spaceReg = new RegExp(r'\s');
      if (spaceReg.hasMatch(value)) {
        return tr("validateTip3");
      }
    }
    return null;
  }
}

Future<bool?> delectConfirm(
  context, {
  tip: 'delectConfirm',
  cancelText: 'cancel',
  confirmText: 'determine',
}) async {
  bool? bakc = false;
  bakc = await showModalBottomSheet<bool>(
      backgroundColor: Color.fromARGB(0, 107, 107, 107),
      isDismissible: true,
      context: context,
      builder: (BuildContext context) {
        return Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(20.0),
              topRight: const Radius.circular(20.0),
            ),
          ),
          height: 330,
          child: Column(
            children: [
              Container(
                height: 250,
                child: Center(
                  child: Text(tr(tip), style: getTipTitle(context)),
                ),
              ),
              Padding(
                  padding: EdgeInsets.all(15),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SizedBox(
                          width: 155.w, // 宽度值必须设置为double.infinity
                          height: 48,
                          child: ElevatedButton(
                              style: ButtonStyle(
                                  backgroundColor:
                                      MaterialStateProperty.all(Colors.white),
                                  side: MaterialStateProperty.all(BorderSide(
                                      width: 1,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .secondary)),
                                  //定义文本的样式 这里设置的文本颜色，但是是不会起作用的
                                  textStyle: MaterialStateProperty.all(
                                      const TextStyle(
                                          fontSize: 16,
                                          color: Color(0xFF12507B))),
                                  foregroundColor: MaterialStateProperty.all(
                                      Theme.of(context).colorScheme.secondary),
                                  // 设置按钮圆角大小
                                  shape: MaterialStateProperty.all(
                                      const RoundedRectangleBorder(
                                          borderRadius: BorderRadius.all(
                                              Radius.circular(8))))),
                              onPressed: () {
                                Navigator.of(context).pop(false);
                              },
                              child: Text(cancelText).tr())),
                      SizedBox(
                          width: 155.w, // 宽度值必须设置为double.infinity
                          height: 48,
                          child: ElevatedButton(
                              style: ButtonStyle(
                                  backgroundColor: MaterialStateProperty.all(
                                      Theme.of(context).colorScheme.secondary),
                                  //定义文本的样式 这里设置的文本颜色，但是是不会起作用的
                                  textStyle: MaterialStateProperty.all(
                                      const TextStyle(fontSize: 14)),
                                  // 设置按钮圆角大小
                                  shape: MaterialStateProperty.all(
                                      const RoundedRectangleBorder(
                                          borderRadius: BorderRadius.all(
                                              Radius.circular(8))))),
                              onPressed: () {
                                Navigator.of(context).pop(true);
                              },
                              child: Text(confirmText).tr()))
                    ],
                  ))
            ],
          ),
        );
      });
  return bakc;
}

class MinMaxTextInputFormatter extends TextInputFormatter {
  final double min;
  final double max;

  MinMaxTextInputFormatter(this.min, this.max);

  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    final double? value = double.tryParse(newValue.text);
    final double? oldvalue = double.tryParse(oldValue.text);
    if (value == null) {
      return TextEditingValue(
        text: '',
      );
    }
    if (value < min) {
      return TextEditingValue(
        text: oldvalue == null ? min.toString() : oldvalue.toString(),
        selection: TextSelection.collapsed(
            offset: oldvalue == null ? 1 : oldvalue.toString().length),
      );
    } else if (value > max) {
      return TextEditingValue(
        text: max.toString(),
        selection: TextSelection.collapsed(offset: max.toString().length),
      );
    }
    return newValue;
  }
}

class MinMaxTextInputIntFormatter extends TextInputFormatter {
  final int min;
  final int max;

  MinMaxTextInputIntFormatter(this.min, this.max);

  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    final int? value = int.tryParse(newValue.text);
    final int? oldvalue = int.tryParse(oldValue.text);
    if (value == null) {
      return TextEditingValue(
        text: newValue.text == '-' ? newValue.text : '',
        selection: TextSelection.collapsed(offset:newValue.text == '-' ? newValue.text.length : 0)
      );
    }
    
    if (value < min) {
      return TextEditingValue(
        text: oldvalue == null ? min.toString() : oldvalue.toString(),
        selection: TextSelection.collapsed(
            offset: oldvalue == null ? 1 : oldvalue.toString().length),
      );
    } else if (value > max) {
      return TextEditingValue(
        text: max.toString(),
        selection: TextSelection.collapsed(offset: max.toString().length),
      );
    }
    return newValue;
  }
}

class _NumberRangeTextInputFormatter extends TextInputFormatter {
  final double minValue;
  final double maxValue;

  _NumberRangeTextInputFormatter(this.minValue, this.maxValue);

  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    final text = newValue.text;
    final number = double.tryParse(text) ?? minValue;
    final value = number.clamp(minValue, maxValue);
    final newText = value.toStringAsFixed(newValue.selection.end);
    return TextEditingValue(
      text: newText,
      selection: newValue.selection.copyWith(
        baseOffset: newText.length,
        extentOffset: newText.length,
      ),
    );
  }
}
