import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:kong/views/page/Class/deviceTypeList.dart';
import 'package:kong/views/public/inputSelect.dart';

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
      return '输入不能为空';
    } else if (minLength != null && value.length < minLength) {
      return "输入最短$minLength个字符";
    } else if (maxLength != null && value.length > maxLength) {
      return "输入最长$maxLength个字符";
    } else if (cannotContainSpace != null && cannotContainSpace != false) {
      RegExp spaceReg = new RegExp(r'\s');
      if (spaceReg.hasMatch(value)) {
        return "输入不能出现空格";
      }
    }
    return null;
  }
}

/**
 * 页面构造方法
 * IO_page: 构建IO Switch组件
 */
Widget createIOItem(_index, configJson) {
  var itemValue = true.obs;
  itemValue.value = configJson['IO'][_index]['enable'];
  if( configJson['IO'][_index]['Model'] == null)
  {
    configJson['IO'][_index]['Model'] = '';
  }
  List<Map<String, dynamic>> ModelList = [
    {'text': '-', 'label': '-', 'value':''}
  ];
  for (var element in configJson['WU-IO-Model']) {
     ModelList.add({'text': element["label"], 'label': element["label"], 'value': element["value"]});
  }
  return Obx(() => Container(
        child: Column(
          children: [
            ListTile(
                title: Padding(
                  padding: const EdgeInsets.fromLTRB(0, 0, 0, 0),
                  child: Text("模块${_index + 1}"),
                ),
                trailing: Switch(
                    value: itemValue.value,
                    onChanged: (value) {
                      itemValue.value = value;
                      configJson['IO'][_index]['enable'] = value;
                    })),
            if (configJson['IO'][_index]['Model'] != null)
              ListTile(
                  title: const Padding(
                    padding: EdgeInsets.fromLTRB(0, 0, 0, 0),
                    child: Text(''),
                  ),
                  trailing: Container(
                    width: 180,
                    color:  const Color.fromRGBO(169, 169, 169, 0.545),
                    child: Padding(padding: const EdgeInsets.fromLTRB(0, 5, 0, 5),child: Row(
                      children: [
                        SizedBox(
                          width: 180 - 16 - 5,
                          child: inputSelect(
                              isMultiple: false,
                              isNormalStyle: false,
                              showBorder: false,
                              title: '',
                              optionsList: ModelList ?? [],
                              initValue: [configJson['IO'][_index]['Model']],
                              changeCallBack: (value) {
                                if (value != null) {
                                  configJson['IO'][_index]['Model'] = value;
                                }
                              }),
                        ),
                        const Icon(
                          Icons.keyboard_arrow_down,
                          size: 16,
                        ),
                        const SizedBox(
                          width: 5,
                        )
                      ],
                    ),),
                  ))
          ],
        ),
      ));
}

// Widget IO_page(configJson, context) {
//   var FromBase = Card(
//     shadowColor: Theme.of(context).shadowColor, // 阴影颜色
//     elevation: 5, // 阴影高度
//     borderOnForeground: false, // 是否在 child 前绘制 border，默认为 true
//     margin: const EdgeInsets.fromLTRB(0, 0, 0, 15), // 外边距
//     child: Column(
//       children: [
//         Container(
//             // decoration: BoxDecoration(
//             //     border: Border(
//             //         bottom: BorderSide(
//             //             // 设置单侧边框的样式
//             //             color: Theme.of(context).colorScheme.secondary,
//             //             width: 1,
//             //             style: BorderStyle.solid))),
//             child: ListTile(
//                 title: Padding(
//               padding: const EdgeInsets.fromLTRB(0, 15, 0, 15),
//               child: Text(
//                 "悟空IO",
//                 style: TextStyle(
//                     // 文字颜色
//                     color: Theme.of(context).colorScheme.secondary,
//                     // none 不显示装饰线条，underline 字体下方，overline 字体上方，lineThrough穿过文字
//                     decoration: TextDecoration.none,
//                     // solid 直线，double 双下划线，dotted 虚线，dashed 点下划线，wavy 波浪线
//                     decorationStyle: TextDecorationStyle.solid,
//                     // 装饰线的颜色
//                     decorationColor: Theme.of(context).colorScheme.secondary,
//                     // 文字大小
//                     fontSize: 18.0,
//                     // normal 正常，italic 斜体
//                     fontStyle: FontStyle.normal,
//                     // 字体的粗细
//                     fontWeight: FontWeight.bold,
//                     // 文字间的宽度
//                     letterSpacing: 1.0,
//                     // 文本行与行的高度，作为字体大小的倍数（取值1~2，如1.2）
//                     height: 1,
//                     //对齐文本的水平线:
//                     //TextBaseline.alphabetic：文本基线是标准的字母基线
//                     //TextBaseline.ideographic：文字基线是表意字基线；
//                     //如果字符本身超出了alphabetic 基线，那么ideograhpic基线位置在字符本身的底部。
//                     textBaseline: TextBaseline.alphabetic),
//               ),
//             ))),
//         Container(
//           height: 300,
//           decoration: BoxDecoration(
//             borderRadius: BorderRadius.circular(20),
//           ),
//           child: Padding(
//             padding: const EdgeInsets.all(15),
//             child: ListView.separated(
//                 //排列方向 垂直和水平
//                 scrollDirection: Axis.vertical,
//                 //分割线构建器
//                 separatorBuilder: (BuildContext context, int index) {
//                   return Divider(
//                       height: 2, color: Theme.of(context).shadowColor);
//                 },
//                 itemBuilder: (BuildContext context, int position) {
//                   return createIOItem(position, configJson);
//                 },
//                 itemCount: configJson['IO'].length),
//           ),
//         )
//       ],
//     ),
//   );
//   return FromBase;
// }

class IO_page extends StatefulWidget {
  Map<String, dynamic> configJson;
  IO_page({super.key, required this.configJson});

  @override
  State<IO_page> createState() => _IO_pageState();
}

class _IO_pageState extends State<IO_page> {
  bool isExpanded = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      shadowColor: Theme.of(context).shadowColor, // 阴影颜色
      elevation: 5, // 阴影高度
      borderOnForeground: false, // 是否在 child 前绘制 border，默认为 true
      margin: const EdgeInsets.fromLTRB(0, 0, 0, 15), // 外边距
      child: Column(
        children: [
          ListTile(
              title: Padding(
            padding: const EdgeInsets.fromLTRB(0, 15, 0, 15),
            child: Text(
              "悟空IO",
              style: TextStyle(
                  // 文字颜色
                  color: Theme.of(context).colorScheme.secondary,
                  // none 不显示装饰线条，underline 字体下方，overline 字体上方，lineThrough穿过文字
                  decoration: TextDecoration.none,
                  // solid 直线，double 双下划线，dotted 虚线，dashed 点下划线，wavy 波浪线
                  decorationStyle: TextDecorationStyle.solid,
                  // 装饰线的颜色
                  decorationColor: Theme.of(context).colorScheme.secondary,
                  // 文字大小
                  fontSize: 18.0,
                  // normal 正常，italic 斜体
                  fontStyle: FontStyle.normal,
                  // 字体的粗细
                  fontWeight: FontWeight.bold,
                  // 文字间的宽度
                  letterSpacing: 1.0,
                  // 文本行与行的高度，作为字体大小的倍数（取值1~2，如1.2）
                  height: 1,
                  //对齐文本的水平线:
                  //TextBaseline.alphabetic：文本基线是标准的字母基线
                  //TextBaseline.ideographic：文字基线是表意字基线；
                  //如果字符本身超出了alphabetic 基线，那么ideograhpic基线位置在字符本身的底部。
                  textBaseline: TextBaseline.alphabetic),
            ),
          )),
          Container(
            height: isExpanded ? 112 * 16 : 244,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
            ),
            child: Padding(
              padding: const EdgeInsets.all(15),
              child: ListView.separated(
                physics: NeverScrollableScrollPhysics(),
                  //排列方向 垂直和水平
                  scrollDirection: Axis.vertical,
                  //分割线构建器
                  separatorBuilder: (BuildContext context, int index) {
                    return Divider(
                        height: 2, color: Theme.of(context).shadowColor);
                  },
                  itemBuilder: (BuildContext context, int position) {
                    return createIOItem(position, widget.configJson);
                  },
                  itemCount: widget.configJson['IO'].length),
            ),
          ),
          GestureDetector(
              onTap: () async {
                setState(() {
                  isExpanded = !isExpanded;
                });
              },
              child: SizedBox(
                width: double.infinity,
                child: Padding(
                  padding: const EdgeInsets.all(15),
                  child: !isExpanded
                      ? Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [Icon(Icons.expand_more), Text('展开')],
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [Icon(Icons.expand_less), Text('收起')],
                        ),
                ),
              ))
        ],
      ),
    );
  }
}

/**
 * 页面构造方法
 * Modbus_page: Modbus
 */
Widget buildTheModbusInput(configItem, context) {
  return Container(
      padding: const EdgeInsets.all(15),
      child: SingleChildScrollView(
        child: Column(
          children: [
            // GestureDetector(
            //   onTap: () {
            //     FocusScopeNode currentFocus = FocusScope.of(context);
            //     if (!currentFocus.hasPrimaryFocus) {
            //       currentFocus.focusedChild?.unfocus();
            //     }
            //   },
            //   child: TextFormField(
            //       initialValue: configItem['Name'],
            //       decoration: const InputDecoration(
            //         labelText: '名称',
            //         hintText: "请输入名称",
            //         // prefixIcon: Icon(Icons.person)
            //       ),
            //       onSaved: (value) {
            //         configItem['Name'] = value;
            //       },
            //       onChanged: (value) {
            //         configItem['Name'] = value;
            //       },
            //       validator:
            //           const Validation(required: true, cannotContainSpace: true)
            //               ._validate),
            // ),
            // GestureDetector(
            //   onTap: () {
            //     FocusScopeNode currentFocus = FocusScope.of(context);
            //     if (!currentFocus.hasPrimaryFocus) {
            //       currentFocus.focusedChild?.unfocus();
            //     }
            //   },
            //   child: inputSelect(
            //     // key: ValueKey(getTheDeviceSerial485List().length),
            //     isMultiple: false,
            //     title: '设备类型',
            //     optionsList: getTheDeviceSerial485List(),
            //     initValue: [configItem['Model']],
            //     changeCallBack: (value) => {configItem['Model'] = value},
            //   ),
            // ),

            inputSelect(
              isMultiple: false,
              title: '波特率',
              optionsList: new List<Map<String, dynamic>>.from(
                      configJson['Serial485-Baud']) ??
                  [],
              initValue: [configItem['Baud'].toString()],
              changeCallBack: (value) => {configItem['Baud'] = value},
            ),
            inputSelect(
              isMultiple: false,
              title: '数据位',
              optionsList: new List<Map<String, dynamic>>.from(
                      configJson['Serial485-DataBit']) ??
                  [],
              initValue: [configItem['DataBit'].toString()],
              changeCallBack: (value) => {configItem['DataBit'] = value},
            ),
            inputSelect(
              isMultiple: false,
              title: '停止位',
              optionsList: new List<Map<String, dynamic>>.from(
                      configJson['Serial485-StopBit']) ??
                  [],
              initValue: [configItem['StopBit'].toString()],
              changeCallBack: (value) => {configItem['StopBit'] = value},
            ),
            inputSelect(
              isMultiple: false,
              title: '校验位',
              optionsList: new List<Map<String, dynamic>>.from(
                      configJson['Serial485-Parity']) ??
                  [],
              initValue: [configItem['Parity'].toString()],
              changeCallBack: (value) => {configItem['Parity'] = value},
            ),
            // inputSelect(
            //   isMultiple: true,
            //   title: '可用地址',
            //   optionsList: [
            //     {'label': '1', 'value': 1},
            //     {'label': '2', 'value': 2},
            //     {'label': '3', 'value': 3},
            //     {'label': '4', 'value': 4},
            //     {'label': '5', 'value': 5},
            //     {'label': '6', 'value': 6},
            //     {'label': '7', 'value': 7},
            //     {'label': '8', 'value': 8}
            //   ],
            //   initValue: configItem['Enable'],
            //   changeCallBack: (value) => {configItem['Enable'] = value},
            // ),
          ],
        ),
      ));
}

List<ExpansionPanel> ModbusItem(configJson, activeItem, context) {
  var back = <ExpansionPanel>[];
  for (var index = 0; index < configJson['Serial485'].length; index++) {
    back.add(ExpansionPanel(
        canTapOnHeader: true,
        isExpanded: activeItem.value == index,
        headerBuilder: (context, isExpanded) {
          return ListTile(
            title: Text("${configJson['Serial485'][index]['Name']}"),
          );
        },
        body: Container(
          height: 300,
          padding: const EdgeInsets.fromLTRB(15, 0, 15, 0),
          child: buildTheModbusInput(configJson['Serial485'][index], context),
        )));
  }
  return back;
}

Widget Modbus_page(configJson, context) {
  var activeItem = 999.obs;
  var FromBase = Card(
    shadowColor: Theme.of(context).shadowColor, // 阴影颜色
    elevation: 5, // 阴影高度
    borderOnForeground: false, // 是否在 child 前绘制 border，默认为 true
    margin: const EdgeInsets.fromLTRB(0, 0, 0, 15), // 外边距
    child: Obx(() => Column(
          children: [
            Container(
                // decoration: BoxDecoration(
                //     border: Border(
                //         bottom: BorderSide(
                //             // 设置单侧边框的样式
                //             color: Theme.of(context).colorScheme.secondary,
                //             width: 1,
                //             style: BorderStyle.solid))),
                child: ListTile(
                    title: Padding(
              padding: const EdgeInsets.fromLTRB(0, 15, 0, 15),
              child: Text(
                "Modbus配置",
                style: TextStyle(
                    // 文字颜色
                    color: Theme.of(context).colorScheme.secondary,
                    // none 不显示装饰线条，underline 字体下方，overline 字体上方，lineThrough穿过文字
                    decoration: TextDecoration.none,
                    // solid 直线，double 双下划线，dotted 虚线，dashed 点下划线，wavy 波浪线
                    decorationStyle: TextDecorationStyle.solid,
                    // 装饰线的颜色
                    decorationColor: Theme.of(context).colorScheme.secondary,
                    // 文字大小
                    fontSize: 18.0,
                    // normal 正常，italic 斜体
                    fontStyle: FontStyle.normal,
                    // 字体的粗细
                    fontWeight: FontWeight.bold,
                    // 文字间的宽度
                    letterSpacing: 1.0,
                    // 文本行与行的高度，作为字体大小的倍数（取值1~2，如1.2）
                    height: 1,
                    //对齐文本的水平线:
                    //TextBaseline.alphabetic：文本基线是标准的字母基线
                    //TextBaseline.ideographic：文字基线是表意字基线；
                    //如果字符本身超出了alphabetic 基线，那么ideograhpic基线位置在字符本身的底部。
                    textBaseline: TextBaseline.alphabetic),
              ),
            ))),
            ExpansionPanelList(
              animationDuration: const Duration(seconds: 1),
              expansionCallback: (index, isExpanded) {
                if (activeItem.value == index) {
                  activeItem.value = 999;
                } else {
                  activeItem.value = index;
                }
              },
              children: ModbusItem(configJson, activeItem, context),
            )
          ],
        )),
  );
  return FromBase;
}

List<Map<String, dynamic>> getTheDeviceSerial485List() {
  List<Map<String, dynamic>> back = [];
  if (configJson['Serial485-Model'].length > 0) {
    for (var element in configJson['Serial485-Model']) {
      back.add({'label': element['label'], 'value': element['value']});
    }
  }
  return back;
}
