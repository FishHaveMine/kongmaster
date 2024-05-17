/*
 * @Author: FishHaveMine 751174479@qq.com
 * @Date: 2022-10-13 10:35:31
 * @LastEditors: FishHaveMine 751174479@qq.com
 * @LastEditTime: 2024-04-11 10:24:20
 * @FilePath: /kong_matser/lib/views/page/Bluetooth/wukong/devicePage/devicePage.dart
 * @Description: 这是默认设置,请设置`customMade`, 打开koroFileHeader查看配置 进行设置: https://github.com/OBKoro1/koro1FileHeader/wiki/%E9%85%8D%E7%BD%AE
 */
import 'dart:ui';

import 'package:animated_segmented_tab_control/animated_segmented_tab_control.dart';
import 'package:flutter/material.dart';

// import '../../class/deviceTypeList.dart';
import 'page/IFTTTCard.dart';
import 'page/conditionsCard.dart';
import 'page/deviceCard.dart';
import 'page/panelCard.dart';
import 'page/sceneCard.dart';
/**
 * 逻辑梳理：
 * 1)读取首页动态生成的 configJson['deviceTypeList']
 * 2)遍历生成配置表单s
 */

Widget device_page(context) {
  final width = MediaQuery.of(context).size.width;
  final height = MediaQuery.of(context).size.height;
  return devicePage(
    heighSize: height,
  );
}

// List<String> tabList = ["设备", "场景", "面板", "条件", "IFTTT"];
List<String> tabList = ["设备", "场景", "面板"];
List<SegmentTab> getTabBar(context) {
  List<SegmentTab> back = [];
  for (var element in tabList) {
    back.add(SegmentTab(
      label: element,
      // For example, this overrides [indicatorColor] from [SegmentedTabControl]
      color: Theme.of(context).colorScheme.secondary,
    ));
  }
  return back;
}

class devicePage extends StatelessWidget {
  const devicePage({Key? key, required this.heighSize}) : super(key: key);
  final double heighSize;
  @override
  Widget build(BuildContext context) {
    return Container(
      height: heighSize - 240,
      child: DefaultTabController(
        length: tabList.length,
        child: Scaffold(
          body: SafeArea(
            child: Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.all(5.0),
                  child: SegmentedTabControl(
                    // Customization of widget
                    radius: const Radius.circular(3),
                    backgroundColor: Colors.grey.shade300,
                    indicatorColor: Colors.orange.shade200,
                    tabTextColor: Colors.black45,
                    selectedTabTextColor: Colors.white,
                    squeezeIntensity: 2,
                    height: 45,
                    tabPadding: const EdgeInsets.symmetric(horizontal: 8),
                    textStyle: Theme.of(context).textTheme.bodyText1,
                    // Options for selection
                    // All specified values will override the [SegmentedTabControl] setting
                    tabs: getTabBar(context),
                  ),
                ),
                // Sample pages
                const Padding(
                  padding: EdgeInsets.only(top: 50),
                  child: TabBarView(
                    physics: BouncingScrollPhysics(),
                    children: [
                      deviceCard(),
                      sceneCard(),
                      panelCard(),
                      // conditionsCard(),
                      // IFTTTCardCard(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
