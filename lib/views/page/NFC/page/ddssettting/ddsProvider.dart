import 'dart:async';

import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:shared_preferences/shared_preferences.dart';

String ddsbaseUrl = '';
String ddstoken = '';
late Dio ddsDio;

class ddsProvider {
  static ddsProvider get instance => _getInstance();
  static ddsProvider? _ddsProvider;
  static ddsProvider _getInstance() {
    return _ddsProvider ?? ddsProvider();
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

  ddsProvider() {
    ddsDio = Dio();
    ddsDio.options
      ..baseUrl = 'https://192.168.4.1'
      ..sendTimeout = Duration(seconds: 60)
      ..receiveTimeout = Duration(seconds: 60)
      ..validateStatus = (int? status) {
        return status != null && status > 0;
      }
      ..headers = getHeader();

    ddsDio.interceptors
        .add(InterceptorsWrapper(onRequest: (options, handler) async {
      /**添加token */
      // String back = await getToken();
      // if (back != '') {
      //   options.headers['authorization'] = 'bearer ' + back;
      // }
      return handler.next(options);
    }, onResponse: (response, handler) {
      SmartDialog.dismiss();
      handler.next(response);
    }, onError: (DioError e, handler) {
      print('onError: ${e.error.toString()}');
      SmartDialog.dismiss();
      if (e.error.toString().indexOf('timed out') != -1) {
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
                    Text(tr('timedOut'), style: TextStyle(color: Colors.white)),
                  ],
                ),
              );
            });
      }
      const timeout = const Duration(seconds: 2);
      Timer(timeout, () {
        //callback function
        SmartDialog.dismiss();
      });
      return handler.next(e);
    }));
  }

  Future get(String url,
      {Map<String, dynamic>? parameters, Options? options}) async {
    Response response;
    if (parameters != null && options != null) {
      response =
          await ddsDio.get(url, queryParameters: parameters, options: options);
    } else if (parameters != null && options == null) {
      response = await ddsDio.get(url, queryParameters: parameters);
    } else if (parameters == null && options != null) {
      response = await ddsDio.get(url, options: options);
    } else {
      response = await ddsDio.get(url);
    }
    return response;
  }

  Future delete(String url,
      {Map<String, dynamic>? parameters, Options? options}) async {
    Response response;
    if (parameters != null && options != null) {
      response = await ddsDio.delete(url,
          data: parameters, queryParameters: parameters, options: options);
    } else if (parameters != null && options == null) {
      response = await ddsDio.delete(url,
          data: parameters, queryParameters: parameters);
    } else if (parameters == null && options != null) {
      response = await ddsDio.delete(url, options: options);
    } else {
      response = await ddsDio.delete(url);
    }
    return response;
  }

  ///post
  Future post(String url,
      {required Map<String, dynamic>? parameters, Options? options}) async {
    Response response;
    if (parameters != null && options != null) {
      response = await ddsDio.post(url,
          data: parameters, queryParameters: parameters, options: options);
    } else if (parameters != null && options == null) {
      response =
          await ddsDio.post(url, data: parameters, queryParameters: parameters);
    } else if (parameters == null && options != null) {
      response = await ddsDio.post(url, options: options);
    } else {
      response = await ddsDio.post(url);
    }
    return response;
  }

  ///表单请求
  Future postFormData(String url,
      {required FormData parameters, Options? options}) async {
    Response response;
    if (parameters != null && options != null) {
      response = await ddsDio.post(url, data: parameters, options: options);
    } else if (parameters != null && options == null) {
      response = await ddsDio.post(url, data: parameters);
    } else if (parameters == null && options != null) {
      response = await ddsDio.post(url, options: options);
    } else {
      response = await ddsDio.post(url);
    }
    return response;
  }
}
