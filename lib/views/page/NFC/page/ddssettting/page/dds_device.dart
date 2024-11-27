/*
 * 配置“设备”页
 * 
 * 添加 是否配置完成 字段，1.如果全部设备配置完成才能部署， 2.设备配置页面进行校验，赋值这个是否配置完成的属性； 3.添加是否配置完成的状态
 */
import 'dart:convert';
import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:kong/unit/style.dart';
import 'package:kong/views/page/FormValidate/unit.dart';
import 'package:kong/views/page/NFC/page/ddssettting/inddexModel.dart';
import 'package:kong/views/page/NFC/page/ddssettting/page/unit.dart';
import 'package:kong/views/page/NFC/page/ddssettting/share.dart';
import 'package:kong/views/public/DropdownList.dart';
import 'package:kong/views/public/inputSelect.dart';
import 'package:kong/views/public/myIcons.dart';
import 'deviceConfig/index.dart';
import 'deviceConfig/unit.dart';

class ddsDevice extends StatefulWidget {
  ddsDevice({super.key, required this.configBase});
  var configBase;
  @override
  State<ddsDevice> createState() => _ddsDevicestate();
}

class _ddsDevicestate extends State<ddsDevice> {
  // deviceConfigController workersController = Get.put(deviceConfigController());
  var KeyID = "";
  List<dynamic> devicesAddList = [];
  bool isJsLoadComply = false;
  final iscomplyController _iscomplycontroller = Get.put(iscomplyController());
  @override
  void dispose() {
    super.dispose();
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    /**
     * 初始化模块数据——将全局对象的模块数据绑定到状态内
     */
    devicesAddList = widget.configBase['devices'];
    for (var element in devicesAddList) {
      if (element['isCompleted'] == null) {
        element['isCompleted'] = false;
      }
    }
    setState(() {
      devicesAddList;
    });
    _initWebView();
  }

  _initWebView() async {
    setState(() {
      SmartDialog.dismiss();
      isJsLoadComply = true;
    });
  }

  _refresh() {
    setState(() {
      devicesAddList = widget.configBase['devices'];
    });
  }

  _addproduct() {
    if (devicesAddList.length >= 6) {
      return false;
    }
    _editItem(devicesAddList.length);
  }

  _editItem(item) async {
    bool isAdd = item == devicesAddList.length;
    int MaxIndex = 0;
    for (int i = 0; i < devicesAddList.length; i++) {
      devicesAddList[i]['name'] = "${tr("device")}{i + 1}";
      devicesAddList[i]['dev_idx'] = i;
    }
    MaxIndex = devicesAddList.length + 1;
    /**
     * dev_idx 需要按顺序
     */
    var _formKey = GlobalKey<FormState>();
    var editItem = isAdd
        ? {
            "name": "${tr("device")}$MaxIndex",
            "description": "",
            "dev_idx": MaxIndex - 1,
            "app_idx": "--",
            "config": [],
            "isCompleted": false,
            "json_str": ""
          }
        : json.decode(json.encode(devicesAddList[item]));

    if (editItem['isCompleted'] == null) {
      editItem['isCompleted'] = false;
    }

    bool? back = await showModalBottomSheet<bool>(
      backgroundColor: const Color.fromARGB(0, 107, 107, 107),
      isDismissible: true,
      context: context,
      builder: (BuildContext context) {
        return SingleChildScrollView(
            // !important
            child: Container(
                padding: EdgeInsets.only(
                    bottom:
                        MediaQuery.of(context).viewInsets.bottom), // !important
                child: Container(
                  clipBehavior: Clip.antiAlias,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(20.0),
                      topRight: Radius.circular(20.0),
                    ),
                  ),
                  height: 50 + 1 + 250 + 48 + 30,
                  child: Column(children: [
                    SizedBox(
                      height: 50,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Container(
                            width: 24,
                          ),
                          Center(
                            child: Text(
                              isAdd ? tr('addDevice') : tr('editDevice'),
                              style: getBottomSheetTitleStyle(context),
                            ),
                          ),
                          if (isAdd) Container(),
                          if (!isAdd)
                            IconButton(
                              onPressed: () async {
                                bool? isDelect = await delectConfirm(context,
                                    tip: tr('delectDeviceTip'));
                                if (isDelect == true) {
                                  _iscomplycontroller.switchiscomply(false);
                                  devicesAddList.removeAt(item);
                                  for (int i = 0;
                                      i < devicesAddList.length;
                                      i++) {
                                    devicesAddList[i]['name'] = "${tr("device")}${i + 1}";
                                    devicesAddList[i]['dev_idx'] = i;
                                  }
                                  setState(() {
                                    devicesAddList;
                                  });
                                  FocusScope.of(context).unfocus();
                                  Navigator.of(context).pop(true);
                                }
                              },
                              icon: const Icon(MyIcons.icon_lajitong, size: 16),
                            )
                        ],
                      ),
                    ),
                    const Divider(height: 1.0, 
                                  color: Color.fromARGB(46, 0, 0, 0)),
                    SizedBox(
                        height: Platform.isAndroid ? 250 : 200,
                        child: SingleChildScrollView(
                            child: Container(
                          key: const ValueKey('devicesAddList'),
                          padding: const EdgeInsets.all(25.0),
                          child: Form(
                            key: _formKey,
                            autovalidateMode:
                                AutovalidateMode.onUserInteraction,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Padding(
                                    padding:
                                        const EdgeInsets.fromLTRB(0, 0, 0, 15),
                                    child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(tr('deviceName')),
                                          const SizedBox(
                                            height: 12,
                                          ),
                                          TextFormField(
                                              enabled: false,
                                              initialValue:
                                                  editItem['name'].toString(),
                                              keyboardType: TextInputType.text,
                                              decoration: InputDecoration(
                                                // labelText: tr('deviceName'),
                                                hintText: tr("deviceNameTip"),
                                                labelStyle:
                                                    getTipContent(context),
                                                filled: true,
                                                fillColor: const Color.fromRGBO(
                                                    243, 243, 243, 1),
                                                focusedBorder:
                                                    const UnderlineInputBorder(
                                                        borderSide: BorderSide(
                                                            color:
                                                                Color.fromRGBO(
                                                                    0,
                                                                    0,
                                                                    0,
                                                                    0.0))),
                                                enabledBorder:
                                                    const UnderlineInputBorder(
                                                        borderSide: BorderSide(
                                                            color:
                                                                Color.fromRGBO(
                                                                    0,
                                                                    0,
                                                                    0,
                                                                    0.0))),
                                              ),
                                              validator: (v) {
                                                return validateLength(v, 10);
                                              },
                                              onSaved: (value) {
                                                editItem['name'] =
                                                    value.toString();
                                              },
                                              onChanged: (value) {
                                                editItem['name'] =
                                                    value.toString();
                                              })
                                        ])),
                                Padding(
                                    padding:
                                        const EdgeInsets.fromLTRB(0, 0, 0, 15),
                                    child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(tr('id')),
                                          const SizedBox(
                                            height: 12,
                                          ),
                                          TextFormField(
                                              enabled: false,
                                              initialValue: editItem['dev_idx']
                                                  .toString(),
                                              keyboardType: TextInputType.text,
                                              decoration: InputDecoration(
                                                // labelText: tr('id'),
                                                hintText: tr("deviceNameTip"),
                                                labelStyle:
                                                    getTipContent(context),
                                                filled: true,
                                                fillColor: const Color.fromRGBO(
                                                    243, 243, 243, 1),
                                                focusedBorder:
                                                    const UnderlineInputBorder(
                                                        borderSide: BorderSide(
                                                            color:
                                                                Color.fromRGBO(
                                                                    0,
                                                                    0,
                                                                    0,
                                                                    0.0))),
                                                enabledBorder:
                                                    const UnderlineInputBorder(
                                                        borderSide: BorderSide(
                                                            color:
                                                                Color.fromRGBO(
                                                                    0,
                                                                    0,
                                                                    0,
                                                                    0.0))),
                                              ),
                                              onSaved: (value) {},
                                              onChanged: (value) {})
                                        ])),

                                Padding(
                                    padding:
                                        const EdgeInsets.fromLTRB(0, 0, 0, 15),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(tr('remarks')),
                                        const SizedBox(
                                          height: 12,
                                        ),
                                        TextFormField(
                                            initialValue:
                                                editItem['description']
                                                    .toString(),
                                            keyboardType: TextInputType.text,
                                            decoration: InputDecoration(
                                              // labelText: tr('remarks'),
                                              filled: true,
                                              fillColor: const Color.fromRGBO(
                                                  243, 243, 243, 1),
                                              hintText: tr("remarksTip"),
                                              labelStyle:
                                                  getTipContent(context),
                                              focusedBorder:
                                                  const UnderlineInputBorder(
                                                      borderSide: BorderSide(
                                                          color: Color.fromRGBO(
                                                              0, 0, 0, 0.0))),
                                              enabledBorder:
                                                  const UnderlineInputBorder(
                                                      borderSide: BorderSide(
                                                          color: Color.fromRGBO(
                                                              0, 0, 0, 0.0))),
                                            ),
                                            onSaved: (value) {
                                              editItem['description'] =
                                                  value.toString();
                                            },
                                            onChanged: (value) {
                                              editItem['description'] =
                                                  value.toString();
                                            })
                                      ],
                                    )),

                                Padding(
                                    padding:
                                        const EdgeInsets.fromLTRB(0, 0, 0, 15),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(tr('applicationMode')),
                                        const SizedBox(
                                          height: 12,
                                        ),

                                        Container(
                                    height: 48,
                                    decoration: BoxDecoration(
                                        color:
                                            Theme.of(context).backgroundColor,
                                        borderRadius: BorderRadius.circular(8)),
                                    padding:
                                        const EdgeInsets.fromLTRB(12, 0, 0, 0),
                                    margin:
                                        const EdgeInsets.fromLTRB(0, 0, 0, 16),
                                    child: inputSelect(
                                      isMultiple: false,
                                      showBorder: false,
                                      isDismissible: false,
                                      // isDisable: true,
                                      title: '',
                                      borderColor: Colors.transparent,
                                      optionsList: allFlowList,
                                      initValue: [editItem['app_idx']],
                                      changeCallBack: (value) => {
                                          if (value != null)
                                              {
                                                editItem['app_idx'] = value,
                                                editItem['config'] = {},
                                                allFlowList.forEach((element) {
                                                  if (element['id']
                                                          .toString() ==
                                                      value.toString()) {
                                                    editItem['json_str'] =
                                                        element['json_str'];
                                                    editItem['flowName'] =
                                                        element['name'];
                                                  }
                                                }),
                                                editItem['config'] =
                                                    initDeviceConifg(
                                                        editItem['json_str']),
                                              }
                                      },
                                    )),
                                  //       Container(
                                  //           decoration: BoxDecoration(
                                  // border: Border.all
                                  // (
                                  //         width: 1,
                                  //         color: Theme.of(context)
                                  //             .backgroundColor)),
                                  //         child: MyDropdownButtonFormField(
                                  //         optionsList: allFlowList,
                                  //         initValue:
                                  //             editItem['app_idx'].toString(),
                                  //         changeCallBack: (value) => {
                                  //           if (value != null)
                                  //             {
                                  //               editItem['app_idx'] = value,
                                  //               editItem['config'] = {},
                                  //               allFlowList.forEach((element) {
                                  //                 if (element['id']
                                  //                         .toString() ==
                                  //                     value.toString()) {
                                  //                   editItem['json_str'] =
                                  //                       element['json_str'];
                                  //                   editItem['flowName'] =
                                  //                       element['name'];
                                  //                 }
                                  //               }),
                                  //               editItem['config'] =
                                  //                   initDeviceConifg(
                                  //                       editItem['json_str']),
                                  //             }
                                  //         },
                                  //         title: '',
                                  //       ),
                                  //       )
                                      ],
                                    )),
                                // Padding(
                                //     padding:
                                //         const EdgeInsets.fromLTRB(0, 0, 0, 15),
                                //     child: inputSelect(
                                //       isMultiple: false,
                                //       title: tr('applicationMode'),
                                //       optionsList: allFlowList,
                                //       initValue: editItem['app_idx'] == ""
                                //           ? []
                                //           : [editItem['app_idx']],
                                //       changeCallBack: (value) => {
                                //         if (value != null)
                                //           {
                                //             editItem['app_idx'] = value,
                                //             editItem['config'] = {},
                                //             allFlowList.forEach((element) {
                                //               if (element['id'].toString() ==
                                //                   value.toString()) {
                                //                 editItem['json_str'] =
                                //                     element['json_str'];
                                //               }
                                //             }),
                                //             editItem['config'] =
                                //                 initDeviceConifg(
                                //                     editItem['json_str']),
                                //           }
                                //       },
                                //     )),
                              ],
                            ),
                          ),
                        ))),
                    Padding(
                        padding: const EdgeInsets.all(15),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            SizedBox(
                                width: 155.w, // 宽度值必须设置为double.infinity
                                height: 48,
                                child: ElevatedButton(
                                    style: ButtonStyle(
                                        backgroundColor: MaterialStateProperty.all(
                                            Colors.white),
                                        side: MaterialStateProperty.all(
                                            BorderSide(
                                                width: 1,
                                                color: Theme.of(context)
                                                    .colorScheme
                                                    .secondary)),
                                        //定义文本的样式 这里设置的文本颜色，但是是不会起作用的
                                        textStyle: MaterialStateProperty.all(
                                            const TextStyle(
                                                fontSize: 16,
                                                color: Color(0xFF12507B))),
                                        foregroundColor:
                                            MaterialStateProperty.all(
                                                Theme.of(context)
                                                    .colorScheme
                                                    .secondary),
                                        // 设置按钮圆角大小
                                        shape: MaterialStateProperty.all(
                                            const RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.all(Radius.circular(8))))),
                                    onPressed: () {
                                      Navigator.of(context).pop(false);
                                    },
                                    child:  Text(tr('cancel').toUpperCase()) )),
                            SizedBox(
                                width: 155.w, // 宽度值必须设置为double.infinity
                                height: 48,
                                child: ElevatedButton(
                                    style: ButtonStyle(
                                        backgroundColor:
                                            MaterialStateProperty.all(
                                                Theme.of(context)
                                                    .colorScheme
                                                    .secondary),
                                        //定义文本的样式 这里设置的文本颜色，但是是不会起作用的
                                        textStyle: MaterialStateProperty.all(
                                            const TextStyle(fontSize: 14)),
                                        // 设置按钮圆角大小
                                        shape: MaterialStateProperty.all(
                                            const RoundedRectangleBorder(
                                                borderRadius: BorderRadius.all(
                                                    Radius.circular(8))))),
                                    onPressed: () {
                                      if (_formKey.currentState!.validate()) {
                                        _formKey.currentState?.save();
                                        if (!isAdd) {
                                          devicesAddList[item] = editItem;
                                        } else {
                                          devicesAddList.add(editItem);
                                        }
                                        devicesAddList.sort((a, b) {
                                          return a['dev_idx'] - b['dev_idx'];
                                        });
                                        setState(() {
                                          devicesAddList;
                                        });

                                        _iscomplycontroller
                                            .switchiscomply(false);
                                        Navigator.of(context).pop(true);
                                      }
                                    },
                                    child:  Text(tr('determine').toUpperCase())))
                          ],
                        ))
                  ]),
                )));
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    double CardWidth = 375.w - 30 - 30 - 30;
    return ListView.builder(
        itemCount: devicesAddList.isEmpty ? 1 : devicesAddList.length,
        itemBuilder: (BuildContext context, int index) {
          // ignore: prefer_is_empty
          if (devicesAddList.length == 0) {
            return Padding(
                padding: const EdgeInsets.fromLTRB(0, 16, 0, 16),
                child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      primary: Colors.white,
                      onPrimary: Colors.black,
                      elevation: 0,
                      minimumSize: const Size(double.infinity, 50),
                    ),
                    onPressed: () {
                      _addproduct();
                    },
                    icon: const Icon(Icons.add_circle_outline,
                        color: Color.fromRGBO(51, 51, 51, 1)),
                    label:  Text(
                      tr('addDevice'),
                      style: const TextStyle(
                          color: Color.fromRGBO(51, 51, 51, 1), fontSize: 16),
                    )));
          } else {
            return SizedBox(
                width: double.infinity,
                child: Column(
                  children: [
                    Container(
                      width: double.infinity,
                      height: 90,
                      decoration: const BoxDecoration(color: Colors.white),
                      child: Center(
                        child: Column(
                          children: [
                            SizedBox(
                              width: 270.w,
                              height: 89,
                              child: Flex(
                                direction: Axis.horizontal,
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            GestureDetector(
                                                onTap: () {
                                                  _editItem(index);
                                                },
                                                child: Row(
                                                  children: [
                                                    Text(
                                                        tr(devicesAddList[index]
                                                                ['name']
                                                            .toString()),
                                                        style: deviceCardTitle(
                                                            context)),
                                                    !devicesAddList[index]
                                                            ['isCompleted']
                                                        ? Container(
                                                            margin:
                                                                const EdgeInsets
                                                                        .fromLTRB(
                                                                    5, 0, 0, 0),
                                                            width: 42,
                                                            height: 18,
                                                            color: const Color
                                                                    .fromRGBO(
                                                                255,
                                                                133,
                                                                25,
                                                                0.1),
                                                            child:  Center(
                                                              child: Text(
                                                                tr('nofinish'),
                                                                style: const TextStyle(
                                                                    fontSize:
                                                                        12,
                                                                    color: Color
                                                                        .fromRGBO(
                                                                            255,
                                                                            133,
                                                                            25,
                                                                            1)),
                                                              ),
                                                            ),
                                                          )
                                                        : Container()
                                                  ],
                                                )),
                                            const SizedBox(
                                              width: 10,
                                            ),
                                            GestureDetector(
                                              onTap: () {
                                                _editItem(index);
                                              },
                                              child: const Icon(
                                                MyIcons.icon_edit,
                                                // ignore: unnecessary_const
                                                color: const Color.fromRGBO(
                                                    143, 143, 143, 1),
                                                size: 14,
                                              ),
                                            )
                                          ],
                                        ),
                                        const Padding(padding: EdgeInsets.all(8),),
                                        Text(
                                            tr(devicesAddList[index]
                                                    ['description']
                                                .toString()),
                                            style:
                                                deviceCardDescription(context)),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    padding :const EdgeInsets.all(0),
                                    alignment:Alignment.centerRight,
                                      onPressed: () async {
                                        if (widget.configBase['devices']
                                                [index] !=
                                            null) {
                                          var dataBack = await Get.to(
                                              ddsDeviceConfigSetting(
                                            editItemIndex: index,
                                            configBase: widget.configBase,
                                          ));
                                          setState(() {
                                            devicesAddList[index] =
                                                json.decode(dataBack);
                                          });
                                          //返回刷新页面
                                          setState(() {
                                            KeyID = DateTime.now().toString();
                                          });
                                        }
                                      },
                                      icon: const Icon(
                                        Icons.chevron_right_sharp,
                                        size: 24,
                                        color: Color.fromRGBO(153, 153, 153, 1),
                                      ))
                                ],
                              ),
                            ),
                            SizedBox(
                                width: 258.w, child: const Divider(height: 1,
                                  color: Color.fromARGB(46, 0, 0, 0)))
                          ],
                        ),
                      ),
                    ),
                    if (index == devicesAddList.length - 1)
                      const Padding(padding: EdgeInsets.all(8)),
                    if (index == devicesAddList.length - 1)
                      ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            primary: Colors.white,
                            onPrimary: Colors.black,
                            elevation: 0,
                            minimumSize: const Size(double.infinity, 50),
                          ),
                          onPressed: () {
                            _addproduct();
                          },
                          icon: const Icon(Icons.add_circle_outline,
                              color: Color.fromRGBO(51, 51, 51, 1)),
                          label:  const Text(
                            'addDevice',
                            style: TextStyle(
                                color: Color.fromRGBO(51, 51, 51, 1),
                                fontSize: 16),
                          ).tr())
                  ],
                ));
          }
        });
  }
}
