/*
 * @Author: FishHaveMine 751174479@qq.com
 * @Date: 2023-09-09 10:36:56
 * @LastEditors: hanlf2 751174479@qq.com
 * @LastEditTime: 2024-11-25 18:11:08
 * @FilePath: /kong_matser/lib/views/public/DropdownList.dart
 * @Description: 这是默认设置,请设置`customMade`, 打开koroFileHeader查看配置 进行设置: https://github.com/OBKoro1/koro1FileHeader/wiki/%E9%85%8D%E7%BD%AE
 */
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../unit/style.dart';

_validatorBase(String? field) {
  return null;
}

class MyDropdownButtonFormField extends StatefulWidget {
  MyDropdownButtonFormField({
    Key? key,
    required this.changeCallBack,
    required this.title,
    required this.optionsList,
    required this.initValue,
    this.isRequired = true,
    this.isDisable = false,
    this.divValidator = _validatorBase,
    this.needTr = true,
  }) : super(key: key);
  bool isRequired = true;
  bool isDisable = false;
  bool needTr = false;
  Function divValidator = () {
    return null;
  };
  final String title;
  final String initValue;
  final List<Map<String, dynamic>> optionsList;
  final ValueChanged<dynamic> changeCallBack;
  @override
  State<MyDropdownButtonFormField> createState() =>
      _MyDropdownButtonFormFieldState();
}

class _MyDropdownButtonFormFieldState extends State<MyDropdownButtonFormField> {
  String? _selectedOption;

  List<DropdownMenuItem<String>> stringItems = [];
  @override
  void initState() {
    super.initState();
    if (widget.initValue.isNotEmpty && widget.initValue != '--') {
      setState(() {
        _selectedOption = widget.initValue;
      });
    }
    List<Map<String, dynamic>> items = widget.optionsList; // 原始列表
    stringItems = items.map((item) {
      return DropdownMenuItem<String>(
        value: item!['value'].toString(), // 假设 Map 中有一个名为 value 的键
        child: SizedBox(
          width: 240,
          child:  widget.needTr
            ? Text(tr(item!['label']))
            : Text(item!['label']),
        ),
         // 假设 Map 中有一个名为 label 的键
      );
    }).toList();
    setState(() {
      stringItems;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      child: IgnorePointer(
        ignoring: widget.isDisable,
        child:DropdownButtonFormField<String>(
          // menuMaxHeight: 240,
          validator: (String? value) {
            if (widget.isRequired) {
              if (value == null || value.isEmpty) {
                return tr('selectisRequired');
              } else {
                return widget.divValidator(value);
              }
            } else {
              return null;
            }
          },
          decoration: InputDecoration(
            labelText: widget.title == '' ? null : widget.title,
            hintText: "${tr("self.input")}${widget.title}",
            labelStyle: getTipContent(context),
            filled: widget.title == '',
            fillColor: const Color.fromRGBO(243, 243, 243, 1),
            errorBorder: const OutlineInputBorder(
              borderSide:
                  BorderSide(width: 0, color: Color.fromRGBO(0, 0, 0, 0)),
            ),
            focusedBorder: UnderlineInputBorder(
                borderSide: widget.title == ''
                    ? const BorderSide(color: Color.fromRGBO(0, 0, 0, 0.0))
                    : const BorderSide(color: Color.fromRGBO(0, 0, 0, 0.06))),
            enabledBorder: UnderlineInputBorder(
                borderSide: widget.title == ''
                    ? const BorderSide(color: Color.fromRGBO(0, 0, 0, 0.0))
                    : const BorderSide(color: Color.fromRGBO(0, 0, 0, 0.06))),
            // prefixIcon: Icon(Icons.person)
          ),
          value: _selectedOption,
          items: stringItems,
          onChanged: (newValue) {
            setState(() {
              _selectedOption = newValue!;
            });
            widget.changeCallBack(newValue);
          },
          selectedItemBuilder: (BuildContext context) {
            return stringItems;
          },
        ),
        ),
    );
  }
}
