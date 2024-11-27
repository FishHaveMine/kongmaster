/*
 * 配置“模块”页
 * 
 * 遗留： 地址唯一性校验、图片按类型展示  (按类型展示尚未确认)
 */
import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:kong/unit/style.dart';
import 'package:kong/views/page/FormValidate/unit.dart';
import 'package:kong/views/page/NFC/page/ddssettting/inddexModel.dart';
import 'package:kong/views/public/DropdownList.dart';
import 'package:kong/views/public/myIcons.dart';

import '../share.dart';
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
  final iscomplyController _iscomplycontroller = Get.put(iscomplyController());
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

  _imagesByType(type) {
    String back = '';
    switch (type) {
      case 'MKG616-P1-FW11E':
        back = 'MKG616-P1-FW11E';
        break;
      case 'MKG616-P1-FW11':
        back = 'MKG616-P1-FW11';
        break;
      case 'MKS-TH-NK2W1':
        back = 'MKS-TH-NK2W1';
        break;
      case 'MK0011-P1-FM':
        back = 'MK0011-P1-FM';
        break;
      case 'MK4511-P1':
        back = 'MK4511-P1';
        break;
      default:
        back = 'MKS-TH-FK2W1-180-B';
    }
    return back;
  }

  _editItem(item) async {
    var addressList = [];
    bool isAdd = item == productAddList.length;
    var editItem = isAdd
        ? {
            'modelLabel': '--',
            'modelname': '--',
            'description': '${tr("menu_model")}{productAddList.length + 1}',
            'address': productAddList.length,
            'property': {},
            "tag": [],
          }
        : json.decode(json.encode(productAddList[item]));
    print(editItem);
    List<String> productAlready = [];
    productAddList.forEach((element) {
      addressList.add(element['address']);
      productAlready.add(element['modelLabel'].toString());
    });
    if (!isAdd) addressList.remove(editItem['address']);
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
    var modelOp = item == 0
        ? _Product_Model.where(
                (element) => element['unique'] != null && element['unique'])
            .toList()
        : _Product_Model.where(
                (element) => element['unique'] != null && !element['unique'])
            .toList();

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
                            editItem['modelname'] != mainMode && item != 0
                                ? IconButton(
                                    onPressed: () async {
                                      bool? isDelect =
                                          await delectConfirm(context);
                                      if (isDelect == true) {
                                        _iscomplycontroller
                                            .switchiscomply(false);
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
                    Divider(height: 1.0, color: Color.fromARGB(46, 0, 0, 0)),
                    SizedBox(
                      height: 250,
                      child: SingleChildScrollView(
                          child: Container(
                        key: ValueKey('productAddList$item'),
                        padding: const EdgeInsets.all(25.0),
                        child: Form(
                          key: _formKey,
                          autovalidateMode: AutovalidateMode.onUserInteraction,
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
                                      Text(tr('ddsModelSetting')),
                                      const SizedBox(
                                        height: 12,
                                      ),
                                      MyDropdownButtonFormField(
                                        // isDisable:
                                        //     editItem['modelname'] == mainMode,
                                        optionsList: modelOp,
                                        initValue: editItem['modelname'],
                                        changeCallBack: (value) => {
                                          if (value != null)
                                            {
                                              editItem['modelname'] = value,
                                              editItem['modelLabel'] = value,
                                              editItem['property'] =
                                                  propertyMap[value]
                                                      ['property'],
                                              editItem['tag'] =
                                                  propertyMap[value]['tag']
                                            }
                                        },
                                        title: '',
                                      ),
                                    ],
                                  )),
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
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(tr('address')),
                                      const SizedBox(
                                        height: 12,
                                      ),
                                      TextFormField(
                                          readOnly: editItem['modelname'] ==
                                                  mainMode ||
                                              item == 0,
                                          initialValue:
                                              editItem['address'].toString(),
                                          keyboardType:
                                              TextInputType.number, //设置键盘为数字
                                          validator: (v) {
                                            return validateAddress(
                                                v, addressList);
                                          },
                                          decoration: InputDecoration(
                                            // labelText: tr('address'),
                                            filled: true,
                                            fillColor: const Color.fromRGBO(
                                                243, 243, 243, 1),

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
                                            if (!addressList.contains(value)) {
                                              editItem['address'] = value;
                                            }
                                          },
                                          onChanged: (value) {
                                            if (!addressList.contains(value)) {
                                              editItem['address'] = value;
                                            }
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
                                            })
                                      ])),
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
                                    child: Text(tr('cancel').toUpperCase()))),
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
                                        setState(() {
                                          if (!isAdd) {
                                            productAddList[item] = editItem;
                                          } else {
                                            productAddList.add(editItem);
                                          }
                                        });
                                        _iscomplycontroller
                                            .switchiscomply(false);
                                        Navigator.of(context).pop(true);
                                      }
                                    },
                                    child: Text(tr('determine').toUpperCase())))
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
                    minimumSize: const Size(double.infinity, 50),
                  ),
                  onPressed: () {
                    _addproduct();
                  },
                  icon: const Icon(Icons.add_circle_outline,
                      color: Color.fromRGBO(51, 51, 51, 1)),
                  label: const Text(
                    'addModel',
                    style: TextStyle(
                        color: Color.fromRGBO(51, 51, 51, 1), fontSize: 16),
                  ).tr()));
        } else {
          return SizedBox(
              width: double.infinity,
              child: Column(
                children: [
                  Container(
                    width: double.infinity,
                    height: 122,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                    ),
                    child: Center(
                      child: Column(
                        children: [
                          GestureDetector(
                            onTap: () {
                              _editItem(index);
                            },
                            child: SizedBox(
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
                                          children: [
                                            SizedBox(
                                              width: 150,
                                              child: Text(
                                                  tr(productAddList[index]
                                                          ['description']
                                                      .toString()),
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style:
                                                      deviceCardTitle(context)),
                                            ),
                                            const SizedBox(
                                              width: 8,
                                            ),
                                            const Icon(
                                              MyIcons.icon_edit,
                                              color: Color.fromRGBO(
                                                  143, 143, 143, 1),
                                              size: 14,
                                            ),
                                          ],
                                        ),
                                        const Padding(
                                          padding: EdgeInsets.all(8),
                                        ),
                                        Text(
                                            tr(productAddList[index]
                                                    ['modelLabel']
                                                .toString()),
                                            style: deviceCardMsg(context)),
                                        const Padding(
                                          padding: EdgeInsets.all(8),
                                        ),
                                        Text(
                                            '${tr('address')}:${productAddList[index]['address']}',
                                            style: const TextStyle(
                                                // 文字颜色
                                                color: Color.fromRGBO(
                                                    51, 51, 51, 1),
                                                // none 不显示装饰线条，underline 字体下方，overline 字体上方，lineThrough穿过文字
                                                decoration: TextDecoration.none,
                                                // solid 直线，double 双下划线，dotted 虚线，dashed 点下划线，wavy 波浪线
                                                decorationStyle:
                                                    TextDecorationStyle.solid,
                                                // 装饰线的颜色
                                                // 文字大小
                                                fontSize: 14.0,
                                                // normal 正常，italic 斜体
                                                fontStyle: FontStyle.normal,
                                                // 字体的粗细
                                                fontWeight: FontWeight.w400,
                                                // 文字间的宽度
                                                letterSpacing: 1.0,
                                                // 文本行与行的高度，作为字体大小的倍数（取值1~2，如1.2）
                                                height: 1,
                                                //对齐文本的水平线:
                                                //TextBaseline.alphabetic：文本基线是标准的字母基线
                                                //TextBaseline.ideographic：文字基线是表意字基线；
                                                //如果字符本身超出了alphabetic 基线，那么ideograhpic基线位置在字符本身的底部。
                                                textBaseline:
                                                    TextBaseline.alphabetic)),
                                      ],
                                    ),
                                  ),
                                  SizedBox(
                                    width: 54,
                                    child: Center(
                                      child: Image.asset(
                                        'images/product/${_imagesByType(productAddList[index]['modelname']).toString().toUpperCase()}.png',
                                        width: 54,
                                        height: null,
                                      ),
                                    ),
                                  )
                                ],
                              ),
                            ),
                          ),
                          SizedBox(
                              width: 258.w,
                              child: const Divider(
                                  height: 1,
                                  color: Color.fromARGB(46, 0, 0, 0)))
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
                          minimumSize: const Size(double.infinity, 50),
                        ),
                        onPressed: () {
                          _addproduct();
                        },
                        icon: const Icon(Icons.add_circle_outline,
                            color: Color.fromRGBO(51, 51, 51, 1)),
                        label: const Text(
                          'addModel',
                          style: TextStyle(
                              color: Color.fromRGBO(51, 51, 51, 1),
                              fontSize: 16),
                        ).tr())
                ],
              ));
        }
      },
    );
  }
}
