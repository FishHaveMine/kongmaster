// 遍历流程JSON 生成默认config
import 'dart:convert';

Map<String, dynamic> nodeMap = {};
/**
 * 修改设备应用模式后初始化设备的 Conifg 属性
 */
List<dynamic> initDeviceConifg(json_str) {
  // print('遍历生成点位地图');
  List<dynamic> baseConfig = [];
  var flowObject;
  if (json_str.runtimeType == String) {
    flowObject = json.decode(json_str);
  } else {
    flowObject = json_str;
  }
  List<String> configuration = [];
  List<String> swInputDefault = [];
  for (var flowItem in flowObject) {
    //找到需要配置的属性  分类统计  configuration（ hwExpander / hwChannelIndex ），其他 swInputDefault
    if (flowItem['configuration'] != null) {
      var settingLimit = flowItem; //所有配置信息对象
      settingLimit.forEach((key, value) => {
            value.forEach((pageData) => {
                  if (pageData['page'] != null)
                    {
                      pageData['page'].forEach((pagekey, pagevalue) => {
                            if (key == 'configuration' &&
                                !configuration!.contains(pagevalue))
                              {configuration.add(pagevalue)},
                            if ((key == 'paraConfig') &&
                                !swInputDefault!.contains(pagevalue))
                              {swInputDefault.add(pagevalue)}
                          })
                    }
                })
          });
      break;
    }
  }
  int _allLength = configuration.length * 2 + swInputDefault.length;

  for (var _flowItem in flowObject) {
    //遍历流程JSON 找出对应的需要编辑的节点 查看对应节点是否用需要编辑的属性及默认值
    if (_flowItem['configuration'] == null) {
      //非配置项节点
      if (_flowItem['name'].runtimeType == String) {
        if (configuration.contains(_flowItem['name']) ||
            swInputDefault.contains(_flowItem['name'])) {
          //匹配需要修改的节点
          int addType = configuration.contains(_flowItem['name'])
              ? 1
              : 2; //  1：硬件  2：参数、调试

          // print('${_flowItem['name']} : ${addType}');
          int _hwExpanderIndex = 0;
          int _hwChannelIndex = 0;

          //找到可能需要修改的属性
          List<String> _editingKey = [
            'swInputDefault',
            'hwExpander',
            'hwChannelIndex',
            'hwOutputMode',
            'hwInputMode'
          ];
          List<dynamic> _datas = _flowItem['fields']
              .where((_fieldsItem) =>
                  _editingKey.contains(_fieldsItem['name']))
              .toList();
          _flowItem['_editingList'] = _datas;
          for (var _fieldsItem in _datas) {
            // inputTypeItem _editingItem = inputTypeItem(_fieldsItem);
            // _flowItem['_editingList'].add(_fieldsItem);
            if (_fieldsItem['name'] == "swInputDefault" && addType == 2) {
              // print('${_fieldsItem['name']} : 创建属性 swInputDefault');
              baseConfig.add({
                "nodeName": _flowItem['name'],
                "property": "swInputDefault",
                "value": _fieldsItem['options']['originalValue']
              });
              // swInputDefault.remove(_flowItem['name']);
              break;
            }

            if (_fieldsItem['name'] == "hwExpander" && addType == 1) {
              // print('${_fieldsItem['name']} : 创建属性 hwExpander');
              baseConfig.add({
                "nodeName": _flowItem['name'],
                "property": "hwExpander",
                "value": _fieldsItem['options']['originalValue']
              });
              _hwExpanderIndex = 1;
            }
            if (_fieldsItem['name'] == "hwChannelIndex" && addType == 1) {
              // print('${_fieldsItem['name']} : 创建属性 hwChannelIndex');
              baseConfig.add({
                "nodeName": _flowItem['name'],
                "property": "hwChannelIndex",
                "value": _fieldsItem['options']['originalValue']
              });
              _hwChannelIndex = 1;
            }
            if (_hwExpanderIndex == 1 && _hwChannelIndex == 1 && addType == 1) {
              // configuration.remove(_flowItem['name']);
              break;
            }
          }
          nodeMap[_flowItem['name']] = _flowItem;
        }
      }
    }
  }
  // print(baseConfig);
  return baseConfig;
}


checkConfigByType(baseConfig,type){
  List<String> typeName = [];
  if(baseConfig.isEmpty) {
    return;
  }
  for (var element in baseConfig) {
    if(element['property'] == type){
      typeName.add(element['nodeName']);
    }
  }
  // print(typeName);
}