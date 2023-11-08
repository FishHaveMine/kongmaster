import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:liquid_progress_indicator/liquid_progress_indicator.dart';

class sendingPresent extends StatelessWidget {
  sendingPresent({super.key});
  static var _present = 0.obs;
  static var _tip = tr('sendingStatus1').obs;
  Path _buildBoatPath() {
    double height = 94;
    double width = 59;
    return Path()
      ..lineTo(0, height)
      ..lineTo(width, height)
      ..lineTo(width, 0)
      ..close();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Container(
        width: 345.w,
        height: 560.h - 56 - 80 - 48 - 15,
        margin: EdgeInsets.fromLTRB(0, 15, 0, 15),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 200,
                height: 252,
                // color: Colors.black,
                child: Stack(
                  children: [
                    Positioned(
                      left: 0,
                      right: 0,
                      child: Container(
                        width: 200,
                        height: 252,
                        decoration: BoxDecoration(
                          image: DecorationImage(
                              image: AssetImage('images/connect_BG.png'),
                              fit: BoxFit.cover),
                        ),
                        child: Stack(children: [
                          Positioned(
                            left: 42.5,
                            bottom: 25,
                            child: Image.asset(
                              'images/connect_dds.png',
                              width: 115,
                            ),
                          ),
                          Positioned(
                            left: 90,
                            bottom: 55,
                            child: connectIng(),
                          ),
                          Positioned(
                            left: 95,
                            bottom: 35,
                            child: RotatedBox(
                                quarterTurns: 2, child: connectIng()),
                          ),
                          Positioned(
                            left: 20,
                            bottom: 40,
                            child: Image.asset(
                              'images/connect_phone.png',
                              width: 160,
                            ),
                          ),
                        ]),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(0, 20.h, 0, 53.h),
                child: Text(_tip.value).tr(),
              ),
              SizedBox(
                width: 270.w,
                height: 9.h,
                child: Stack(
                  children: [
                    // 下面的背景盒子
                    Container(
                      height: 9.h,
                      width: 270.w,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.all(Radius.circular(15)),
                        color: Color.fromRGBO(224, 236, 248, 1),
                      ),
                    ),
                    // 上面的进度条盒子

                    Container(
                      height: 9.h,
                      width: (_present.value / 100) * 270.w, // 动态更改进度条盒子的宽度即可
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.all(Radius.circular(15)),
                          color: Theme.of(context).colorScheme.secondary),
                    )
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  static void changePresent(int present) {
    _present.value = present > 100 ? 100 : present;
  }

  static void changeTip(String Tip) {
    _tip.value = Tip;
  }

  static void reset() {
    _present.value = 0;
    _tip.value = tr('sendingStatus1');
  }
}

class connectIng extends StatefulWidget {
  const connectIng({super.key});

  @override
  State<connectIng> createState() => _connectIngState();
}

class _connectIngState extends State<connectIng>
    with SingleTickerProviderStateMixin {
  late AnimationController controller;
  late Animation<double> animation;

  void initState() {
    super.initState();
    // 创建动画周期为1秒的AnimationController对象
    controller = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1000));

    final CurvedAnimation curve =
        CurvedAnimation(parent: controller, curve: Curves.elasticOut);

    animation = Tween<double>(
      begin: 1,
      end: 1.05,
    ).animate(controller)
      ..addListener(() {
        setState(() {});
      })
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          controller.reverse();
        } else if (status == AnimationStatus.dismissed) {
          controller.forward();
        }
      });
    controller.forward();
  }

  @override
  void dispose() {
    // 释放资源
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SlideTransition(
      position: Tween(begin: Offset(0, 0), end: Offset(0.1, -0.1))
          .animate(controller),
      //将要执行动画的子view
      child: Image.asset(
        'images/connecting1.png',
        width: 60,
      ),
    );
  }
}
