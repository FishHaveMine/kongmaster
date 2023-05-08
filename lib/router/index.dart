import 'package:flutter/material.dart';
import '../views/home.dart';
import '../views/page/deviceConfig.dart';

final routesBase = {
  '/home': (context, {arguments}) => HomePage(arguments: arguments),
  // '/deviceConfig': (context, {arguments}) => RegisterFormGetx(),
};

var onGenerateRoute = (RouteSettings settings) {
  //String? 表示name为可空类型
  final String? name = settings.name;
  print(name);
  //Function? 表示pageContentBuilder为可空类型
  final Function? pageContentBuilder = routesBase[name];
  if (pageContentBuilder != null) {
    if (settings.arguments != null) {
      final Route route = MaterialPageRoute(
          builder: (context) =>
              pageContentBuilder(context, arguments: settings.arguments));
      return route;
    } else {
      final Route route =
          MaterialPageRoute(builder: (context) => pageContentBuilder(context));
      return route;
    }
  }
};
