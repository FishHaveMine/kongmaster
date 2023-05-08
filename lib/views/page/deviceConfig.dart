// ignore: unused_import
// ignore_for_file: unnecessary_string_escapes

import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../GetxController/index.dart';
import '../../globalData.dart';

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

class RegisterFormGetx extends StatelessWidget {
  RegisterFormGetx({Key? key, required this.device}) : super(key: key);
  final BluetoothDevice device;

  final _formKey = GlobalKey<FormState>();

  var currentIndex = 0.obs; //展示的模块
  late Map<String, dynamic> configBase; // 对应的DDC配置JSON

  List<BottomNavigationBarItem> _barItem = [
    //底部选项列表
    BottomNavigationBarItem(icon: Icon(Icons.home), label: '模块'),
    BottomNavigationBarItem(icon: Icon(Icons.list), label: '配置'),
    BottomNavigationBarItem(icon: Icon(Icons.people), label: '系统'),
    BottomNavigationBarItem(icon: Icon(Icons.phone), label: '帮助'),
  ];

  final _deviceConfig = Get.put(deviceConfigController());

  @override
  Widget build(BuildContext context) {
    print('----------- build -----------');
    var start = DateTime.now();
    configBase = _deviceConfig.deviceConfig;
    Map<String, dynamic> configJson = configBase;
    if (configJson.isEmpty) {
      return Scaffold(
          appBar: AppBar(title: Text('配置信息'), actions: []),
          body: Text('暂无配置信息'));
    }
    Widget ioWidget = IOpage(configJson, context);
    Widget ModbusWidget = Modbuspage(configJson, context);

    // 将配置分类组成对应的模块
    final FromBase = <Widget>[
      TextFormField(
          initialValue: configJson['model'],
          decoration: InputDecoration(
              labelText: 'model',
              hintText: "请输入model",
              prefixIcon: Icon(Icons.person)),
          onSaved: (value) {
            configJson['model'] = value;
          },
          validator: const Validation(required: true, cannotContainSpace: true)
              ._validate)
    ];
    var listFromLength = 0;
    var listFrom = Map<int, dynamic>();
    _barItem.forEach((element) => {
          if (listFromLength == 0)
            {
              listFrom[listFromLength] = <Widget>[ioWidget, ModbusWidget],
              listFromLength++
            }
          else
            {
              listFrom[listFromLength] = <Widget>[
                TextFormField(
                    initialValue: configJson['model'],
                    decoration: InputDecoration(
                        labelText: 'model' + listFromLength.toString(),
                        hintText: "请输入model",
                        prefixIcon: Icon(Icons.person)),
                    onSaved: (value) {
                      configJson['model'] = value;
                    },
                    validator: const Validation(
                            required: true, cannotContainSpace: true)
                        ._validate)
              ],
              listFromLength++
            }
        });
    var end = DateTime.now();
    Duration duration = start.difference(end);
    print('----------- build end  -----------' +
        duration.inMilliseconds.toString());
    return Scaffold(
        appBar: AppBar(title: Text('配置信息'), actions: []),
        body: Scaffold(
          bottomNavigationBar: Obx(() => new BottomNavigationBar(
                items: _barItem,
                currentIndex: currentIndex.value,
                onTap: (int index) {
                  currentIndex.value = index;
                },
                selectedItemColor: Theme.of(context).accentColor,
                unselectedItemColor: Theme.of(context).primaryColor,
                selectedFontSize: 12.0,
                type: BottomNavigationBarType.fixed,
              )),
          body: Obx(() => SingleChildScrollView(
                  child: Container(
                padding: const EdgeInsets.all(25.0),
                child: Form(
                  key: _formKey,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      ...listFrom[currentIndex.value],
                      Container(
                        padding: const EdgeInsets.only(top: 32.0),
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            if (_formKey.currentState!.validate()) {
                              // print("验证通过！");
                              _formKey.currentState?.save();
                              print(configJson['IO']);
                              print(configJson['Serial485']);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text('Processing Data')),
                              );
                              Get.back();
                            }
                          },
                          child: const Text('Submit'),
                        ),
                      )
                    ],
                  ),
                ),
              ))),
        ));
  }
}

/**
 * 页面构造方法
 * IOpage: 构建IO Switch组件
 */
Widget createIOItem(_index, configJson) {
  var itemValue = true.obs;
  itemValue.value = configJson['IO'][_index]['enable'];
  return Obx(() => Container(
        child: ListTile(
            title: Padding(
              padding: EdgeInsets.fromLTRB(0, 0, 0, 0),
              child: Text("模块" + (_index + 1).toString()),
            ),
            trailing: Switch(
                value: itemValue.value,
                onChanged: (value) {
                  itemValue.value = value;
                  configJson['IO'][_index]['enable'] = value;
                })),
      ));
}

Widget IOpage(configJson, context) {
  var FromBase = Card(
    shadowColor: Theme.of(context).shadowColor, // 阴影颜色
    elevation: 5, // 阴影高度
    borderOnForeground: false, // 是否在 child 前绘制 border，默认为 true
    margin: const EdgeInsets.fromLTRB(0, 0, 0, 15), // 外边距
    child: Column(
      children: [
        Container(
            child: ListTile(
                title: Padding(
              padding: EdgeInsets.fromLTRB(0, 15, 0, 15),
              child: Text(
                "悟空IO",
                style: TextStyle(
                    // 文字颜色
                    color: Theme.of(context).accentColor,
                    // none 不显示装饰线条，underline 字体下方，overline 字体上方，lineThrough穿过文字
                    decoration: TextDecoration.none,
                    // solid 直线，double 双下划线，dotted 虚线，dashed 点下划线，wavy 波浪线
                    decorationStyle: TextDecorationStyle.solid,
                    // 装饰线的颜色
                    decorationColor: Theme.of(context).accentColor,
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
            decoration: BoxDecoration(
                border: Border(
                    bottom: BorderSide(
                        // 设置单侧边框的样式
                        color: Theme.of(context).accentColor,
                        width: 1,
                        style: BorderStyle.solid)))),
        Container(
          height: 300,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: EdgeInsets.all(15),
            child: ListView.separated(
                //排列方向 垂直和水平
                scrollDirection: Axis.vertical,
                //分割线构建器
                separatorBuilder: (BuildContext context, int index) {
                  return Divider(
                      height: 2, color: Theme.of(context).shadowColor);
                },
                itemBuilder: (BuildContext context, int position) {
                  return createIOItem(position, configJson);
                },
                itemCount: configJson['IO'].length),
          ),
        )
      ],
    ),
  );
  return FromBase;
}

/**
 * 页面构造方法
 * Modbuspage: Modbus
 */
Widget buildTheModbusInput(configItem) {
  print(configItem.runtimeType);
  return Container(
      padding: EdgeInsets.all(15),
      child: SingleChildScrollView(
        child: Column(
          children: [
            TextFormField(
                initialValue: configItem['Name'],
                decoration: InputDecoration(
                    labelText: '名称',
                    hintText: "请输入名称",
                    prefixIcon: Icon(Icons.person)),
                onSaved: (value) {
                  configItem['Name'] = value;
                },
                validator:
                    const Validation(required: true, cannotContainSpace: true)
                        ._validate),
            TextFormField(
                initialValue: configItem['Model'],
                decoration: InputDecoration(
                    labelText: '设备类型',
                    hintText: "请输入设备类型",
                    prefixIcon: Icon(Icons.person)),
                onSaved: (value) {
                  configItem['Model'] = value;
                },
                validator:
                    const Validation(required: true, cannotContainSpace: true)
                        ._validate),
            TextFormField(
                initialValue: configItem['Baud'].toString(),
                decoration: InputDecoration(
                    labelText: '波特率',
                    hintText: "请输入波特率",
                    prefixIcon: Icon(Icons.person)),
                onSaved: (value) {
                  configItem['Baud'] = value;
                },
                validator:
                    const Validation(required: true, cannotContainSpace: true)
                        ._validate),
            TextFormField(
                initialValue: configItem['DataBit'].toString(),
                decoration: InputDecoration(
                    labelText: '数据位',
                    hintText: "请输入数据位",
                    prefixIcon: Icon(Icons.person)),
                onSaved: (value) {
                  configItem['DataBit'] = value;
                },
                validator:
                    const Validation(required: true, cannotContainSpace: true)
                        ._validate),
            TextFormField(
                initialValue: configItem['StopBit'].toString(),
                decoration: InputDecoration(
                    labelText: '停止位',
                    hintText: "请输入停止位",
                    prefixIcon: Icon(Icons.person)),
                onSaved: (value) {
                  configItem['StopBit'] = value;
                },
                validator:
                    const Validation(required: true, cannotContainSpace: true)
                        ._validate),
            TextFormField(
                initialValue: configItem['Parity'],
                decoration: InputDecoration(
                    labelText: '校验位',
                    hintText: "请输入校验位",
                    prefixIcon: Icon(Icons.person)),
                onSaved: (value) {
                  configItem['Parity'] = value;
                },
                validator:
                    const Validation(required: true, cannotContainSpace: true)
                        ._validate),
            TextFormField(
                initialValue: configItem['Enable'].toString(),
                decoration: InputDecoration(
                    labelText: '可用地址',
                    hintText: "请输入可用地址",
                    prefixIcon: Icon(Icons.person)),
                onSaved: (value) {
                  configItem['Enable'] = value;
                }),
          ],
        ),
      ));
}

List<ExpansionPanel> ModbusItem(configJson, activeItem, context) {
  var back = <ExpansionPanel>[];
  for (var index = 0; index < configJson['Serial485'].length; index++) {
    print(configJson['Serial485'][index]);
    back.add(ExpansionPanel(
        canTapOnHeader: true,
        isExpanded: activeItem.value == index,
        headerBuilder: (context, isExpanded) {
          return ListTile(
            title: Text("端口" + (index + 1).toString()),
          );
        },
        body: Container(
          height: 300,
          child: buildTheModbusInput(configJson['Serial485'][index]),
        )));
  }
  return back;
}

Widget Modbuspage(configJson, context) {
  var activeItem = 999.obs;
  var FromBase = Card(
    shadowColor: Theme.of(context).shadowColor, // 阴影颜色
    elevation: 5, // 阴影高度
    borderOnForeground: false, // 是否在 child 前绘制 border，默认为 true
    margin: const EdgeInsets.fromLTRB(0, 0, 0, 15), // 外边距
    child: Obx(() => Column(
          children: [
            Container(
                child: ListTile(
                    title: Padding(
                  padding: EdgeInsets.fromLTRB(0, 15, 0, 15),
                  child: Text(
                    "Modbus配置",
                    style: TextStyle(
                        // 文字颜色
                        color: Theme.of(context).accentColor,
                        // none 不显示装饰线条，underline 字体下方，overline 字体上方，lineThrough穿过文字
                        decoration: TextDecoration.none,
                        // solid 直线，double 双下划线，dotted 虚线，dashed 点下划线，wavy 波浪线
                        decorationStyle: TextDecorationStyle.solid,
                        // 装饰线的颜色
                        decorationColor: Theme.of(context).accentColor,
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
                decoration: BoxDecoration(
                    border: Border(
                        bottom: BorderSide(
                            // 设置单侧边框的样式
                            color: Theme.of(context).accentColor,
                            width: 1,
                            style: BorderStyle.solid)))),
            ExpansionPanelList(
              animationDuration: Duration(seconds: 1),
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

//----------------  旧有代码  ----------------
/**
class RegisterForm extends StatefulWidget {
  final arguments;
  RegisterForm({this.arguments});

  @override
  State<RegisterForm> createState() => _RegisterFormState();
}

// 配置信息分三种类型 模块/配置/系统

class _RegisterFormState extends State<RegisterForm> {
  final _formKey = GlobalKey<FormState>();

  int _currentIndex = 0; //展示的模块
  late Map<String, dynamic> configBase; // 对应的DDC配置JSON

  List<BottomNavigationBarItem> _barItem = [
    //底部选项列表
    BottomNavigationBarItem(icon: Icon(Icons.home), label: '模块'),
    BottomNavigationBarItem(icon: Icon(Icons.list), label: '配置'),
    BottomNavigationBarItem(icon: Icon(Icons.people), label: '系统'),
    BottomNavigationBarItem(icon: Icon(Icons.phone), label: '帮助'),
  ];

  @override
  Widget build(BuildContext context) {
    // 获取缓存的配置JSON
    configBase = Get.arguments;
    Map<String, dynamic> configJson = configBase['config'];
    // 将配置分类组成对应的模块
    final FromBase = <Widget>[
      TextFormField(
          initialValue: configJson['model'],
          decoration: InputDecoration(
              labelText: 'model',
              hintText: "请输入model",
              prefixIcon: Icon(Icons.person)),
          onSaved: (value) {
            configJson['model'] = value;
          },
          validator: const Validation(required: true, cannotContainSpace: true)
              ._validate)
    ];
    var listFromLength = 0;
    var listFrom = Map<int, dynamic>();
    _barItem.forEach(
        (element) => {listFrom[listFromLength] = FromBase, listFromLength++});
    print('----------- build -----------');
    // 暂时屏蔽--- 遍历JSON
    // configBase.forEach((key, value) {
    //   print(value.runtimeType);
    //   if (value.runtimeType == String) {
    //     Widget item = TextFormField(
    //         initialValue: configBase['model'],
    //         decoration: InputDecoration(
    //             labelText: 'model',
    //             hintText: "请输入model",
    //             prefixIcon: Icon(Icons.person)),
    //         onSaved: (value) {
    //           configBase['model'] = value;
    //         },
    //         validator:
    //             const Validation(required: true, cannotContainSpace: true)
    //                 ._validate);
    //     FromBase.add(item);
    //   }
    //   if (value.runtimeType == int) {
    //     Widget item = TextFormField(
    //         initialValue: value.toString(),
    //         keyboardType: TextInputType.number, //限定数字键盘
    //         inputFormatters: <TextInputFormatter>[
    //           FilteringTextInputFormatter.digitsOnly
    //         ],
    //         decoration: InputDecoration(
    //             labelText: key,
    //             hintText: "请输入${key}",
    //             prefixIcon: Icon(Icons.person)),
    //         onSaved: (value) {
    //           var base = int.parse(value!);
    //           configBase[key] = value;
    //         },
    //         validator:
    //             const Validation(required: true, cannotContainSpace: true)
    //                 ._validate);
    //     FromBase.add(item);
    //   }
    // });

    return Scaffold(
        appBar: AppBar(title: Text(configBase['title']), actions: []),
        body: Scaffold(
          bottomNavigationBar: new BottomNavigationBar(
            items: _barItem,
            currentIndex: _currentIndex,
            onTap: (int index) {
              setState(() {
                _currentIndex = index;
              });
            },
            selectedItemColor: Colors.amber[800],
            unselectedItemColor: Colors.grey,
            selectedFontSize: 12.0,
            type: BottomNavigationBarType.fixed,
          ),
          body: Container(
            padding: const EdgeInsets.all(25.0),
            child: Form(
              key: _formKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  ...listFrom[_currentIndex],
                  Container(
                    padding: const EdgeInsets.only(top: 32.0),
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        if (_formKey.currentState!.validate()) {
                          // print("验证通过！");
                          _formKey.currentState?.save();
                          print(configBase);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Processing Data')),
                          );
                          Get.back();
                        }
                      },
                      child: const Text('Submit'),
                    ),
                  )
                ],
              ),
            ),
          ),
        ));
  }
}
*/