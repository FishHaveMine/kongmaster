/*
 * “配置”页布局
 */
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:kong/views/page/NFC/page/ddssettting/page/dds_device.dart';
import 'package:kong/views/page/NFC/page/ddssettting/page/dds_model.dart';

class configIndex extends StatefulWidget {
  var configBase;
  configIndex({super.key, required this.configBase});

  @override
  State<configIndex> createState() => _configIndexState();
}

class _configIndexState extends State<configIndex>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int activeIndex = 0;
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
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
    return Column(children: [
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
                    borderRadius: const BorderRadius.all(Radius.circular(3)),
                    color: Colors.white,
                  ),
                  labelColor: const Color.fromRGBO(18, 80, 123, 1),
                  unselectedLabelColor: const Color.fromRGBO(13, 13, 13, 0.75),
                  isScrollable: false,
                  tabs:  [
                    Tab(
                      child: Text("menu_model").tr(),
                    ),
                    Tab(
                      child: Text("device").tr(),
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
              child: widget.configBase != null &&
                      widget.configBase['productAddList'] != null
                  ? activeIndex == 0
                      ? ddsModel(configBase: widget.configBase)
                      : ddsDevice(configBase: widget.configBase)
                  : null)),
    ]);
    ;
  }
}
