/*
 * @Author: FishHaveMine 751174479@qq.com
 * @Date: 2023-03-09 10:56:01
 * @LastEditors: FishHaveMine 751174479@qq.com
 * @LastEditTime: 2023-10-30 17:53:11
 * @FilePath: /kong_matser/lib/views/page/NFC/nfcConfig/page/com/configType.dart
 * @Description: 这是默认设置,请设置`customMade`, 打开koroFileHeader查看配置 进行设置: https://github.com/OBKoro1/koro1FileHeader/wiki/%E9%85%8D%E7%BD%AE
 */
Map<String, List<String>> ToggleSwitchLable = {
  'on': ["关闭", "开启"],
  'mo': ["AP模式", "STA模式"],
  'bE': ["禁用", "启用"],
  'dp': ["禁用", "启用"],
  'dhcp': ["禁用", "启用"],
  'py': ["disable", "even", "odd"],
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
  'TR': ['不使能','使能']
};
