/*
 * “配置”页布局
 */
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:kong/views/page/VRF/page/configSetting/commonPage.dart';
import 'package:kong/views/page/VRF/share.dart';
import 'devicePage.dart';
import 'scencePage.dart';
import 'schedulePage.dart';

class configIndex extends StatefulWidget {
  configIndex({super.key});

  @override
  State<configIndex> createState() => _configIndexState();
}

class _configIndexState extends State<configIndex>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int activeIndex = 0;

  List<Widget> tabView = [
    ddsDevicePage(),
    scencePage(),
    const schedulePage(),
    const commonPage(),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: tabView.length, vsync: this);
    _tabController.addListener(_handelTabSelection);
  }

  void _handelTabSelection() {
    if (_tabController.indexIsChanging) {
      setState(() {
        activeIndex = _tabController.index;
      });
    }
  }

  @override
  void dispose() {
    _tabController.removeListener(_handelTabSelection);
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    MediaQueryData mediaQueryData = MediaQuery.of(context);

    // Get screen height in logical pixels
    double screenHeight = mediaQueryData.size.height;

    // Get height of app bar
    double appBarHeight = AppBar().preferredSize.height;

    // Calculate remaining height for page content
    double contentHeight = screenHeight - appBarHeight;
    return GetBuilder<vrfsetttingController>(
        builder: (_) => Column(children: [
              Container(
                  width: 375.w - 17 * 2,
                  height: 60,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                  ),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(35.w, 15, 35.w, 15),
                    child: Center(
                      child: Container(
                        width: 270.w,
                        height: 30,
                        decoration: const BoxDecoration(
                          color: Color.fromRGBO(230, 230, 230, 1),
                          borderRadius: BorderRadius.all(Radius.circular(3)),
                        ),
                        child: TabBar(
                          indicatorPadding: const EdgeInsets.all(0),
                          controller: _tabController,
                          indicator: BoxDecoration(
                            border: Border.all(
                                width: 2,
                                color: const Color.fromRGBO(230, 230, 230, 1)),
                            borderRadius:
                                const BorderRadius.all(Radius.circular(3)),
                            color: Colors.white,
                          ),
                          labelColor: const Color.fromRGBO(18, 80, 123, 1),
                          unselectedLabelColor:
                              const Color.fromRGBO(13, 13, 13, 0.75),
                          isScrollable: false,
                          tabs:  [
                            Tab(
                              child: const Text("sceneDevice",maxLines: 1, overflow: TextOverflow.ellipsis,style: TextStyle(fontSize: 10),).tr(),
                            ),
                            Tab(
                              child: const Text("name.scene",maxLines: 1, overflow: TextOverflow.ellipsis,style: TextStyle(fontSize: 10)).tr(),
                            ),
                            Tab(
                              child: const Text("schedule",maxLines: 1, overflow: TextOverflow.ellipsis,style: TextStyle(fontSize: 10)).tr(),
                            ),
                            Tab(
                              child: const Text("orther",maxLines: 1, overflow: TextOverflow.ellipsis,style: TextStyle(fontSize: 10)).tr(),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )),
              Expanded(
                  child: Container(
                      width: double.infinity,
                      color: const Color.fromRGBO(243, 243, 243, 1),
                      child: tabView[activeIndex])),
            ]));
    ;
  }
}
