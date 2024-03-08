import 'dart:convert';
import 'dart:ffi';

class DeviceConfigItem {
  String key;
  String name;
  DeviceConfigItem(this.key, this.name);
}

var configList = {
  "curtain": {
    "name": "窗帘",
    "required": <DeviceConfigItem>[
      DeviceConfigItem('open', '开'),
      DeviceConfigItem('close', '关'),
    ],
    "notRequired": <DeviceConfigItem>[
      DeviceConfigItem('stop', '停止'),
    ],
  },
  "light": {
    "name": "照明",
    "required": <DeviceConfigItem>[
      DeviceConfigItem('relay', '开关'),
    ],
    "notRequired": <DeviceConfigItem>[
      DeviceConfigItem('dimmer', '调光'),
    ],
  },
  "socket": {
    "name": "插座",
    "required": <DeviceConfigItem>[
      DeviceConfigItem('relay', '开关'),
    ],
    "notRequired": <DeviceConfigItem>[],
  },
  "switch": {
    "name": "开关",
    "required": <DeviceConfigItem>[
      DeviceConfigItem('relay', '开关'),
    ],
    "notRequired": <DeviceConfigItem>[],
  },
  "sensor": {
    "name": "传感器",
    "required": <DeviceConfigItem>[],
    "notRequired": <DeviceConfigItem>[
      DeviceConfigItem('WorkState', '人感'),
      DeviceConfigItem('LightSensor', '光照'),
      DeviceConfigItem('roomTemperature', '室温'),
      DeviceConfigItem('Temperature', '温度'),
      DeviceConfigItem('Humidity', '湿度'),
      DeviceConfigItem('PM25', 'PM25'),
      DeviceConfigItem('TVOC', '有毒物质'),
      DeviceConfigItem('CO2', '二氧化碳'),
      DeviceConfigItem('CH2O', '甲醛'),
      DeviceConfigItem('EP', '电量'),
      DeviceConfigItem('Current', '电流'),
      DeviceConfigItem('Voltage', '电压'),
      DeviceConfigItem('property-1', '自定义1'),
      DeviceConfigItem('property-2', '自定义2'),
      DeviceConfigItem('property-3', '自定义3'),
      DeviceConfigItem('property-4', '自定义4'),
      DeviceConfigItem('property-5', '自定义5'),
      DeviceConfigItem('property-6', '自定义6'),
      DeviceConfigItem('property-7', '自定义7'),
      DeviceConfigItem('property-8', '自定义8'),
      DeviceConfigItem('property-9', '自定义9'),
    ],
  },
  "ac": {
    "name": "空调",
    "required": <DeviceConfigItem>[
     
    ],
    "notRequired": <DeviceConfigItem>[
      DeviceConfigItem('version', '版本号'),
      DeviceConfigItem('systemType', '系统类型'),
      DeviceConfigItem('valve1Status', '阀门1状态'),
      DeviceConfigItem('valve2Status', '阀门2状态'),
      DeviceConfigItem('roomTemperature', '房间温度'),
      DeviceConfigItem('onoff', '空调开关'),
      DeviceConfigItem('mode', '空调模式'),
      DeviceConfigItem('setTemperature', '设置温度'),
      DeviceConfigItem('fanspeed', '风速')
    ]
  },"customizedDevice": {
    "name": "自定义串口设备",
    "required": <DeviceConfigItem>[
    
    ],
    "notRequired": <DeviceConfigItem>[
     
    ]
  }
};

class DeviceConfig {
  late String name;
  late String channel;
  String type;
  late int bus;
  late int address;
  late String Mac;
  late int endpoint;
  late List<DeviceConfigItem> requiredList;
  late List<DeviceConfigItem> notRequiredList;
  late int delay;
  DeviceConfig(this.type, {this.delay = -1}) {
    name = "";
    channel = "";
    bus = 0;
    address = 1;
    Mac = "";
    endpoint = 0;
    var configItem = configList[type];
    requiredList = configItem!['required'] as List<DeviceConfigItem>;
    notRequiredList = configItem!['notRequired'] as List<DeviceConfigItem>;
  }
  List<DeviceConfigItem> getNotRequiredList() {
    return notRequiredList;
  }

  List<DeviceConfigItem> getrequiredList() {
    return requiredList;
  }

  Map<String, Object> getBase() {
    var baseObject = {
      'name': name,
      'channel': channel,
      'bus': bus,
      'address': address,
      'endpoint': endpoint,
      "Model": "-",
    };
    for (var element in requiredList) {
      baseObject[element.key] = {
        'enable': true,
        'device': 0,
        'type': 'BO',
        'address': 1,
        "property": '-'
      };
    }
    return baseObject;
  }
}

/**
 * 定义JSON内设备信息
 */
class configItem {
  Bool enable;
  int device;
  String type;
  int address;
  configItem(this.enable, this.device, this.type, this.address);
}

abstract class DeviceForm {
  late String id;
  late String name;
  late String channel;
  String type;
  late int bus;
  late int address;
  late String Mac;
  late int endpoint;
  configItem getByKey(String key);
  void setByKey(String key, configItem value);
  DeviceForm(this.type,
      {this.id = '',
      this.name = '',
      this.channel = '',
      this.bus = 0,
      this.address = 0,
      this.Mac = '',
      this.endpoint = 0}) {}
}

var deviceTypeListBase = {
  'curtain': {
    'key': 'curtain',
    'label': 'Curtain窗帘',
    'list': [],
    'baseObject': DeviceConfig("curtain", delay: 15)
  },
  'light': {
    'key': 'light',
    'label': 'Light照明',
    'list': [],
    'baseObject': DeviceConfig("light")
  },
  'ac': {
    'key': 'ac',
    'label': 'Air空调',
    'list': [],
    'baseObject': DeviceConfig("ac")
  },
  // 'socket': {
  //   'key': 'socket',
  //   'label': 'Socket插座',
  //   'list': [],
  //   'baseObject': DeviceConfig("socket")
  // },
  // 'switch': {
  //   'key': 'switch',
  //   'label': 'Switch开关',
  //   'list': [],
  //   'baseObject': DeviceConfig("switch")
  // },
  'sensor': {
    'key': 'sensor',
    'label': 'Sensor传感器',
    'list': [],
    'baseObject': DeviceConfig("sensor")
  },
  'customizedDevice': {
    'key': 'customizedDevice',
    'label': '自定义串口设备',
    'list': [],
    'baseObject': DeviceConfig("customizedDevice")
  }
};
var deviceTypeList = deviceTypeListBase;
var sceneList = [];
var conditionsList = [];
bool wifiEdit = false;
Map<String, dynamic> configJson = new Map();

void clearHistory() {
  sceneList = [];
  conditionsList = [];
  wifiEdit = false;
  configJson = new Map();
  for (var element in deviceTypeListBase.keys) {
    deviceTypeListBase[element]!['list'] = [];
  }
  deviceTypeList = deviceTypeListBase;
}

class selectOp {
  String label;
  String value;
  selectOp(this.label, this.value);
}
