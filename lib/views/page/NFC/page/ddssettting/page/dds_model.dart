/*
 * 配置“模块”页
 */
import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:kong/unit/style.dart';
import 'package:kong/views/page/FormValidate/unit.dart';
import 'package:kong/views/page/NFC/page/ddssettting/inddexModel.dart';
import 'package:kong/views/public/DropdownList.dart';
import 'package:kong/views/public/inputSelect.dart';
import 'package:kong/views/public/myIcons.dart';

import '../InheritedTestModel.dart';
import 'unit.dart';

/// 模块信息  新增  编辑   删除
class ddsModel extends StatefulWidget {
  ddsModel({super.key, required this.configBase});
  var configBase;
  @override
  State<ddsModel> createState() => _ddsModelstate();
}

class _ddsModelstate extends State<ddsModel> {
  var KeyID = "";
  List<dynamic> productAddList = [];
  Map<String, dynamic> supportList = {};
  @override
  void dispose() {
    super.dispose();
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    print('ddsModel : initState');

    /**
     * 初始化模块数据——将全局对象的模块数据绑定到状态内
     */
    _init();
  }

  // 初始化配置项
  _init() {
    if (widget.configBase['productAddList'] != null) {
      for (var _modelElement in Product_Model) {
        supportList[_modelElement['label']] = _modelElement['property'];
      }
      for (var element in widget.configBase['productAddList']) {
        if (element['property'] == null || element['property'].isEmpty) {
          element['property'] = supportList[element['modelLabel']];
        }
      }
      setState(() {
        productAddList = widget.configBase['productAddList'];
      });
    }
  }

  _addproduct() {
    _editItem(productAddList.length);
  }

  _editItem(item) async {
    bool isAdd = item == productAddList.length;
    var editItem = isAdd
        ? {
            'modelLabel': '--',
            'modelname': '--',
            'description': '模块' + (productAddList.length + 1).toString(),
            'address': productAddList.length,
            'property': {},
            "tag": [],
          }
        : json.decode(json.encode(productAddList[item]));
    List<String> productAlready = [];
    productAddList.forEach((element) {
      productAlready.add(element['modelLabel'].toString());
    });
    Map<String, dynamic> propertyMap = {};
    List<Map<String, dynamic>> _Product_Model = []; //可选模块对象
    if (Product_Model.isNotEmpty) {
      Product_Model.forEach((element) {
        propertyMap[element['label']] = element;
        element['value'] = element['label'];
        element['text'] = element['label'];
        if (element['unique'] == null || !element['unique']) {
          //非唯一模块
          _Product_Model.add(element);
        } else if (productAlready.indexOf(element['label']) == -1) {
          //唯一模块且未添加
          _Product_Model.add(element);
        } else if (element['label'] == editItem['modelLabel']) {
          //唯一模块编辑
          _Product_Model.add(element);
        }
      });
    }
    final _formKey = GlobalKey<FormState>();
    bool? isChaneg = await showModalBottomSheet<bool>(
      backgroundColor: const Color.fromARGB(0, 107, 107, 107),
      isScrollControlled: true,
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
                  height: 380,
                  child: Column(children: [
                    SizedBox(
                      height: 50,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            width: 24,
                          ),
                          Center(
                            child: Text(
                              isAdd ? tr('addModel') : tr('editModel'),
                              style: getBottomSheetTitleStyle(context),
                            ),
                          ),
                          if (isAdd) Container(),
                          if (!isAdd)
                            editItem['modelname'] != 'mainModelv1'
                                ? IconButton(
                                    onPressed: () async {
                                      bool? isDelect =
                                          await delectConfirm(context);
                                      if (isDelect == true) {
                                        setState(() {
                                          productAddList.removeAt(item);
                                        });
                                        FocusScope.of(context).unfocus();
                                        Navigator.of(context).pop(true);
                                      }
                                    },
                                    icon: const Icon(MyIcons.icon_lajitong,
                                        size: 16),
                                  )
                                : Container()
                        ],
                      ),
                    ),
                    const Divider(height: 1.0),
                    SizedBox(
                      height: 250,
                      child: SingleChildScrollView(
                          child: Container(
                        key: ValueKey('productAddList' + item.toString()),
                        padding: const EdgeInsets.all(25.0),
                        child: Form(
                          key: _formKey,
                          autovalidateMode: AutovalidateMode.onUserInteraction,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              MyDropdownButtonFormField(
                                isDisable:
                                    editItem['modelname'] == 'mainModelv1',
                                optionsList: _Product_Model,
                                initValue: editItem['modelname'],
                                changeCallBack: (value) => {
                                  if (value != null)
                                    {
                                      editItem['modelname'] = value,
                                      editItem['modelLabel'] = value,
                                      editItem['property'] =
                                          propertyMap[value]['property'],
                                      editItem['tag'] =
                                          propertyMap[value]['tag']
                                    }
                                },
                                title: tr('ddsModelSetting'),
                              ),
                              // Padding(
                              //     padding:
                              //         const EdgeInsets.fromLTRB(0, 0, 0, 15),
                              //     child: inputSelect(
                              //       isMultiple: false,
                              //       isDisable:
                              //           editItem['modelname'] == 'mainModelv1',
                              //       title: tr('ddsModelSetting'),
                              //       optionsList: _Product_Model,
                              //       initValue: [editItem['modelname']],
                              //       changeCallBack: (value) => {
                              //         if (value != null)
                              //           {
                              //             editItem['modelname'] = value,
                              //             editItem['modelLabel'] = value,
                              //             editItem['property'] =
                              //                 propertyMap[value]['property'],
                              //             editItem['tag'] =
                              //                 propertyMap[value]['tag']
                              //           }
                              //       },
                              //     )),
                              Padding(
                                  padding:
                                      const EdgeInsets.fromLTRB(0, 0, 0, 15),
                                  child: TextFormField(
                                      readOnly: editItem['modelname'] ==
                                          'mainModelv1',
                                      initialValue:
                                          editItem['address'].toString(),
                                      keyboardType:
                                          TextInputType.number, //设置键盘为数字
                                      validator: (v) {
                                        return validatePhone(v);
                                      },
                                      decoration: InputDecoration(
                                        labelText: tr('address'),
                                        hintText: tr("addressTip"),
                                        labelStyle: getTipContent(context),
                                        focusedBorder:
                                            const UnderlineInputBorder(
                                                borderSide: BorderSide(
                                                    color: Color.fromRGBO(
                                                        0, 0, 0, 0.06))),
                                        enabledBorder:
                                            const UnderlineInputBorder(
                                                borderSide: BorderSide(
                                                    color: Color.fromRGBO(
                                                        0, 0, 0, 0.06))),
                                      ),
                                      onSaved: (value) {
                                        editItem['address'] = value;
                                      },
                                      onChanged: (value) {
                                        editItem['address'] = value;
                                      })),
                              Padding(
                                  padding:
                                      const EdgeInsets.fromLTRB(0, 0, 0, 15),
                                  child: TextFormField(
                                      initialValue:
                                          editItem['description'].toString(),
                                      keyboardType: TextInputType.text,
                                      decoration: InputDecoration(
                                        labelText: tr('remarks'),
                                        hintText: tr("remarksTip"),
                                        labelStyle: getTipContent(context),
                                        focusedBorder:
                                            const UnderlineInputBorder(
                                                borderSide: BorderSide(
                                                    color: Color.fromRGBO(
                                                        0, 0, 0, 0.06))),
                                        enabledBorder:
                                            const UnderlineInputBorder(
                                                borderSide: BorderSide(
                                                    color: Color.fromRGBO(
                                                        0, 0, 0, 0.06))),
                                      ),
                                      onSaved: (value) {
                                        editItem['description'] = value;
                                      },
                                      onChanged: (value) {
                                        editItem['description'] = value;
                                      })),
                            ],
                          ),
                        ),
                      )),
                    ),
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
                                    child: const Text('cancel').tr())),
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
                                            const TextStyle(fontSize: 16)),
                                        // 设置按钮圆角大小
                                        shape: MaterialStateProperty.all(
                                            const RoundedRectangleBorder(
                                                borderRadius: BorderRadius.all(
                                                    Radius.circular(8))))),
                                    onPressed: () {
                                      if (_formKey.currentState!.validate()) {
                                        _formKey.currentState?.save();
                                        setState(() {
                                          if (!isAdd) {
                                            productAddList[item] = editItem;
                                          } else {
                                            productAddList.add(editItem);
                                          }
                                        });
                                        Navigator.of(context).pop(true);
                                      }
                                    },
                                    child: const Text('determine').tr()))
                          ],
                        ))
                  ]),
                )));
      },
    );

    // if (isChaneg == null) {
    //   setState(() {
    //     if (!isAdd) {
    //       // productAddList[item] = editItem;
    //     } else {
    //       productAddList.add(editItem);
    //     }
    //   });
    // }
  }

  @override
  Widget build(BuildContext context) {
    double CardWidth = 375.w - 30 - 30 - 30;
    return ListView.builder(
      itemCount: productAddList.isEmpty ? 1 : productAddList.length,
      itemBuilder: (BuildContext context, int index) {
        if (productAddList.isEmpty) {
          return Padding(
              padding: const EdgeInsets.fromLTRB(0, 16, 0, 16),
              child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    primary: Colors.white,
                    onPrimary: Colors.black,
                    elevation: 0,
                    minimumSize: Size(double.infinity, 50),
                  ),
                  onPressed: () {
                    _addproduct();
                  },
                  icon: const Icon(Icons.add_circle_outline,
                      color: Color.fromRGBO(51, 51, 51, 1)),
                  label: const Text(
                    '添加模块',
                    style: TextStyle(
                        color: Color.fromRGBO(51, 51, 51, 1), fontSize: 16),
                  )));
        } else {
          return SizedBox(
              width: double.infinity,
              child: Column(
                children: [
                  Container(
                    width: double.infinity,
                    height: 121,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                    ),
                    child: Center(
                      child: Column(
                        children: [
                           SizedBox(
                                width: 258.w,
                                height: 120,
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
                                            children: [Text(
                                              tr(productAddList[index]
                                                      ['description']
                                                  .toString()),
                                              style: deviceCardTitle(context)),
                                              const SizedBox(
                                            width: 8,
                                          ),
                                               GestureDetector(
                                              onTap: () {
                                                _editItem(index);
                                              },
                                              child: const Icon(
                                                  Icons.edit_rounded,
                                                  color: const Color.fromRGBO(
                                                  143, 143, 143, 1),
                                                  size: 14,),
                                              
                                            )],
                                          ),
                                          const SizedBox(
                                            height: 8,
                                          ),
                                          Text(
                                              tr(productAddList[index]
                                                      ['modelLabel']
                                                  .toString()),
                                              style: deviceCardMsg(context)),
                                          const SizedBox(
                                            height: 8,
                                          ),
                                          Text(
                                              tr(productAddList[index]
                                                      ['address']
                                                  .toString()),
                                              style: deviceCardMsg(context)),
                                        ],
                                      ),
                                    ),
                                    SizedBox(
                                      width: 54,
                                      child: Center(
                                        child: Image.asset(
                                          'images/product/MK0011-P1-FM.png',
                                          width: 54,
                                          height: null,
                                        ),
                                      ),
                                    )
                                  ],
                                ),
                              ),
                          SizedBox(
                              width: 258.w, child: const Divider(height: 1))
                        ],
                      ),
                    ),
                  ),
                  if (index == productAddList.length - 1)
                    const Padding(padding: EdgeInsets.all(8)),
                  if (index == productAddList.length - 1)
                    ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          primary: Colors.white,
                          onPrimary: Colors.black,
                          elevation: 0,
                          minimumSize: Size(double.infinity, 50),
                        ),
                        onPressed: () {
                          _addproduct();
                        },
                        icon: const Icon(Icons.add_circle_outline,
                            color: Color.fromRGBO(51, 51, 51, 1)),
                        label: const Text(
                          '添加模块',
                          style: TextStyle(
                              color: Color.fromRGBO(51, 51, 51, 1),
                              fontSize: 16),
                        ))
                ],
              ));
        }
      },
    );
  }
}
