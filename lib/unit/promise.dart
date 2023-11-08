import 'dart:async';

class Promise{
  static final String FULFILLED = 'fulfilled';
  static final String REJECTED = 'rejected';

  /// 用于将多个 Future 实例，包装成一个新的 Future 实例。
  /// 不论成功失败，都返回结果
  static Future allSettled(Iterable<Future> futures) {
    List<dynamic> result = List.generate(futures.length, (index) => null);
    final completer = Completer();

    for (int i = 0; i < futures.length; i++) {
      futures.elementAt(i).then((value) {
        result[i] = {'status': FULFILLED, 'value': value};
      }).catchError((error) {
        result[i] = {'status': REJECTED, 'reason': error};
      }).whenComplete(() {
        if (result.every((element) => element != null)) {
          return completer.complete(result);
        }
      });
    }

    return completer.future;
  }
}
