import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:kong_matser/views/page/deviceConfig.dart';
import 'package:provider/provider.dart';
import '../../GetxController/index.dart';
import '../../globalData.dart';
import '../public/BottomSheetWidget.dart';
import './widgets.dart';

/**
 * 注意说明：
 *  1.蓝牙服务 Notify 服务互斥，需要两个蓝牙服务 46/47 需要关闭另外一个的监听才能接收自己的事件
 *  2.收起键盘事件： 
 *    FocusScopeNode currentFocus = FocusScope.of(context);
      FocusManager.instance.primaryFocus?.unfocus();
 *
 */

class DeviceScreen extends StatefulWidget {
  const DeviceScreen({super.key, required this.device});
  final BluetoothDevice device;
  @override
  State<DeviceScreen> createState() => _DeviceScreenState();
}

class _DeviceScreenState extends State<DeviceScreen> {
  /**
   * 基本对象说明
   * [_device] : BluetoothDevice对象
   * [isLoginDevice] : 是否已登录设备
   * [isCanRead] : 4D46服务已读取（读写配置）
   * [isCanWrite] : 4D47服务已读取（下发指令）
   */
  late final BluetoothDevice _device;
  final _deviceConfig = Get.put(deviceConfigController());
  late RxBool isLoginDevice = false.obs;
  late bool isCanRead = false;
  late bool isCanWrite = false;

  final _formKey = GlobalKey<FormState>();
  RxString loginName = "".obs;
  RxString loginPassWord = "".obs;

  late StreamSubscription<bool> subscription;
  //创建StreamController
  var streamController;
  // 获取StreamSink用于发射事件
  StreamSink<bool> get streamSink => streamController.sink;
  // 获取Stream用于监听
  Stream<bool> get streamData => streamController.stream;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _device = widget.device;
    isLoginDevice.value = false;
    // streamSink.add(false);
    isCanRead = false;
    isCanWrite = false;

    loadTheDeviceServe(_device, context);
    print('DeviceScreen initState');
  }

  @override
  void didChangeDependencies() {
    // TODO: implement didChangeDependencies
    super.didChangeDependencies();
    print('DeviceScreen didChangeDependencies');
  }

  @override
  void reassemble() {
    // TODO: implement reassemble
    super.reassemble();
    print('DeviceScreen reassemble');
  }

  @override
  void dispose() {
    super.dispose();
    print('DeviceScreen dispose');
  }

  @override
  Widget build(BuildContext context) {
    print('DeviceScreen build');
    return Scaffold(
        appBar: AppBar(
          title: Text(_device.name),
          actions: <Widget>[
            StreamBuilder<BluetoothDeviceState>(
              stream: _device.state,
              initialData: BluetoothDeviceState.connecting,
              builder: (c, snapshot) {
                VoidCallback? onPressed;
                String text = '';
                if (isLoginDevice.value) {
                  switch (snapshot.data) {
                    case BluetoothDeviceState.connected:
                      onPressed = () => _device.disconnect();
                      text = 'DISCONNECT';
                      break;
                    case BluetoothDeviceState.disconnected:
                      onPressed = () => _device.connect();
                      text = 'CONNECT';
                      break;
                    default:
                      onPressed = null;
                      text =
                          snapshot.data.toString().substring(21).toUpperCase();
                      break;
                  }
                }
                return TextButton(
                    onPressed: onPressed,
                    child: Text(
                      text,
                      style: Theme.of(context)
                          .primaryTextTheme
                          .button
                          ?.copyWith(color: Colors.white),
                    ));
              },
            )
          ],
        ),
        body: Obx(() => GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: () {
                print('触摸收起键盘');
                // 触摸收起键盘
                FocusScopeNode currentFocus = FocusScope.of(context);
                FocusManager.instance.primaryFocus?.unfocus();
              },
              child: isLoginDevice.value
                  ? Column(
                      children: <Widget>[deviceIfo(context)],
                    )
                  : loginToDevice(context),
            )));
  }

  Widget loginToDevice(context) {
    final FromBase = <Widget>[
      TextFormField(
          initialValue: loginName.value,
          decoration: InputDecoration(
              labelText: '账号',
              hintText: "请输入账号",
              prefixIcon: Icon(Icons.person)),
          onSaved: (value) {
            loginName.value = value!;
          },
          validator: const Validation(required: true, cannotContainSpace: true)
              ._validate),
      TextFormField(
          initialValue: loginPassWord.value,
          decoration: InputDecoration(
              labelText: '密码',
              hintText: "请输入密码",
              prefixIcon: Icon(Icons.person)),
          onSaved: (value) {
            loginPassWord.value = value!;
          },
          validator: const Validation(required: true, cannotContainSpace: true)
              ._validate)
    ];
    return SingleChildScrollView(
        child: Container(
      padding: const EdgeInsets.all(25.0),
      child: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            ...FromBase,
            Container(
              padding: const EdgeInsets.only(top: 32.0),
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  FocusScopeNode currentFocus = FocusScope.of(context);
                  FocusManager.instance.primaryFocus?.unfocus();
                  if (_formKey.currentState!.validate()) {
                    // print("验证通过！");
                    _formKey.currentState?.save();
                    print(loginName.value.toString());
                    print(loginPassWord.value.toString());
                    startSendCode('startLoginDDC');
                  }
                },
                child: const Text('登录'),
              ),
            ),
            Container(
              padding: const EdgeInsets.only(top: 32.0),
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  getAllConfig();
                },
                child: const Text('测试'),
              ),
            )
          ],
        ),
      ),
    ));
  }

  Widget deviceIfo(context) {
    return Column(
      children: <Widget>[
        StreamBuilder<BluetoothDeviceState>(
          stream: _device.state,
          initialData: BluetoothDeviceState.connecting,
          builder: (c, snapshot) => ListTile(
            leading: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                snapshot.data == BluetoothDeviceState.connected
                    ? const Icon(Icons.bluetooth_connected)
                    : const Icon(Icons.bluetooth_disabled),
                snapshot.data == BluetoothDeviceState.connected
                    ? StreamBuilder<int>(
                        stream: rssiStream(),
                        builder: (context, snapshot) {
                          return Text(
                              snapshot.hasData ? '${snapshot.data}dBm' : '',
                              style: Theme.of(context).textTheme.caption);
                        })
                    : Text('', style: Theme.of(context).textTheme.caption),
              ],
            ),
            title: Text('Device is ${snapshot.data.toString().split('.')[1]}.'),
            subtitle: Text('${_device.id}'),
            trailing: StreamBuilder<bool>(
              stream: _device.isDiscoveringServices,
              initialData: false,
              builder: (c, snapshot) => IndexedStack(
                index: snapshot.data! ? 1 : 0,
                children: <Widget>[
                  IconButton(
                    icon: const Icon(Icons.refresh),
                    onPressed: () => loadTheDeviceServe(_device, context),
                  ),
                  const IconButton(
                    icon: SizedBox(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation(Colors.grey),
                      ),
                      width: 18.0,
                      height: 18.0,
                    ),
                    onPressed: null,
                  )
                ],
              ),
            ),
          ),
        )
      ],
    );
  }

  Stream<int> rssiStream() async* {
    var isConnected = true;
    final subscription = _device.state.listen((state) {
      isConnected = state == BluetoothDeviceState.connected;
    });
    while (isConnected) {
      yield await _device.readRssi();
      await Future.delayed(const Duration(seconds: 1));
    }
    subscription.cancel();
    // Device disconnected, stopping RSSI stream
  }

  /**
   * 蓝牙对象说明
   * [request_Characteristic] : 读取配置的Characteristic对象
   * [send_Characteristic] : 下发配置的Characteristic对象
   * [_notifySubscriptionR/W] : 监听蓝牙notify对象
   * [targetKey] : 
   * [configBase] : 配置信息
   * [currentIndex] : 配置JSON分包当前分包下标
   * [errorTime] : 错误次数
   * [handelButton] : 下悬浮操作栏列表
   * [handelContext] : 下悬浮操作栏对象
   * [handelObject] : 下悬浮操作对象
   * 
   * [codeSize] : 下发指标数组长度
   */

  var request_Characteristic;
  var send_Characteristic;
  var _notifySubscriptionR;
  var _notifySubscriptionW;
  var targetKey = "";
  List<int> configBase = [];
  var configMax;
  var configJson;
  int currentIndex = 0;
  int errorTime = 0;
  int codeSize = 0;

  List<String> handelButton = [];
  BuildContext? handelContext;
  BluetoothDevice? handelObject;

  Future<void> loadTheDeviceServe(item, content) async {
    handelObject = item;
    handelContext = content;
    List<BluetoothService> result = await item.discoverServices();
    SmartDialog.showLoading(msg: "加载设备服务...");
    if (!result.isEmpty) {
      var now = DateTime.now();
      print(
          '---------------------- loadTheDeviceServe ---------------------- $now');
      result.forEach((service) async {
        var characteristics = service.characteristics;
        for (BluetoothCharacteristic c in characteristics) {
          if (c.uuid.toString().toUpperCase().substring(4, 8).toUpperCase() ==
              '4D46') {
            //read
            request_Characteristic = c;
            /**
           * [_notifySubscriptionR] : 为空 初始化话进入； 不为空，cancel旧有监听，重新创建
           * 1.notify监听返回值 >= 250 表示接口请求错误；
           * 2.getAllConfig获取设备配置分包长度
           * 3.getConfigList处理配置分包
           */
            if (_notifySubscriptionR != null) {
              _notifySubscriptionR.cancel();
            }
            _notifySubscriptionR =
                request_Characteristic.value.listen((value) async {
              print('4D46 Back');
              print(value);
              if (value.isNotEmpty) {
                currentIndex = value[0];
                if (currentIndex > 250) {
                  SmartDialog.dismiss();
                  SmartDialog.showToast("蓝牙传输错误");
                  return false;
                }
                if (targetKey == "getAllConfig") {
                  getConfigList(value);
                } else if (targetKey == "getConfigList") {
                  handleConfig(value);
                }
              }
            });
            isCanRead = true;
          }
          if (c.uuid.toString().toUpperCase().substring(4, 8).toUpperCase() ==
              '4D47') {
            //write
            send_Characteristic = c;
            /**
           * [_notifySubscriptionW] : 为空 初始化话进入； 不为空，cancel旧有监听，重新创建
           * 1.notify监听返回值 >= 250 表示接口请求错误；
           * 2.getAllConfig获取设备配置分包长度
           * 3.getConfigList处理配置分包
           */
            if (_notifySubscriptionW != null) {
              _notifySubscriptionW.cancel();
            }
            _notifySubscriptionW =
                send_Characteristic.value.listen((value) async {
              if (value.isNotEmpty) {
                currentIndex = value[0];
                if (currentIndex > 250) {
                  SmartDialog.dismiss();
                  SmartDialog.showToast("蓝牙传输错误");
                  return false;
                } else {
                  handerl47Back(value);
                }
              }
            });
            isCanWrite = true;
          }
          if (c.uuid.toString().toUpperCase().substring(4, 8).toUpperCase() ==
              '4D48') {}
        }
      });
      if (isCanRead) {
        handelButton.add('刷新配置');
        handelButton.add('修改配置');
      }
      if (isCanWrite) {
        handelButton.add('zigbee配网');
        handelButton.add('设备配置');
      }

      // getAllConfig();
      Future.delayed(Duration(seconds: 2), () => {SmartDialog.dismiss()});
      print('----------- loadTheDeviceServe end -----------');
    } else {
      Navigator.of(context).pop({'success': false, 'msg': '设备服务为空'});
    }
  }

  /**
   * 46蓝牙服务操作方法
   * [initConfigSetting] : 初始化悟空配置数据
   * [getAllConfig] : 下发获取配置方法 , 下发255到 4D46 读写服务
   * [handleConfig] : 处理4D46读取分包数据
   * [sendTheCode] : 下发配置分包下标
   * [sendCode] : 下发指令
   * 
   * 公共方法
   * [_showPresent] : 显示加载百分比 _loadingPresentState.setting.changePresent(present) 更新对应百分比数据
   */

  initConfigSetting() {
    handelButton = [];
    targetKey = "";
    configMax = null; //配置JSON分包长度
    configJson = null;
    errorTime = 0;
    currentIndex = 0;
  }

  void showBottom(context, item) async {
    showDialog(
        barrierDismissible: true, //是否点击空白区域关闭对话框,默认为true，可以关闭
        context: context,
        builder: (BuildContext context) {
          var list = <String>[...handelButton];
          list.add('断开连接');
          return BottomSheetWidget(
            list: list,
            onItemClickListener: (index) async {
              Navigator.pop(context);
              if (list[index] == 'zigbee配网') {
                Provider.of<GlobalData>(context, listen: false).increment();
              } else if (list[index] == 'zigbee配网') {
                Provider.of<GlobalData>(context, listen: false).increment();
              } else if (list[index] == '断开连接') {
                item.disconnect();
                // Get.find<homeController>().changeTab("");
                SmartDialog.showToast('连接已断开');
              } else {
                Get.put(deviceConfigController()).saveTheConfig(configJson);
                Get.to(RegisterFormGetx(device: item));
              }
            },
          );
        });
  }

  Future<void> getAllConfig() async {
    initConfigSetting();
    try {
      SmartDialog.showLoading(msg: "下发加载配置指令...");
      // SmartDialog.dismiss();
      targetKey = "getAllConfig";

      await send_Characteristic.setNotifyValue(false);
      await request_Characteristic.setNotifyValue(true);

      await request_Characteristic.write([255]);
    } catch (e) {
      print(e);
      SmartDialog.dismiss();
      SmartDialog.showToast("加载配置失败");
    }
  }

  getConfigList(max) {
    print('----------- getConfigList -----------');
    try {
      if (max.isNotEmpty) {
        SmartDialog.showLoading(msg: "开始加载...");
        errorTime = 0;
        configMax = max[0];
        targetKey = "getConfigList";
        var back = request_Characteristic.write([0]);
        _showPresent();
      }
    } catch (e) {
      print('----------- getConfigList error -----------');
      print(e);
      SmartDialog.dismiss();
    }
    print('----------- getConfigList end -----------');
  }

  void _showPresent({String tip = '已加载'}) {
    SmartDialog.dismiss();
    SmartDialog.show(builder: (_) {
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
            Text(tip, style: TextStyle(color: Colors.white)),
            loadingPresent(),
          ],
        ),
      );
    });
  }

  handleConfig(item) async {
    // print('----------- handleConfig start -----------');
    try {
      if (item.isNotEmpty) {
        currentIndex = item[0];
        Uint8List back = item.sublist(1);
        configBase = [...configBase, ...back];
        int present = ((currentIndex / configMax) * 100).round();
        loadingPresent.changePresent(present);
        if (currentIndex == configMax - 1) {
          SmartDialog.dismiss();
          SmartDialog.showToast("加载完成");
          var inflated = zlib.decode(configBase);
          var data = utf8.decode(inflated);
          configJson = json.decode(data);
          print(configJson);
          print(configJson.runtimeType);
          showBottom(handelContext, handelObject);
        } else {
          int nextIndex = currentIndex + 1;
          sendTheCode(nextIndex);
        }
      }
    } catch (e) {
      print('----------- handleConfig error -----------');
      print(e);
      SmartDialog.dismiss();
    }
  }

  sendTheCode(int msg) async {
    print('sendTheCode:' + msg.toString());
    try {
      sleep(Duration(milliseconds: 200));
      var wirteResult = await request_Characteristic.write([msg]);
    } catch (e) {
      print('----------- sendTheCode error -----------');
      print(e);
      errorTime = errorTime + 1;
      print('errorTime:' + errorTime.toString());
      if (errorTime < 4) {
        sendTheCode(msg);
      } else {
        errorTime = 0;
        SmartDialog.dismiss();
        SmartDialog.showToast("加载失败");
      }
    }
  }

  /**
   * 47蓝牙服务操作方法
   * [initCodeInfo] : 初始化下发配置对象
   * [handerl47Back] : 集中处理返回
   * [startSendCode] : 开启指令下发 , 下发255到 4D47 读写服务
   * 
   * 公共方法
   * [_showPresent] : 显示加载百分比 _loadingPresentState.setting.changePresent(present) 更新对应百分比数据
   */

  initCodeInfo() {
    errorTime = 0;
    codeSize = 0;
  }

  handerl47Back(backData) {
    print(targetKey + ":" + backData[0].toString());
    try {
      if (backData.isNotEmpty) {
        if (targetKey == 'startLoginDDC' && backData[0] < 249) {
          SmartDialog.showLoading(msg: "开始登录...");
          sendCode(
              json.encode({
                'username': loginName.value,
                'password': loginPassWord.value
              }),
              'loginDDc');
        }
        if (targetKey == 'loginDDc' && backData[0] < 249) {
          if (codeSize != 0 && codeSize == backData[0] + 1) {
            endSendCode('endLoginDDC');
          }
        }
        if (targetKey == 'endLoginDDC' && backData[0] < 249) {
          SmartDialog.dismiss();
          SmartDialog.showToast('登录成功');
        } else {
          SmartDialog.dismiss();
          SmartDialog.showToast('登录失败');
        }
      }
    } catch (e) {
      print('----------- getConfigList error -----------');
      print(e);
      SmartDialog.dismiss();
    }
  }

  startSendCode(String _Key) async {
    initCodeInfo();
    try {
      targetKey = _Key;
      await send_Characteristic.setNotifyValue(true);
      await request_Characteristic.setNotifyValue(false);
      await send_Characteristic.write([255]);
    } catch (e) {
      print('-------- startSendCode error --------');
      print(e);
    }
  }

  sendCode(String code, String _Key) async {
    try {
      targetKey = _Key;
      List<int> list = code.codeUnits;
      print('----------- 下发指令 -----------');
      print(code);
      int dataNum = (list.length / 19).round();
      print('----------- 下发指令分包数 -----------');
      print(dataNum);
      codeSize = dataNum;
      for (int i = 0; i < dataNum; i++) {
        int start = i * 19;
        int end = (i + 1) * 19;
        List<int> arrInt = list.getRange(start, end).toList();
        arrInt.insert(0, i);
        if (arrInt.length < 20) {
          var listAdd = 20 - arrInt.length;
          for (int i = 0; i < listAdd; i++) {
            arrInt.add(0);
          }
        }
        print(arrInt);
        print(arrInt.length);
        Uint8List bytes = Uint8List.fromList(arrInt);
        print(bytes);
        sleep(Duration(milliseconds: 200));
        var wirteResult = await send_Characteristic.write(bytes);
      }
    } catch (e) {}
  }

  endSendCode(String _Key) async {
    targetKey = _Key;
    await send_Characteristic.write([254]);
  }
}

class loadingPresent extends StatelessWidget {
  loadingPresent({super.key});
  static var _present = 0.obs;

  @override
  Widget build(BuildContext context) {
    return Obx(() => Container(
          child: Text(
            '' + _present.toString() + '%',
            style: TextStyle(color: Colors.white),
          ),
        ));
  }

  static void changePresent(int present) {
    _present.value = present;
  }
}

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
