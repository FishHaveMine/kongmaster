import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

confirmDialog(BuildContext context, String tiptitle, String tipcontent,
    VoidCallback submitFunction) {
  // set up the buttons
  Widget cancelButton = TextButton(
    child: const Text("determine").tr(),
    onPressed: () {
      submitFunction();
      Navigator.pop(context);
    },
  );
  Widget continueButton = TextButton(
    child: const Text("cancel").tr(),
    onPressed: () {
      Navigator.pop(context);
    },
  );

  // set up the AlertDialog
  CupertinoAlertDialog alert = CupertinoAlertDialog(
    title: Text(tiptitle),
    content: Text(tipcontent),
    actions: [
      cancelButton,
      continueButton,
    ],
  );

  // show the dialog
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return alert;
    },
  );
}

Future<bool> divConfirmDialog(
  context, {
  confirmTitle: '',
  confirmDescription: '',
  confirmWidget: null,
  cancelText: 'cancel',
  confirmText: 'determine',
}) async {
  AlertDialog alert = AlertDialog(
    title: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(confirmTitle),
    ]),
    titlePadding: const EdgeInsets.fromLTRB(15, 15, 0, 0), // 标题外间距
    // 标题样式 TextStyle
    titleTextStyle: const TextStyle(
      color: Color.fromRGBO(38, 38, 38, 1),
      fontSize: 18,
    ),
    contentPadding: const EdgeInsets.all(15), // 内容外间距
    // 内容样式 TextStyle
    contentTextStyle: const TextStyle(
      color: Color.fromRGBO(38, 38, 38, 1),
      fontSize: 16,
    ),
    elevation: 0,
    // 内容控件
    content: confirmWidget ??
        SizedBox(
          width: 320.w,
          height: 50,
          child: Center(
            child: Text(
              confirmDescription,
              textAlign: TextAlign.center,
            ),
          ),
        ),

    backgroundColor: Colors.white, // 背景色

    actionsPadding: const EdgeInsets.fromLTRB(15, 15, 15, 15), // 事件子控件间距
    // 事件子控件
    actions: [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          SizedBox(
              width: 130.w - 10, // 宽度值必须设置为double.infinity
              height: 48,
              child: ElevatedButton(
                  style: ButtonStyle(
                      backgroundColor: MaterialStateProperty.all(Colors.white),
                      side: MaterialStateProperty.all(BorderSide(
                          width: 1,
                          color: Theme.of(context).colorScheme.secondary)),
                      //定义文本的样式 这里设置的文本颜色，但是是不会起作用的
                      textStyle: MaterialStateProperty.all(const TextStyle(
                          fontSize: 16, color: Color(0xFF12507B))),
                      foregroundColor: MaterialStateProperty.all(
                          Theme.of(context).colorScheme.secondary),
                      // 设置按钮圆角大小
                      shape: MaterialStateProperty.all(
                          const RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.all(Radius.circular(8))))),
                  onPressed: () {
                    try {
                      Navigator.of(context).pop(false);
                    } catch (e) {}
                  },
                  child: Text(tr(cancelText).toUpperCase()))),
          SizedBox(
              width: 130.w - 10, // 宽度值必须设置为double.infinity
              height: 48,
              child: ElevatedButton(
                  style: ButtonStyle(
                      backgroundColor: MaterialStateProperty.all(
                          Theme.of(context).colorScheme.secondary),
                      //定义文本的样式 这里设置的文本颜色，但是是不会起作用的
                      textStyle: MaterialStateProperty.all(
                          const TextStyle(fontSize: 14)),
                      // 设置按钮圆角大小
                      shape: MaterialStateProperty.all(
                          const RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.all(Radius.circular(8))))),
                  onPressed: () {
                    // Navigator.of(context).pushNamed('/ddsHome');
                    // Navigator.pushAndRemoveUntil(context,
                    //   MaterialPageRoute(builder: (BuildContext context) => ddsHome()),
                    //   ModalRoute.withName('/ddsHome'),
                    // );
                    try {
                      Navigator.of(context).pop(true);
                    } catch (e) {}
                  },
                  child: Text(tr(confirmText).toUpperCase()).tr()))
        ],
      )
    ],
    // shape 形状
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(15),
      side: const BorderSide(
        color: Colors.transparent,
        width: 1,
      ),
    ),
  );
  ;
  bool isback = await showDialog(
    context: context,
    builder: (BuildContext context) {
      return alert;
    },
  );

  return isback;
}

Future<bool> divTipConfirmDialog(
  context, {
  confirmTitle: '',
  confirmDescription: '',
  confirmText: 'determine',
}) async {
  AlertDialog alert = AlertDialog(
    title: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(confirmTitle),
    ]),
    titlePadding: const EdgeInsets.fromLTRB(15, 15, 0, 0), // 标题外间距
    // 标题样式 TextStyle
    titleTextStyle: const TextStyle(
      color: Color.fromRGBO(38, 38, 38, 1),
      fontSize: 18,
    ),
    contentPadding: const EdgeInsets.all(15), // 内容外间距
    // 内容样式 TextStyle
    contentTextStyle: const TextStyle(
      color: Color.fromRGBO(38, 38, 38, 1),
      fontSize: 16,
    ),
    elevation: 0,
    // 内容控件
    content: SizedBox(
      width: 320.w,
      height: 50,
      child: Center(
        child: Text(
          confirmDescription,
          textAlign: TextAlign.center,
        ),
      ),
    ),

    backgroundColor: Colors.white, // 背景色

    actionsPadding: const EdgeInsets.fromLTRB(15, 15, 15, 15), // 事件子控件间距
    // 事件子控件
    actions: [
      SizedBox(
          width: double.infinity, // 宽度值必须设置为double.infinity
          height: 48,
          child: ElevatedButton(
              style: ButtonStyle(
                  backgroundColor: MaterialStateProperty.all(
                      Theme.of(context).colorScheme.secondary),
                  //定义文本的样式 这里设置的文本颜色，但是是不会起作用的
                  textStyle:
                      MaterialStateProperty.all(const TextStyle(fontSize: 14)),
                  // 设置按钮圆角大小
                  shape: MaterialStateProperty.all(const RoundedRectangleBorder(
                      borderRadius: BorderRadius.all(Radius.circular(8))))),
              onPressed: () {
                // Navigator.of(context).pushNamed('/ddsHome');
                // Navigator.pushAndRemoveUntil(context,
                //   MaterialPageRoute(builder: (BuildContext context) => ddsHome()),
                //   ModalRoute.withName('/ddsHome'),
                // );
                Navigator.of(context).pop(true);
              },
              child: Text(tr(confirmText).toUpperCase())))
    ],
    // shape 形状
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(15),
      side: const BorderSide(
        color: Colors.transparent,
        width: 1,
      ),
    ),
  );
  ;
  bool isback = await showDialog(
    context: context,
    builder: (BuildContext context) {
      return alert;
    },
  );

  return isback;
}
