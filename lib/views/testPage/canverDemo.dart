import 'dart:math';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
class svgDemo extends StatefulWidget {
  @override
  _svgDemoState createState() => _svgDemoState();
}
class _svgDemoState extends State<svgDemo> with TickerProviderStateMixin {
  ///结合动画
  late AnimationController _animationController =
      new AnimationController(vsync: this, duration: new Duration(seconds: 1))
        // 每一帧回调
        ..addListener(() {
          setState(() {
            _percentage = _percentage + 1;
          });
        });
  double _percentage = 0.0;
  ///结合手势
  List<Offset> _points = <Offset>[];
  Offset _center = Offset(100, 250);
  bool _inner = false;
  initState() {
    _animationController =
        new AnimationController(vsync: this, duration: new Duration(seconds: 1))
          // 每一帧回调
          ..addListener(() {
            setState(() {
              _percentage = _percentage + 1;
            });
          });
    _animationController.repeat();
    super.initState();
  }
  @override
  void reassemble() {
    _percentage = 0;
    _animationController.repeat();
    _points.clear();
    super.reassemble();
  }
  /// 通过assets路径，获取资源图片
  Future<ui.Image> load(String asset) async {
    ByteData data = await rootBundle.load(asset);
    ui.Codec codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
    ui.FrameInfo fi = await codec.getNextFrame();
    return fi.image;
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: Text('CustomPaint'),
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 30,
              color: Colors.red,
            ),
            Expanded(
              child: Stack(
                children: [
                  GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onPanDown: (DragDownDetails details) {
                      // 判断拖动点是否在圆内，如果是，拖动时更新圆心坐标
                      Offset localPosition = Offset(
                          details.localPosition.dx, details.localPosition.dy);
                      Offset center = _center ?? Offset(100, 250);
                      double radius = 40;
                      double interval = sqrt(
                          pow((localPosition.dx - center.dx), 2) +
                              pow((localPosition.dy - center.dy), 2));
                      if (interval <= radius) {
                        _inner = true;
                        print('触发点击事件');
                      }
                    },
                    onPanUpdate: (DragUpdateDetails details) {
                      // globalPosition：相对全局坐标系的位置(手机屏幕左上角为原点)
                      // localPosition：相对组件坐标系的位置(当前包裹组件左上角为原点)
                      Offset localPosition = Offset(
                          details.localPosition.dx, details.localPosition.dy);
                      if (_inner ?? false) {
                        // 拖动点在圆内，更新圆心坐标
                        _center = localPosition;
                      } else {
                        // 拖动点在圆外，更新面板点集
                        _points = List.from(_points)..add(localPosition);
                      }
                      //刷新面板点集_points和圆圈中心点_center
                      setState(() {});
                    },
                    onPanEnd: (DragEndDetails details) {
                      // add(null)，使绘制时松手手指到再次点击的两点不连接
                      // _points.add();
                      _inner = false;
                    },
                  ),
                  CustomPaint(
                    //size确定事件区域，如GestureDetector事件只能在范围内
                    size: Size(30, 60),
                    // painter：绘制的 backgroud 层
                    painter: BasicPainter(context),
                    // child：在 painter 层上绘制
                    child: Text('你好'),
                    // foregroundPainter：在 child 层上绘制
                    foregroundPainter:
                        BusinessPainter(_percentage, _points, _center),
                  ),
                ],
              ),
            ),
          ],
        ));
  }
}
/// 写在前面
/// 所有canvas操作都调用的native方法
/// 原点(0, 0)为控件左上角，
/// 宽x：右为正方向，高y：下为正方向
/// 顺时针是旋转正方向(即从x轴的正方向到y轴正方向)，和数学相反。
/// pi:圆周率，表示180度。
/// 界面尺寸单位是像素
/// CustomPainter展示的是静态时点的静态页面，如果想要实现动态效果(如动画，手势)需要通过setState更新
class BasicPainter extends CustomPainter {
  final BuildContext context;
  BasicPainter(this.context);
  Paint _paint = Paint()
        ..color = Colors.red //画笔颜色
        ..strokeWidth = 3 //画笔宽度
      // ..isAntiAlias = true //是否抗锯齿
      // ..style = PaintingStyle.fill //绘画风格，默认为填充
      // ..invertColors = true//图像颜色反转
      // ..colorFilter = ColorFilter.mode(Colors.blueAccent, BlendMode.exclusion) //颜色渲染模式，是混合模式
      // ..maskFilter = MaskFilter.blur(BlurStyle.inner, 3.0) //模糊遮罩效果
      // ..filterQuality = FilterQuality.high //颜色渲染模式的质量
      // ..strokeCap = StrokeCap.round //末端处理 round:圆滑处理(延伸一小截圆形) square:延伸一小截矩形 butt:不延伸
      // ..strokeJoin=StrokeJoin.round  //拐角类型,仅影响多边形连线(Canvas.drawPath) round:圆角 miter:锐角 bevel:斜角
      ;
  // 该方法绘制自定义的效果
  // 所有canvas操作都调用到native方法
  // canvas:画布
  // size:CustomPaint构造方法传入,决定绘制区域宽高
  @override
  void paint(Canvas canvas, Size size) {
    ///绘制点
    var points1 = [
      Offset(size.width / 2, size.height / 2),
      Offset(size.width, size.height),
      Offset(size.width * 2, size.height * 2),
    ];
    canvas.drawPoints(ui.PointMode.points, points1, _paint);
    var points2 = [
      // 原点(0, 0)为控件左上角
      Offset(0, 0),
      Offset(100, 100),
      Offset(100, 300), //被忽略
    ];
    _paint.color = Colors.black;
    //PointMode.lines只2个点有效，后面参数被忽略
    canvas.drawPoints(ui.PointMode.lines, points2, _paint);
    var points3 = [
      Offset(100, 100),
      Offset(200, 100),
      Offset(100, 50),
    ];
    _paint.color = Colors.blueAccent;
    //PointMode.polygon N个点连成线
    canvas.drawPoints(ui.PointMode.polygon, points3, _paint);
    //分割线
    var separate1 = [
      Offset(0, 150),
      Offset(MediaQuery.of(context).size.width, 150),
    ];
    _paint.color = Colors.black;
    canvas.drawPoints(ui.PointMode.lines, separate1, _paint);
    ///绘制形状
    _paint
      ..style = PaintingStyle.fill
      ..color = Colors.green;
    //绘制圆形。第二个参数半径
    canvas.drawCircle(Offset(150, 200), 20, _paint);
    //绘制椭圆。两个坐标点，左上右下。Rect是正方形则绘制圆形
    canvas.drawOval(Rect.fromLTRB(200, 170, 300, 220), _paint);
    // canvas.drawOval(Rect.fromLTRB(200, 200, 300, 300), _paint);
    // 矩形确定的几种方式：下列等效
    // fromCenter：确定矩形。第一值是中心点坐标，参数2宽，参数3高
    // Rect rect = Rect.fromCenter(center: Offset(60, 250), width: 80, height: 100);
    // fromCircle：确定正方形。center：中心点，radius：边长一半
    // Rect rect= Rect.fromCircle(center: Offset(60, 250),radius: 40);
    // fromLTRB：确定矩形。前两个值对应左上角的xy坐标，后两个值对应右小角xy坐标
    // Rect rect= Rect.fromLTRB(20, 200, 100, 300);
    // fromPoints：确定矩形。两参数分别为左上角和右下角的点坐标
    // Rect rect = Rect.fromPoints(Offset(20, 200), Offset(100, 300),);
    // fromLTWH：确定矩形。前两个值是左上角坐标，参数3宽，参数4高
    // Rect rect = Rect.fromLTWH(20, 200, 80, 100);
    // Offset&Size：确定矩形。Offset是左上角坐标，Size是宽高
    // Rect rect = Offset(20, 200) & Size(80, 100);
    // 绘制圆弧。重要：pi:圆周率，180度。顺时针是正方向，和数学相反。
    // drawArc(Rect rect, double startAngle, double sweepAngle, bool useCenter, Paint paint)
    // rect：Rect.fromLTRB确定绘制范围。矩形中心点是绘制圆心。
    // startAngle：从哪开始绘制。sweepAngle：绘制多少角度。useCenter：是否和中心相连
    // 解释：以rect中心为原点，startAngle确定绘制起始方向，sweepAngle确定绘制的弧度
    Rect rect = Offset(20, 200) & Size(80, 100);
    canvas.drawArc(rect, pi / 2, pi / 2, false, _paint);
    canvas.drawArc(rect, pi / 2, -pi / 2, false, _paint);
    canvas.drawArc(rect, -pi / 2, -pi / 2, false, _paint);
    canvas.drawArc(rect, -pi / 2, pi / 2, true, _paint);
    //中心点
    canvas.drawPoints(
        ui.PointMode.points,
        [
          Offset(60, 250),
        ],
        _paint);
    //左上角
    canvas.drawPoints(
        ui.PointMode.points,
        [
          Offset(20, 200),
        ],
        _paint);
    //右下角
    canvas.drawPoints(
        ui.PointMode.points,
        [
          Offset(100, 300),
        ],
        _paint);
    // 圆角矩形几种方式
    // fromLTRBR/fromRectAndRadius：最后一个参数是圆角半径
    // RRect rRect = RRect.fromLTRBR(120, 230, 160, 300, Radius.circular(10));
    // RRect rRect = RRect.fromRectAndRadius(Rect.fromLTRB(120, 230, 160, 300), Radius.circular(10));
    // fromLTRBAndCorners：可以分别设置四个角的半径
    // RRect rRect = RRect.fromLTRBAndCorners(120, 230, 160, 300, topLeft: Radius.circular(10),);
    // fromLTRBXY：最后两个参数XY确定的是椭圆弧度，不是半径相同的圆弧
    // RRect rRect = RRect.fromLTRBXY(120, 230, 160, 300, 20, 10);
    // 绘制圆角矩形
    RRect rRect = RRect.fromLTRBAndCorners(
      120,
      230,
      160,
      300,
      topLeft: Radius.circular(10),
    );
    canvas.drawRRect(rRect, _paint);
    // 绘制颜色,画布上的所有颜色均会被混合叠加
    // 全局置灰
    // canvas.drawColor(Colors.grey, BlendMode.color);
    //绘制图像
    // drawImage(Image image, Offset offset, Paint paint)
    // 注意这里的image是ui包里的，而非material包。留意image生成方式
    // offset:图像左上角点
    // canvas.drawImage(image, Offset(200, 250), _paint);
    // drawImageRect(Image image, Rect src, Rect dst, Paint paint)
    // src：截取图像显示部分，dst：确定图像显示区域
    // src确定的部分会在dst确定的范围内平铺
    var separate2 = [
      Offset(0, 310),
      Offset(MediaQuery.of(context).size.width, 310),
    ];
    _paint.color = Colors.black;
    canvas.drawPoints(ui.PointMode.lines, separate2, _paint);
    ///绘制路径
    // moveTo起始点（没有默认起始点是0，0），lineTo途径点（只有1个是线段）
    // close闭合，不调用则开口
    _paint.style = PaintingStyle.stroke;
    var path = Path()
      ..moveTo(30, 350)
      ..lineTo(80, 400)
      ..lineTo(30, 400)
      ..close();
    canvas.drawPath(path, _paint);
    //reset:重新适用参数，取消之前对path的设置
    //如果不reset，界面上所有已绘制过的path都共用_paint新设置的参数。
    path.reset();
    _paint.color = Colors.blueAccent;
    //二阶贝塞尔曲线arcTo
    path.moveTo(100, 380);
    rect = Rect.fromCircle(center: Offset(80, 450), radius: 60);
    //arcTo(Rect rect, double startAngle, double sweepAngle, bool forceMoveTo)
    //以rect中心为原点，矩形边长/2为半径，从起点startAngle绘制sweepAngle弧度的弧线。
    //forceMoveTo:true,启动新路径,忽略设置的moveTo。false,原moveTo点和绘制起点相连接
    path.arcTo(rect, 0, pi, false);
    //path绘制圆
    rect = Rect.fromCircle(center: Offset(80, 450), radius: 30);
    //绘制圆。无效，可能是把0和pi*2看成1个点了！！！
    // path.arcTo(rect, 0, pi * 2, true);
    //绘制圆。有效
    path.arcTo(rect, 0, 3.14 * 2, true);
    _paint.style = PaintingStyle.stroke;
    canvas.drawPath(path, _paint);
    //三阶贝塞尔曲线cubicTo
    //cubicTo(double x1, double y1, double x2, double y2, double x3, double y3)
    //定点(x3,y3)，控制点(x1,y1)和(x2, y2)。
    //调用cubicTo前一般先moveTo(x0,y0)确认起始点。
    //起点(x0,y0)，终点(x3,y3),
    //(x1,y1)指示起点切线方向，(x2,y2)指示终点切线方向。(x1,y1)和(x2,y2)要在绘制路径范围内。
    path.reset();
    //确定桃心顶部中间点
    path.moveTo(200, 350);
    //画桃心左半边
    path.cubicTo(150, 320, 150, 380, 200, 400);
    //回到桃心顶部中间点
    path.moveTo(200, 350);
    //画桃心右半边
    path.cubicTo(250, 320, 250, 380, 200, 400);
    //上色填充
    _paint.style = PaintingStyle.fill;
    _paint.color = Colors.red;
    canvas.drawPath(path, _paint);
  }
  //是否需要重绘。通常在当前实例和旧实例属性不一致时返回true
  @override
  bool shouldRepaint(BasicPainter oldDelegate) {
    return this != oldDelegate;
  }
}
class BusinessPainter extends CustomPainter {
  //结合动画
  final double percentage;
  //结合手势
  final List<Offset> points;
  final Offset center;
  BusinessPainter(
    this.percentage,
    this.points,
    this.center,
  );
  Paint _paint = Paint()
    ..color = Colors.red
    ..strokeWidth = 3
    ..style = PaintingStyle.stroke;
  @override
  void paint(Canvas canvas, Size size) {
    /// painter跟动画结合
    // 动画绘制原理:逐帧绘制,每变换一帧绘制一部分
    // 下一帧绘制时其实把上一帧的覆盖了
    // 这里实现圆圈绘制。奇数化圈,偶数画圆
    bool useCenter = false;
    if ((percentage ~/ 360).isOdd) {
      _paint.style = PaintingStyle.fill;
      useCenter = true;
    } else {
      _paint.style = PaintingStyle.stroke;
      useCenter = false;
    }
    Rect rect = Rect.fromCircle(center: center ?? Offset(100, 250), radius: 40);
    canvas.drawArc(
        rect, 0, 2 * pi * (percentage % 360 / 360), useCenter, _paint);
    /// painter跟手势结合
    // 这里实现画板功能。原理是通过手势监听将滑动时的坐标点存起来，然后通过划线绘制出来
    for (int i = 0; i < points.length - 1; i++) {
      if (points[i] != null && points[i + 1] != null)
        canvas.drawLine(points[i], points[i + 1], _paint);
    }
    /// 实现点击事件
    // 也需要跟手势结合实现。原理是通过判断按下点是不是在绘制区域内，是的话进行操作
  }
  @override
  bool shouldRepaint(BusinessPainter oldDelegate) {
    return oldDelegate.points != points;
  }
}
