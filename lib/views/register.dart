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
import 'package:roundcheckbox/roundcheckbox.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'loginUnit.dart';

import 'package:encrypt/encrypt.dart' as encrypt;

/// 1.输入手机号
/// 2.检验手机号（通过 获取校验码 可用 、失败 获取校验码按钮失效）
// ignore: camel_case_types
class registerWeb extends StatefulWidget {
  String loginPhone;
  registerWeb({super.key, required this.loginPhone});
  @override
  State<registerWeb> createState() => _loginWebState();
}

// ignore: camel_case_types
class _loginWebState extends State<registerWeb> {
  // ignore: non_constant_identifier_names
  HttpUtil Http_Utildio = HttpUtil();
  final _formKeyisUsingPassWord = GlobalKey<FormState>();
  // ignore: non_constant_identifier_names
  String KeyID = "";
  // ignore: non_constant_identifier_names
  RxString Userphone = "".obs;
  RxString UserName = "".obs;
  RxString UserPassword = "".obs;
  RxString UserPasswordcheck = "".obs;

  // ignore: non_constant_identifier_names
  RxString verifyCode = "".obs;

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
    Userphone.value = widget.loginPhone;
    isPassPhone.value = validatePhone(Userphone.value) == null;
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
      final response = await Http_Utildio.post(Api.LOBINB, parameters: {
        "username": encryptAES(UserName.value),
        "password": encryptAES(UserPassword.value),
      });
      // SmartDialog.dismiss();
      SmartDialog.showLoading(msg: tr("login.tip"));
      if (response.data['success']) {
        /**
         * 缓存登录信息
         */
        await prefs.setString(
            'otaToken', 'bearer ${response.data['data']['access_token']}');
        await prefs.setString('userId', '${response.data['data']['userId']}');
        await prefs.setString(
            'token', '${response.data['data']['access_token']}');
        await prefs.setString('kongLogName', Userphone.value);
        // ignore: use_build_context_synchronously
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
        // Navigator.pop(context);
        Get.back(result: Userphone.value);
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
                  response.data['msg'] ?? tr("self.login") + tr("failure"),
                  style: const TextStyle(color: Colors.white),
                ),
              );
            },
            displayTime: const Duration(seconds: 5),
            animationType: SmartAnimationType.fade);
        verifyCode.value = '';
        countTime.value = 60;
        isPassVerity.value = false;
        if (_timer != null) {
          _timer.cancel();
        }
      }
    } catch (e) {
      SmartDialog.dismiss();
    }
  }

  Future<void> toRegister() async {
    SmartDialog.showLoading(msg: tr("registering"));
    // Obtain shared preferences.

    final prefs = await SharedPreferences.getInstance();
    try {
      final response = await Http_Utildio.post(Api.REGISTER, parameters: {
        "userName": encryptAES(Userphone.value),
        "password": encryptAES(UserPassword.value),
        "phone": encryptAES(Userphone.value),
        "verifyCode": encryptAES(verifyCode.value),
        "registerByPhone": 1
      });
      SmartDialog.dismiss();
      if (response.data['success']) {
        // toLogin();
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
                  tr("register.success"),
                  style: TextStyle(color: Colors.white),
                ),
              );
            },
            displayTime: const Duration(seconds: 5),
            animationType: SmartAnimationType.fade);
        Future.delayed(const Duration(seconds: 1), () {
          Get.back(result: Userphone.value);
        });
      } else {
        // ignore: use_build_context_synchronously
        FocusScope.of(context).unfocus();
        verifyCode.value = '';
        countTime.value = 60;
        isPassVerity.value = false;
        if (_timer != null) {
          _timer.cancel();
        }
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
                  response.data['msg'] ?? tr("self.register") + tr("failure"),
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
      verifyCode.value = '';
      countTime.value = 60;
      isPassVerity.value = false;
      if (_timer != null) {
        _timer.cancel();
      }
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
                tr("self.register") + tr("failure"),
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
      'phone': Userphone.value,
      'timestamp': now.millisecondsSinceEpoch.toString()
    };
    var content = const Utf8Encoder().convert(json.encode(send));
    var digest = md5.convert(content);
    try {
      verifyCode.value = '';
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
      print(response);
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
                  tr('verificationcodesend'),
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

    return WillPopScope(
        onWillPop: () async {
          bool isback = await divConfirmDialog(context,
              confirmDescription: tr('layoutregisterWarn'));
          if (isback) {
            //  Navigator.of(context).pushNamed('/ddsHome');
            //  Get.offAll(ddsHome());
            Get.back(result: Userphone.value);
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
                              padding: const EdgeInsets.fromLTRB(25, 5, 5, 5),
                              child: Text("appTitle",
                                      style: TextStyle(
                                          // 文字颜色
                                          fontFamily: 'APPLE MID',
                                          color: Theme.of(context)
                                              .colorScheme
                                              .secondary,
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
                          padding: const EdgeInsets.fromLTRB(0, 40, 0, 40),
                          child: Text("welcomeregister",
                                  style: TextStyle(
                                      // 文字颜色
                                      color: Colors.black,
                                      fontFamily: 'APPLE MID',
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
                                              // 文字颜色
                                              color: Theme.of(context)
                                                  .indicatorColor,
                                              fontFamily: 'APPLE MID',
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
                                        type: 2,
                                        value: Userphone.value,
                                        // decoration: InputDecoration(
                                        //     border: InputBorder.none,
                                        //     // labelText: tr('loginphone'),
                                        //     hintText:
                                        //         "${tr('self.input')}${tr('loginphone')}"),
                                        hintText:
                                            "${tr('self.input')}${tr('loginphone')}",
                                        selfvalidate: validatePhone,
                                        onSetChanged: (back) {
                                          isPassPhone.value =
                                              validatePhone(back) == null;
                                          Userphone.value = back!;
                                        },
                                        // onChanged: (back) {
                                        //   isPassPhone.value =
                                        //       validatePhone(back) == null;
                                        //   Userphone.value = back!;
                                        // },
                                        // validator: (v) {
                                        //   return validatePhone(v);
                                        // }
                                      ))),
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
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.start,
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
                                                  color: Theme.of(context)
                                                      .indicatorColor,
                                                  fontFamily: 'APPLE MID',
                                                  // none 不显示装饰线条，underline 字体下方，overline 字体上方，lineThrough穿过文字
                                                  decoration:
                                                      TextDecoration.none,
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
                                                  textBaseline: TextBaseline
                                                      .alphabetic))))),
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
                                              maxLength: 6,
                                              keyboardType:
                                                  TextInputType.number,
                                              enabled: isPassVerity.value,
                                              decoration: InputDecoration(
                                                border: InputBorder.none,
                                                counterText: '',
                                                // labelText: tr('logincode'),
                                                hintText:
                                                    "${tr('self.input')}${tr('logincode')}",
                                              ),
                                              onSaved: (back) {
                                                verifyCode.value = back!;
                                              },
                                              onChanged: (back) {
                                                verifyCode.value = back!;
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
                                width: 115.w - 1,
                                height: 65,
                                child: Center(
                                  child: TextButton(
                                    child: !isPassVerity.value
                                        ? Text(
                                            "verificationcode",
                                            style: TextStyle(
                                                fontSize: 14,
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
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.w400,
                                                    color: Theme.of(context)
                                                        .focusColor))
                                            : Text("verificationcode",
                                                    style: TextStyle(
                                                        fontSize: 14,
                                                        fontWeight:
                                                            FontWeight.w400,
                                                        color: isPassPhone.value
                                                            ? Theme.of(context)
                                                                .focusColor
                                                            : Color.fromRGBO(15,
                                                                17, 28, 0.5)))
                                                .tr(),
                                    onPressed: () async {
                                      isPassPhone.value =
                                          validatePhone(Userphone.value) ==
                                              null;
                                      if (!isPassVerity.value) {
                                        if (countTime.value <= 0 ||
                                            countTime.value == 60) {
                                          sendTheCode();
                                        }
                                      } else {
                                        if (isPassPhone.value) {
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
                                      }
                                    },
                                  ),
                                ),
                              ),
                            ],
                          ),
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
                                              // 文字颜色
                                              color: Theme.of(context)
                                                  .indicatorColor,
                                              fontFamily: 'APPLE MID',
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
                          margin: const EdgeInsets.fromLTRB(0, 0, 0, 40),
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
                                              // 文字颜色
                                              color: Theme.of(context)
                                                  .indicatorColor,
                                              fontFamily: 'APPLE MID',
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
                                              return tr('value.passwordcheck');
                                            }
                                            return null;
                                          }))),
                            ))
                          ]),
                        ),
                        SizedBox(
                          width: 325.w,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                                backgroundColor: Userphone.value.isNotEmpty &&
                                        UserPassword.value.isNotEmpty &&
                                        verifyCode.value.isNotEmpty &&
                                        checkboxSelected.value &&
                                        isPassVerity.value
                                    ? Theme.of(context).colorScheme.secondary
                                    : Theme.of(context).disabledColor,
                                padding: const EdgeInsets.all(15),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8))),
                            child: const Text("self.register").tr(),
                            onPressed: () async {
                              if (Userphone.value.isNotEmpty &&
                                  UserPassword.value.isNotEmpty &&
                                  isPassVerity.value &&
                                  verifyCode.value.isNotEmpty &&
                                  UserPasswordcheck.value.isNotEmpty &&
                                  checkboxSelected.value) {
                                if (UserPasswordcheck.value ==
                                    UserPassword.value) {
                                  if (_formKeyisUsingPassWord.currentState!
                                      .validate()) {
                                    _formKeyisUsingPassWord.currentState
                                        ?.save();
                                    toRegister();
                                  }
                                } else {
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
                                          child: const Text(
                                            "value.passworddoublecheck",
                                            style:
                                                TextStyle(color: Colors.white),
                                          ).tr(),
                                        );
                                      },
                                      displayTime: const Duration(seconds: 5),
                                      animationType: SmartAnimationType.fade);
                                }
                              } else {
                                if (!checkboxSelected.value) {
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
                                            tr("loginTip2"),
                                            style: const TextStyle(
                                                color: Colors.white),
                                          ),
                                        );
                                      },
                                      displayTime: const Duration(seconds: 5),
                                      animationType: SmartAnimationType.fade);
                                }
                              }
                            },
                          ),
                        ),
                        Container(
                            width: 325.w,
                            // height: 45,
                            margin: const EdgeInsets.fromLTRB(0, 15, 0, 0),
                            child: Row(
                              textDirection: TextDirection.ltr,
                              crossAxisAlignment: CrossAxisAlignment.center,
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
                                  checkedColor:
                                      Theme.of(context).colorScheme.secondary,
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
                                          color: Colors.black, fontSize: 12),
                                      children: [
                                        TextSpan(
                                          text: tr("loginNeed2"),
                                          recognizer: _registProtocolRecognizer
                                            ..onTap = () async {
                                              var text = await userProtocolPage
                                                  .show2<String>(context, 0);
                                            },
                                          style: TextStyle(
                                              fontWeight: FontWeight.w500,
                                              color:
                                                  Theme.of(context).focusColor),
                                        ),
                                        TextSpan(
                                          text: ' ${tr("self.and")} ',
                                          style: const TextStyle(
                                              color: Colors.black),
                                        ),
                                        TextSpan(
                                          text: tr("loginNeed1"),
                                          recognizer: _privacyProtocolRecognizer
                                            ..onTap = () async {
                                              var text = await userProtocolPage
                                                  .show2<String>(context, 1);
                                            },
                                          style: TextStyle(
                                              fontWeight: FontWeight.w500,
                                              color:
                                                  Theme.of(context).focusColor),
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

Future<bool?> showConfirm(context, tip) async {
  // 获取当前的语言
  Locale currentLocale = context.locale;

  // 获取语言代码和国家代码
  String languageCode = currentLocale.languageCode;
  String countryCode = currentLocale.countryCode ?? '';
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
                  decoration: BoxDecoration(
                    color: Theme.of(context).shadowColor,
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                  width: 232,
                  height: 200,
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
