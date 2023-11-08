import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roundcheckbox/roundcheckbox.dart';

Future<Future<sheetBack?>> showCustomModalBottomSheet(context, List options,
    {String titleName = '选择列表',
    required List<String> baseValue,
    required bool isMultiple}) async {
  return showModalBottomSheet<sheetBack>(
    backgroundColor: const Color.fromARGB(0, 107, 107, 107),
    isDismissible: true,
    context: context,
    builder: (BuildContext context) {
      return bottomSheet(
        isMultiple: isMultiple,
        options: options,
        titleName: titleName,
        baseValue: baseValue,
      );
    },
  );
}

class bottomSheet extends StatefulWidget {
  const bottomSheet(
      {super.key,
      required this.isMultiple,
      required this.options,
      required this.titleName,
      required this.baseValue});
  final bool isMultiple;
  final List options;
  final String titleName;
  final List<String> baseValue;
  @override
  State<bottomSheet> createState() => _bottomSheetState();
}

class _bottomSheetState extends State<bottomSheet> {
  List<String> baseValue = [];
  List<int> indexValue = [];

  int initialItem = 0;

  @override
  void initState() {
    super.initState();
    for (var i = 0; i < widget.options.length; i++) {
      if (widget.baseValue.indexOf(widget.options[i]['value'].toString()) !=
          -1) {
        indexValue.add(i);
        initialItem = i;
      }
    }
    baseValue = widget.baseValue;
    if (indexValue.isEmpty && !widget.isMultiple && widget.options.isNotEmpty) {
      indexValue = [0];
      initialItem = 0;
      baseValue = [widget.options[0]['value'].toString()];
      setState(() {
        indexValue;
        baseValue;
        initialItem;
      });
    }
  }

  void setbaseValue(value, index) {
    if (widget.isMultiple) {
      //多选
      if (baseValue.indexOf(value) == -1) {
        baseValue.add(value);
      } else {
        baseValue.removeAt(baseValue.indexOf(value));
      }

      if (indexValue.indexOf(index) == -1) {
        indexValue.add(index);
      } else {
        indexValue.removeAt(indexValue.indexOf(index));
      }

      if (value == 'all' && baseValue.indexOf(value) != -1) {
        for (var i = 0; i < widget.options.length; i++) {
          if (baseValue.indexOf(widget.options[i]['value'].toString()) == -1) {
            baseValue.add(widget.options[i]['value'].toString());
            indexValue.add(i);
          }
        }
      }
    } else {
      //单选
      if (baseValue.indexOf(value) == -1) {
        baseValue = [value];
        indexValue = [index];
      } else {
        baseValue = ['-1'];
        indexValue = [-1];
      }
    }
    setState(() {
      baseValue;
      indexValue;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20.0),
          topRight: Radius.circular(20.0),
        ),
      ),
      height: 320,
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(10, 20, 10, 20),
          child: SizedBox(
            // height: 50,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                    onPressed: () {
                      FocusScope.of(context).unfocus();
                      Navigator.of(context).pop();
                    },
                    child: Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          tr('cancel'),
                          style: const TextStyle(
                              fontWeight: FontWeight.w400,
                              fontSize: 14.0,
                              color: Color.fromRGBO(15, 17, 28, 0.5)),
                        ))),
                Center(
                  child: Text(
                    widget.titleName,
                    style: const TextStyle(
                        fontWeight: FontWeight.w500, fontSize: 20.0),
                  ).tr(),
                ),
                TextButton(
                    onPressed: () {
                      FocusScope.of(context).unfocus();
                      Navigator.of(context)
                          .pop(new sheetBack(baseValue, indexValue));
                    },
                    child: Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          tr('determine'),
                          style: const TextStyle(
                              fontWeight: FontWeight.w400,
                              fontSize: 14.0,
                              color: Color.fromRGBO(43, 52, 72, 1)),
                        )))
              ],
            ),
          ),
        ),

        // const Divider(height: 1.0),
        // 单选
        if (!widget.isMultiple)
          Expanded(
            child: CupertinoPicker(
              scrollController:
                  FixedExtentScrollController(initialItem: initialItem),
              backgroundColor: Colors.white,
              selectionOverlay: Container(
                decoration: BoxDecoration(),
              ),
              itemExtent: 50,
              onSelectedItemChanged: (int index) {
                setbaseValue(widget.options[index]['value'].toString(), index);
              },
              children:
                  List<Widget>.generate(widget.options.length, (int index) {
                return Container(
                  decoration: BoxDecoration(
                    border: Border(
                      top: baseValue.contains(
                                  widget.options[index]['value'].toString()) ||
                              initialItem == index
                          ? BorderSide(
                              color: Theme.of(context).dividerColor,
                              width: 0.5,
                            )
                          : BorderSide.none,
                      bottom: baseValue.contains(
                                  widget.options[index]['value'].toString()) ||
                              initialItem == index
                          ? BorderSide(
                              color: Theme.of(context).dividerColor,
                              width: 0.5,
                            )
                          : BorderSide.none,
                    ),
                  ),
                  child: SizedBox(
                    height: 48,
                    width: 375.w,
                    child: Center(
                      child: Text(widget.options[index]['label'],
                          style: baseValue.contains(widget.options[index]
                                          ['value']
                                      .toString()) ||
                                  initialItem == index
                              ? const TextStyle(
                                  fontWeight: FontWeight.w500,
                                  fontSize: 16.0,
                                  color: Color.fromRGBO(15, 17, 28, 1))
                              : const TextStyle(
                                  fontWeight: FontWeight.w500,
                                  fontSize: 14.0,
                                  color: Color.fromRGBO(15, 17, 28, 0.50))),
                    ),
                  ),
                );
              }),
            ),
          ),
        if (widget.isMultiple)
          Expanded(
            child: ListView.builder(
              itemBuilder: (BuildContext context, int index) {
                return ListTile(
                    enabled: widget.options[index]['disabled'] == null &&
                        !baseValue.contains(
                            widget.options[index]['value'].toString()),
                    onTap: () {
                      setbaseValue(
                          widget.options[index]['value'].toString(), index);
                    },
                    horizontalTitleGap:0,
                    title: Text(widget.options[index]['label'].toString(),
                            style: const TextStyle(
                                color: Color.fromRGBO(13, 13, 13, 1),
                                decoration: TextDecoration.none,
                                // 文字大小
                                fontSize: 14.0,
                                // normal 正常，italic 斜体
                                fontStyle: FontStyle.normal,
                                // 字体的粗细
                                fontWeight: FontWeight.w400,
                                // 文字间的宽度
                                letterSpacing: 1.0))
                        .tr(),
                    leading: RoundCheckBox(
                      isChecked: baseValue
                          .contains(widget.options[index]['value'].toString()),
                      onTap: widget.options[index]['disabled'] != null &&
                              !baseValue.contains(
                                  widget.options[index]['value'].toString())
                          ? null
                          : (selected) {
                              setbaseValue(
                                  widget.options[index]['value'].toString(),
                                  index);
                            },
                      size: 20,
                      checkedWidget: const Icon(
                        Icons.check,
                        color: Colors.white,
                        size: 16,
                      ),
                      checkedColor: Theme.of(context).colorScheme.secondary,
                      border: Border.all(
                          // width: 1,
                          color: Theme.of(context).colorScheme.secondary),
                    ));
              },
              itemCount: widget.options.length,
            ),
          ),
      ]),
    );
  }
}

class sheetBack {
  final List<String> _baseValue;
  final List<int> _indexValue;

  sheetBack(this._baseValue, this._indexValue);

  List<String>? get baseValue => _baseValue;
  List<int>? get indexValue => _indexValue;
}
