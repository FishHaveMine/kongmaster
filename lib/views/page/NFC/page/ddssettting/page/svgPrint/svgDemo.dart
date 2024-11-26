/*
 * @Author: FishHaveMine 751174479@qq.com
 * @Date: 2023-06-02 17:13:35
 * @LastEditors: hanlf2 751174479@qq.com
 * @LastEditTime: 2024-11-25 11:27:46
 * @FilePath: /kong_matser/lib/views/testPage/svgPrint.dart
 * @Description: 这是默认设置,请设置`customMade`, 打开koroFileHeader查看配置 进行设置: https://github.com/OBKoro1/koro1FileHeader/wiki/%E9%85%8D%E7%BD%AE
 */
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui' as svgPrintui;
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:kong/views/page/NFC/page/ddssettting/inddexModel.dart';
import 'package:kong/views/page/NFC/page/ddssettting/page/svgPrint/com/tooptipButton.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:xml/xml.dart';
import '../../../../../../testPage/FreeScrollView.dart';
import '../../../../../../testPage/MyParagraphWidget.dart';
import 'com/unit.dart';

class svgPrint extends StatefulWidget {
  var editingDevice;
  svgPrint({super.key, required this.editingDevice});

  @override
  State<svgPrint> createState() => _svgPrintState();
}

class _svgPrintState extends State<svgPrint> {
  late final WebViewController _controller;
  bool isJsLoadComply = false;

  double contentWidth = 0;
  double contentHeight = 0;

  double pageWidth = 0;
  double pageHeight = 0;

  List<String> nodeListen = [];
  List<line> lineList = [];
  List<geometry> geometryList = [];
  List<geometry> imageList = [];
  List<geometry> textList = [];
  List<deviceObject> deviceObjectList = [];
  double scrollOffset = 0;
  final nodeValueController _nodeController = Get.put(nodeValueController());
  @override
  void initState() {
    super.initState();
    setState(() {
      contentWidth = svgPrintui.window.physicalSize.height;
      contentHeight = svgPrintui.window.physicalSize.width - 48 - 62;
    });
    SystemChrome.setPreferredOrientations([DeviceOrientation.landscapeLeft]);

    _getXML();
  }
@override
  void deactivate(){
    super.deactivate();
    _endDebug();
  }
  // 初始化参数信息配置项
  Map<String, String> _nodeID = {};
  Map<String, String> _nodeValue = {};
  late Timer _timer;
  _getNode() async {
    var flowObject = widget.editingDevice['json_str'];
    // var flowObject = json.decode(ddsflow);
    for (var element in flowObject) {
      if (element['monitor'] != null) {
      } else {
        _nodeID[element['name']] = element['id'];
        _nodeValue[element['id']] = "";
        _nodeValue[element['id'] + 'Key'] = element['id'];
        _nodeValue[element['id'] + 'Setting'] = "";
      }
    }
    _nodeController.updataNodeValue(_nodeValue);
  }

  _startDebug() {
    _endDebug();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _initTableInfo();
    });
  }

  _endDebug() {
    try {
      if (_timer != null && _timer.isActive) {
        _timer.cancel();
      }
    } catch (e) {}
  }

  //定时轮询数据
  _initTableInfo() async {
    try {
      print('svgDemo');
      var back = await todebug();
      if (back.data != null) {
        var nodeList = json.decode(back.data);
        nodeList['data'].forEach((data) => {_updataNode(data)});
      }
      // if (kDebugMode) {
      //   for (var name in nodeListen) {
      //     String mockData =
      //         '0|0|${_nodeID[name]}|1|0|${Random().nextDouble().toStringAsFixed(2)}';
      //     // print('name : $name    mockData: $mockData');
      //     _updataNode(mockData);
      //   }
      // } else {
      //   var back = await todebug();
      //   if (back.data != null) {
      //     var nodeList = json.decode(back.data);
      //     nodeList['data'].forEach((data) => {_updataNode(data)});
      //   }
      // }
    } catch (e) {
       _endDebug();
      // AwesomeDialog(
      //   context: context,
      //   animType: AnimType.SCALE,
      //   dialogType: DialogType.ERROR,
      //   dismissOnTouchOutside: false,
      //   body: const Padding(
      //     padding: EdgeInsets.all(15),
      //     child: Center(
      //       child: Text('获取实时数据接口异常'),
      //     ),
      //   ),
      //   title: '',
      //   desc: '',
      //   btnOkOnPress: () => {},
      // ).show();
    }
  }

  _updataNode(value) {
   try {
      var nodeValue = value.split('|');
    if (nodeValue.length == 6 &&
        _nodeValue[nodeValue[2]] != null &&
        _nodeValue[nodeValue[2]] != nodeValue[5]) {
        double? flexvalue = double.tryParse(nodeValue[5]);
        String getValue = flexvalue == null ? nodeValue[5] : flexvalue.toString();
      setState(() {
        _nodeValue[nodeValue[2]] = getValue;
        _nodeValue[nodeValue[2] + 'Key'] =
            nodeValue[2] + DateTime.now().toString();
      });
      _nodeController.updataNodeValue(_nodeValue);
    }
   } catch (e) {
     
   }
  }

/**读取文件 */
  _readFile(FileName) async {
    print('读取APP内存文件：${FileName}');
    var documentsDirectory = await getApplicationDocumentsDirectory();
    String path =
        '${documentsDirectory.path}${Platform.pathSeparator}NFCCONFIGDDSBase${Platform.pathSeparator}${FileName}';
    ;
    var send;
    var file = File(path);
    if (file.existsSync()) {
      String Code = '';
      List lines = await file.readAsLines();
      lines.forEach((element) {
        Code = Code + element;
      });
      try {
        send = Code;
      } catch (e) {
        print('读取APP内存文件：${FileName} 失败${e}');
      }
      return send;
    } else {
      return null;
    }
  }

  _getXML() async {
    await _getNode();
    // var xmlName = jsonDecode(widget.editingDevice);
    String flowName = widget.editingDevice['flowName'];
    var drawing = '';
    if(flowName != null) {
      drawing = await _readFile(flowName.replaceAll('.json', '.xml'));
    }else {
     drawing = await rootBundle.loadString("assets/nfcJson/Drawing1.xml");
    }
    final document = XmlDocument.parse(drawing);

    final main = document.getElement('mxGraphModel');
    if (main != null) {
      setState(() {
        pageWidth = double.parse(main.getAttribute('pageWidth').toString());
        pageHeight = double.parse(main.getAttribute('pageHeight').toString());
        print('pageWidth:${pageWidth}   pageHeight:${pageHeight}');
      });

      // /** 遍历 root 按第一层的元素来判断是否带有nodeid */
      // final root = main.findAllElements('root');
      // root.forEach((element) {
      //   print('root element: ${element}');
      // });
      nodeListen = [];
      lineList = [];
      geometryList = [];
      imageList = [];
      textList = [];
      deviceObjectList = [];
      for (XmlElement element in main.findAllElements("object")) {
        String label = element.getAttribute("label")!;
        String node = element.getAttribute("node")!;
        String nodeName = element.getAttribute("nodeName")!;
        node.split('/').forEach((nodeNameItem) {
          if (!nodeListen.contains(element)) nodeListen.add(nodeNameItem);
        });
        double height = 0;
        double width = 0;
        double y = 0;
        double x = 0;
        for (XmlElement mxCell in element.findAllElements('mxCell')) {
          for (XmlElement mxGeometry in element.findAllElements('mxGeometry')) {
            height = mxGeometry.getAttribute("height") != null
                ? double.parse(mxGeometry.getAttribute("height") as String)
                : 0;
            width = mxGeometry.getAttribute("width") != null
                ? double.parse(mxGeometry.getAttribute("width") as String)
                : 0;
            y = mxGeometry.getAttribute("y") != null
                ? double.parse(mxGeometry.getAttribute("y") as String)
                : 0;
            x = mxGeometry.getAttribute("x") != null
                ? double.parse(mxGeometry.getAttribute("x") as String)
                : 0;
          }
        }
        deviceObjectList
            .add(deviceObject(x, y, width, height, label, node, nodeName));
      }

      final rootmxCell = main.findAllElements('mxCell');
      for (var mxCell in rootmxCell) {
        String nodeId = mxCell.parent?.getAttribute('nodeid') ?? '';
        final rootmxGeometry = mxCell.findAllElements('mxGeometry');
        String mxCellstyle = mxCell.getAttribute("style") ?? '';
        String mxCellid = mxCell.getAttribute("id") ?? '';
        String mxCellvalue = mxCell.getAttribute("value") ?? '';
        int lineMax = 0;
        for (var mxGeometry in rootmxGeometry) {
          //存在 mxPoint 表示在元素是线段 style内 startArrow/endArrow 表示前后箭头
          var rootPoint = mxGeometry.findAllElements('mxPoint');
          try {
            if (rootPoint.isNotEmpty) {
              List<mxPoint> linePoint = []; //开始 结束节点
              List<mxPoint> arrayPoint = []; //拐弯节点
              for (var Point in rootPoint) {
                if (Point.getAttribute("x") != null) {
                  if (Point.getAttribute("as") != null) {
                    linePoint.add(mxPoint(
                        double.parse(Point.getAttribute("x").toString())
                            .truncateToDouble(),
                        double.parse(Point.getAttribute("y").toString())
                            .truncateToDouble()));
                  } else {
                    arrayPoint.add(mxPoint(
                        double.parse(Point.getAttribute("x").toString())
                            .truncateToDouble(),
                        double.parse(Point.getAttribute("y").toString())
                            .truncateToDouble()));
                  }
                }
              }
              if (linePoint.isNotEmpty) {
                lineList.add(line("线段${lineMax++}",
                    [linePoint[0], ...arrayPoint, linePoint[1]],
                    startArrow: mxCellstyle.indexOf('startArrow') != -1,
                    endArrow: mxCellstyle.indexOf('endArrow') != -1));
              }
            } else {
              List<String> statsList = mxCellstyle.split(';');
              String statsType = 'Rect'; //图形类型
              switch (statsList[0]) {
                case 'rounded=1':
                  statsType = 'RRect';
                  break;
                case 'text':
                  statsType = 'text';
                  textList.add(geometry(
                      double.parse(mxGeometry.getAttribute("x").toString())
                          .truncateToDouble(),
                      double.parse(mxGeometry.getAttribute("y").toString())
                          .truncateToDouble(),
                      double.parse(mxGeometry.getAttribute("width").toString())
                          .truncateToDouble(),
                      double.parse(mxGeometry.getAttribute("height").toString())
                          .truncateToDouble(),
                      type: statsType,
                      value: mxCellvalue,
                      nodeId: nodeId));
                  break;
                case 'ellipse':
                  statsType = 'ellipse';
                  break;
                case 'triangle':
                  statsType = 'triangle';
                  break;
                case 'image':
                  statsType = 'image';
                  statsList.forEach((element) {
                    if (element.indexOf('image=') != -1) {
                      mxCellvalue = element.replaceAll(
                          RegExp(r'image=stencils/png/'),
                          'images/mxgraph/'); // 'résumé'
                    }
                  });
                  // 图形元素
                  imageList.add(geometry(
                      double.parse(mxGeometry.getAttribute("x").toString())
                          .truncateToDouble(),
                      double.parse(mxGeometry.getAttribute("y").toString())
                          .truncateToDouble(),
                      double.parse(mxGeometry.getAttribute("width").toString())
                          .truncateToDouble(),
                      double.parse(mxGeometry.getAttribute("height").toString())
                          .truncateToDouble(),
                      type: statsType,
                      value: mxCellvalue,
                      nodeId: nodeId));
                  break;
                default:
              }
              // 图形元素
              geometryList.add(geometry(
                  double.parse(mxGeometry.getAttribute("x").toString())
                      .truncateToDouble(),
                  double.parse(mxGeometry.getAttribute("y").toString())
                      .truncateToDouble(),
                  double.parse(mxGeometry.getAttribute("width").toString())
                      .truncateToDouble(),
                  double.parse(mxGeometry.getAttribute("height").toString())
                      .truncateToDouble(),
                  type: statsType,
                  value: mxCellvalue,
                  nodeId: nodeId));
            }
          } catch (e) {}
        }
      }
      setState(() {
        lineList;
        imageList;
        textList;
        geometryList;
      });
      // final mxCell = root!.findAllElements('mxCell');
    }
    _startDebug();
  }

  @override
  void dispose() {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
    ]);
    super.dispose();
    _endDebug();
    try {
      _timer.cancel();
    } catch (e) {}
  }


  List<Widget> imageStack(imageList, textList) {
    List<Widget> back = [];
    for (var element in imageList) {
      try {
        String image = element.value.replaceAll(RegExp('.svg'), '.png');
        image = image.replaceAll(RegExp('顶面.png'), 'topMian.png');
        back.add(Positioned(
          left: element.x,
          top: element.y,
          child:
              Image.asset(image, width: element.width, height: element.height),
        ));
      } catch (e) {}
    }

    for (var element in textList) {
      try {
        print(element);
        back.add(Positioned(
          left: element.x,
          top: element.y,
          child: GestureDetector(
            onTap: () {
              print(element.nodeId + ':' + element.value);
            },
            child: Text(element.nodeId + ':' + element.value),
          ),
        ));
      } catch (e) {}
    }
    return back;
  }

  List<Widget> deviceObjectStack(deviceObjectList) {
    List<Widget> back = [];
    for (deviceObject element in deviceObjectList) {
      try {
        double countHeight =
            12 + 10 + 20 + element.node.split('/').length * 30 + 18;
        double itemHeight = countHeight > 300 ? 300 : countHeight;
        back.add(Positioned(
            left: element.x,
            top: element.y,
            child: Column(
              children: [
                TooptipButton(
                  nodeName: element.label,
                  tooltipContent: Container(
                    padding: EdgeInsets.all(10),
                    width: 200.0,
                    height: itemHeight,
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            element.nodeName,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18.0,
                            ),
                          ),
                          const Divider(
                            color: Colors.white,
                          ),
                          SizedBox(
                            height: element.node.split('/').length * 30,
                            child: ListView.builder(
                              padding: const EdgeInsets.only(top: 5),
                              itemCount: element.node.split('/').length,
                              itemBuilder: (BuildContext context, int index) {
                                return toopItem(
                                  node: element.node.split('/')[index],
                                  nodeID:
                                      _nodeID[element.node.split('/')[index]] ??
                                          '',
                                );
                              },
                            ),
                          )
                        ]),
                  ),
                )
              ],
            )));
      } catch (e) {}
    }
    return back;
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<nodeValueController>(
      builder: (_) => Scaffold(
          appBar: AppBar(
            title: const Text('ddssettting.svgPrint').tr(),
            leading: IconButton(
              padding: EdgeInsets.all(0),
              icon: Icon(Icons.arrow_back_ios_new),
              onPressed: () => Navigator.of(context).pop(),
            ),
            actions: [
              IconButton(
                  onPressed: () {
                    _getXML();
                  },
                  icon: const Icon(Icons.refresh))
            ],
          ),
          body: Container(
            child: Container(
                width: contentWidth,
                height: contentHeight,
                padding: const EdgeInsets.all(0),
                color: Colors.white,
                child: FreeScrollView(
                    onTap: (details) {},
                    child: Container(
                        width: pageWidth,
                        height: pageHeight,
                        child: CustomPaint(
                          size: Size(pageWidth, pageHeight),
                          painter: MyChessBg(),
                          foregroundPainter:
                              BackgroundPainter(lineList, geometryList),
                          child: Stack(
                            children: [
                              if (imageList.isNotEmpty || textList.isNotEmpty)
                                ...imageStack(imageList, textList),
                              if (deviceObjectList.isNotEmpty)
                                ...deviceObjectStack(deviceObjectList),
                            ],
                          ),
                        )))),
          )
          // body: NotificationListener<MyScrollNotification>(
          //     onNotification: (notification) {
          //       _handleButtonPressed(notification.scrollOffset.toString());
          //       return true;
          //     },
          //     child: Container(
          //         width: contentWidth,
          //         height: contentHeight,
          //         padding: const EdgeInsets.all(0),
          //         color: Colors.white,
          //         child: FreeScrollView(
          //             onTap: (details) {},
          //             child: Container(
          //                 width: pageWidth,
          //                 height: pageHeight,
          //                 child: CustomPaint(
          //                   size: Size(pageWidth, pageHeight),
          //                   painter: MyChessBg(),
          //                   foregroundPainter:
          //                       BackgroundPainter(lineList, geometryList),
          //                   child: Stack(
          //                     children: [
          //                       if (imageList.isNotEmpty || textList.isNotEmpty)
          //                         ...imageStack(imageList, textList),
          //                       if (deviceObjectList.isNotEmpty)
          //                         ...deviceObjectStack(deviceObjectList),
          //                     ],
          //                   ),
          //                 )))))
          ),
    );
  }
}

// 获取图片 本地为false 网络为true
Future<svgPrintui.Image> loadImage(
  var path,
  bool isUrl,
  int width,
  int height,
) async {
  ByteData data = await rootBundle.load(path);
  svgPrintui.Codec codec = await svgPrintui.instantiateImageCodec(
      data.buffer.asUint8List(),
      targetWidth: width,
      targetHeight: height);
  svgPrintui.FrameInfo fi = await codec.getNextFrame();
  return fi.image;
}

class BackgroundPainter extends CustomPainter {
  List<line> lineList;
  List<geometry> geometryList;
  int arrowLength = 2;
  BackgroundPainter(this.lineList, this.geometryList);

  @override
  Future<void> paint(Canvas canvas, Size size) async {
    // canvas.drawColor(Color(0xFFF1F1F1), BlendMode.color);
    if (lineList.length > 0) {
      for (var element in lineList) {
        List mxPointList = element.mxPointList;
        Paint paint = Paint()
          ..color = Colors.black
          ..style = PaintingStyle.stroke
          ..strokeWidth = arrowLength.toDouble();
        Path generatePath(double x, double y) {
          Path path = new Path();
          path.moveTo(x, y);
          if (mxPointList.length > 1) {
            for (int i = 1; i < mxPointList.length; i++) {
              path.lineTo(mxPointList[i].x, mxPointList[i].y);
            }
          }

          drawEnd(Index) {
            Rect zoneEnd = Rect.fromCenter(
                center: Offset(mxPointList[Index].x, mxPointList[Index].y),
                width: 6,
                height: 6);
            Offset p0End = zoneEnd.centerLeft;
            Offset p1End =
                zoneEnd.bottomCenter.translate(0, -zoneEnd.height * 0.8);
            Offset p2End = zoneEnd.centerRight;
            Offset p3End = zoneEnd.topCenter.translate(0, zoneEnd.height * 0.8);
            path
              ..moveTo(p0End.dx, p0End.dy)
              ..lineTo(p1End.dx, p1End.dy)
              ..lineTo(p2End.dx, p2End.dy)
              ..lineTo(p3End.dx, p3End.dy)
              ..close();
          }

          if (element.startArrow) {
            drawEnd(0);
          }
          if (element.endArrow) {
            drawEnd(mxPointList.length - 1);
          }

          return path;
        }

        canvas.drawPath(
            generatePath(mxPointList[0].x, mxPointList[0].y), paint);
      }
    }

    if (geometryList.length > 0) {
      for (var element in geometryList) {
        var paint = Paint()
          ..isAntiAlias = true
          ..strokeWidth = 1.0
          ..style = PaintingStyle.stroke
          ..color = Colors.black
          ..invertColors = false;

        switch (element.type) {
          case 'image':
            break;
          case 'text':
            // TextSpan span = TextSpan(
            //   style: const TextStyle(color: Colors.black, fontSize: 16.0),
            //   text: element.nodeId + ':' + element.value,
            //   recognizer: TapGestureRecognizer()
            //     ..onTap = () {
            //       // 添加点击事件处理逻辑
            //     },
            // );

            // TextPainter tp = TextPainter(
            //   text: span,
            //   textAlign: TextAlign.left,
            //   textDirection: TextDirection.ltr,
            //   maxLines: 2,
            // );

            // tp.layout(maxWidth: size.width);

            // tp.paint(canvas, Offset(element.x, element.y));
            break;
          case 'ellipse':
            // canvas.drawCircle(
            //     Offset(element.x + element.width / 2,
            //         element.y + element.width / 2),
            //     element.width / 2,
            //     paint);
            break;
          case 'triangle':
// 使用 Path绘制三角形
            Path trianglePath = Path();
// 空心绘制
            paint.style = PaintingStyle.stroke;

            trianglePath.moveTo(element.x - 30, 300);
            trianglePath.lineTo(element.x + 30, 300);
            trianglePath.lineTo(element.x, 352);
            trianglePath.lineTo(element.x - 30, 300);
            canvas.drawPath(trianglePath, paint);
            break;
          default:
            if (element.type == 'RRect' || element.type == 'Rect') {
              Rect rect = Rect.fromCenter(
                  center: Offset(element.x + element.width / 2,
                      element.y + element.height / 2),
                  height: element.height,
                  width: element.width);
              if (element.type == 'RRect') {
                RRect rrect =
                    RRect.fromRectAndRadius(rect, const Radius.circular(10.0));
                canvas.drawRRect(rrect, paint);
              } else {
                canvas.drawRect(rect, paint);
              }
            }
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}

class ForegroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {}

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}

///自定义棋盘背景类
class MyChessBg extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    var rect = Offset.zero & size;
    //画棋盘
    drawChessboard(canvas, rect, size);
    //画棋子
    // drawPieces(canvas, rect);
  }

  // 返回false, 后面介绍
  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;

  void drawChessboard(Canvas canvas, Rect rect, Size size) {
    //棋盘背景
    var paint = Paint()
      ..isAntiAlias = true
      ..style = PaintingStyle.fill //填充
      ..color = Colors.white;
    canvas.drawRect(rect, paint);

    //画棋盘网格
    paint
      ..style = PaintingStyle.stroke //线
      ..color = const Color.fromARGB(95, 199, 199, 199)
      ..strokeWidth = 1.0;

    //画横线
    for (int i = 0; i <= size.height / 30; ++i) {
      double dy = rect.top + 30 * i;
      canvas.drawLine(Offset(rect.left, dy), Offset(rect.right, dy), paint);
    }

    for (int i = 0; i <= size.width / 30; ++i) {
      double dx = rect.left + 30 * i;
      canvas.drawLine(Offset(dx, rect.top), Offset(dx, rect.bottom), paint);
    }
  }
}

class line {
  String name;
  bool endArrow = false;
  bool startArrow = false;
  List<mxPoint> mxPointList;
  line(this.name, this.mxPointList,
      {this.endArrow = false, this.startArrow = false});
}

class mxPoint {
  double x;
  double y;
  mxPoint(this.x, this.y);
}

class geometry {
  double x;
  double y;
  String type = 'Rect';
  String value = '';
  String nodeId = '';
  double width;
  double height;
  geometry(
    this.x,
    this.y,
    this.width,
    this.height, {
    this.type = 'Rect',
    this.value = '',
    this.nodeId = '',
  });
}

class imageItem {
  String name;
  ByteData data;
  imageItem(this.name, this.data);
}

class deviceObject {
  double x;
  double y;
  String label = '';
  String node = '';
  String nodeName = '';
  double width;
  double height;
  deviceObject(this.x, this.y, this.width, this.height, this.label, this.node,
      this.nodeName);
}

class toopItem extends StatefulWidget {
  String node;
  String nodeID;
  toopItem({super.key, required this.node, required this.nodeID});
  @override
  State<toopItem> createState() => _toopItemState();
}

class _toopItemState extends State<toopItem> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<nodeValueController>(
        builder: (_) => Padding(
              padding: const EdgeInsets.all(5),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(widget.node,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14.0,
                      )).tr(),
                  Text(_.nodeValue.value[widget.nodeID] ?? '--',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14.0,
                      ))
                ],
              ),
            ));
  }
}
