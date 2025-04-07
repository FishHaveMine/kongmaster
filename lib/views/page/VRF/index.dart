// ignore_for_file: unnecessary_this
/*
 * @Author: FishHaveMine 751174479@qq.com
 * @Date: 2023-04-04 16:42:23
 * @LastEditors: FishHaveMine 751174479@qq.com
 * @LastEditTime: 2024-06-25 10:11:21
 * @FilePath: /kong_matser/lib/views/vrfHome.dart
 * @Description: 这是默认设置,请设置`customMade`, 打开koroFileHeader查看配置 进行设置: https://github.com/OBKoro1/koro1FileHeader/wiki/%E9%85%8D%E7%BD%AE
 */
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/route_manager.dart';
import 'package:kong/views/login.dart';
import 'package:kong/views/public/myIcons.dart';
import 'package:kong/views/page/UserCenter/userCenter.dart';
import 'package:provider/provider.dart';
import 'package:video_player/video_player.dart';
import '../../../globalData.dart';
import '../../welcomeHome.dart';
import 'indexType.dart';

class vrfHome extends StatefulWidget {
  const vrfHome({super.key});
  @override
  State<vrfHome> createState() => _vrfHomeState();
}

class _vrfHomeState extends State<vrfHome> {
  int _currentIndex = 0;
  final List _HomePage = [const vrfIndexView(), userPage()];

  Future<bool> checkFirstLaunch(context) async {
    // 获取 SharedPreferences 实例
    final prefs = await SharedPreferences.getInstance();
    bool? isFirstLaunch = prefs.getBool('isFirstLaunch');

    if (isFirstLaunch == null || isFirstLaunch == true) {
      // 如果是第一次启动，设置标识为 false
      prefs.setBool('isFirstLaunch', false);
      _showVideoDialog(context);
      return true; // 表示第一次启动
    } else {
      return false; // 不是第一次启动
    }
  }

  // 弹出播放视频的弹框
  void _showVideoDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => VideoDialog(),
    );
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    checkFirstLaunch(context);
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
        onWillPop: () async {
          Get.offAll(const welcomePgae());
          return true;
        },
        child: Scaffold(
            appBar: PreferredSize(
                preferredSize: Size(375.w, 56),
                child: Offstage(
                  offstage: false,
                  child: AppBar(
                      title: const Text('appTitle').tr(),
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
                      leading: IconButton(
                        icon: Icon(
                          Platform.isAndroid
                              ? Icons.arrow_back
                              : Icons.arrow_back_ios,
                        ),
                        onPressed: () {
                          Get.offAll(const welcomePgae());
                        },
                      ),
                      centerTitle: true,
                      actions: [
                        TextButton(
                            onPressed: () {
                              _showVideoDialog(context);
                            },
                            child: const Text(
                              "帮助",
                              style: TextStyle(color: Colors.white),
                            ))
                      ]),
                )),
            body: this._HomePage[this._currentIndex],
            bottomNavigationBar: BottomNavigationBar(
              selectedItemColor: Theme.of(context).colorScheme.secondary,
              currentIndex: this._currentIndex,
              // ignore: non_constant_identifier_names
              onTap: (int Index) async {
                if (Index == 1) {
                  if (!Provider.of<GlobalData>(context, listen: false)
                      .isLogin) {
                    Get.off(const loginWeb());
                    return;
                  }
                }
                setState(() {
                  this._currentIndex = Index;
                });
              },
              items: [
                // BottomNavigationBarItem(
                //     icon: Icon(Icons.bluetooth), label: tr('bottomNavigationTitle1')),
                BottomNavigationBarItem(
                    icon: const Padding(
                        padding: EdgeInsets.fromLTRB(0, 5, 10, 5),
                        child: Icon(MyIcons.icon_lianjie, size: 16)),
                    label: tr('bottomNavigationTitle2')),
                BottomNavigationBarItem(
                    icon: const Padding(
                        padding: EdgeInsets.fromLTRB(0, 5, 0, 5),
                        child: Icon(MyIcons.icon_wode, size: 16)),
                    label: tr('bottomNavigationTitle3'))
              ],
            )));
    ;
  }
}

class VideoDialog extends StatefulWidget {
  @override
  _VideoDialogState createState() => _VideoDialogState();
}

class _VideoDialogState extends State<VideoDialog> {
  late VideoPlayerController _controller;
  double _progress = 0.0;
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();
    // 替换为你的 .mov 文件路径
    _controller = VideoPlayerController.asset('assets/video.mov')
      ..initialize().then((_) {
        setState(() {});
        _controller.play(); // 自动播放视频
        _isPlaying = true;
      });

    _controller.addListener(() {
      if (_controller.value.isInitialized) {
        setState(() {
          _progress = _controller.value.position.inMilliseconds /
              _controller.value.duration.inMilliseconds;
        });
      }
    });
  }

  @override
  void dispose() {
    super.dispose();
    _controller.dispose();
  }

  void _playPause() {
    setState(() {
      if (_isPlaying) {
        _controller.pause();
      } else {
        _controller.play();
      }
      _isPlaying = !_isPlaying;
    });
  }

  void _seekTo(double value) {
    final position = value * _controller.value.duration.inMilliseconds;
    _controller.seekTo(Duration(milliseconds: position.toInt()));
  }

  void _openFullScreen(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => FullScreenVideoPage(controller: _controller),
      ),
    );
  }

  void _replay() {
    setState(() {
      _controller.seekTo(Duration.zero);
      _controller.play();
      _isPlaying = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(
        '操作流程',
        style: TextStyle(color: Colors.black),
      ),
      content: SizedBox(
        width: 640 * 0.5,
        height: 360 * 0.5 + 80,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AspectRatio(
                aspectRatio: _controller.value.aspectRatio,
                child: VideoPlayer(_controller),
              ),
              const SizedBox(height: 10),
              // 进度条
              Slider(
                value: _progress,
                min: 0.0,
                max: 1.0,
                onChanged: _seekTo,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  IconButton(
                    icon: Icon(_isPlaying ? Icons.pause : Icons.play_arrow),
                    onPressed: _playPause,
                  ),
                  IconButton(
                    icon: const Icon(Icons.replay),
                    onPressed: _replay,
                  ),
                  IconButton(
                    icon: const Icon(Icons.fullscreen),
                    onPressed: () => _openFullScreen(context),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [],
    );
  }
}

class FullScreenVideoPage extends StatelessWidget {
  final VideoPlayerController controller;

  const FullScreenVideoPage({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: const Text('appTitle').tr(),
          flexibleSpace: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black,
                  Colors.black,
                ],
              ),
            ),
          ),
          leading: IconButton(
            icon: Icon(
              Platform.isAndroid ? Icons.arrow_back : Icons.arrow_back_ios,
            ),
            onPressed: () {
              Navigator.of(context).pop();
            },
          ),
          centerTitle: true,
          actions: []),
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTap: () => Navigator.of(context).pop(),
        child: Container(
          height: 1280.h - 56,
          child: Center(
            child: AspectRatio(
              aspectRatio: controller.value.aspectRatio,
              child: VideoPlayer(controller),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    // 退出全屏时恢复状态栏和导航栏
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  }
}
