/*
 * @Author: FishHaveMine 751174479@qq.com
 * @Date: 2023-09-04 17:25:12
 * @LastEditors: FishHaveMine 751174479@qq.com
 * @LastEditTime: 2023-11-02 15:39:38
 * @FilePath: /kong_matser/lib/views/testPage/MyTabBar.dart
 * @Description: 这是默认设置,请设置`customMade`, 打开koroFileHeader查看配置 进行设置: https://github.com/OBKoro1/koro1FileHeader/wiki/%E9%85%8D%E7%BD%AE
 */
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
class MyTabBar extends StatefulWidget {
  @override
  _MyTabBarState createState() => _MyTabBarState();
}
class _MyTabBarState extends State<MyTabBar>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }
  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: Text("My TabBar"),
        ),
        body: Container(
          width: 375.w,
          height: 560.h,
          padding: EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment : CrossAxisAlignment.start,
            children: [
              Container(
                width: 200,
                height: 36,
                decoration: const BoxDecoration(
                  color: Colors.grey,
                  borderRadius: BorderRadius.all(Radius.circular(8)),
                ),
                child: TabBar(
                  indicatorPadding: EdgeInsets.all(0),
                  controller: _tabController,
                  indicator:  BoxDecoration(
                     border:  Border.all(width: 1, color: Colors.black),
                    borderRadius: BorderRadius.all(Radius.circular(8)),
                    color: Colors.white,
                  ),
                  isScrollable: false,
                  tabs: const [
                    Tab(
                      child: Text("实时监控",style: TextStyle(
                        color: Colors.black
                      ),),
                    ),
                    Tab(
                      child:Text("参数设定",style: TextStyle(
                        color: Colors.black
                      )),
                    ),
                  ],
                ),
              ),
              Container(
                width: 375.w,
                height: 300,
                child: TabBarView(
                  physics: NeverScrollableScrollPhysics(),
                  controller: _tabController,
                  children: [
                    Center(
                      child: Text("Page 1"),
                    ),
                    Center(
                      child: Text("Page 2"),
                    ),
                  ],
                ),
              )
            ],
          ),
        ));
  }
}
