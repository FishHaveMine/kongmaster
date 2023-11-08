/*
 * @Author: FishHaveMine 751174479@qq.com
 * @Date: 2023-06-02 17:13:35
 * @LastEditors: FishHaveMine 751174479@qq.com
 * @LastEditTime: 2023-11-02 15:40:43
 * @FilePath: /kong_matser/lib/views/testPage/svgPrint.dart
 * @Description: 这是默认设置,请设置`customMade`, 打开koroFileHeader查看配置 进行设置: https://github.com/OBKoro1/koro1FileHeader/wiki/%E9%85%8D%E7%BD%AE
 */
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as svgPrintui;
import 'package:image/image.dart' as img;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:path_provider/path_provider.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:xml/xml.dart';
import 'FreeScrollView.dart';
class svgPrint extends StatefulWidget {
  const svgPrint({super.key});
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
  List<line> lineList = [];
  List<geometry> geometryList = [];
  svgPrintui.Image? image = null;
  List<imageItem> imageAll = [];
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
  /**遍历文件夹，获取文件列表 */
  // _dirList() async {
  //   // >> To get paths you need these 2 lines
  //   final manifestContent = await rootBundle.loadString('AssetManifest.json');
  //   final Map<String, dynamic> manifestMap = json.decode(manifestContent);
  //   // >> To get paths you need these 2 lines
  //   final imagePaths = manifestMap.keys
  //       .where((String key) => key.contains('images/mxgraph/'))
  //       .where((String key) => key.contains('.svg'))
  //       .toList();
  //   for (var element in imagePaths) {
  //     String ImageName = Uri.decodeComponent(element);
  //     ByteData data = await rootBundle.load(ImageName);
  //     imageAll.add(imageItem(
  //         ImageName.replaceAll(RegExp(r'images/mxgraph/'), ''),
  //         data.buffer.asUint8List()));
  //   }
  //   setState(() {
  //     imageAll;
  //   });
  // }
  _getXML() async {
    var drawing = await rootBundle.loadString("assets/nfcJson/Drawing1.xml");
    final document = XmlDocument.parse(drawing);
    final main = document.getElement('mxGraphModel');
    if (main != null) {
      setState(() {
        pageWidth = double.parse(main.getAttribute('pageWidth').toString());
        pageHeight = double.parse(main.getAttribute('pageHeight').toString());
      });
      final rootmxCell = main.findAllElements('mxCell');
      for (var mxCell in rootmxCell) {
        final rootmxGeometry = mxCell.findAllElements('mxGeometry');
        String mxCellstyle = mxCell.getAttribute("style") ?? '';
        String mxCellid = mxCell.getAttribute("id") ?? '';
        String mxCellvalue = mxCell.getAttribute("value") ?? '';
        svgPrintui.Image? mxCellimage = null;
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
                      // mxCellvalue = element.replaceAll(
                      //     RegExp(r'image=stencils/svg/'),
                      //     'images/mxgraph/'); // 'résumé'
                      mxCellvalue = 'images/konglogo.png';
                    }
                  });
                  print("mxCellvalue:"+mxCellvalue);
                  mxCellimage = await loadImage(
                      mxCellvalue,
                      int.parse(mxGeometry.getAttribute("width").toString()),
                      int.parse(mxGeometry.getAttribute("height").toString()));
                  imageAll.add(imageItem(
                      mxCellvalue.replaceAll(RegExp(r'images/mxgraph/'), ''),
                      mxCellimage));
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
                  image: mxCellimage));
            }
          } catch (e) {}
        }
      }
      setState(() {
        lineList;
        geometryList;
        imageAll;
      });
      // final mxCell = root!.findAllElements('mxCell');
    }
  }
  @override
  void dispose() {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
    ]);
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return Container(
        width: contentWidth,
        height: contentHeight,
        padding: const EdgeInsets.all(0),
        color: Colors.white,
        child: FreeScrollView(
            onTap: (details) {},
            child: Container(
              width: pageWidth,
              height: pageHeight,
              child: imageAll.isNotEmpty
                  ? CustomPaint(
                      size: Size(pageWidth, pageHeight),
                      painter: MyChessBg(),
                      foregroundPainter:
                          BackgroundPainter(lineList, geometryList, imageAll),
                      child: Stack(
                        children: [
                          // Positioned(
                          //   child: GestureDetector(
                          //     onTap: () {
                          //       print("测试");
                          //     },
                          //     child: Text("测试"),
                          //   ),
                          //   left: 390,
                          //   top: 450,
                          // )
                        ],
                      ),
                    )
                  : Center(
                      child: Text('加载中'),
                    ),
            )));
  }
}
// 获取图片 本地为false 网络为true
Future<svgPrintui.Image> loadImage(
  var path,
  int width,
  int height,
) async {
  print(path + '  width:' + width + '  height:' + height);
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
  List<imageItem> imageAll;
  BackgroundPainter(this.lineList, this.geometryList, this.imageAll);
  @override
  Future<void> paint(Canvas canvas, Size size) async {
    canvas.drawColor(Color(0xFFF1F1F1), BlendMode.color);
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
            if (element.image != null) {
              canvas.drawImage(element.image as svgPrintui.Image,
                  Offset(element.x, element.y), Paint());
            }
            break;
          case 'text':
            svgPrintui.ParagraphBuilder paragraphBuilder =
                svgPrintui.ParagraphBuilder(svgPrintui.ParagraphStyle());
            paragraphBuilder.pushStyle(svgPrintui.TextStyle(
              color: Colors.black,
              fontSize: 14,
            ));
            paragraphBuilder.addText(element.value);
            svgPrintui.ParagraphConstraints paragraphConstraints =
                svgPrintui.ParagraphConstraints(width: element.width);
            svgPrintui.Paragraph paragraph = paragraphBuilder.build();
            paragraph.layout(paragraphConstraints);
            canvas.drawParagraph(paragraph, Offset(element.x, element.y));
            break;
          case 'ellipse':
            canvas.drawCircle(
                Offset(element.x + element.width / 2,
                    element.y + element.width / 2),
                element.width / 2,
                paint);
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
      ..color = Color.fromARGB(95, 199, 199, 199)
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
  svgPrintui.Image? image;
  String nodeId = '';
  double width;
  double height;
  geometry(this.x, this.y, this.width, this.height,
      {this.type = 'Rect',
      this.value = '',
      this.nodeId = '',
      this.image = null});
}
class imageItem {
  String name;
  svgPrintui.Image value;
  imageItem(this.name, this.value);
}
