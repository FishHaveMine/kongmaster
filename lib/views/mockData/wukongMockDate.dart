var wukong_mockDate = {
  "output": [
    [
      "light-2",
      {
        "name": "射灯-LF-1",
        "channel": "Serial485",
        "type": "light",
        "relay": {
          "enable": true,
          "device": 1,
          "type": "BO",
          "address": 2,
          "property": "RELAY-1"
        },
        "Model": "Laffey"
      }
    ],
    [
      "light-3",
      {
        "name": "筒灯-LF-2",
        "channel": "Serial485",
        "type": "light",
        "relay": {
          "enable": true,
          "device": 1,
          "type": "BO",
          "address": 2,
          "property": "RELAY-2"
        },
        "Model": "Laffey"
      }
    ],
    [
      "light-4",
      {
        "name": "灯带-LF-3",
        "channel": "Serial485",
        "type": "light",
        "relay": {
          "enable": true,
          "device": 1,
          "type": "BO",
          "address": 2,
          "property": "RELAY-3"
        },
        "Model": "Laffey"
      }
    ],
    [
      "ac-3",
      {
        "name": "空调左-和祐定制",
        "channel": "Serial485",
        "type": "ac",
        "bus": 1,
        "address": 1,
        "Mac": "",
        "endpoint": "",
        "id": "ac-3",
        "Model": "HY-GTH-86"
      }
    ],
    [
      "ac-4",
      {
        "name": "空调右-86A",
        "channel": "Serial485",
        "type": "ac",
        "bus": 1,
        "address": 32,
        "Mac": "",
        "endpoint": "",
        "id": "ac-4",
        "Model": "KJRP86"
      }
    ],
    [
      "sensor-1",
      {
        "name": "存在传感器",
        "channel": "Serial485",
        "type": "sensor",
        "bus": 0,
        "address": 2,
        "Mac": "",
        "endpoint": "",
        "id": "sensor1",
        "Model": "ISE101R-2"
      }
    ],
    [
      "sensor-2",
      {
        "name": "环境传感器",
        "channel": "Serial485",
        "type": "sensor",
        "bus": 0,
        "address": 3,
        "Mac": "",
        "endpoint": "",
        "id": "sensor2",
        "Model": "AWM2611"
      }
    ],
    [
      "customizedDevice-1",
      {
        "name": "外窗帘-布",
        "type": "customizedDevice",
        "channel": "Serial485-Customized",
        "bus": 0,
        "id": "customizedDevice-1",
        "serialCommand": {
          "enable": true,
          "stateTexts": [
            {
              "value": 1,
              "name": "开",
              "tx": "0D 06 00 04 00 00 C8 C7",
              "timeout": "200"
            },
            {
              "value": 2,
              "name": "停",
              "tx": "0D 06 00 04 00 64 C9 2C",
              "timeout": "200"
            },
            {
              "value": 3,
              "name": "关",
              "tx": "0D 06 00 04 00 63 88 EE",
              "timeout": "200"
            }
          ]
        }
      }
    ],
    [
      "customizedDevice-2",
      {
        "name": "外窗帘-纱",
        "type": "customizedDevice",
        "channel": "Serial485-Customized",
        "bus": 0,
        "id": "customizedDevice-2",
        "serialCommand": {
          "enable": true,
          "stateTexts": [
            {
              "value": 1,
              "name": "开",
              "tx": "0D 06 00 05 00 00 99 07",
              "timeout": "300"
            },
            {
              "value": 2,
              "name": "停",
              "tx": "0D 06 00 05 00 64 98 EC",
              "timeout": "300"
            },
            {
              "value": 3,
              "name": "关",
              "tx": "0D 06 00 05 00 63 D9 2E",
              "timeout": "300"
            }
          ]
        }
      }
    ],
    [
      "customizedDevice-3",
      {
        "name": "内窗帘",
        "type": "customizedDevice",
        "channel": "Serial485-Customized",
        "bus": 0,
        "id": "customizedDevice-3",
        "serialCommand": {
          "enable": true,
          "stateTexts": [
            {
              "value": 1,
              "name": "开",
              "tx": "0D 06 00 06 00 00 69 07",
              "timeout": "100"
            },
            {
              "value": 2,
              "name": "停",
              "tx": "0D 06 00 06 00 64 68 EC",
              "timeout": "100"
            },
            {
              "value": 3,
              "name": "关",
              "tx": "0D 06 00 06 00 63 29 2E",
              "timeout": "100"
            }
          ]
        }
      }
    ]
  ],
  "scene": [
    [
      "scene-1",
      {
        "name": "开空调",
        "targets": [
          {
            "name": "ac-3",
            "target": "",
            "comments": "target 可以是 on 、 off 、数字",
            "onoff": "on",
            "mode": "--",
            "fanspeed": "--",
            "setTemperature": "--"
          }
        ]
      }
    ],
    [
      "scene-2",
      {
        "name": "关空调",
        "targets": [
          {
            "name": "ac-3",
            "target": "",
            "comments": "target 可以是 on 、 off 、数字",
            "onoff": "off",
            "mode": "--",
            "fanspeed": "--",
            "setTemperature": "--"
          }
        ]
      }
    ],
    [
      "scene-3",
      {
        "name": "控温+送风",
        "targets": [
          {
            "name": "ac-3",
            "target": "",
            "comments": "target 可以是 on 、 off 、数字",
            "onoff": "--",
            "mode": "fan",
            "fanspeed": "low",
            "setTemperature": "--"
          }
        ]
      }
    ],
    [
      "scene-4",
      {
        "name": "制冷",
        "targets": [
          {
            "name": "ac-3",
            "target": "",
            "comments": "target 可以是 on 、 off 、数字",
            "onoff": "--",
            "mode": "cool",
            "fanspeed": "--",
            "setTemperature": "--"
          }
        ]
      }
    ],
    [
      "scene-5",
      {
        "name": "制热+30",
        "targets": [
          {
            "name": "ac-3",
            "target": "",
            "comments": "target 可以是 on 、 off 、数字",
            "onoff": "--",
            "mode": "heat",
            "fanspeed": "--",
            "setTemperature": 30
          }
        ]
      }
    ],
    [
      "scene-6",
      {
        "name": "窗帘群开",
        "targets": [
          {
            "name": "customizedDevice-1",
            "target": 1,
            "comments": "target 可以是 on 、 off 、数字"
          },
          {
            "name": "customizedDevice-2",
            "target": 1,
            "dimmerAble": false,
            "comments": "target可以是 open 、 close 、 stop"
          },
          {
            "name": "customizedDevice-3",
            "target": 1,
            "dimmerAble": false,
            "comments": "target可以是 open 、 close 、 stop"
          }
        ]
      }
    ],
    [
      "scene-7",
      {
        "name": "窗帘停",
        "targets": [
          {
            "name": "customizedDevice-1",
            "target": 2,
            "comments": "target 可以是 on 、 off 、数字"
          },
          {
            "name": "customizedDevice-2",
            "target": 2,
            "dimmerAble": false,
            "comments": "target可以是 open 、 close 、 stop"
          },
          {
            "name": "customizedDevice-3",
            "target": 2,
            "dimmerAble": false,
            "comments": "target可以是 open 、 close 、 stop"
          }
        ]
      }
    ],
    [
      "scene-8",
      {
        "name": "窗帘群关",
        "targets": [
          {
            "name": "customizedDevice-1",
            "target": 3,
            "comments": "target 可以是 on 、 off 、数字"
          },
          {
            "name": "customizedDevice-2",
            "target": 3,
            "dimmerAble": false,
            "comments": "target可以是 open 、 close 、 stop"
          },
          {
            "name": "customizedDevice-3",
            "target": 3,
            "dimmerAble": false,
            "comments": "target可以是 open 、 close 、 stop"
          }
        ]
      }
    ]
  ],
  "input": [
    {
      "funtion": "toggleLight",
      "input": [
        {
          "channel": "Serial485",
          "device": 1,
          "type": "DI",
          "address": 2,
          
          "Model": "Laffey",
          "property": "SWITCH-4"
        }
      ],
      "output": [
        {
          "type": "output",
          "name": ["light-2", "light-3", "light-4"]
        }
      ]
    },
    {
      "funtion": "triggerScene",
      "input": [
        {
          "channel": "Serial485",
          "device": 1,
          "type": "DI",
          "address": 2,
          "Model": "Laffey",
          "property": "SWITCH-5"
        }
      ],
      "output": [
        {"type": "scene", "name": "scene-6"}
      ]
    },
    {
      "funtion": "toggleScene",
      "input": [
        {
          "channel": "Serial485",
          "device": 1,
          "type": "DI",
          "address": 2,
          "Model": "Laffey",
          "property": "SWITCH-6"
        }
      ],
      "output": [
        {"type": "scene", "name": "scene-7"},
        {"type": "scene", "name": "scene-8"}
      ]
    }
  ],
  "conditions": [],
  "ifttt": [],
  "room": "SP",
  "meetingRoomConfig": {
    "humanLeaveDelayMinutes": 15,
    "meetingPrepareAheadMinutes": 10,
    "onlyTriggerWhenIdle": 1,
    "meetingLogicEnable": 1
  },
  "bacnet": {"instance": 1990, "name": "SP", "net": 186},
  "Serial485-Baud": [
    {"label": 2400, "value": 2400},
    {"label": 4800, "value": 4800},
    {"label": 9600, "value": 9600},
    {"label": 14400, "value": 14400},
    {"label": 19200, "value": 19200},
    {"label": 38400, "value": 38400},
    {"label": 57600, "value": 57600},
    {"label": 115200, "value": 115200}
  ],
  "Serial485-DataBit": [
    {"label": 5, "value": 5},
    {"label": 6, "value": 6},
    {"label": 7, "value": 7},
    {"label": 8, "value": 8}
  ],
  "Serial485-StopBit": [
    {"label": 1, "value": 1},
    {"label": 1.5, "value": 1.5},
    {"label": 2, "value": 2}
  ],
  "Serial485-Parity": [
    {"label": "None", "value": "None"},
    {"label": "Odd", "value": "Odd"},
    {"label": "Even", "value": "Even"},
    {"label": "Mark", "value": "Mark"},
    {"label": "Space", "value": "Space"}
  ],
  "Serial485": [
    {
      "Name": "BUS-1",
      "Port": "/dev/ttySU0",
      "Baud": 9600,
      "DataBit": 8,
      "StopBit": 1,
      "Parity": "None",
      "Model": "",
      "Enable": [1, 2, 3, 4, 5, 6, 7, 8]
    },
    {
      "Name": "BUS-2",
      "Port": "/dev/ttySU1",
      "Baud": 9600,
      "DataBit": 8,
      "StopBit": 1,
      "Parity": "None",
      "Model": "",
      "Enable": [1, 2, 3, 4, 5, 6, 7, 8]
    },
    {
      "Name": "BUS-3",
      "Port": "/dev/ttySU2",
      "Baud": 9600,
      "DataBit": 8,
      "StopBit": 1,
      "Parity": "None",
      "Model": "",
      "Enable": [1, 2, 3, 4, 5, 6, 7, 8]
    },
    {
      "Name": "BUS-4",
      "Port": "/dev/ttySU3",
      "Baud": 9600,
      "DataBit": 8,
      "StopBit": 1,
      "Parity": "None",
      "Model": "",
      "Enable": [1, 2, 3, 4, 5, 6, 7, 8]
    }
  ],
  "Serial485-Model": [
    {
      "label": "自定义串口设备",
      "value": "Serial485-Customized",
      "type": "Serial485-Customized",
      "properties": ["serialCommand"]
    },
    {
      "label": "7合1传感器-AWM2611",
      "value": "AWM2611",
      "type": "env-sensor",
      "properties": [
        "Temperature",
        "Humidity",
        "CO2",
        "TVOC",
        "PM25",
        "CH2O",
        "PM1",
        "PM10"
      ]
    },
    {
      "label": "电量表-DDSU666.004",
      "value": "DDSU666.004",
      "type": "ele-meter",
      "properties": ["Voltage", "Current", "EP"]
    },
    {
      "label": "通用温控器-和祐定制",
      "value": "HY-GTH-86",
      "type": "ac",
      "properties": [
        "roomTemperature",
        "onoff",
        "mode",
        "setTemperature",
        "fanspeed"
      ]
    },
    {
      "label": "口袋IO-MK3200",
      "value": "IO-MK3200",
      "type": "switch",
      "properties": ["RELAY-1", "RELAY-2", "SWITCH-1", "SWITCH-2", "SWITCH-3"]
    },
    {
      "label": "口袋IO-MK3300",
      "value": "IO-MK3300",
      "type": "switch",
      "properties": [
        "RELAY-1",
        "RELAY-2",
        "RELAY-3",
        "SWITCH-1",
        "SWITCH-2",
        "SWITCH-3"
      ]
    },
    {
      "label": "存在传感器-ISE101R-2",
      "value": "ISE101R-2",
      "type": "human-sensor",
      "properties": [
        "WorkState",
        "LightLumin",
        "RadarDistanceMacroMove",
        "RadarDistanceMicroMove",
        "RadarSensitivityMacroMove",
        "RadarSensitivityMicroMove",
        "RadarHoldingTime"
      ]
    },
    {
      "label": "风盘温控器-KJRP86",
      "value": "KJRP86",
      "type": "ac",
      "properties": [
        "roomTemperature",
        "onoff",
        "mode",
        "setTemperature",
        "fanspeed",
        "version",
        "systemType",
        "valve1Status",
        "valve2Status",
        "fanSpeedHigh",
        "fanSpeedMedium",
        "fanSpeedLow"
      ]
    },
    {
      "label": "多合一传感器-KSM",
      "value": "KSM",
      "type": "env-sensor",
      "properties": [
        "Temperature",
        "Humidity",
        "CO2",
        "TVOC",
        "PM25",
        "CH2O",
        "CO"
      ]
    },
    {
      "label": "智拉斐开关-Laffey",
      "value": "Laffey",
      "type": "switch",
      "properties": [
        "LED-1",
        "LED-2",
        "LED-3",
        "LED-4",
        "LED-5",
        "LED-6",
        "RELAY-1",
        "RELAY-2",
        "RELAY-3",
        "RELAY-4",
        "SWITCH-1",
        "SWITCH-2",
        "SWITCH-3",
        "SWITCH-4",
        "SWITCH-5",
        "SWITCH-6"
      ]
    },
    {
      "label": "MKB2-1P",
      "value": "MKB2-1P",
      "type": "switch",
      "properties": [
        "Command",
        "Lifespan",
        "RELAY",
        "WorkStatus",
        "ErrorStatus",
        "AlarmStatus",
        "InternalTemp",
        "Frequency",
        "Energy",
        "L1-Current",
        "L1-Voltage",
        "L1-Power"
      ]
    },
    {
      "label": "MKB2-3P",
      "value": "MKB2-3P",
      "type": "switch",
      "properties": [
        "Command",
        "Lifespan",
        "RELAY",
        "WorkStatus",
        "ErrorStatus",
        "AlarmStatus",
        "InternalTemp",
        "Frequency",
        "Energy",
        "L1-Current",
        "L1-Voltage",
        "L1-Power",
        "L2-Current",
        "L2-Voltage",
        "L2-Power",
        "L3-Current",
        "L3-Voltage",
        "L3-Power"
      ]
    },
    {
      "label": "天朗开关-TNC",
      "value": "TNC",
      "type": "switch",
      "properties": [
        "RELAY-1",
        "RELAY-2",
        "RELAY-3",
        "RELAY-4",
        "SWITCH-1",
        "SWITCH-2",
        "SWITCH-3",
        "SWITCH-4",
        "SWITCH-5",
        "SWITCH-6"
      ]
    }
  ],
  "WU-IO-Model": [
    {
      "value": "MK3300",
      "label": "悟空IO-MK3300",
      "IOs": {"AO": 0, "DI": 3, "DO": 3}
    },
    {
      "value": "MK6602",
      "label": "悟空IO-MK6602",
      "IOs": {"AO": 2, "DI": 6, "DO": 6}
    }
  ],
  "IO": [
    {"device": 1, "enable": false, "Model": "MK6602"},
    {"device": 2, "enable": false, "Model": "MK3300"},
    {"device": 3, "enable": false, "Model": "MK6602"},
    {"device": 4, "enable": false, "Model": "MK6602"},
    {"device": 5, "enable": false, "Model": "MK6602"},
    {"device": 6, "enable": false, "Model": "MK6602"},
    {"device": 7, "enable": false, "Model": "MK6602"},
    {"device": 8, "enable": false, "Model": "MK6602"},
    {"device": 9, "enable": false, "Model": "MK6602"},
    {"device": 10, "enable": false, "Model": "MK6602"},
    {"device": 11, "enable": false, "Model": "MK6602"},
    {"device": 12, "enable": false, "Model": "MK6602"},
    {"device": 13, "enable": false, "Model": "MK6602"},
    {"device": 14, "enable": false, "Model": "MK6602"},
    {"device": 15, "enable": false, "Model": "MK6602"}
  ],
  "Zigbee-List": [
    {
      "Mac": "00158D0004BC6203",
      "Name": "midea.switch.002.001",
      "type": "switch",
      "dimmer": false,
      "endpoints": 2,
      "Instance": 3000,
      "modelName": "midea.switch.002.001",
      "properties": [
        ["OnOff"],
        ["OnOff"]
      ]
    }
  ],
  "model": "WUWARD",
  "ethernet": {
    "address": "192.168.100.186",
    "netmask": "255.255.255.0",
    "gateway": "192.168.100.254",
    "plugin": {"ETH1": true, "ETH2": true}
  },
  "zigbeeOpenNet": false,
  "wifi": {
    "ssid": "MK-001",
    "address": "192.168.0.113",
    "connected": true,
    "status": "on"
  }
};
