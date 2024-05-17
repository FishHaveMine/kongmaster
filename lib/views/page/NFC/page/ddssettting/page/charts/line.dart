/*
 * @Author: FishHaveMine 751174479@qq.com
 * @Date: 2023-05-26 17:07:47
 * @LastEditors: FishHaveMine 751174479@qq.com
 * @LastEditTime: 2024-03-21 14:04:17
 * @FilePath: /kong_matser/lib/views/page/NFC/page/ddssettting/page/charts/line.dart
 * @Description: 这是默认设置,请设置`customMade`, 打开koroFileHeader查看配置 进行设置: https://github.com/OBKoro1/koro1FileHeader/wiki/%E9%85%8D%E7%BD%AE
 */
/// Dart imports
import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:easy_localization/easy_localization.dart';
/// Package import
import 'package:flutter/material.dart';
import 'package:kong/views/page/NFC/page/ddssettting/inddexModel.dart';

/// Chart import
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:syncfusion_flutter_charts/sparkcharts.dart';

/// Renders the line sample with dynamically updated data points.
class AnimationLineDefault extends StatefulWidget {
  /// Renders the line chart sample with dynamically updated data points.
  AnimationLineDefault(
      {super.key,
      required this.dev_id,
      required this.watchNodeId,
      required this.watchNodeName,
      required this.contentHeight});
  double contentHeight;
  String dev_id;
  List<String> watchNodeId;
  List<String> watchNodeName;
  @override
  _AnimationLineDefaultState createState() => _AnimationLineDefaultState();
}

class _AnimationLineDefaultState extends State<AnimationLineDefault> {
  _AnimationLineDefaultState();

  Timer? _timer;
  List<_ChartData> _chartData = <_ChartData>[];
  int errorTime = 0;
  @override
  Widget build(BuildContext context) {
    return _buildAnimationLineChart();
  }

  ///Get the cartesian chart with line series
  SfCartesianChart _buildAnimationLineChart() {
    return SfCartesianChart(
        plotAreaBorderWidth: 0,
        primaryXAxis: CategoryAxis(),
        // Enable legend
        legend: Legend(isVisible: true),
        // Enable tooltip
        tooltipBehavior: TooltipBehavior(enable: true),
        series: <ChartSeries<_ChartData, String>>[
          LineSeries<_ChartData, String>(
              dataSource: _chartData,
              xValueMapper: (_ChartData sales, _) => sales.x,
              yValueMapper: (_ChartData sales, _) => sales.y,
              name: tr(widget.watchNodeName[0]),
              // Enable data label
              dataLabelSettings: const DataLabelSettings(isVisible: true))
        ]);
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _setClock();
  }

  @override
  void dispose() {
    super.dispose();
    _clearClock();
    try {
      _chartData!.clear();
    } catch (e) {}
  }

  int _getRandomInt(int min, int max) {
    final Random random = Random();
    return min + random.nextInt(max - min);
  }

  _updataNode(value) {
    var nodeValue = value.split('|');
    if (nodeValue.length == 6 && nodeValue[0].toString() == widget.dev_id &&
        widget.watchNodeId.contains(nodeValue[2])) {
      setState(() {
        DateTime nodeNow = DateTime.now();
        String x = "${nodeNow.minute}:${nodeNow.second}";
        _chartData!.add(_ChartData(x, double.parse(nodeValue[5])));
      });
    }
  }

  Future<void> _getChartData() async {
    try {
      var back = await todebug();
      if (back.data != null) {
        var nodeList = json.decode(back.data);
        nodeList['data'].forEach((data) => {_updataNode(data)});
      }
    } catch (e) {
      print("_getChartData error ${e}");
      errorTime++;
      if (errorTime > 3) {
        _clearClock();
      }
    }
  }

  _clearClock() {
    try {
      _timer?.cancel();
    } catch (e) {}
  }

  _setClock() {
    print("------ 开始轮询 ${widget.watchNodeId}------");
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _getChartData();
      });
    });
  }
}

class _ChartData {
  _ChartData(this.x, this.y);
  final String x;
  final double y;
}
