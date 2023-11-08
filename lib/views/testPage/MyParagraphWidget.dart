/*
 * @Author: FishHaveMine 751174479@qq.com
 * @Date: 2023-08-25 10:59:12
 * @LastEditors: FishHaveMine 751174479@qq.com
 * @LastEditTime: 2023-11-02 15:39:23
 * @FilePath: /kong_matser/lib/views/testPage/MyParagraphWidget.dart
 * @Description: 这是默认设置,请设置`customMade`, 打开koroFileHeader查看配置 进行设置: https://github.com/OBKoro1/koro1FileHeader/wiki/%E9%85%8D%E7%BD%AE
 */
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/gestures.dart';
import 'dart:ui' as ui;
class MyParagraphWidget extends LeafRenderObjectWidget {
  final String text;
  MyParagraphWidget({required this.text});
  @override
  RenderObject createRenderObject(BuildContext context) {
    return MyParagraphRenderBox(text: text);
  }
}
class MyParagraphRenderBox extends RenderBox {
  final String text;
  late ui.Paragraph paragraph;
  late List<Rect> boxes;
  MyParagraphRenderBox({required this.text}) {
    _createParagraph();
  }
  void _createParagraph() {
    final paragraphBuilder = ui.ParagraphBuilder(
      ui.ParagraphStyle(
        textAlign: TextAlign.left,
        fontSize: 16,
        textDirection: TextDirection.ltr,
      ),
    );
    paragraphBuilder.pushStyle(ui.TextStyle(color: Colors.black));
    paragraphBuilder.addText(text);
    final paragraph = paragraphBuilder.build();
    paragraph.layout(ui.ParagraphConstraints(width: 100));
    this.paragraph = paragraph;
    boxes = paragraph.getBoxesForRange(0, text.length, boxHeightStyle: ui.BoxHeightStyle.tight, boxWidthStyle: ui.BoxWidthStyle.tight).cast<Rect>();
  }
  @override
  void performLayout() {
    size = Size(100, paragraph.height);
  }
  @override
  void paint(PaintingContext context, Offset offset) {
    context.canvas.drawParagraph(paragraph, offset);
  }
  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    for (int i = 0; i < boxes.length; i++) {
      if (boxes[i].contains(position)) {
        result.add(BoxHitTestEntry(this, position));
        return true;
      }
    }
    return false;
  }
  @override
  void handleEvent(PointerEvent event, BoxHitTestEntry entry) {
    if (event is PointerDownEvent) {
      for (int i = 0; i < boxes.length; i++) {
        if (boxes[i].contains(event.localPosition)) {
          print('Clicked on element $i');
          break;
        }
      }
    }
  }
}