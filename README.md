<!--
 * @Author: FishHaveMine 751174479@qq.com
 * @Date: 2022-08-25 10:25:23
 * @LastEditors: FishHaveMine 751174479@qq.com
 * @LastEditTime: 2024-02-22 14:55:16
 * @FilePath: /kong_matser/README.md
 * @Description: 这是默认设置,请设置`customMade`, 打开koroFileHeader查看配置 进行设置: https://github.com/OBKoro1/koro1FileHeader/wiki/%E9%85%8D%E7%BD%AE
-->

{
  sn: 100F9AA32B79494C87BBAA82, 
  ver: v1.0.1, 
  model: MKG616-P1-FW11E, 
  eth: {
    ip: [192, 168, 100, 185], 
    nm: [255, 255, 255, 0], 
    gw: [192, 168, 100, 1], 
    mac: [84, 67, 178, 181, 133, 103], 
    dp: 0
  }, wifi: {on: 1, mo: 0, ap: {id: dds_5443b2b58567, pw: 12345678, am: 4}, sta: {id: kong_wifi, pw: 12345678}}, bacnet: {dN: kong_dds, dI: 43210, bE: 0, bP: 48562, bT: 300, bI: [192, 168, 100, 66]}, system: {pc: 123AB@ab, lk: 0, bg: 0}, modbus: {bd: 9600, py: 0, sb: 1, rD: 10, rT: 100}, kongbus: {bd: 9600, py: 0, sb: 1, rD: 10, rT: 100}, mqtt: {en: 0, prjid: A1B2C3D4}, uptime: 202311131430730}

# kong_matser

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.


# 功能清单
基本功能
1.kongclub账号登录
2.获取kongclub admin账号上传的配置文件（ Product_Model.json 、 ddsflow_20230424135150.json 等）

DDS系列
1.系统配置（适配IO\温控器设备配置）
  NFC获取设备的JSON配置，并按JSON内的model字段判断连接的设备类型，并跳转到配置表单页面；
  配置结束后反写JSON回设备；
2.WIFI-AP
  判断手机是否已经连接WiFi，如果是则直接跳转设备点表配置页面；如果不是，则跳转到NFC读取页面进行开启WiFi；
3.模拟配置
  模拟设备点表配置
4.离线配置
  将手机本地的配置信息文件进行管理（删除、上传到云端）；
  同步云端个人配置文件；

wukong系列
（通过蓝牙链接设备并进行配置、初版搬迁功能）
