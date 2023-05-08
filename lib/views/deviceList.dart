// Copyright 2019 The Flutter team. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
import 'package:flutter/material.dart';

// ignore: depend_on_referenced_packagess
class deviceListPage extends StatefulWidget {
  final arguments;
  deviceListPage({this.arguments});

  @override
  State<deviceListPage> createState() => _HomeState();
}

class _HomeState extends State<deviceListPage> {
  @override
  Widget build(BuildContext context) {
    return Container(
      child: Text('deviceListPage'),
    );
  }
}
