import 'dart:async';
import 'dart:convert';
import 'dart:io';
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

import 'userDel.dart';

/// 1.输入手机号
/// 2.检验手机号（通过 获取校验码 可用 、失败 获取校验码按钮失效）
// ignore: camel_case_types
class loginWeb extends StatefulWidget {
  const loginWeb({super.key});
  @override
  State<loginWeb> createState() => _loginWebState();
}

// ignore: camel_case_types
class _loginWebState extends State<loginWeb> {
  // ignore: non_constant_identifier_names
  HttpUtil Http_Utildio = HttpUtil();
  final _formKey = GlobalKey<FormState>();
  final _formKeyisUsingPassWord = GlobalKey<FormState>();
  // ignore: non_constant_identifier_names
  String KeyID = "";
  // ignore: non_constant_identifier_names
  RxString UserName = "".obs;
  // ignore: non_constant_identifier_names
  RxString PhoneCode = "".obs;

  // ignore: non_constant_identifier_names
  RxString User = "".obs;
  // ignore: non_constant_identifier_names
  RxString Pass = "".obs;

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

  Future<void> toLogin() async {
    SmartDialog.showLoading(msg: tr("logining"));
    // Obtain shared preferences.

    final prefs = await SharedPreferences.getInstance();
    try {
      final response = !isUsingPassWord.value
          ? await Http_Utildio.post(Api.LOBINBYPHONE, parameters: {
              'phone': UserName.value,
              'verifyCode': PhoneCode.value,
            })
          : await Http_Utildio.post(Api.LOBINB, parameters: {
              "username": encryptAES(User.value),
              "password": encryptAES(Pass.value),
            });
      // SmartDialog.dismiss();
      SmartDialog.showLoading(msg: tr("login.tip"));
      if (response.data['success']) {
        /**
         * 缓存登录信息
         */
        SmartDialog.dismiss();

        await prefs.setString(
            'kongclubeusername', '${response.data['data']['name']}');
        await prefs.setString(
            'otaToken', 'bearer ${response.data['data']['access_token']}');
        await prefs.setString('userId', '${response.data['data']['userId']}');
        await prefs.setString(
            'token', '${response.data['data']['access_token']}');
        await prefs.setString('kongLogName', UserName.value);
        loadTheBaseMsg(context);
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
                  tr("self.login") + tr("success"),
                  style: const TextStyle(color: Colors.white),
                ),
              );
            },
            displayTime: const Duration(seconds: 5),
            animationType: SmartAnimationType.fade);
        // ignore: use_build_context_synchronously
        Navigator.pop(context);
      } else {
        SmartDialog.dismiss();
        FocusScope.of(context).unfocus();
        PhoneCode.value = '';
        countTime.value = 60;
        if (!response.data['msg'].contains('验证码')) {
          isPassVerity.value = false;
        }
        if (_timer != null) {
          _timer.cancel();
        }
        String showMs =
            response.data['msg'] ?? tr("self.login") + tr("failure");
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
        if (showMs.contains('请注册')) {
          Future.delayed(const Duration(seconds: 1), () async {
            var phoneBack = await Get.to(registerWeb(
              loginPhone: UserName.value,
            ));
            if (phoneBack != null) {
              isPassPhone.value = validatePhone(phoneBack) == null;
              UserName.value = phoneBack;
              isUsingPassWord.value = false;
              setState(() {
                KeyID = DateTime.now().toString();
              });
            }
          });
        }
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
      String showMs = tr("self.login") + tr("failure");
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
      await prefs.setString('userId', now.millisecondsSinceEpoch.toString());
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
      isPassVerity.value = false;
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
    return WillPopScope(
        onWillPop: () async {
          bool isback = await divConfirmDialog(context,
              confirmDescription: tr('layoutWarn'));
          if (isback) {
            //  Navigator.of(context).pushNamed('/ddsHome');
            //  Get.offAll(ddsHome());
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
                  child: !isUsingPassWord.value
                      ? Form(
                          key: _formKey,
                          autovalidateMode: AutovalidateMode.onUserInteraction,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                children: [
                                  Image.asset(
                                    'images/konglogo.png',
                                    width: 44,
                                  ),
                                  Container(
                                    padding:
                                        const EdgeInsets.fromLTRB(25, 5, 5, 5),
                                    child: Text("appTitle",
                                            style: TextStyle(
                                                fontFamily: 'APPLE MID',
                                                // 文字颜色
                                                color: Theme.of(context)
                                                    .colorScheme
                                                    .secondary,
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
                                                fontSize: 22.0,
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
                                                textBaseline:
                                                    TextBaseline.alphabetic))
                                        .tr(),
                                  )
                                ],
                              ),
                              Container(
                                padding:
                                    const EdgeInsets.fromLTRB(0, 40, 0, 40),
                                child: Text("welcome",
                                        style: TextStyle(
                                            // 文字颜色

                                            fontFamily: 'APPLE MID',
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
                                            textBaseline:
                                                TextBaseline.alphabetic))
                                    .tr(),
                              ),
                              Container(
                                width: 325.w,
                                decoration: BoxDecoration(
                                  border: Border(
                                      bottom: BorderSide(
                                          width: 1,
                                          color: Theme.of(context)
                                              .dividerColor)),
                                ),
                                child: Row(children: [
                                  SizedBox(
                                    width: 55.w,
                                    height: 65,
                                    child: Center(
                                        child: SizedBox(
                                            width: 55.w,
                                            child: Text(tr('loginphone'),
                                                style: TextStyle(
                                                    fontFamily: 'APPLE MID',
                                                    // 文字颜色
                                                    color: Theme.of(context)
                                                        .indicatorColor,
                                                    // none 不显示装饰线条，underline 字体下方，overline 字体上方，lineThrough穿过文字
                                                    decoration:
                                                        TextDecoration.none,
                                                    // solid 直线，double 双下划线，dotted 虚线，dashed 点下划线，wavy 波浪线
                                                    decorationStyle:
                                                        TextDecorationStyle
                                                            .solid,
                                                    // 装饰线的颜色
                                                    decorationColor:
                                                        Theme.of(context)
                                                            .colorScheme
                                                            .secondary,
                                                    // 文字大小
                                                    fontSize: 16.0,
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
                                                    textBaseline: TextBaseline
                                                        .alphabetic)))),
                                  ),
                                  Expanded(
                                      child: SizedBox(
                                    height: 65,
                                    child: Center(
                                        child: Padding(
                                            padding: const EdgeInsets.fromLTRB(
                                                24, 0, 0, 0),
                                            child:
                                                //  MyInputField(
                                                //   key: ValueKey('loginphone$KeyID'),
                                                //   type: 2,
                                                //   value: UserName.value,
                                                //   hintText:
                                                //       "${tr('self.input')}${tr('loginphone')}",
                                                //   onSetChanged: (back) {
                                                //     isPassPhone.value =
                                                //         validatePhone(back) == null;
                                                //     UserName.value = back!;
                                                //   },
                                                // )
                                                TextFormField(
                                                    keyboardType:
                                                        TextInputType.number,
                                                    initialValue:
                                                        UserName.value,
                                                    key: ValueKey(
                                                        'loginphone$KeyID'),
                                                    decoration: InputDecoration(
                                                        border:
                                                            InputBorder.none,
                                                        // labelText: tr('loginphone'),
                                                        hintText:
                                                            "${tr('self.input')}${tr('loginphone')}"),
                                                    onSaved: (back) {
                                                      isPassPhone.value =
                                                          validatePhone(back) ==
                                                              null;
                                                      UserName.value = back!;
                                                    },
                                                    onChanged: (back) {
                                                      isPassPhone.value =
                                                          validatePhone(back) ==
                                                              null;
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
                                margin: const EdgeInsets.fromLTRB(0, 0, 0, 0),
                                decoration: BoxDecoration(
                                  border: Border(
                                      bottom: BorderSide(
                                          width: 1,
                                          color: Theme.of(context)
                                              .dividerColor)),
                                ),
                                child: Row(
                                  children: [
                                    SizedBox(
                                        width: 55.w,
                                        height: 65,
                                        child: Center(
                                            child: Text(tr('logincode'),
                                                style: TextStyle(
                                                    fontFamily: 'APPLE MID',
                                                    // 文字颜色
                                                    color: Theme.of(context)
                                                        .indicatorColor,
                                                    // none 不显示装饰线条，underline 字体下方，overline 字体上方，lineThrough穿过文字
                                                    decoration:
                                                        TextDecoration.none,
                                                    // solid 直线，double 双下划线，dotted 虚线，dashed 点下划线，wavy 波浪线
                                                    decorationStyle:
                                                        TextDecorationStyle
                                                            .solid,
                                                    // 装饰线的颜色
                                                    decorationColor:
                                                        Theme.of(context)
                                                            .colorScheme
                                                            .secondary,
                                                    // 文字大小
                                                    fontSize: 16.0,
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
                                                    textBaseline: TextBaseline
                                                        .alphabetic)))),
                                    Expanded(
                                        child: SizedBox(
                                            height: 65,
                                            child: Center(
                                              child: Padding(
                                                padding:
                                                    const EdgeInsets.fromLTRB(
                                                        24, 0, 0, 0),
                                                child: TextFormField(
                                                    key: ValueKey(
                                                        'isPassVerity_${isPassVerity.value}'),
                                                    focusNode: _focusNode,
                                                    maxLength: 6,
                                                    keyboardType:
                                                        TextInputType.number,
                                                    // enabled: isPassVerity.value,
                                                    decoration: InputDecoration(
                                                      border: InputBorder.none,
                                                      counterText: '',
                                                      // labelText: tr('logincode'),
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
                                      width: 100,
                                      height: 65,
                                      child: Center(
                                          child: Container(
                                        width: double.infinity,
                                        
                                        alignment: Alignment.centerRight,
                                        child: TextButton(
                                          child: !isPassVerity.value
                                              ? Text(
                                                  "verificationcode",
                                                  style: TextStyle(
                                                      fontSize: 14,
                                                      fontWeight:
                                                          FontWeight.w400,
                                                      color: isPassPhone.value ? Theme.of(
                                                                      context)
                                                                  .focusColor : Color.fromRGBO(
                                                          15, 17, 28, 0.5)),
                                                ).tr()
                                              : countTime.value > 0
                                                  ? Text(
                                                      "${tr('self.sended')}(${countTime.value})s",
                                                      style: TextStyle(
                                                          fontSize: 14,
                                                          fontWeight:
                                                              FontWeight.w400,
                                                          color:
                                                              Theme.of(context)
                                                                  .focusColor))
                                                  : Text("verificationcode",
                                                          style: TextStyle(
                                                              fontSize: 14,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w400,
                                                              color: isPassPhone.value ? Theme.of(
                                                                      context)
                                                                  .focusColor : Color.fromRGBO(
                                                          15, 17, 28, 0.5)))
                                                      .tr(),
                                          onPressed: () async {
                                            if (isPassVerity.value) {
                                              if (countTime.value <= 0) {
                                                sendTheCode();
                                              }
                                            } else {
                                              if (_formKey.currentState!
                                                  .validate()) {
                                                _formKey.currentState?.save();
                                                if (!isPhoneNumber(
                                                    UserName.value)) {
                                                  return;
                                                }
                                                bool? value = await showConfirm(
                                                    context,
                                                    tr('verificationcode'));
                                                bool isPassConfirm =
                                                    value as bool;
                                                if (isPassConfirm) {
                                                  sendTheCode();
                                                } else {
                                                  SmartDialog.show(
                                                      builder: (_) {
                                                        return Container(
                                                          height: 80,
                                                          width: 180,
                                                          padding:
                                                              const EdgeInsets
                                                                  .all(15),
                                                          decoration:
                                                              BoxDecoration(
                                                            color: const Color
                                                                    .fromRGBO(
                                                                0, 0, 0, 0.6),
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        10),
                                                          ),
                                                          alignment:
                                                              Alignment.center,
                                                          child: Text(
                                                            '${tr('self.check')}${tr('failure')}',
                                                            style:
                                                                const TextStyle(
                                                                    color: Colors
                                                                        .white),
                                                          ),
                                                        );
                                                      },
                                                      displayTime:
                                                          const Duration(
                                                              seconds: 2),
                                                      animationType:
                                                          SmartAnimationType
                                                              .fade);
                                                }
                                              }
                                            }
                                          },
                                        ),
                                      )),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                width: 325.w,
                                margin: const EdgeInsets.fromLTRB(0, 0, 0, 16),
                                decoration: BoxDecoration(
                                  border: Border(
                                      bottom: BorderSide(
                                          width: 1,
                                          color: Theme.of(context)
                                              .backgroundColor)),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    // SizedBox(
                                    //   width: 55.w,
                                    //   height: 65,
                                    // ),
                                    // Expanded(
                                    //     child: SizedBox(
                                    //         height: 65,
                                    //         child: Center(
                                    //           child: Padding(
                                    //             padding:
                                    //                 const EdgeInsets.fromLTRB(
                                    //                     24, 0, 0, 0),
                                    //             child: Container(),
                                    //           ),
                                    //         ))),
                                    SizedBox(
                                      // width: 120,
                                      // height: 65,
                                      child: Center(
                                        child: Row(
                                          children: [TextButton(
                                          child: Text(
                                            "userRegister",
                                            style: TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w400,
                                                color: Theme.of(context)
                                                    .focusColor),
                                          ).tr(),
                                          onPressed: () async {
                                            var phoneBack =
                                                await Get.to(registerWeb(
                                              loginPhone: UserName.value,
                                            ));
                                            if (phoneBack != null) {
                                              isPassPhone.value =
                                                  validatePhone(phoneBack) ==
                                                      null;
                                              UserName.value = phoneBack;
                                              isUsingPassWord.value = false;
                                              setState(() {
                                                KeyID =
                                                    DateTime.now().toString();
                                              });
                                            }
                                          },
                                        ), if (!Platform.isAndroid)TextButton(
                                          child: Text(
                                            "userDel",
                                            style: TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w400,
                                                color: Theme.of(context)
                                                    .focusColor),
                                          ).tr(),
                                          onPressed: () async {
                                            var phoneBack =
                                                await Get.to(userDel(
                                              loginPhone: UserName.value,
                                            ));
                                          },
                                        ),],
                                        )
                                      ),
                                    ),
                                    if (!Platform.isAndroid) SizedBox(
                                      // width: 125.w - 1,
                                      // height: 65,
                                      child: Center(
                                        child: TextButton(
                                          child: Text(
                                            "login.userlogin",
                                            style: TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w400,
                                                color: Theme.of(context)
                                                    .focusColor),
                                          ).tr(),
                                          onPressed: () async {
                                            User.value = '';
                                            Pass.value = '';
                                            isUsingPassWord.value =
                                                !isUsingPassWord.value;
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
                                      backgroundColor:
                                          PhoneCode.value.isNotEmpty &&
                                                  checkboxSelected.value && isPassVerity.value
                                              ? Theme.of(context)
                                                  .colorScheme
                                                  .secondary
                                              : Theme.of(context).disabledColor,
                                      padding: const EdgeInsets.all(15),
                                      shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(8))),
                                  child: const Text("self.login").tr(),
                                  onPressed: () async {
                                    /** 登录请求 */
                                    if ((PhoneCode.value.isNotEmpty &&
                                            checkboxSelected.value &&
                                            isPassVerity.value) ||
                                        (User.value.isNotEmpty &&
                                            Pass.value.isNotEmpty &&
                                            checkboxSelected.value &&
                                            !isPassVerity.value)) {
                                      // isPassVerity.value = false;
                                      toLogin();
                                    } else {
                                      FocusScopeNode currentFocus =
                                          FocusScope.of(context);
                                      if (!currentFocus.hasPrimaryFocus &&
                                          currentFocus.focusedChild != null) {
                                        FocusManager.instance.primaryFocus
                                            ?.unfocus();
                                      }
                                      SmartDialog.show(
                                          builder: (_) {
                                            return Container(
                                              height: 80,
                                              width: 180,
                                              padding: const EdgeInsets.all(15),
                                              decoration: BoxDecoration(
                                                color: const Color.fromRGBO(
                                                    0, 0, 0, 0.6),
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                              ),
                                              alignment: Alignment.center,
                                              child: Text(
                                                checkboxSelected.value
                                                    ? tr('loginTip1')
                                                    : tr('loginTip2'),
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
                                  },
                                ),
                              ),
                              Container(
                                  width: 325.w,
                                  // height: 45,
                                  margin:
                                      const EdgeInsets.fromLTRB(0, 15, 0, 0),
                                  child: Row(
                                    textDirection: TextDirection.ltr,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      RoundCheckBox(
                                        isChecked: checkboxSelected.value,
                                        onTap: (selected) {
                                          checkboxSelected.value = selected!;
                                        },
                                        size: 20,
                                        checkedWidget: const Icon(
                                          Icons.check,
                                          color: Colors.white,
                                          size: 16,
                                        ),
                                        checkedColor: Theme.of(context)
                                            .colorScheme
                                            .secondary,
                                        border: Border.all(
                                            // width: 1,
                                            color: Theme.of(context)
                                                .colorScheme
                                                .secondary),
                                      ),
                                      const Padding(padding: EdgeInsets.all(5)),
                                      Expanded(
                                          child: RichText(
                                        //必传文本
                                        text: TextSpan(
                                            text: tr("loginTip3"),
                                            style: const TextStyle(
                                                color: Colors.black,
                                                fontSize: 12),
                                            children: [
                                              TextSpan(
                                                text: tr("loginNeed2"),
                                                recognizer:
                                                    _registProtocolRecognizer
                                                      ..onTap = () async {
                                                        var text =
                                                            await userProtocolPage
                                                                .show2<String>(
                                                                    context, 0);
                                                      },
                                                style: TextStyle(
                                                    fontWeight: FontWeight.w500,
                                                    color: Theme.of(context)
                                                        .focusColor),
                                              ),
                                              TextSpan(
                                                text: ' ${tr("self.and")} ',
                                                style: const TextStyle(
                                                    color: Colors.black),
                                              ),
                                              TextSpan(
                                                text: tr("loginNeed1"),
                                                recognizer:
                                                    _privacyProtocolRecognizer
                                                      ..onTap = () async {
                                                        var text =
                                                            await userProtocolPage
                                                                .show2<String>(
                                                                    context, 1);
                                                      },
                                                style: TextStyle(
                                                    fontWeight: FontWeight.w500,
                                                    color: Theme.of(context)
                                                        .focusColor),
                                              )
                                            ]),
                                      ))
                                    ],
                                  )),
                            ],
                          ),
                        )
                      : Form(
                          key: _formKeyisUsingPassWord,
                          autovalidateMode: AutovalidateMode.onUserInteraction,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                children: [
                                  Image.asset(
                                    'images/konglogo.png',
                                    width: 44,
                                  ),
                                  Container(
                                    padding:
                                        const EdgeInsets.fromLTRB(25, 5, 5, 5),
                                    child: Text("appTitle",
                                            style: TextStyle(
                                                fontFamily: 'APPLE MID',
                                                // 文字颜色
                                                color: Theme.of(context)
                                                    .colorScheme
                                                    .secondary,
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
                                                fontSize: 22.0,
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
                                                textBaseline:
                                                    TextBaseline.alphabetic))
                                        .tr(),
                                  )
                                ],
                              ),
                              Container(
                                padding:
                                    const EdgeInsets.fromLTRB(0, 40, 0, 40),
                                child: Text("welcome",
                                        style: TextStyle(
                                            fontFamily: 'APPLE MID',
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
                                            textBaseline:
                                                TextBaseline.alphabetic))
                                    .tr(),
                              ),
                              Container(
                                width: 325.w,
                                decoration: BoxDecoration(
                                  border: Border(
                                      bottom: BorderSide(
                                          width: 1,
                                          color: Theme.of(context)
                                              .dividerColor)),
                                ),
                                child: Row(children: [
                                  SizedBox(
                                    width: 55.w,
                                    height: 65,
                                    child: Center(
                                        child: SizedBox(
                                            width: 55.w,
                                            child: Text(tr('loginusername'),
                                                style: TextStyle(
                                                    fontFamily: 'APPLE MID',
                                                    // 文字颜色
                                                    color: Theme.of(context)
                                                        .indicatorColor,
                                                    // none 不显示装饰线条，underline 字体下方，overline 字体上方，lineThrough穿过文字
                                                    decoration:
                                                        TextDecoration.none,
                                                    // solid 直线，double 双下划线，dotted 虚线，dashed 点下划线，wavy 波浪线
                                                    decorationStyle:
                                                        TextDecorationStyle
                                                            .solid,
                                                    // 装饰线的颜色
                                                    decorationColor:
                                                        Theme.of(context)
                                                            .colorScheme
                                                            .secondary,
                                                    // 文字大小
                                                    fontSize: 16.0,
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
                                                    textBaseline: TextBaseline
                                                        .alphabetic)))),
                                  ),
                                  Expanded(
                                      child: SizedBox(
                                    height: 65,
                                    child: Center(
                                        child: Padding(
                                            padding: const EdgeInsets.fromLTRB(
                                                24, 0, 0, 0),
                                            child: TextFormField(
                                                // keyboardType: TextInputType.number,
                                                initialValue: User.value,
                                                decoration: InputDecoration(
                                                    border: InputBorder.none,
                                                    // labelText: tr('loginphone'),
                                                    hintText:
                                                        "${tr('self.input')}${tr('loginusername')}"),
                                                onSaved: (back) {
                                                  User.value = back!;
                                                },
                                                onChanged: (back) {
                                                  User.value = back!;
                                                },
                                                validator: (v) {
                                                  return validateEmpty(v);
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
                                          color: Theme.of(context)
                                              .dividerColor)),
                                ),
                                child: Row(children: [
                                  SizedBox(
                                    width: 55.w,
                                    height: 65,
                                    child: Center(
                                        child: SizedBox(
                                            width: 55.w,
                                            child: Text(tr('loginpassword'),
                                                style: TextStyle(
                                                    fontFamily: 'APPLE MID',
                                                    // 文字颜色
                                                    color: Theme.of(context)
                                                        .indicatorColor,
                                                    // none 不显示装饰线条，underline 字体下方，overline 字体上方，lineThrough穿过文字
                                                    decoration:
                                                        TextDecoration.none,
                                                    // solid 直线，double 双下划线，dotted 虚线，dashed 点下划线，wavy 波浪线
                                                    decorationStyle:
                                                        TextDecorationStyle
                                                            .solid,
                                                    // 装饰线的颜色
                                                    decorationColor:
                                                        Theme.of(context)
                                                            .colorScheme
                                                            .secondary,
                                                    // 文字大小
                                                    fontSize: 16.0,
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
                                                    textBaseline: TextBaseline
                                                        .alphabetic)))),
                                  ),
                                  Expanded(
                                      child: SizedBox(
                                    height: 65,
                                    child: Center(
                                        child: Padding(
                                            padding: const EdgeInsets.fromLTRB(
                                                24, 0, 0, 0),
                                            child: TextFormField(
                                                keyboardType:
                                                    TextInputType.number,
                                                initialValue: User.value,
                                                decoration: InputDecoration(
                                                    border: InputBorder.none,
                                                    // labelText: tr('loginphone'),
                                                    hintText:
                                                        "${tr('self.input')}${tr('loginpassword')}"),
                                                onSaved: (back) {
                                                  Pass.value = back!;
                                                },
                                                onChanged: (back) {
                                                  Pass.value = back!;
                                                },
                                                validator: (v) {
                                                  return validateEmpty(v);
                                                }))),
                                  ))
                                ]),
                              ),
                              Container(
                                width: 325.w,
                                margin: const EdgeInsets.fromLTRB(0, 0, 0, 16),
                                decoration: BoxDecoration(
                                  border: Border(
                                      bottom: BorderSide(
                                          width: 1,
                                          color: Theme.of(context)
                                              .backgroundColor)),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    SizedBox(
                                      child: TextButton(
                                        child: Text(
                                          "userRegister",
                                          style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w400,
                                              color:
                                                  Theme.of(context).focusColor),
                                        ).tr(),
                                        onPressed: () async {
                                          var phoneBack =
                                              await Get.to(registerWeb(
                                            loginPhone: UserName.value,
                                          ));
                                          if (phoneBack != null) {
                                            isPassPhone.value =
                                                validatePhone(phoneBack) ==
                                                    null;
                                            UserName.value = phoneBack;
                                            isUsingPassWord.value = false;
                                            setState(() {
                                              KeyID = DateTime.now().toString();
                                            });
                                          }
                                        },
                                      ),
                                    ),
                                    SizedBox(
                                      child: TextButton(
                                        child: Text(
                                          "login.phonelogin",
                                          style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w400,
                                              color:
                                                  Theme.of(context).focusColor),
                                        ).tr(),
                                        onPressed: () async {
                                          isUsingPassWord.value =
                                              !isUsingPassWord.value;
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(
                                width: 325.w,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                      backgroundColor: User.value.isNotEmpty &&
                                              Pass.value.isNotEmpty &&
                                              checkboxSelected.value
                                          ? Theme.of(context)
                                              .colorScheme
                                              .secondary
                                          : Theme.of(context).disabledColor,
                                      padding: const EdgeInsets.all(15),
                                      shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(8))),
                                  child: const Text("self.login").tr(),
                                  onPressed: () async {
                                    if (User.value.isNotEmpty &&
                                        Pass.value.isNotEmpty &&
                                        checkboxSelected.value) {
                                      toLogin();
                                    }
                                  },
                                ),
                              ),
                              Container(
                                  width: 325.w,
                                  // height: 45,
                                  margin:
                                      const EdgeInsets.fromLTRB(0, 15, 0, 0),
                                  child: Row(
                                    textDirection: TextDirection.ltr,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      RoundCheckBox(
                                        isChecked: checkboxSelected.value,
                                        onTap: (selected) {
                                          checkboxSelected.value = selected!;
                                        },
                                        size: 20,
                                        checkedWidget: const Icon(
                                          Icons.check,
                                          color: Colors.white,
                                          size: 16,
                                        ),
                                        checkedColor: Theme.of(context)
                                            .colorScheme
                                            .secondary,
                                        border: Border.all(
                                            // width: 1,
                                            color: Theme.of(context)
                                                .colorScheme
                                                .secondary),
                                      ),
                                      const Padding(padding: EdgeInsets.all(5)),
                                      Expanded(
                                          child: RichText(
                                        //必传文本
                                        text: TextSpan(
                                            text: tr("loginTip3"),
                                            style: const TextStyle(
                                                color: Colors.black,
                                                fontSize: 12),
                                            children: [
                                              TextSpan(
                                                text: tr("loginNeed1"),
                                                recognizer:
                                                    _registProtocolRecognizer
                                                      ..onTap = () async {
                                                        var text =
                                                            await userProtocolPage
                                                                .show2<String>(
                                                                    context, 0);
                                                      },
                                                style: TextStyle(
                                                    fontWeight: FontWeight.w500,
                                                    color: Theme.of(context)
                                                        .focusColor),
                                              ),
                                              TextSpan(
                                                text: ' ${tr("self.and")} ',
                                                style: const TextStyle(
                                                    color: Colors.black),
                                              ),
                                              TextSpan(
                                                text: tr("loginNeed2"),
                                                recognizer:
                                                    _privacyProtocolRecognizer
                                                      ..onTap = () async {
                                                        var text =
                                                            await userProtocolPage
                                                                .show2<String>(
                                                                    context, 1);
                                                      },
                                                style: TextStyle(
                                                    fontWeight: FontWeight.w500,
                                                    color: Theme.of(context)
                                                        .focusColor),
                                              )
                                            ]),
                                      ))
                                    ],
                                  )),
                            ],
                          ),
                        ),
                )))));
  }
}

Future<bool?> showConfirm(context, tip) async {
  return await showDialog<bool>(
    context: context,
    barrierDismissible: false, // user must tap button!
    builder: (BuildContext context) {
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
                            fontSize: 16.0,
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
                            fontSize: 16.0,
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

// ignore: camel_case_types
class userProtocolPage extends StatelessWidget {
  String userPrivateProtocol = tr('userPrivateProtocol');
  final focusNode = FocusNode();
  final controller = TextEditingController();
  int showType;
  static Future<T?> show2<T>(BuildContext context, int showType) {
    return Navigator.of(context).push(
      PageRouteBuilder(
        // 关键
        opaque: false,
        pageBuilder: (BuildContext context, Animation<double> animation,
            Animation<double> secondaryAnimation) {
          return userProtocolPage(showType: showType);
        },
      ),
    );
  }

  userProtocolPage({super.key, required this.showType});
  @override
  Widget build(BuildContext context) {
    // 加个小延迟
    Timer(const Duration(milliseconds: 50), (() {
      focusNode.requestFocus();
    }));
    return Scaffold(
        // 关键
        backgroundColor: Colors.black.withAlpha((255 * 0.4).toInt()),
        body: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            //撑起上部分
            Expanded(child: GestureDetector(
              onTap: () {
                Navigator.pop(context);
                // Get.back();
              },
            )),
            Container(
              padding: const EdgeInsets.all(25),
              width: 375.w,
              height: 350.h,
              decoration: BoxDecoration(
                color: Colors.white,
                //设置四周圆角 角度
                borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(15.0),
                    topRight: Radius.circular(15.0)),
                //设置四周边框
                border: Border.all(width: 1, color: Colors.transparent),
              ),
              child: Column(
                children: [
                  Text(showType == 0 ? 'loginNeed2' : 'loginNeed1',
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold))
                      .tr(),
                  SizedBox(
                    width: 325.w,
                    height: 350.h - 50 - 45 - 50 - 20 - 50,
                    child: Scrollbar(
                      child: SizedBox(
                        width: double.infinity,
                        child: SingleChildScrollView(
                            physics: const BouncingScrollPhysics(),
                            padding: const EdgeInsets.all(10),
                            child: HtmlWidget(showType == 0
                                ? loginNeed1HtmlWidget
                                : loginNeed2HtmlWidget)),
                      ),
                    ),
                  ),
                  Container(
                      width: 325.w,
                      height: 45,
                      margin: const EdgeInsets.fromLTRB(0, 15, 0, 15),
                      child: Row(
                        textDirection: TextDirection.ltr,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          RoundCheckBox(
                            isChecked: _loginWebState.checkboxSelected.value,
                            onTap: (selected) {
                              _loginWebState.checkboxSelected.value = selected!;
                            },
                            size: 20,
                            checkedWidget: const Icon(
                              Icons.check,
                              color: Colors.white,
                              size: 16,
                            ),
                            checkedColor:
                                Theme.of(context).colorScheme.secondary,
                            border: Border.all(
                                // width: 1,
                                color: Theme.of(context).colorScheme.secondary),
                          ),
                          const Padding(padding: EdgeInsets.all(5)),
                          Expanded(
                              child: RichText(
                            //必传文本
                            text: TextSpan(
                                text: tr("loginTip3"),
                                style: const TextStyle(color: Colors.grey),
                                //手势监听
                                // recognizer: ,
                                children: [
                                  TextSpan(
                                    text: tr("loginNeed2"),
                                    style: TextStyle(
                                        fontWeight: FontWeight.w500,
                                        color: Theme.of(context).focusColor),
                                  ),
                                  TextSpan(
                                    text: tr("self.and"),
                                    style: const TextStyle(color: Colors.grey),
                                  ),
                                  TextSpan(
                                    text: tr("loginNeed1"),
                                    style: TextStyle(
                                        fontWeight: FontWeight.w500,
                                        color: Theme.of(context).focusColor),
                                  )
                                ]),
                          )),
                        ],
                      )),
                  SizedBox(
                      width: 325.w,
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                            backgroundColor:
                                Theme.of(context).colorScheme.secondary,
                            padding: const EdgeInsets.all(15),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8))),
                        child: const Text("self.agree").tr(),
                        onPressed: () async {
                          _loginWebState.checkboxSelected.value = true;
                          Navigator.pop(context);
                        },
                      ))
                ],
              ),
            ),
          ],
        ));
  }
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
