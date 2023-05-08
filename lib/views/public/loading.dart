import 'package:flutter/material.dart';

class Loading extends StatelessWidget {
  Loading({required this.showDialogText});
  String showDialogText;
  @override
  Widget build(BuildContext context) {
    return new Material(
      type: MaterialType.transparency,
      child: new Center(
        child: new SizedBox(
          width: 120.0,
          height: 120.0,
          child: new Container(
            decoration: ShapeDecoration(
              color: Color(0xffffffff),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.all(
                  Radius.circular(8.0),
                ),
              ),
            ),
            child: new Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                new Padding(
                  padding: const EdgeInsets.only(
                    top: 20.0,
                  ),
                  child: new CircularProgressIndicator(
                    valueColor: new AlwaysStoppedAnimation(Color(0xffAA1F52))),
                ),
                new Padding(
                  padding: const EdgeInsets.only(
                    top: 10.0,
                  ),
                  child: new Text(
                    showDialogText,
                    style: TextStyle(
                      fontSize: 16.0,
                      color: Colors.black,
                      height: 2.5,
                      letterSpacing: 0.7,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    ;
  }
}

void showLoading(BuildContext context, {required String showDialogText}) {
  showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return new Loading(showDialogText: showDialogText);
      });
}
