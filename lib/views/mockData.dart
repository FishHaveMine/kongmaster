Map<String, dynamic> configJson = {
  "model": "WUWARD",
  "room": 2202,
  "bacnet": {"instance": 1990, "name": "WU-WARD"},
  "reboot": true,
  "ip": {
    "address": "192.168.100.222",
    "mask": "255.255.255.0",
    "gateway": "192.168.100.1"
  },
  "wifi": {"ssid": "Smart"},
  "Serial485": [
    {
      "Name": "BUS-1",
      "Port": "/dev/ttySU0",
      "Baud": 9600,
      "DataBit": 8,
      "StopBit": 1,
      "Parity": "None",
      "Model": "KJRP86",
      "Enable": [1, 2, 3, 4, 5, 6]
    },
    {
      "Name": "BUS-2",
      "Port": "/dev/ttySU1",
      "Baud": 9600,
      "DataBit": 8,
      "StopBit": 1,
      "Parity": "None",
      "Model": "MODBUS-Light",
      "Enable": [1, 2]
    },
    {
      "Name": "BUS-3",
      "Port": "/dev/ttySU2",
      "Baud": 9600,
      "DataBit": 8,
      "StopBit": 1,
      "Parity": "None",
      "Model": "MODBUS-Curtain",
      "Enable": [3, 4]
    }
  ],
  "IO": [
    {"device": 1, "enable": true},
    {"device": 2, "enable": true},
    {"device": 3, "enable": true},
    {"device": 4, "enable": false}
  ],
  "output": [
    [
      "light-1",
      {
        "name": "客厅藏灯 FROM IO",
        "type": "light",
        "channel": "IO",
        "relay": {"enable": true, "device": 1, "type": "BO", "address": 1},
        "dimmer": {"enable": true, "device": 2, "type": "AO", "address": 1}
      }
    ],
    [
      "light-2",
      {
        "name": "客厅藏灯 FROM MODBUS",
        "type": "light",
        "channel": "Serial485",
        "bus": 2,
        "address": 1
      }
    ],
    [
      "light-3",
      {
        "name": "客厅吊灯 FROM Zigbee light",
        "type": "light",
        "channel": "Zigbee",
        "Mac": "BD3245234",
        "endpoint": 1
      }
    ],
    [
      "light-4",
      {
        "name": "客厅吊灯 FROM Zigbee switch",
        "type": "light",
        "channel": "Zigbee",
        "Mac": "BD32434EE",
        "endpoint": 2
      }
    ],
    [
      "curtain-1",
      {
        "name": "窗帘1 From IO",
        "type": "curtain",
        "channel": "IO",
        "open": {"enable": true, "device": 1, "type": "BO", "address": 4},
        "close": {"enable": true, "device": 1, "type": "BO", "address": 5},
        "delay": 15,
        "Mac": "BD32434BB",
        "endpoint": 1
      }
    ],
    [
      "curtain-2",
      {
        "name": "窗帘2 From Modbus",
        "type": "curtain",
        "channel": "Serial485",
        "bus": 3,
        "address": 3,
        "delay": 15
      }
    ],
    [
      "curtain-3",
      {
        "name": "窗帘3 From Zigbee",
        "type": "curtain",
        "channel": "Zigbee",
        "Mac": "BD32434BB",
        "endpoint": 1
      }
    ],
    [
      "ac-1",
      {
        "name": "客厅空调 From Modbus",
        "channel": "Serial485",
        "type": "ac",
        "bus": 1,
        "address": 1
      }
    ]
  ],
  "scene": [
    [
      "scene-1",
      {
        "name": "场景1",
        "targets": [
          {
            "name": "light-2",
            "target": "off",
            "comments": "target 可以是 on 、 off 、数字"
          },
          {
            "name": "curtain-2",
            "target": "open",
            "comments": "target可以是 open 、 close 、 stop"
          },
          {
            "name": "ac-1",
            "target": "off-cool-16-high",
            "comments": "onoff-mode-setpoint-fanspeed"
          }
        ],
        "iconName": "sleep.light"
      }
    ],
    [
      "scene-2",
      {
        "name": "场景2",
        "targets": [
          {
            "name": "light-1",
            "target": 23,
            "comments": "target 可以是 on 、 off 、数字"
          },
          {
            "name": "curtain-1",
            "target": "close",
            "comments": "target可以是 open 、 close 、 stop"
          },
          {
            "name": "ac-1",
            "target": "on-heat-31-low",
            "onoff": 1,
            "mode": "cool",
            "fanspeed": "low",
            "setTemperature": 26,
            "comments": "onoff-mode-setpoint-fanspeed"
          }
        ],
        "iconName": "sleep.light"
      }
    ]
  ],
  "input": [
    {
      "funtion": "toggleLight",
      "input": [
        {"channel": "IO", "device": 0, "type": "BI", "address": 1}
      ],
      "output": [
        {"type": "output", "name": "客厅藏灯"}
      ]
    },
    {
      "funtion": "triggerScene",
      "input": [
        {"channel": "Zigbee", "Mac": "BD32434EE", "endpoint": 1}
      ],
      "output": [
        {"type": "scene", "name": "场景1", "comments": "关藏灯，开窗帘2"}
      ]
    },
    {
      "funtion": "toggleScene",
      "input": [
        {
          "channel": "IO",
          "device": 0,
          "type": "BI",
          "address": 5,
          "comments": "睡眠开关"
        }
      ],
      "output": [
        {"type": "scene", "name": "scene-1", "comments": "关藏灯，开窗帘2"},
        {"type": "scene", "name": "scene-2", "comments": "藏灯23，关窗帘2"}
      ]
    },
    {
      "funtion": "dimming1Gang",
      "input": [
        {
          "channel": "IO",
          "device": 0,
          "type": "BI",
          "address": 6,
          "comments": "晨起开关"
        }
      ],
      "output": [
        {"type": "output", "name": "客厅藏灯"}
      ]
    },
    {
      "funtion": "dimming2Gang",
      "input": [
        {"channel": "IO", "device": 1, "type": "BI", "address": 7},
        {"channel": "IO", "device": 2, "type": "BI", "address": 8}
      ],
      "output": [
        {"type": "output", "name": "客厅藏灯"}
      ]
    },
    {
      "funtion": "curtain1Gang",
      "input": [
        {"channel": "IO", "device": 3, "type": "BI", "address": 1}
      ],
      "output": [
        {"type": "output", "name": "窗帘2"}
      ]
    },
    {
      "funtion": "curtain2Gang",
      "input": [
        {"channel": "IO", "device": 3, "type": "BI", "address": 5},
        {"channel": "IO", "device": 3, "type": "BI", "address": 6}
      ],
      "output": [
        {"type": "output", "name": "窗帘2"}
      ]
    }
  ],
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
  "Serial485-Model": [
    {"label": "风盘温控器-KJRP86", "value": "KJRP86", "type": "ac"},
    {
      "label": "MODBUS-Light",
      "value": "MODBUS-Light",
      "type": "light",
      "dimmer": false
    },
    {
      "label": "MODBUS-Light-DIMMER",
      "value": "MODBUS-Light-DIMMER",
      "type": "light",
      "dimmer": true
    },
    {"label": "MODBUS-Curtain", "value": "MODBUS-Curtain", "type": "curtain"}
  ],
  "Zigbee-List": [
    {
      "Mac": "BD3245234",
      "Name": "light livingroom",
      "type": "light",
      "dimmer": true,
      "endpoints": 1
    },
    {
      "Mac": "BD32452AA",
      "Name": "light livingroom no dimmer",
      "type": "light",
      "dimmer": false,
      "endpoints": 1
    },
    {
      "Mac": "BD32434EE",
      "Name": "light livingroom Switch",
      "type": "switch",
      "dimmer": false,
      "endpoints": 4
    },
    {
      "Mac": "BD32434BB",
      "Name": "curtainZig",
      "type": "curtain",
      "endpoints": 1
    },
    {}
  ]
};
