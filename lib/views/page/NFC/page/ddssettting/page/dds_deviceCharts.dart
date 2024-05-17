/*
 * @Author: FishHaveMine 751174479@qq.com
 * @Date: 2023-05-26 16:28:07
 * @LastEditors: FishHaveMine 751174479@qq.com
 * @LastEditTime: 2024-03-21 14:04:00
 * @FilePath: /kong_matser/lib/views/page/NFC/page/ddssettting/page/dds_deviceCharts.dart
 * @Description: 这是默认设置,请设置`customMade`, 打开koroFileHeader查看配置 进行设置: https://github.com/OBKoro1/koro1FileHeader/wiki/%E9%85%8D%E7%BD%AE
 */
/*
 * 设备折线图
 */
import 'dart:ui';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'charts/line.dart';

// ignore: camel_case_types
class dds_deviceCharts extends StatefulWidget {
  dds_deviceCharts(
      {super.key, required this.dev_id, required this.watchNodeId, required this.watchNodeName});
      String dev_id;
  List<String> watchNodeId;
  List<String> watchNodeName;
  @override
  State<dds_deviceCharts> createState() => _dds_deviceChartsState();
}

class _dds_deviceChartsState extends State<dds_deviceCharts> {
  var baselineX = 0.0;
  var baselineY = 0.0;
  double contentWidth = 0;
  double contentHeight = 0;
  @override
  void initState() {
    super.initState();
    // TargetPlatform platform = Theme.of(context).platform;
    // String platformName = describeEnum(platform);
    setState(() {
      contentWidth = window.physicalSize.height;
      contentHeight = window.physicalSize.width - 48 - 62;
    });
    SystemChrome.setPreferredOrientations([DeviceOrientation.landscapeLeft]);
  }

  @override
  void dispose() {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
    ]);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
            title: Text(tr("pointMonitor")),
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
            centerTitle: true),
        body: Container(
          width: contentWidth,
          height: contentHeight,
          padding: const EdgeInsets.all(25),
          color: Colors.white,
          child: AnimationLineDefault(
              dev_id: widget.dev_id,
              watchNodeId: widget.watchNodeId,
              watchNodeName: widget.watchNodeName,
              contentHeight: contentHeight),
        ));
  }
}
