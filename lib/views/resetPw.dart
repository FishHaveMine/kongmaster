import 'dart:async';
import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:flutter_widget_from_html_core/flutter_widget_from_html_core.dart';
import 'package:get/get.dart';
import 'package:kong/unit/confirm.dart';
import 'package:kong/views/api/Api.dart';
import 'package:kong/views/api/custom_Interceptors.dart';
import 'package:kong/views/page/FormValidate/unit.dart';
import 'package:kong/views/public/demoVerity.dart';
import 'package:kong/views/public/function/index.dart';
import 'package:kong/views/register.dart';
import 'package:roundcheckbox/roundcheckbox.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'loginUnit.dart';

import 'package:encrypt/encrypt.dart' as encrypt;

/// 1.输入手机号
/// 2.检验手机号（通过 获取校验码 可用 、失败 获取校验码按钮失效）
// ignore: camel_case_types
class resetPw extends StatefulWidget {
  const resetPw({super.key});
  @override
  State<resetPw> createState() => _resetPwState();
}

// ignore: camel_case_types
class _resetPwState extends State<resetPw> {
  // ignore: non_constant_identifier_names
  HttpUtil Http_Utildio = HttpUtil();
  final _formKey = GlobalKey<FormState>();
  // ignore: non_constant_identifier_names
  String KeyID = "";
  // ignore: non_constant_identifier_names
  RxString UserName = "".obs;
  // ignore: non_constant_identifier_names
  RxString PhoneCode = "".obs;

  // ignore: non_constant_identifier_names
  RxString UserPassword = "".obs;
  // ignore: non_constant_identifier_names
  RxString UserPasswordcheck = "".obs;

  // ignore: prefer_typing_uninitialized_variables
  var _timer;
  RxInt countTime = 60.obs;
  RxBool isPassPhone = false.obs;
  RxBool isPassVerity = false.obs;
  TapGestureRecognizer _registProtocolRecognizer = TapGestureRecognizer();
  TapGestureRecognizer _privacyProtocolRecognizer = TapGestureRecognizer();
  static var checkboxSelected = false.obs;

  RxBool isUsingPassWord = false.obs;
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    checkboxSelected.value = false;
    _registProtocolRecognizer = TapGestureRecognizer();
    //隐私协议的手势
    _privacyProtocolRecognizer = TapGestureRecognizer();
    KeyID = DateTime.now().toString();
    isPassPhone.value = validatePhone(UserName.value) == null;
  }

  ///生命周期函数 页面销毁时执行一次
  @override
  void dispose() {
    super.dispose();

    ///销毁
    _registProtocolRecognizer.dispose();
    _privacyProtocolRecognizer.dispose();
  }

  void refreshKey() {
    setState(() {
      KeyID = DateTime.now().toString();
    });
  }

  String encryptAES(String data) {
    return AESUtil.generateAES(data, 'thisIsIOCUserAES', 'thisIsIOCUserAES');
  }

  Future<void> toResetPW() async {
    SmartDialog.showLoading(msg: tr("sendingReset"));
    // Obtain shared preferences.
    try {
      // Dio dioPw = Dio();
      // dioPw.options.sendTimeout = const Duration(seconds: 60);
      // dioPw.options.receiveTimeout = const Duration(seconds: 60);
      // dioPw.options.headers = {
      //   'Accept': '*/*',
      //   'Content-Type': 'application/json',
      // };
      // var putData = {
      //   "phone": UserName.value.toString(),
      //   "verifyCode": PhoneCode.value.toString(),
      //   "newPassword": encryptAES(UserPassword.value)
      // };
      // print(putData);
      // final response = await dioPw.put('https://kongtech.midea.com/api_doc/mk-user/user/resetForBBS', data: putData);

      Dio dio = Dio();
      Map<String, dynamic> data = {
        "phone": UserName.value.toString(),
        "verifyCode": PhoneCode.value.toString(),
        "newPassword": encryptAES(UserPassword.value)
      };

      var responseBack = await dio.post(
          '${Api.BASE_URL}/api_doc/mk-user/user/resetPwdForBBS',
          data: data);
      if (responseBack.data['success']) {
        /**
         * 缓存登录信息
         */
        String showMs = tr("passwordReset") + tr("success");
        SmartDialog.dismiss();
        SmartDialog.show(
            builder: (_) {
              return Container(
                height: 80,
                width: 180,
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: const Color.fromRGBO(0, 0, 0, 0.6),
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: Text(
                  showMs,
                  style: const TextStyle(color: Colors.white),
                ),
              );
            },
            displayTime: const Duration(seconds: 5),
            animationType: SmartAnimationType.fade);
        Future.delayed(const Duration(seconds: 1), () {
          Navigator.pop(context);
        });
      } else {
        SmartDialog.dismiss();
        FocusScope.of(context).unfocus();
        PhoneCode.value = '';
        countTime.value = 60;
        isPassVerity.value = false;
        if (_timer != null) {
          _timer.cancel();
        }
        String showMs =
            responseBack.data['msg'] ?? tr("self.login") + tr("failure");
        SmartDialog.show(
            builder: (_) {
              return Container(
                height: 80,
                width: 180,
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: const Color.fromRGBO(0, 0, 0, 0.6),
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: Text(
                  showMs,
                  style: const TextStyle(color: Colors.white),
                ),
              );
            },
            displayTime: const Duration(seconds: 5),
            animationType: SmartAnimationType.fade);
      }
    } catch (e) {
      SmartDialog.dismiss();
      FocusScope.of(context).unfocus();
      PhoneCode.value = '';
      countTime.value = 60;
      isPassVerity.value = false;
      if (_timer != null) {
        _timer.cancel();
      }
      String showMs = tr("passwordReset") + tr("failure");
      SmartDialog.show(
          builder: (_) {
            return Container(
              height: 80,
              width: 180,
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: const Color.fromRGBO(0, 0, 0, 0.6),
                borderRadius: BorderRadius.circular(10),
              ),
              alignment: Alignment.center,
              child: Text(
                showMs,
                style: const TextStyle(color: Colors.white),
              ),
            );
          },
          displayTime: const Duration(seconds: 5),
          animationType: SmartAnimationType.fade);
    }
  }

  Future<void> sendTheCode() async {
    if (_timer != null) {
      _timer.cancel();
    }
    const period = Duration(seconds: 1);
    countTime.value = 60;
    final prefs = await SharedPreferences.getInstance();
    /**
     * 请求获取验证码
     */
    DateTime now = DateTime.now();
    Map send = {
      'phone': UserName.value,
      'timestamp': now.millisecondsSinceEpoch.toString()
    };
    var content = const Utf8Encoder().convert(json.encode(send));
    var digest = md5.convert(content);
    try {
      PhoneCode.value = '';
      SmartDialog.showLoading(msg: tr('login.sendTheCodetip'));
      Dio dio = Dio();
      dio.options
        ..baseUrl = Api.BASE_URL
        ..sendTimeout = const Duration(seconds: 60)
        ..receiveTimeout = const Duration(seconds: 60)
        ..validateStatus = (int? status) {
          return status != null && status > 0;
        }
        ..headers = {
          'Accept': 'application/json, text/plain, */*',
          'Content-Type': 'application/json; charset=UTF-8',
        };
      await prefs.setString('userId', now.millisecondsSinceEpoch.toString());
      final response = await dio.post(Api.PHONECODE,
          data: {...send, 'sign': digest.toString().toUpperCase()});
      if (response.data['success']) {
        isPassVerity.value = true;
        SmartDialog.dismiss();
        SmartDialog.show(
            builder: (_) {
              return Container(
                height: 80,
                width: 180,
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: const Color.fromRGBO(0, 0, 0, 0.6),
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: Text(
                  tr("verificationcodesend"),
                  style: const TextStyle(color: Colors.white),
                ),
              );
            },
            displayTime: const Duration(seconds: 5),
            animationType: SmartAnimationType.fade);
        Future.delayed(const Duration(seconds: 1), () {
          _focusNode.requestFocus();
        });
        /**
           * 获取验证码倒计时
           */
        _timer = Timer.periodic(period, (timer) {
          countTime.value = countTime.value - 1;
          if (countTime.value == 0) {
            _timer.cancel();
            _timer = null;
          }
        });
      } else {
        SmartDialog.show(
            builder: (_) {
              return Container(
                height: 80,
                width: 180,
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: const Color.fromRGBO(0, 0, 0, 0.6),
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: Text(
                  tr("verificationcode") + tr("failure"),
                  style: const TextStyle(color: Colors.white),
                ),
              );
            },
            displayTime: const Duration(seconds: 5),
            animationType: SmartAnimationType.fade);
        isPassVerity.value = false;
      }
    } catch (e) {
      SmartDialog.dismiss();
      SmartDialog.show(
          builder: (_) {
            return Container(
              height: 80,
              width: 180,
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: const Color.fromRGBO(0, 0, 0, 0.6),
                borderRadius: BorderRadius.circular(10),
              ),
              alignment: Alignment.center,
              child: Text(
                tr("verificationcode") + tr("failure"),
                style: const TextStyle(color: Colors.white),
              ),
            );
          },
          displayTime: const Duration(seconds: 5),
          animationType: SmartAnimationType.fade);
    }
  }

  @override
  Widget build(BuildContext context) {
    // 获取当前的语言
    Locale currentLocale = context.locale;

    // 获取语言代码和国家代码
    String languageCode = currentLocale.languageCode;
    String countryCode = currentLocale.countryCode ?? '';

    print("languageCode: $languageCode");
    return WillPopScope(
        onWillPop: () async {
          bool isback = await divConfirmDialog(context,
              confirmDescription: tr('layoutWarnReset'));
          if (isback) {
            Get.back();
          }
          //拦截
          return false;
        },
        child: Scaffold(
            appBar: AppBar(
              backgroundColor: const Color.fromRGBO(240, 245, 255, 1),
              leading: IconButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  icon: const Icon(Icons.chevron_left,
                      color: Colors.black, size: 36)),
              title: const Text(""),
            ),
            body: Obx(() => SingleChildScrollView(
                child: Container(
                    width: 375.w,
                    height: 560.h - 56 - 50,
                    // color: Colors.white,
                    decoration: const BoxDecoration(
                        gradient: LinearGradient(
                      colors: [Colors.white, Color.fromRGBO(240, 245, 255, 1)],
                      begin: Alignment.bottomLeft,
                      end: Alignment.topRight,
                    )),
                    key: ValueKey('body$KeyID'),
                    padding: const EdgeInsets.all(25.0),
                    child: Form(
                      key: _formKey,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.fromLTRB(0, 20, 0, 40),
                            child: Text("passwordReset",
                                    style: TextStyle(
                                        // 文字颜色
                                        color: Colors.black,
                                        // none 不显示装饰线条，underline 字体下方，overline 字体上方，lineThrough穿过文字
                                        decoration: TextDecoration.none,
                                        // solid 直线，double 双下划线，dotted 虚线，dashed 点下划线，wavy 波浪线
                                        decorationStyle:
                                            TextDecorationStyle.solid,
                                        // 装饰线的颜色
                                        decorationColor: Theme.of(context)
                                            .colorScheme
                                            .secondary,
                                        // 文字大小
                                        fontSize: 24.0,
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
                                        textBaseline: TextBaseline.alphabetic))
                                .tr(),
                          ),
                          Container(
                            width: 325.w,
                            decoration: BoxDecoration(
                              border: Border(
                                  bottom: BorderSide(
                                      width: 1,
                                      color: Theme.of(context).dividerColor)),
                            ),
                            child: Row(children: [
                              SizedBox(
                                width: 75,
                                height: 65,
                                child: Center(
                                    child: SizedBox(
                                        width: 75,
                                        child: Text(tr('loginphone'),
                                            style: TextStyle(
                                                fontFamily: 'APPLE MID',
                                                // 文字颜色
                                                color: Theme.of(context)
                                                    .indicatorColor,
                                                // none 不显示装饰线条，underline 字体下方，overline 字体上方，lineThrough穿过文字
                                                decoration: TextDecoration.none,
                                                // solid 直线，double 双下划线，dotted 虚线，dashed 点下划线，wavy 波浪线
                                                decorationStyle:
                                                    TextDecorationStyle.solid,
                                                // 装饰线的颜色
                                                decorationColor:
                                                    Theme.of(context)
                                                        .colorScheme
                                                        .secondary,
                                                // 文字大小
                                                fontSize: languageCode == "en"
                                                    ? 14
                                                    : 16.0,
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
                                                    TextBaseline.alphabetic)))),
                              ),
                              Expanded(
                                  child: SizedBox(
                                height: 65,
                                child: Center(
                                    child: Padding(
                                        padding: const EdgeInsets.fromLTRB(
                                            24, 0, 0, 0),
                                        child: TextFormField(
                                            keyboardType: TextInputType.number,
                                            initialValue: UserName.value,
                                            key: ValueKey('loginphone$KeyID'),
                                            decoration: InputDecoration(
                                                border: InputBorder.none,
                                                // labelText: tr('loginphone'),
                                                hintText:
                                                    "${tr('self.input')}${tr('loginphone')}"),
                                            onSaved: (back) {
                                              isPassPhone.value =
                                                  validatePhone(back) == null;
                                              UserName.value = back!;
                                            },
                                            onChanged: (back) {
                                              isPassPhone.value =
                                                  validatePhone(back) == null;
                                              UserName.value = back!;
                                            },
                                            validator: (v) {
                                              return validatePhone(v);
                                            }))),
                              ))
                            ]),
                          ),
                          Container(
                            width: 325.w,
                            decoration: BoxDecoration(
                              border: Border(
                                  bottom: BorderSide(
                                      width: 1,
                                      color: Theme.of(context).dividerColor)),
                            ),
                            child: Row(children: [
                              SizedBox(
                                width: 75,
                                height: 65,
                                child: Center(
                                    child: SizedBox(
                                        width: 75,
                                        child: Text(tr('loginpassword'),
                                            style: TextStyle(
                                                fontFamily: 'APPLE MID',
                                                // 文字颜色
                                                color: Theme.of(context)
                                                    .indicatorColor,
                                                // none 不显示装饰线条，underline 字体下方，overline 字体上方，lineThrough穿过文字
                                                decoration: TextDecoration.none,
                                                // solid 直线，double 双下划线，dotted 虚线，dashed 点下划线，wavy 波浪线
                                                decorationStyle:
                                                    TextDecorationStyle.solid,
                                                // 装饰线的颜色
                                                decorationColor:
                                                    Theme.of(context)
                                                        .colorScheme
                                                        .secondary,
                                                // 文字大小
                                                fontSize: languageCode == "en"
                                                    ? 14
                                                    : 16.0,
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
                                                    TextBaseline.alphabetic)))),
                              ),
                              Expanded(
                                  child: SizedBox(
                                height: 65,
                                child: Center(
                                    child: Padding(
                                        padding: const EdgeInsets.fromLTRB(
                                            24, 0, 0, 0),
                                        child: MyInputField(
                                            value: UserPassword.value,
                                            onSetChanged: (back) {
                                              UserPassword.value = back!;
                                            },
                                            selfvalidate: (value) {
                                              if (value.isEmpty) {
                                                return tr('value.isEmpty');
                                              }
                                              if (value.length < 10) {
                                                return tr('value.length',
                                                    namedArgs: {"val": "10"});
                                              }
                                              if (value.contains(' ')) {
                                                return tr('value.contains');
                                              }
                                              if (!RegExp(
                                                      r'^(?![a-zA-Z0-9]+$)[a-zA-Z0-9\W_]{8,}$')
                                                  .hasMatch(value)) {
                                                return tr('value.password');
                                              }
                                              return null;
                                            }))),
                              )),
                            ]),
                          ),
                          Container(
                            width: 325.w,
                            margin: const EdgeInsets.fromLTRB(0, 0, 0, 0),
                            decoration: BoxDecoration(
                              border: Border(
                                  bottom: BorderSide(
                                      width: 1,
                                      color: Theme.of(context).dividerColor)),
                            ),
                            child: Row(children: [
                              SizedBox(
                                width: 75,
                                height: 65,
                                child: Center(
                                    child: SizedBox(
                                        width: 75,
                                        child: Text(tr('loginpasswordcheck'),
                                            style: TextStyle(
                                                fontFamily: 'APPLE MID',
                                                // 文字颜色
                                                color: Theme.of(context)
                                                    .indicatorColor,
                                                // none 不显示装饰线条，underline 字体下方，overline 字体上方，lineThrough穿过文字
                                                decoration: TextDecoration.none,
                                                // solid 直线，double 双下划线，dotted 虚线，dashed 点下划线，wavy 波浪线
                                                decorationStyle:
                                                    TextDecorationStyle.solid,
                                                // 装饰线的颜色
                                                decorationColor:
                                                    Theme.of(context)
                                                        .colorScheme
                                                        .secondary,
                                                // 文字大小
                                                fontSize: languageCode == "en"
                                                    ? 14
                                                    : 16.0,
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
                                                    TextBaseline.alphabetic)))),
                              ),
                              Expanded(
                                  child: SizedBox(
                                height: 65,
                                child: Center(
                                    child: Padding(
                                        padding: const EdgeInsets.fromLTRB(
                                            24, 0, 0, 0),
                                        child: MyInputField(
                                            value: UserPassword.value,
                                            onSetChanged: (back) {
                                              UserPasswordcheck.value = back!;
                                            },
                                            selfvalidate: (value) {
                                              if (value.isEmpty) {
                                                return tr('value.isEmpty');
                                              }
                                              if (value != UserPassword.value) {
                                                return tr(
                                                    'value.passwordcheck');
                                              }
                                              return null;
                                            }))),
                              ))
                            ]),
                          ),
                          Container(
                            width: 325.w,
                            margin: const EdgeInsets.fromLTRB(0, 0, 0, 40),
                            decoration: BoxDecoration(
                              border: Border(
                                  bottom: BorderSide(
                                      width: 1,
                                      color: Theme.of(context).dividerColor)),
                            ),
                            child: Row(
                              children: [
                                SizedBox(
                                    width: 75,
                                    height: 65,
                                    child: Center(
                                        child: SizedBox(
                                      width: 75,
                                      child: Text(tr('logincode'),
                                          style: TextStyle(
                                              // 文字颜色
                                              fontFamily: 'APPLE MID',
                                              color: Theme.of(context)
                                                  .indicatorColor,
                                              // none 不显示装饰线条，underline 字体下方，overline 字体上方，lineThrough穿过文字
                                              decoration: TextDecoration.none,
                                              // solid 直线，double 双下划线，dotted 虚线，dashed 点下划线，wavy 波浪线
                                              decorationStyle:
                                                  TextDecorationStyle.solid,
                                              // 装饰线的颜色
                                              decorationColor: Theme.of(context)
                                                  .colorScheme
                                                  .secondary,
                                              // 文字大小
                                              fontSize: languageCode == "en"
                                                  ? 14
                                                  : 16.0,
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
                                    ))),
                                Expanded(
                                    child: SizedBox(
                                        height: 65,
                                        child: Center(
                                          child: Padding(
                                            padding: const EdgeInsets.fromLTRB(
                                                24, 0, 0, 0),
                                            child: TextFormField(
                                                key: ValueKey(
                                                    'isPassVerity_${isPassVerity.value}'),
                                                focusNode: _focusNode,
                                                keyboardType:
                                                    TextInputType.number,
                                                enabled: isPassVerity.value,
                                                decoration: InputDecoration(
                                                  border: InputBorder.none,
                                                  // labelText: tr('logincode'),
                                                  hintStyle: const TextStyle(
                                                    color: Color.fromRGBO(
                                                        169, 169, 169, 1),
                                                  ),
                                                  hintText:
                                                      "${tr('self.input')}${tr('logincode')}",
                                                ),
                                                onSaved: (back) {
                                                  PhoneCode.value = back!;
                                                },
                                                onChanged: (back) {
                                                  PhoneCode.value = back!;
                                                }),
                                          ),
                                        ))),
                                SizedBox(
                                    width: 1,
                                    height: 65,
                                    child: Center(
                                        child: Container(
                                      height: 24,
                                      width: 1,
                                      color: Theme.of(context).dividerColor,
                                    ))),
                                SizedBox(
                                  width: 105.w - 1,
                                  height: 65,
                                  child: Center(
                                    child: TextButton(
                                      child: !isPassVerity.value
                                          ? Text(
                                              "verificationcode",
                                              style: TextStyle(
                                                  fontSize: languageCode == "en"
                                                      ? 12
                                                      : 14,
                                                  fontWeight: FontWeight.w400,
                                                  color: isPassPhone.value
                                                      ? Theme.of(context)
                                                          .focusColor
                                                      : Color.fromRGBO(
                                                          15, 17, 28, 0.5)),
                                            ).tr()
                                          : countTime.value > 0
                                              ? Text(
                                                  "${tr('self.sended')}(${countTime.value})s",
                                                  style: TextStyle(
                                                      fontSize:
                                                          languageCode == "en"
                                                              ? 12
                                                              : 14,
                                                      fontWeight:
                                                          FontWeight.w400,
                                                      color: Theme.of(context)
                                                          .focusColor))
                                              : Text("verificationcode",
                                                      style: TextStyle(
                                                          fontSize:
                                                              languageCode == "en"
                                                                  ? 12
                                                                  : 14,
                                                          fontWeight:
                                                              FontWeight.w400,
                                                          color:
                                                              Theme.of(context)
                                                                  .focusColor))
                                                  .tr(),
                                      onPressed: () async {
                                        if (isPassVerity.value) {
                                          if (countTime.value <= 0) {
                                            sendTheCode();
                                          }
                                        } else {
                                          if (!isPhoneNumber(UserName.value)) {
                                            return;
                                          }
                                          bool? value = await showConfirm(
                                              context, tr('verificationcode'));
                                          bool isPassConfirm = value as bool;
                                          if (isPassConfirm) {
                                            sendTheCode();
                                          } else {
                                            SmartDialog.show(
                                                builder: (_) {
                                                  return Container(
                                                    height: 80,
                                                    width: 180,
                                                    padding:
                                                        const EdgeInsets.all(
                                                            15),
                                                    decoration: BoxDecoration(
                                                      color:
                                                          const Color.fromRGBO(
                                                              0, 0, 0, 0.6),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              10),
                                                    ),
                                                    alignment: Alignment.center,
                                                    child: Text(
                                                      '${tr('self.check')}${tr('failure')}',
                                                      style: const TextStyle(
                                                          color: Colors.white),
                                                    ),
                                                  );
                                                },
                                                displayTime:
                                                    const Duration(seconds: 2),
                                                animationType:
                                                    SmartAnimationType.fade);
                                          }
                                        }
                                      },
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(
                            width: 325.w,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                  backgroundColor: PhoneCode.value.isNotEmpty &&
                                          UserPassword.value != '' &&
                                          UserPassword.value ==
                                              UserPasswordcheck.value
                                      ? Theme.of(context).colorScheme.secondary
                                      : Theme.of(context).disabledColor,
                                  padding: const EdgeInsets.all(15),
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8))),
                              child: const Text("submitReset").tr(),
                              onPressed: () async {
                                if (PhoneCode.value.isNotEmpty &&
                                    UserPassword.value != '' &&
                                    UserPassword.value ==
                                        UserPasswordcheck.value) {
                                  toResetPW();
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                    ))))));
  }
}

Future<bool?> showConfirm(context, tip) async {
  return await showDialog<bool>(
    context: context,
    barrierDismissible: false, // user must tap button!
    builder: (BuildContext context) {
      // 获取当前的语言
      Locale currentLocale = context.locale;

      // 获取语言代码和国家代码
      String languageCode = currentLocale.languageCode;
      String countryCode = currentLocale.countryCode ?? '';
      return AlertDialog(
        // title: const Text('loginTip4').tr(),
        elevation: 0,
        content: SizedBox(
            width: 232,
            height: 270,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('loginTip4title',
                        style: TextStyle(
                            // 文字颜色
                            color: Colors.black,
                            // none 不显示装饰线条，underline 字体下方，overline 字体上方，lineThrough穿过文字
                            decoration: TextDecoration.none,
                            // solid 直线，double 双下划线，dotted 虚线，dashed 点下划线，wavy 波浪线
                            decorationStyle: TextDecorationStyle.solid,
                            // 装饰线的颜色
                            decorationColor:
                                Theme.of(context).colorScheme.secondary,
                            // 文字大小
                            fontSize: languageCode == "en" ? 14 : 16.0,
                            // normal 正常，italic 斜体
                            fontStyle: FontStyle.normal,
                            // 字体的粗细
                            fontWeight: FontWeight.normal,
                            // 文字间的宽度
                            letterSpacing: 1,
                            // 文本行与行的高度，作为字体大小的倍数（取值1~2，如1.2）
                            height: 1.5,
                            //对齐文本的水平线:
                            textBaseline: TextBaseline.alphabetic))
                    .tr(),
                const Padding(padding: EdgeInsets.only(bottom: 10)),
                Text('loginTip4',
                        style: TextStyle(
                            // 文字颜色
                            color: Colors.black,
                            // none 不显示装饰线条，underline 字体下方，overline 字体上方，lineThrough穿过文字
                            decoration: TextDecoration.none,
                            // solid 直线，double 双下划线，dotted 虚线，dashed 点下划线，wavy 波浪线
                            decorationStyle: TextDecorationStyle.solid,
                            // 装饰线的颜色
                            decorationColor:
                                Theme.of(context).colorScheme.secondary,
                            // 文字大小
                            fontSize: languageCode == "en" ? 14 : 16.0,
                            // normal 正常，italic 斜体
                            fontStyle: FontStyle.normal,
                            // 字体的粗细
                            fontWeight: FontWeight.bold,
                            // 文字间的宽度
                            letterSpacing: 1,
                            // 文本行与行的高度，作为字体大小的倍数（取值1~2，如1.2）
                            height: 1.5,
                            //对齐文本的水平线:
                            textBaseline: TextBaseline.alphabetic))
                    .tr(),
                const Padding(padding: EdgeInsets.only(bottom: 10)),
                Container(
                  width: 232,
                  height: 200,
                  decoration: BoxDecoration(
                    color: Theme.of(context).shadowColor,
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                  child: DemoVerity(lister: (value) {
                    Navigator.of(context).pop(value);
                  }),
                )
              ],
            )),
      );
    },
  );
}

class AESUtil {
  static String generateAES(String data, String keyStr, String ivStr) {
    final plainText = data;
    final key = encrypt.Key.fromUtf8(keyStr);
    final iv = encrypt.IV.fromUtf8(ivStr);
    final encrypter = encrypt.Encrypter(
        encrypt.AES(key, mode: encrypt.AESMode.ctr, padding: null));

    final encrypted = encrypter.encrypt(plainText, iv: iv);

    return encrypted.base64;
  }
}
