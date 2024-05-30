/*
 * @Author: FishHaveMine 751174479@qq.com
 * @Date: 2023-03-17 15:27:34
 * @LastEditors: FishHaveMine 751174479@qq.com
 * @LastEditTime: 2024-05-09 17:35:22
 * @FilePath: /kong_matser/lib/views/page/File/index.dart
 * @Description: 这是默认设置,请设置`customMade`, 打开koroFileHeader查看配置 进行设置: https://github.com/OBKoro1/koro1FileHeader/wiki/%E9%85%8D%E7%BD%AE
 */
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:kong/unit/confirm.dart';
import 'package:kong/views/page/File/nfcConfigCloudList.dart';
import 'package:kong/views/page/File/nfcConfigLocalList.dart';
import 'package:wifi_iot/wifi_iot.dart';

class nfcConfigList extends StatefulWidget {
  nfcConfigList({super.key, this.isSelectImport = false,this.deviceType = ''});
  bool isSelectImport = false; //是否导入模式
  String deviceType = ''; //设备类型  VRF DDS 等
  @override
  State<nfcConfigList> createState() => _nfcConfigListState();
}

class _nfcConfigListState extends State<nfcConfigList>
    with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  late StreamController streamController;
  final List<String> _tabs = [tr('localConfig'), tr('cloudConfig')];
  late TabController _tabController = TabController(length: 2, vsync: this);
  RxString SearchFileName = "".obs;
  RxBool editing = false.obs;

  GlobalKey<nfcLocalConfigListWidgetState> LocalKey = GlobalKey();
  GlobalKey<nfcLocalConfigListWidgetState> CloundKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    try {
      WiFiForIoTPlugin.forceWifiUsage(false);
    } catch (e) {
      print(e);
    }
    streamController = StreamController.broadcast();
    _tabController = TabController(length: _tabs.length, vsync: this);
    _tabController.addListener(() {
      _currentIndex = _tabController.index;
      editing.value = false;
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    // 5. 销毁 streamController
    streamController.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() => WillPopScope(
        onWillPop: () async {
          if (editing.value) {
            editing.value = false;
            streamController.sink.add('editing:${editing}');
          } else {
            return true;
          }
          return false;
        },
        child: DefaultTabController(
            length: 1,
            child: Scaffold(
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
                leading: editing.value
                    ? TextButton(
                        onPressed: () {
                          streamController.sink.add('delectFile:true');
                        },
                        child: Text('self.delect',
                                style: TextStyle(
                                    fontSize: 18, color: Colors.white))
                            .tr())
                    : IconButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        icon: Icon(Icons.chevron_left,
                            color: Colors.white, size: 36)),
                centerTitle: true,
                actions: [
                  if (!widget.isSelectImport)
                    TextButton(
                        onPressed: () {
                          editing.value = !editing.value;
                          streamController.sink.add('editing:${editing}');
                        },
                        child: Text(editing.value ? 'finish' : 'manage',
                                style: TextStyle(
                                    fontSize: 18, color: Colors.white))
                            .tr())
                ],
                bottom: PreferredSize(
                  preferredSize: widget.isSelectImport
                      ? Size.fromHeight(68 + 20)
                      : Size.fromHeight(68 + 40 + 20),
                  child: Material(
                    color: Colors.white,
                    child: Column(
                      children: [
                        Padding(
                            padding: EdgeInsets.all(20),
                            child: Container(
                              width: 375.w - 40,
                              height: 40,
                              decoration: new BoxDecoration(
                                color: Color(0xFFF7F7F7),
                                //设置四周圆角 角度
                                borderRadius:
                                    BorderRadius.all(Radius.circular(15.0)),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  const Padding(
                                      padding:
                                          EdgeInsets.fromLTRB(15, 10, 15, 10),
                                      child: SizedBox(
                                        width: 22,
                                        height: 22,
                                        child: Icon(Icons.search,
                                            size: 22, color: Colors.black),
                                      )),
                                  Expanded(
                                    child: TextField(
                                      autofocus: false,
                                      decoration: InputDecoration(
                                        isDense: true,
                                        border: InputBorder.none,
                                        hintText:
                                            '${tr('self.input')}${tr('fileName')}',
                                        hintStyle: TextStyle(
                                            fontSize: 14,
                                            color: Color(0xFF999999)),
                                      ),
                                      style: TextStyle(
                                          fontSize: 14,
                                          color: Color(0xFF333333),
                                          height: 1.3),
                                      textInputAction: TextInputAction.search,
                                      // onTap: widget.onTap,
                                      onSubmitted: (value) {
                                        SearchFileName.value = value;
                                        streamController.sink
                                            .add('searchFile:${value}');
                                      },
                                    ),
                                  )
                                ],
                              ),
                            )),
                        if (!widget.isSelectImport)
                          TabBar(
                            indicatorSize: TabBarIndicatorSize.label,
                            indicatorWeight: 2.0,
                            onTap: (inde) {
                              editing.value = false;
                            },
                            labelStyle: const TextStyle(
                                // none 不显示装饰线条，underline 字体下方，overline 字体上方，lineThrough穿过文字
                                decoration: TextDecoration.none,
                                // 文字大小
                                fontSize: 16.0,
                                // normal 正常，italic 斜体
                                fontStyle: FontStyle.normal,
                                // 字体的粗细
                                fontWeight: FontWeight.w400,
                                // 文字间的宽度
                                letterSpacing: 1.0),
                            indicatorColor: Theme.of(context)
                                .colorScheme
                                .secondary, //选中下划线颜色,如果使用了indicator这里设置无效
                            controller: _tabController,
                            labelColor: Theme.of(context).colorScheme.secondary,
                            unselectedLabelColor:
                                Theme.of(context).unselectedWidgetColor,
                            tabs: _tabs
                                .map((item) => Tab(
                                      text: item,
                                    ))
                                .toList(),
                          )
                      ],
                    ),
                  ),
                ),
                title: widget.isSelectImport ? Text('DDS_indexTitle2_inSelect').tr() : Text('offlineConfig').tr(),
              ),
              body: TabBarView(
                controller: _tabController,
                children: [
                  nfcLocalConfigListWidget(
                    isSelectImport: widget.isSelectImport,
                    deviceType:widget.deviceType,
                    streamController: streamController,
                  ),
                  nfcCloudConfigListWidget(
                    streamController: streamController,
                  ),
                ],
              ),
            ))));
  }
}
