/*
 * @Author: FishHaveMine 751174479@qq.com
 * @Date: 2024-05-24 17:46:32
 * @LastEditors: FishHaveMine 751174479@qq.com
 * @LastEditTime: 2024-05-24 18:09:07
 * @FilePath: /kong_matser/lib/views/testPage/StackedBar100Chart.dart
 * @Description: 这是默认设置,请设置`customMade`, 打开koroFileHeader查看配置 进行设置: https://github.com/OBKoro1/koro1FileHeader/wiki/%E9%85%8D%E7%BD%AE
 */
import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

class barCharts extends StatefulWidget {
  const barCharts({super.key});

  @override
  State<barCharts> createState() => _barChartsState();
}

class _barChartsState extends State<barCharts> {
    List<_ChartData> chartData = <_ChartData>[
      _ChartData('Jan', 1, 1, 1),
      _ChartData('Feb', 8, 8, 1.5),
      _ChartData('Mar', 12, 11, 2),
      _ChartData('Apr', 15.5, 16, 2.5),
      _ChartData('May', 20, 21, 3),
      _ChartData('June', 24, 25, 3.5),
    ];

    List colorList = [
      Colors.red,
      Colors.blue,
      Colors.green,
      Colors.grey,
    ];
  @override
  Widget build(BuildContext context) {
    return  SfCartesianChart(
      plotAreaBorderWidth: 1,
   
      primaryXAxis: CategoryAxis(
        // ignore: prefer_const_constructors
        majorGridLines: MajorGridLines(width: 0),
      ),
      primaryYAxis:  NumericAxis(
          rangePadding: ChartRangePadding.none,
          axisLine: AxisLine(width: 0),
          majorTickLines: MajorTickLines(size: 0)),
      series:  [StackedBar100Series<_ChartData, String>(
          dataSource: chartData,
          xValueMapper: (_ChartData sales, _) => sales.x,
          yValueMapper: (_ChartData sales, _) => sales.apple,
          name: 'Apple'),
      StackedBar100Series<_ChartData, String>(
          dataSource: chartData,
          xValueMapper: (_ChartData sales, _) => sales.x,
          yValueMapper: (_ChartData sales, _) => sales.orange,
          name: 'Orange'),
      StackedBar100Series<_ChartData, String>(
          dataSource: chartData,
          xValueMapper: (_ChartData sales, _) => sales.x,
          yValueMapper: (_ChartData sales, _) => sales.wastage,
          name: 'Wastage')],
    );
    
  }
}



/// Private class for storing the stacked bar 100 series data points.
class _ChartData {
  _ChartData(this.x, this.apple, this.orange, this.wastage);
  final String x;
  final num apple;
  final num orange;
  final num wastage;
}