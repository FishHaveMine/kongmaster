import 'dart:async';
import 'dart:convert';
import 'dart:io';
// import 'dart:math';
import 'dart:typed_data';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:kong/GetxController/index.dart';
import 'package:kong/views/page/Bluetooth/wukong/deviceConfig.dart';
import 'package:kong/views/public/bottomSheetWidget.dart';
import 'package:share_extend/share_extend.dart';

/**
 * 注意说明：
 *  1.蓝牙服务 Notify 服务互斥，需要两个蓝牙服务 46/47 需要关闭另外一个的监听才能接收自己的事件
 *  2.收起键盘事件： 
 *    FocusScopeNode currentFocus = FocusScope.of(context);
      FocusManager.instance.primaryFocus?.unfocus();
    3.下发指令JSON要使用双引号：
      jsonEncode({
        "username": loginName.value,
        "password": loginPassWord.value
      })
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
  late RxBool isLoginDevice = true.obs;
  late RxBool isLoadDeviceServe = false.obs;
  late bool isCanRead = false;
  late bool isCanWrite = false;

  final _formKey = GlobalKey<FormState>();
  RxString loginName = "admin".obs;
  RxString loginPassWord = "123AB@ab".obs;

  late StreamSubscription<bool> subscription;
  //创建StreamController
  var streamController;
  // 获取StreamSink用于发射事件
  StreamSink<bool> get streamSink => streamController.sink;
  // 获取Stream用于监听
  Stream<bool> get streamData => streamController.stream;

  var _deviceStateSubscription;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _device = widget.device;
    // isLoginDevice.value = false;
    // streamSink.add(false);
    isCanRead = false;
    isCanWrite = false;

    _deviceStateSubscription =
        widget.device.connectionState.listen((event) async {
      if (event == BluetoothConnectionState.connected) {
        loadTheDeviceServe(widget.device, context);
      } else {
        // widget.device.connect();
      }
    });
  }

  @override
  void didChangeDependencies() {
    // TODO: implement didChangeDependencies
    super.didChangeDependencies();
  }

  @override
  void reassemble() {
    // TODO: implement reassemble
    super.reassemble();
  }

  @override
  void dispose() {
    super.dispose();
    try {
      _deviceStateSubscription?.cancel();
      _deviceStateSubscription = null;
    } catch (e) {}
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() => Scaffold(
          key: ValueKey('isLoginDevice' + isLoginDevice.value.toString()),
          appBar: AppBar(
            flexibleSpace: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color.fromRGBO(29, 94, 141, 1),
                    Color.fromRGBO(31, 100, 144, 1),
                  ],
                ),
              ),
            ),
            title: Text(_device.name).tr(),
            actions: <Widget>[
              StreamBuilder<BluetoothConnectionState>(
                stream: _device.state,
                builder: (c, snapshot) {
                  VoidCallback? onPressed;
                  String text = '';
                  if (isLoginDevice.value) {
                    switch (snapshot.data) {
                      case BluetoothConnectionState.connected:
                        onPressed = () => _device.disconnect();
                        text = 'DISCONNECT';
                        break;
                      case BluetoothConnectionState.disconnected:
                        onPressed = () => _device.connect();
                        text = 'CONNECT';
                        break;
                      default:
                        onPressed = null;
                        text = snapshot.data
                            .toString()
                            .substring(21)
                            .toUpperCase();
                        break;
                    }
                  }
                  return TextButton(
                      onPressed: onPressed,
                      child: Text(
                        tr(text),
                        style: Theme.of(context)
                            .primaryTextTheme
                            .button
                            ?.copyWith(color: Colors.white),
                      ));
                },
              )
            ],
          ),
          body: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: () {
              // 触摸收起键盘
              FocusScopeNode currentFocus = FocusScope.of(context);
              FocusManager.instance.primaryFocus?.unfocus();
            },
            // child:
            //     isLoginDevice.value ? deviceIfo(context) : deviceIfo(context),
            child: isLoginDevice.value
                ? deviceIfo(context)
                : loginToDevice(context),
          ),
          bottomNavigationBar: null,
          bottomSheet: isLoginDevice.value ? _bottomSheet() : null,
        ));
  }

  Widget _sheetMenuItem(
      {String text = '',
      IconData itemIcon = Icons.filter_tilt_shift,
      required VoidCallback onTap}) {
    return TextIconButton(
      onPressed: onTap,
      textSpanText: text,
      icon: itemIcon,
      iconColor: Colors.black54,
    );
  }

  Widget _sheetMenu() {
    return GridView.count(
      scrollDirection: Axis.vertical,
      crossAxisCount: 3,
      children: [
        _sheetMenuItem(
            text: '开启ZigBee配网',
            itemIcon: Icons.leak_add,
            onTap: () {
              startSendCode(
                  'startCodeSending', jsonEncode({"zigbeeOpenNet": true}));
            }),
        _sheetMenuItem(
            text: 'ZigBee设备配置',
            itemIcon: Icons.format_list_numbered,
            onTap: () {}),
        _sheetMenuItem(
            text: '刷新配置', itemIcon: Icons.rotate_right, onTap: getAllConfig),
        _sheetMenuItem(
            text: '修改配置',
            itemIcon: Icons.create,
            onTap: () async {
              if (configJson == null) {
                getAllConfig();
              } else {
                var dataBack = await Get.to(const RegisterFormGetx());
                if (dataBack != null) {
                  Get.put(deviceConfigController()).clearTheConfig();
                  var refrsehObject = new GZipCodec(level: 9);
                  List<int> refrsehObjectlist =
                      refrsehObject.encode(utf8.encode(dataBack));
                  var refrsehinflated = zlib.decode(refrsehObjectlist);
                  var refrsehdata = utf8.decode(refrsehinflated);
                  configJson = json.decode(refrsehdata);
                  Get.put(deviceConfigController()).saveTheConfig(configJson);
                  startSendCode('startConfigSending', dataBack);
                }
              }
            }),
        StreamBuilder<BluetoothConnectionState>(
          stream: _device.state,
          builder: (c, snapshot) {
            VoidCallback onPressed = () {};
            String text = '';
            switch (snapshot.data) {
              case BluetoothConnectionState.connected:
                onPressed = () => _device.disconnect();
                text = '断开连接';
                break;
              case BluetoothConnectionState.disconnected:
                onPressed = () => _device.connect().then(
                    (value) => loadTheDeviceServe(_device, handelContext));
                text = '连接设备';
                break;
            }
            return _sheetMenuItem(
                itemIcon: Icons.leak_remove, onTap: onPressed, text: text);
          },
        ),
        _sheetMenuItem(
            text: '返回',
            itemIcon: Icons.keyboard_return,
            onTap: () {
              Get.back();
            })
      ],
    );
  }

  BottomSheet _bottomSheet() {
    return BottomSheet(
      onClosing: () {},
      builder: (BuildContext context) {
        return Container(
          height: 270,
          // padding: EdgeInsets.all(16),
          decoration: const BoxDecoration(
            color: Colors.white,
            // border: Border(
            //     top: BorderSide(
            //         // 设置单侧边框的样式
            //         color: Theme.of(context).dividerColor,
            //         width: 0,
            //         style: BorderStyle.solid))
          ),
          child: _sheetMenu(),
          alignment: Alignment.center,
        );
      },
    );
  }

  Widget loginToDevice(context) {
    final FromBase = <Widget>[
      TextFormField(
          initialValue: loginName.value,
          decoration: const InputDecoration(
              labelText: '账号',
              hintText: "请输入账号",
              prefixIcon: Icon(Icons.verified_user)),
          onSaved: (value) {
            loginName.value = value!;
          },
          validator: const Validation(required: true, cannotContainSpace: true)
              ._validate),
      TextFormField(
          initialValue: loginPassWord.value,
          decoration: const InputDecoration(
              labelText: '密码',
              hintText: "请输入密码",
              prefixIcon: Icon(Icons.password)),
          onSaved: (value) {
            loginPassWord.value = value!;
          },
          validator: const Validation(required: true, cannotContainSpace: true)
              ._validate)
    ];
    return Center(
        child: Container(
      padding: const EdgeInsets.all(25.0),
      child: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Center(
            child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            ...FromBase,
            Container(
              padding: const EdgeInsets.only(top: 32.0),
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  if (isLoadDeviceServe.value) {
                    FocusScopeNode currentFocus = FocusScope.of(context);
                    FocusManager.instance.primaryFocus?.unfocus();
                    if (_formKey.currentState!.validate()) {
                      // print("验证通过！");
                      _formKey.currentState?.save();
                      startSendCode(
                          'startLoginDDC',
                          jsonEncode({
                            "username": loginName.value,
                            "password": loginPassWord.value
                          }));
                    }
                  }
                },
                child: const Text('登录'),
              ),
            )
          ],
        )),
      ),
    ));
  }

  Widget deviceIfo(context) {
    return Flex(
      direction: Axis.vertical,
      children: <Widget>[
        Expanded(
            child: StreamBuilder<BluetoothConnectionState>(
          stream: _device.state,
          builder: (c, snapshot) => ListTile(
            leading: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                snapshot.data == BluetoothConnectionState.connected
                    ? const Icon(Icons.bluetooth_connected)
                    : const Icon(Icons.bluetooth_disabled),
                snapshot.data == BluetoothConnectionState.connected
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
        )),
        // Flexible(
        //     child: Container(
        //   height: 300,
        //   color: Colors.green,
        // ))
      ],
    );
  }

  Stream<int> rssiStream() async* {
    var isConnected = true;
    final subscription = _device.state.listen((state) {
      isConnected = state == BluetoothConnectionState.connected;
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
  int configMax = 0;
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
    // List<BluetoothService> result = await item.discoverServices();
    List<BluetoothService> result = await item.discoverServices();
    SmartDialog.showLoading(msg: "加载设备服务...");
    if (result.isNotEmpty) {
      var now = DateTime.now();
      print(
          '---------------------- loadTheDeviceServe ---------------------- $now');
      result.forEach((service) async {
        var characteristics = service.characteristics;
        for (BluetoothCharacteristic c in characteristics) {
          if (c.uuid.toString().toUpperCase().contains('4D46')) {
            //read

            request_Characteristic = null;
            request_Characteristic = c;
            /**
           * [_notifySubscriptionR] : 为空 初始化话进入； 不为空，cancel旧有监听，重新创建
           * 1.notify监听返回值 >= 250 表示接口请求错误；
           * 2.getAllConfig获取设备配置分包长度
           * 3.getConfigList处理配置分包
           */
            try {
              _notifySubscriptionR.cancel();
              _notifySubscriptionR = null;
            } catch (e) {
              _notifySubscriptionR = null;
            }
            _notifySubscriptionR =
                request_Characteristic.onValueReceived.listen((value) async {
              if (value.isNotEmpty) {
                currentIndex = value[0];
                if (currentIndex > 250) {
                  SmartDialog.dismiss(status: SmartStatus.loading);
                  SmartDialog.showToast("蓝牙传输错误");
                  return false;
                } else if (targetKey == "getAllConfig") {
                  getConfigList(value);
                } else if (targetKey == "getConfigList") {
                  handleConfig(value);
                }
              }
            });

            final subscription =
                request_Characteristic.lastValueStream.listen((value) {
              if (value.isNotEmpty && configMax != 0) {
                currentIndex = value[0];
                if (currentIndex == (configMax-1)) {
                  checkBackCodeIndex();
                }
              }
            });
            isCanRead = true;
          }
          if (c.uuid.toString().toUpperCase().contains('4D47')) {
            //write
            send_Characteristic = null;
            send_Characteristic = c;

            /**
           * [_notifySubscriptionW] : 为空 初始化话进入； 不为空，cancel旧有监听，重新创建
           * 1.notify监听返回值 >= 250 表示接口请求错误；
           * 2.getAllConfig获取设备配置分包长度
           * 3.getConfigList处理配置分包
           */
            try {
              _notifySubscriptionW.cancel();
              _notifySubscriptionW = null;
            } catch (e) {
              _notifySubscriptionW = null;
            }
            _notifySubscriptionW =
                send_Characteristic.onValueReceived.listen((value) async {
              if (value.isNotEmpty) {
                currentIndex = value[0];

                if (currentIndex > 250) {
                  SmartDialog.dismiss(status: SmartStatus.loading);
                  SmartDialog.showToast("蓝牙传输错误");
                  return false;
                } else {
                  handerl47Back(value);
                }
              }
            });
            isCanWrite = true;
          }
          if (c.uuid.toString().toUpperCase().contains('4D48')) {}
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
      Future.delayed(const Duration(seconds: 2), () => {SmartDialog.dismiss()});
      isLoadDeviceServe.value = true;
    } else {
      // Navigator.of(context).pop({'success': false, 'msg': '设备服务为空'});
    }
  }

  String codeSending = '';
  List<int> backCodeIndex = [];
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
    Get.put(deviceConfigController()).saveTheConfigBase({});
    Get.put(deviceConfigController()).saveTheConfig({});

    handelButton = [];
    targetKey = "";
    configMax = 0; //配置JSON分包长度
    configJson = null;
    configBase = [];
    errorTime = 0;
    currentIndex = 0;
    codeSize = 0;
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
              } else if (list[index] == 'zigbee配网') {
              } else if (list[index] == '断开连接') {
                item.disconnect();
                // Get.find<homeController>().changeTab("");
                SmartDialog.showToast('连接已断开');
              } else {
                Get.put(deviceConfigController()).saveTheConfig(configJson);
                // Get.to(RegisterFormGetx(device: item));
                var dataBack = await Get.to(const RegisterFormGetx());
                // 上个页面返回后，立即拿到数据,456
                if (dataBack != null) {
                  configJson = json.decode(dataBack);
                  setState(() {
                    configJson;
                  });
                  startSendCode('startConfigSending', dataBack);
                }
              }
            },
          );
        });
  }

  Future<void> getAllConfig({String Key = 'getAllConfig'}) async {
    if (targetKey == 'codeSending' || targetKey == 'getConfigList') {
      _showPresent();
    } else {
      initConfigSetting();
      try {
        SmartDialog.showLoading(
            msg: Key == 'getAllConfig' ? "下发加载配置指令..." : '开始下发...');
        // SmartDialog.dismiss(status: SmartStatus.loading);
        targetKey = Key;

        await send_Characteristic.setNotifyValue(false);
        await request_Characteristic.setNotifyValue(true);

        await request_Characteristic.write([255]);
      } catch (e) {
        print(e);
        SmartDialog.dismiss(status: SmartStatus.loading);
        SmartDialog.showToast("加载配置失败");
      }
    }
  }

  int checkBackCodeIndexTime = 0;
  checkBackCodeIndex() async {
    List<int> missingIndex = [];
    for (int i = 0; i < int.parse(configMax.toString()); i++) {
      if (!backCodeIndex.contains(i)) {
        missingIndex.add(i);
      }
    }
    if (missingIndex.isNotEmpty && (checkBackCodeIndexTime % 2 == 1 || checkBackCodeIndexTime == 0)) {
      checkBackCodeIndexTime++;
      missingIndex.forEach((i) {
          request_Characteristic.write([i]);
      });
    }
  }

  getConfigList(max) async {
    print('----------- getConfigList -----------');
    try {
      if (max.isNotEmpty) {
        SmartDialog.showLoading(msg: "开始加载...");
        errorTime = 0;
        configMax = max[0];
        checkBackCodeIndexTime = 0;
        targetKey = "getConfigList";
        backCodeIndex = [];
        for (int i = 0; i < int.parse(configMax.toString()); i++) {
          var back = request_Characteristic.write([i]);
          // await Future.delayed(const Duration(microseconds: 150));
        }
        _showPresent();
        // print('missingIndex time : ${int.parse('${configMax*150}')}');
        // await Future.delayed(Duration(microseconds: int.parse('${configMax*150}')),(){

        // });
        //  checkBackCodeIndex();
      }
    } catch (e) {
      print('----------- getConfigList error -----------');
      print(e);
      sleep(const Duration(milliseconds: 200));
      SmartDialog.dismiss(status: SmartStatus.loading);
    }
    print('----------- getConfigList end -----------');
  }

  void _showPresent({String tip = '已加载'}) {
    SmartDialog.dismiss(status: SmartStatus.loading);
    loadingPresent.changePresent(0);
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
                Text(tip, style: const TextStyle(color: Colors.white)),
                loadingPresent(),
              ],
            ),
          );
        });
  }

  handleConfig(item) async {
    try {
      if (item.isNotEmpty) {
        currentIndex = item[0];
        List<int> back = item.sublist(1);
        configBase = [...configBase, ...back];
        backCodeIndex.add(currentIndex);
        int present = ((backCodeIndex.length / configMax) * 100).round();
        loadingPresent.changePresent(present);
        // ignore: unrelated_type_equality_checks
        // if (currentIndex == configMax - 1)

        if (backCodeIndex.length == configMax ) {
          SmartDialog.dismiss();
          SmartDialog.showToast("加载完成");
          targetKey = "getConfigEnd";
          
          var inflated = zlib.decode(configBase);
          String data = utf8.decode(inflated);
          String dataFl = data.substring(0,data.lastIndexOf('}')+1);
          configJson = json.decode(dataFl);
          /**
           * 缓存一份原始数据用于还原刷新
           */
          Get.put(deviceConfigController()).saveTheConfigBase(configJson);
          Get.put(deviceConfigController()).saveTheConfig(configJson);
          var dataBack = await Get.to(const RegisterFormGetx());
          /**处理返回 */
          // // 上个页面返回后，立即拿到数据,456
          if (dataBack != null) {
            Get.put(deviceConfigController()).clearTheConfig();
            var refrsehObject = new GZipCodec(level: 9);
            List<int> refrsehObjectlist =
                refrsehObject.encode(utf8.encode(dataBack));
            var refrsehinflated = zlib.decode(refrsehObjectlist);
            var refrsehdata = utf8.decode(refrsehinflated);
            configJson = json.decode(refrsehdata);
            Get.put(deviceConfigController()).saveTheConfig(configJson);
            startSendCode('startConfigSending', dataBack);
          }
        } else {
          // await Future.delayed(const Duration(microseconds: 200));
          // int nextIndex = currentIndex + 1;
          // sendTheCode(nextIndex);
        }
      }
    } catch (e) {
      print('----------- handleConfig error -----------');
      print(e);
      SmartDialog.dismiss(status: SmartStatus.loading);
    }
  }

  sendTheCode(int msg) async {
    try {
      sleep(const Duration(milliseconds: 200));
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
        SmartDialog.dismiss(status: SmartStatus.loading);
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
    // codeSize = 0;
  }

  handerl47Back(backData) {
    try {
      if (backData.isNotEmpty) {
        if (backData[0] > 249) {
          SmartDialog.dismiss(status: SmartStatus.loading);
          SmartDialog.showToast('下发失败');
          return false;
        }
        switch (targetKey) {
          case 'startSplitTheJson':
            SmartDialog.showLoading(msg: "开始下发...");
            sendCode(codeSending, 'codeSending');
            break;
          case 'startLoginDDC':
            SmartDialog.showLoading(msg: "开始登录...");
            sendCode(codeSending, 'loginDDc');
            break;
          case 'startCodeSending':
            _showPresent(tip: '已下发');
            sendCode(codeSending, 'codeSending');
            break;
          case 'startConfigSending':
            _showPresent(tip: '已下发');
            sendCode(codeSending, 'codeSending');
            break;
          case 'loginDDc':
            if (codeSize != 0 && codeSize == backData[0] + 1) {
              endSendCode(targetKey == 'loginDDc' ? 'endLoginDDC' : 'endSend');
            } else {
              int present = (((backData[0] + 1) / codeSize) * 100).round();
              loadingPresent.changePresent(present);
            }
            break;
          case 'codeSending':
          // print('codeSize:$codeSize  -----    ${backData[0] + 1}');
            if (codeSize != 0 && codeSize == backData[0] + 1) {
              endSendCode(targetKey == 'loginDDc' ? 'endLoginDDC' : 'endSend');
            } else {
              int present = (((backData[0] + 1) / codeSize) * 100).round();
              loadingPresent.changePresent(present);
            }
            break;
          case 'endLoginDDC':
            isLoginDevice.value = true;
            SmartDialog.dismiss();
            SmartDialog.showToast('登录成功');
            break;
          case 'endSend':
            SmartDialog.dismiss();
            SmartDialog.showToast('下发成功');
            break;
          default:
            SmartDialog.dismiss();
        }

        // if (targetKey == 'startSplitTheJson' && backData[0] < 249) {
        //   SmartDialog.showLoading(msg: "开始下发...");
        //   sendCode(codeSending, 'codeSending');
        // } else if ((targetKey == 'startLoginDDC' ||
        //         targetKey == 'startCodeSending' ||
        //         targetKey == 'startConfigSending') &&
        //     backData[0] < 249) {
        //   if (targetKey == 'startLoginDDC') {
        //     SmartDialog.showLoading(msg: "开始登录...");
        //   } else {
        //     _showPresent(tip: '已下发');
        //   }
        //   sendCode(codeSending,
        //       targetKey == 'startLoginDDC' ? 'loginDDc' : 'codeSending');
        // } else if ((targetKey == 'loginDDc' || targetKey == 'codeSending') &&
        //     backData[0] < 249) {
        //   if (codeSize != 0 && codeSize == backData[0] + 1) {
        //     endSendCode(targetKey == 'loginDDc' ? 'endLoginDDC' : 'endSend');
        //   } else {
        //     int present = (((backData[0] + 1) / codeSize) * 100).round();
        //     loadingPresent.changePresent(present);
        //   }
        // } else if ((targetKey == 'endLoginDDC' || targetKey == 'endSend') &&
        //     backData[0] < 249) {
        //   if (targetKey == 'endLoginDDC') {
        //     isLoginDevice.value = true;
        //     SmartDialog.dismiss(status: SmartStatus.loading);
        //     SmartDialog.showToast('登录成功');
        //   } else {
        //     SmartDialog.dismiss(status: SmartStatus.loading);
        //     SmartDialog.showToast('下发成功');
        //   }
        // } else {
        //   SmartDialog.dismiss(status: SmartStatus.loading);
        //   SmartDialog.showToast('下发失败');
        // }
      }
    } catch (e) {
      print('----------- getConfigList error -----------');
      print(e);
      SmartDialog.dismiss(status: SmartStatus.loading);
    }
  }

  startSendCode(String _Key, String code) async {
    initCodeInfo();
    try {
      targetKey = _Key;
      codeSending = code;
      var gzipObject = new GZipCodec(level: 9);
      List<int> list = gzipObject.encode(utf8.encode(code));
      int dataNum = (list.length / 19).ceil();
      codeSize = dataNum;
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
      var gzipObject = new GZipCodec(level: 9);
      List<int> list = gzipObject.encode(utf8.encode(code));
      int dataNum = (list.length / 19).ceil();
      codeSize = dataNum;
      for (int i = 0; i < dataNum; i++) {
        int start = i * 19;
        int end = (i + 1) * 19;
        if (end > list.length) {
          end = list.length - 1;
        }
        List<int> arrInt = list.getRange(start, end).toList();
        arrInt.insert(0, i);
        if (arrInt.length < 20) {
          var listAdd = 20 - arrInt.length;
          for (int i = 0; i < listAdd; i++) {
            arrInt.add(0);
          }
        }
        Uint8List bytes = Uint8List.fromList(arrInt);
        sleep(const Duration(milliseconds: 200));
        var wirteResult = await send_Characteristic.write(arrInt);
      }
    } catch (e) {
      print(e);
    }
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
            style: const TextStyle(color: Colors.white),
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

class TextIconButton extends StatelessWidget {
  const TextIconButton(
      {Key? key,
      required this.onPressed,
      required this.textSpanText,
      this.backgroundColor,
      this.icon,
      this.iconColor,
      this.alignment})
      : super(key: key);

  final VoidCallback onPressed;
  final String textSpanText;
  final MaterialStateProperty<Color>? backgroundColor;
  final IconData? icon;
  final PlaceholderAlignment? alignment;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    return TextButton(
        style: ButtonStyle(
            side: MaterialStateProperty.all(const BorderSide(
                color: Color.fromARGB(255, 238, 238, 238), width: 1)),
            backgroundColor: backgroundColor ??
                MaterialStateProperty.all<Color>(Colors.white)),
        onPressed: onPressed,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.max,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(0, 0, 0, 10),
              child: Icon(
                icon,
                color: iconColor,
              ),
            ),
            Text(textSpanText, style: TextStyle(color: iconColor, fontSize: 12))
          ],
        ));
  }
}
