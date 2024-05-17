/*
 * @Author: FishHaveMine 751174479@qq.com
 * @Date: 2023-03-09 10:56:01
 * @LastEditors: FishHaveMine 751174479@qq.com
 * @LastEditTime: 2024-04-19 15:20:46
 * @FilePath: /kong_matser/lib/views/page/NFC/nfcConfig/page/com/configType.dart
 * @Description: 这是默认设置,请设置`customMade`, 打开koroFileHeader查看配置 进行设置: https://github.com/OBKoro1/koro1FileHeader/wiki/%E9%85%8D%E7%BD%AE
 */

//  en  int  是  RW  内部PID使能, 布尔0/1，1开启、0关闭
//   p  double  是  RW  比例增益
//   i  double  是  RW  积分增益
//   d  double  是  RW  微分增益
//   UL  double  是  RW  最大值
//   LL  double  是  RW  最小值
//   DB  double  是  RW  死区
//   intV  int  是  RW  运算间隔, 单位秒
//   dir  int  是  RW  运算方向, 布尔0/1，1反向，0正向
//   setV  double  是  RW  目标设定值
//   aiLiEn  bool  是  RW  AI线性变换, 布尔0/1，1使能、0不使能
//   aiLiV  double  是  RW  AI显示值
//   aiMax  double  是  RW  AI最大值
//   aiMin  double  是  RW  AI最小值
//   aoLiEn  bool  是  RW  AO线性变换, 布尔0/1，1使能、0不使能
//   aoLiV  double  是  RW  AO显示值
//   aoMax  double  是  RW  AO最大值
//   aoMin  double  是  RW  Ao最小值

import 'package:flutter/services.dart';
import '../../../page/ddssettting/page/unit.dart';
const disableKey = [
  "sn",
  "version",
  "model",
  "ver",
  "msgversion",
  "ai5",
  "di1",
  "di2",
  "di3",
  "di4",
  "err",
  "ai",
  "temp",
  "humi",
  "mac"
];
var passKey = [
  "uptime",
  "upflag",
  "kongbus",
  "wr",
];

Map<String, List<String>> ToggleSwitchLable = {
  'on': ["关闭", "开启"],
  'mo': ["AP模式", "STA模式"],
  'bE': ["禁用", "启用"],
  'dp': ["禁用", "启用"],
  'dhcp': ["禁用", "启用"],
  'py': ["无校验", "奇校验", "偶校验"],
  'am': [
    "不加密",
    "WIFI_AUTH_WEP",
    /**< authenticate mode : WEP */
    "WIFI_AUTH_WPA_PSK",
    /**< authenticate mode : WPA_PSK */
    "WIFI_AUTH_WPA2_PSK",
    /**< authenticate mode : WPA2_PSK */
    "WIFI_AUTH_WPA_WPA2_PSK",
    /**< authenticate mode : WPA_WPA2_PSK */
    "WIFI_AUTH_WPA2_ENTERPRISE",
    /**< authenticate mode : WPA2_ENTERPRISE */
    "WIFI_AUTH_WPA3_PSK",
    /**< authenticate mode : WPA3_PSK */
    "WIFI_AUTH_WPA2_WPA3_PSK",
    /**< authenticate mode : WPA2_WPA3_PSK */
    "WIFI_AUTH_WAPI_PSK",
    /**< authenticate mode : WAPI_PSK */
    "WIFI_AUTH_MAX"
  ],
  'lk': ["不锁定", "锁定"],
  'bg': ["黑底白字", "白底黑字"],
  'tr': ['不使能','使能'],
  'TR': ['不使能','使能'],
  'forceEn': ["关闭", "开启"],
  'en': ["关闭", "开启"],
  'dir': ["正向", "反向"],
  'aiLiEn': ["不使能", "使能"],
  'aoLiEn': ["不使能", "使能"],
};

// ao	double	是	RW	模拟输出(AO)	输入范围：0~10  浮点
// forceTime	int	是	RW	强制保持时间(分钟)	输入范围：0~99 整数，0 一直有效, 1-99 为超时时间, 单位分钟
// forceEn	int	是	RW	强制输出	0 关闭 debug, 1 开启 
// enable	int	/	RW	内部PID使能
// kp	double	/	RW	比例增益	
// ki	double	/	RW	积分增益
// kd	double	/	RW	微分增益
// UL	double	/	RW	最大值
// LL	double	/	RW	最小值
// DB	double	/	RW	死区
// intv	int	/	RW	运算间隔
// mode	int	/	RW	运算方向
Map<String, List<Map<String, dynamic>>> seletOpByKey = {
  'bd':[
    {'label': '4800', 'name': '4800', 'value': '4800'},
    {'label': '9600', 'name': '9600', 'value': '9600'},
    {'label': '19200', 'name': '19200', 'value': '19200'},
    {'label': '38400', 'name': '38400', 'value': '38400'}
  ],
  'py':[
    {'label': '无校验', 'name': '无校验', 'value': '0'},
    {'label': '奇校验', 'name': '奇校验', 'value': '1'},
    {'label': '偶校验', 'name': '偶校验', 'value': '2'}
  ],
  'sb':[
    {'label': '一位停止位', 'name': '一位停止位', 'value': '1'},
    {'label': '两位停止位', 'name': '两位停止位', 'value': '2'},
  ],
  'DO7':[
    {'label': '断开', 'name': '断开', 'value': '0'},
    {'label': '导通', 'name': '导通', 'value': '1'},
  ],
  'mutiFunc':[
    {'label': '禁止', 'name': '禁止', 'value': '0'},
    {'label': 'DA', 'name': 'DA', 'value': '1'},
    {'label': '步进电机', 'name': '步进电机', 'value': '2'},
  ],
  'stepMotorType':[
    {'label': '未初始化', 'name': '未初始化', 'value': '0'},
    {'label': '4相4拍单4拍', 'name': '4相4拍单4拍', 'value': '1'},
    {'label': '4相4拍双4拍', 'name': '4相4拍双4拍', 'value': '2'},
    {'label': '4相8拍', 'name': '4相8拍', 'value': '3'},
  ],
};

Map<String, TextInputFormatter> limitByKey = {
  "rD":MinMaxTextInputIntFormatter(0, 1000),
  "rT":MinMaxTextInputIntFormatter(0, 1000),
  "AO6":MinMaxTextInputFormatter(0, 10),
  "ao":MinMaxTextInputFormatter(0, 10),
  "slaveAddr":MinMaxTextInputIntFormatter(1, 99),
  "forceTime":MinMaxTextInputIntFormatter(0, 99),
  "stepMotorFreq":MinMaxTextInputIntFormatter(1, 1000),
  "X8":MinMaxTextInputIntFormatter(0, 255),
  "X9":MinMaxTextInputIntFormatter(0, 255),
  "X10":MinMaxTextInputIntFormatter(0, 255),
  "X11":MinMaxTextInputIntFormatter(0, 255),
  "id": LengthLimitingTextInputFormatter(31),
  "dN": LengthLimitingTextInputFormatter(31),
  "bP":MinMaxTextInputIntFormatter(0, 65535),
  "bT":MinMaxTextInputIntFormatter(1, 300),
  "p":MinMaxTextInputFormatter(0, 65535),
  "i":MinMaxTextInputFormatter(0, 65535),
  "d":MinMaxTextInputFormatter(0, 65535),
  "DB":MinMaxTextInputFormatter(0, 65535),
  "intV":MinMaxTextInputIntFormatter(1, 1000),
  "stepMotorStep":MinMaxTextInputIntFormatter(-1000000000, 1000000000),
};