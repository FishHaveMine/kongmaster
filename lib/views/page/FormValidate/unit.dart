/*
 * @Author: FishHaveMine 751174479@qq.com
 * @Date: 2023-03-10 14:51:39
 * @LastEditors: FishHaveMine 751174479@qq.com
 * @LastEditTime: 2023-11-14 09:22:00
 * @FilePath: /kong_matser/lib/views/page/FormValidate/unit.dart
 * @Description: 这是默认设置,请设置`customMade`, 打开koroFileHeader查看配置 进行设置: https://github.com/OBKoro1/koro1FileHeader/wiki/%E9%85%8D%E7%BD%AE
 */
///数组转字符串
String getTaskScreen(List list) {
  String str = '';
  list.forEach((f) {
    if (str == '') {
      str = "$f";
    } else {
      str = "$str" "." "$f";
    }
  });
  return str;
}

String? validateip(value, limit) {
  if (value == null || value.isEmpty) {
    return '输入不能为空';
  }
  RegExp exp = RegExp(
      r'^((2((5[0-5])|([0-4]\d)))|([0-1]?\d{1,2}))(\.((2((5[0-5])|([0-4]\d)))|([0-1]?\d{1,2}))){3}$');
  if (limit == 5) {
    exp = RegExp(
        r'^((2((5[0-5])|([0-4]\d)))|([0-1]?\d{1,2}))(\.((2((5[0-5])|([0-4]\d)))|([0-1]?\d{1,2}))){5}$');
  }
  bool matched = exp.hasMatch(value);
  if (!matched) {
    return '请输入正确格式';
  }
  return null;
}

String? validateLength(value, int limit) {
  if (value == null || value.isEmpty) {
    return '输入不能为空';
  }
  if (value.length > limit) {
    return '输入不能超过' + limit.toString() + '字节';
  }
  return null;
}

String? validatePhone(value) {
  if (value == null || value.isEmpty) {
    return '输入不能为空';
  }
  final RegExp regExp = RegExp(r'^1[3-9]\d{9}$');
  bool matched = regExp.hasMatch(value);
  if (!matched) {
    return '请输入正确格式';
  }
  return null;
}


String? validateNumber(value) {
  if (value == null || value.isEmpty) {
    return '输入不能为空';
  }
  RegExp exp = RegExp(r'^-?[1-9]\d*$');
  bool matched = exp.hasMatch(value);
  if (!matched) {
    return '请输入正确格式';
  }
  return null;
}


String? validateEmpty(value) {
  if (value == null || value.isEmpty) {
    return '输入不能为空';
  }
  return null;
}


String? validateAddress(value,addressList) {
  if (value == null || value.isEmpty) {
    return '输入不能为空';
  }
  RegExp exp = RegExp(r'^-?[0-9]\d*$');
  bool matched = exp.hasMatch(value);
  if (!matched) {
    return '请输入正确格式';
  }

  if(addressList.indexOf(value) != -1) {
    return '输入地址重复';
  }
  return null;
}