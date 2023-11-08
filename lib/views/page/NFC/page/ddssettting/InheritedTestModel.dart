//模型数据
import 'package:flutter/material.dart';

class InheritedTestModel {
  final int step;
  const InheritedTestModel(this.step);
}

//哨所（自定义InheritedWidget类）
class InheritedContext extends InheritedWidget {
  //构造函数
  InheritedContext(
      {Key? key,
      required this.inheritedTestModel,
      required this.increment,
      required this.reduce,
      required this.setStep,
      required this.finish,
      required Widget child})
      : super(key: key, child: child);

  //变量
  final InheritedTestModel inheritedTestModel;
  final Function() increment;
  final Function() reduce;
  final Function(int value) setStep;
  final Function() finish;

  //静态方法
  static InheritedContext? of(BuildContext context) {
    InheritedContext? contexts =
        context.dependOnInheritedWidgetOfExactType<InheritedContext>();
    return context.dependOnInheritedWidgetOfExactType<InheritedContext>();
  }

  //是否重建取决于Widget组件是否相同
  @override
  bool updateShouldNotify(InheritedContext oldWidget) {
    return inheritedTestModel != oldWidget.inheritedTestModel;
  }
}
