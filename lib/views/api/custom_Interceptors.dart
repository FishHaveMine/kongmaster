import 'dart:async';

import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart' hide FormData, Response;
import 'package:kong/views/api/Api.dart';
import 'package:kong/views/login.dart';
import 'package:shared_preferences/shared_preferences.dart';

late Dio dio;
late Dio dioform;
late Dio dioNormal;

class HttpUtil {
  static HttpUtil get instance => _getInstance();
  static HttpUtil? _httpUtil;
  static HttpUtil _getInstance() {
    return _httpUtil ?? HttpUtil();
  }

  getToken() async {
    final prefs = await SharedPreferences.getInstance();
    final String token = prefs.getString('token') ?? '';
    return token;
  }

  getHeader() {
    var headerBack = {
      'Accept': 'application/json, text/plain, */*',
      'Content-Type': 'application/json; charset=UTF-8',
    };
    return headerBack;
  }

  HttpUtil({addHeader,autodismiss=true}) {
    dio = Dio();
    dio.options
      ..baseUrl = Api.BASE_URL
      ..sendTimeout = const Duration(seconds: 60)
      ..receiveTimeout = const Duration(seconds: 60)
      ..validateStatus = (int? status) {
        return status != null && status > 0;
      }
      ..headers = getHeader();
    dio.interceptors
        .add(InterceptorsWrapper(onRequest: (options, handler) async {
      /**添加token */
      String back = await getToken();
      if (back != '') {
        options.headers['authorization'] = 'bearer $back';
      }
      if (addHeader != null) {
        options.headers = {...options.headers, ...addHeader};
      }
      return handler.next(options);
    }, onResponse: (response, handler) {
      if(autodismiss)SmartDialog.dismiss();
      if (response.toString().contains('Not Authenticated')) {
        Get.off(const loginWeb());
      } else {
        handler.next(response);
      }
    }, onError: (DioError e, handler) {
      try {
        SmartDialog.dismiss();
        if (e.error.toString().contains('timed out')) {
          SmartDialog.show(
              clickMaskDismiss: false,
              builder: (_) {
                return Container(
                  height: 80,
                  width: 180,
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(tr('timedOut'),
                          style: const TextStyle(color: Colors.white)),
                    ],
                  ),
                );
              },
              displayTime: const Duration(seconds: 2),
              animationType: SmartAnimationType.fade);
        }
        const timeout = Duration(seconds: 2);
        Timer(timeout, () {
          //callback function
          SmartDialog.dismiss();
        });
      } catch (e) {}
      return handler.next(e);
    }));


    dioform = Dio();
    dioform.options
      ..baseUrl = Api.BASE_URL
      ..sendTimeout = const Duration(seconds: 60)
      ..receiveTimeout = const Duration(seconds: 60)
      ..validateStatus = (int? status) {
        return status != null && status > 0;
      }
       ..headers = {
        'Content-Type': 'multipart/form-data',
        // 在此添加您需要的其他请求头
      };
    dioform.interceptors
        .add(InterceptorsWrapper(onRequest: (options, handler) async {
      /**添加token */
      String back = await getToken();
      if (back != '') {
        options.headers['authorization'] = 'bearer $back';
      }
      if (addHeader != null) {
        options.headers = {...options.headers, ...addHeader};
      }
      return handler.next(options);
    }, onResponse: (response, handler) {
      if(autodismiss)SmartDialog.dismiss();
      if (response.toString().contains('Not Authenticated')) {
        Get.off(const loginWeb());
      } else {
        handler.next(response);
      }
    }, onError: (DioError e, handler) {
      try {
        SmartDialog.dismiss();
        if (e.error.toString().contains('timed out')) {
          SmartDialog.show(
              clickMaskDismiss: false,
              builder: (_) {
                return Container(
                  height: 80,
                  width: 180,
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(tr('timedOut'),
                          style: const TextStyle(color: Colors.white)),
                    ],
                  ),
                );
              },
              displayTime: const Duration(seconds: 2),
              animationType: SmartAnimationType.fade);
        }
        const timeout = Duration(seconds: 2);
        Timer(timeout, () {
          //callback function
          SmartDialog.dismiss();
        });
      } catch (e) {}
      return handler.next(e);
    }));



    dioNormal = Dio();
    dioNormal.options
      ..baseUrl = Api.BASE_URL
      ..sendTimeout = const Duration(seconds: 60)
      ..receiveTimeout = const Duration(seconds: 60)
      ..validateStatus = (int? status) {
        return status != null && status > 0;
      }
      ..headers = {
        'Content-Type': 'application/xml',
        'Accept': 'application/xml',
        // 在此添加您需要的其他请求头
      };
    dioNormal.interceptors
        .add(InterceptorsWrapper(onRequest: (options, handler) async {
      /**添加token */
      String back = await getToken();
      if (back != '') {
        options.headers['authorization'] = 'bearer $back';
      }
      return handler.next(options);
    }, onResponse: (response, handler) {
      if (response.toString().contains('Not Authenticated')) {
        SmartDialog.dismiss();
        Get.off(const loginWeb());
      } else {
        handler.next(response);
      }
    }, onError: (DioError e, handler) {
      try {
        SmartDialog.dismiss();
        if (e.error.toString().contains('timed out')) {
          SmartDialog.show(
              clickMaskDismiss: false,
              builder: (_) {
                return Container(
                  height: 80,
                  width: 180,
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(tr('timedOut'),
                          style: const TextStyle(color: Colors.white)),
                    ],
                  ),
                );
              },
              displayTime: const Duration(seconds: 2),
              animationType: SmartAnimationType.fade);
        }
        const timeout = Duration(seconds: 2);
        Timer(timeout, () {
          //callback function
          SmartDialog.dismiss();
        });
      } catch (e) {}
      return handler.next(e);
    }));
  }

  Future get(String url,
      {Map<String, dynamic>? parameters, Options? options}) async {
    Response response;
    if (parameters != null && options != null) {
      response =
          await dio.get(url, queryParameters: parameters, data: parameters, options: options);
    } else if (parameters != null && options == null) {
      response = await dio.get(url, queryParameters: parameters, data: parameters);
    } else if (parameters == null && options != null) {
      response = await dio.get(url, options: options);
    } else {
      response = await dio.get(url);
    }
    return response;
  }

  Future delete(String url,
      {Map<String, dynamic>? parameters, Options? options}) async {
    Response response;
    if (parameters != null && options != null) {
      response = await dio.delete(url,
          data: parameters, queryParameters: parameters, options: options);
    } else if (parameters != null && options == null) {
      response =
          await dio.delete(url, data: parameters, queryParameters: parameters);
    } else if (parameters == null && options != null) {
      response = await dio.delete(url, options: options);
    } else {
      response = await dio.delete(url);
    }
    return response;
  }

  ///post
  Future post(String url,
      {required Map<String, dynamic>? parameters, Options? options}) async {
    Response response;
    if (parameters != null && options != null) {
      response = await dio.post(url,
          data: parameters, queryParameters: {}, options: options);
    } else if (parameters != null && options == null) {
      response =
          await dio.post(url, data: parameters, queryParameters: {});
    } else if (parameters == null && options != null) {
      response = await dio.post(url, options: options);
    } else {
      response = await dio.post(url);
    }
    return response;
  }

  ///表单请求
  Future postFormData(String url,
      {required FormData parameters, Options? options}) async {
    Response response;
    if (parameters != null && options != null) {
      response = await dioform.post(url, data: parameters, options: options);
    } else if (parameters != null && options == null) {
      response = await dioform.post(url, data: parameters);
    } else if (parameters == null && options != null) {
      response = await dioform.post(url, options: options);
    } else {
      response = await dioform.post(url);
    }
    return response;
  }

  Future download(String url, String savePath) async {
    Response response;
    response = await dioNormal.download(url, savePath);
    return response;
  }


   ///post
  Future put(String url,
      {required Map<String, dynamic>? parameters, Options? options}) async {
    Response response;
    if (parameters != null && options != null) {
      response = await dio.put(url,
          data: parameters, options: options);
    } else if (parameters != null && options == null) {
      print(parameters);
      response =
          await dio.put(url, data: parameters);
    } else if (parameters == null && options != null) {
      response = await dio.put(url, options: options);
    } else {
      response = await dio.put(url);
    }
    return response;
  }
}
