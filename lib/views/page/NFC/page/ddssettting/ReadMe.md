<!--
 * @Author: FishHaveMine 751174479@qq.com
 * @Date: 2023-09-15 15:14:20
 * @LastEditors: FishHaveMine 751174479@qq.com
 * @LastEditTime: 2023-09-15 15:48:10
 * @FilePath: /kong_matser/lib/views/page/NFC/page/ddssettting/ReadMe.md
 * @Description: 这是默认设置,请设置`customMade`, 打开koroFileHeader查看配置 进行设置: https://github.com/OBKoro1/koro1FileHeader/wiki/%E9%85%8D%E7%BD%AE
-->
# 页面说明
1. lib/views/page/NFC/page/ddssettting/index.dart 整体首页，判断是否进入“设备配置调试页” 还是已经完成配置，自动跳转到“实时监控页”

2. lib/views/page/NFC/page/ddssettting/ddsProvider.dart 设置HTTP请求属性

3. lib/views/page/NFC/page/ddssettting/share.dart 管理配置的状态：是否部署、是否完成部署

4. page 子页面文件夹

  4.1 “设备配置调试页” ：「
    lib/views/page/NFC/page/ddssettting/page/dde_configIndex.dart Tab页”配置“页，切换”模块“、”设备“配置布局页；
    lib/views/page/NFC/page/ddssettting/page/dds_model.dart ”模块“配置页
    lib/views/page/NFC/page/ddssettting/page/dds_device.dart ”设备“配置页
    lib/views/page/NFC/page/ddssettting/page/dds_debug.dart Tab页”调试“页
  」

  “实时监控页” ： 「
    lib/views/page/NFC/page/ddssettting/page/dds_monitor.dart
  」

  4.2 lib/views/page/NFC/page/ddssettting/page/dds_deviceCharts.dart 设备实时折线图，需要传入点位ID、名称，定时查询点表，过滤获取点表数据

# 配置简单说明
  首先从
  1.从设备内获取 ”DDS_Configuration“ ，如果没有则给予一个固定配置模板；（对象1）
  
  2.云端获取 ”Product_Model“ （对象2） 两份固定JSON模版 以及 N份 ”ddsflow_20230424135150“ 流程JSON（对象3）
  
  3.配置 对象1 内的 ”productAddList“（模块） 、 ”devices“（设备）

    3.1 ”productAddList“（模块）选项通过 ”Product_Model“ （对象2）生成

    3.2 ”devices“（设备）手动添加，并且匹配对应的 ”ddsflow_20230424135150“ 流程JSON（对象3）

    3.3 配置 ”devices“（设备）内的点表（通道、端口）

    3.4 配置完成后调取内置的JS方法生成对应的 bin 数组，将配置好的 ”DDS_Configuration“ 和 bin数组下发到设备

