var wukong_mockDate ={
  "output": [
    [
      "light-1",
      {
        "name": "会客厅卫生间筒灯",
        "channel": "IO",
        "type": "light",
        "relay": { "enable": true, "device": 1, "type": "BO", "address": 1 }
      }
    ],
    [
      "light-2",
      {
        "name": "会客厅卫生间排气扇",
        "channel": "IO",
        "type": "light",
        "relay": { "enable": true, "device": 1, "type": "BO", "address": 2 }
      }
    ],
    [
      "light-3",
      {
        "name": "会客厅藏光灯",
        "channel": "IO",
        "type": "light",
        "relay": { "enable": true, "device": 1, "type": "BO", "address": 3 }
      }
    ],
    [
      "light-4",
      {
        "name": "会客厅柜藏光",
        "channel": "IO",
        "type": "light",
        "relay": { "enable": true, "device": 1, "type": "BO", "address": 4 }
      }
    ],
    [
      "light-5",
      {
        "name": "会客厅吊灯",
        "channel": "IO",
        "type": "light",
        "relay": { "enable": true, "device": 1, "type": "BO", "address": 5 }
      }
    ],
    [
      "light-6",
      {
        "name": "病房平板灯",
        "channel": "IO",
        "type": "light",
        "relay": { "enable": true, "device": 1, "type": "BO", "address": 6 }
      }
    ],
    [
      "light-7",
      {
        "name": "病房藏光",
        "channel": "IO",
        "type": "light",
        "relay": { "enable": true, "device": 2, "type": "BO", "address": 1 }
      }
    ],
    [
      "light-8",
      {
        "name": "病房卫生间藏光",
        "channel": "IO",
        "type": "light",
        "relay": { "enable": true, "device": 2, "type": "BO", "address": 2 }
      }
    ],
    [
      "light-9",
      {
        "name": "病房卫生间射灯",
        "channel": "IO",
        "type": "light",
        "relay": { "enable": true, "device": 2, "type": "BO", "address": 3 }
      }
    ],
    [
      "light-10",
      {
        "name": "夜灯",
        "channel": "IO",
        "type": "light",
        "relay": { "enable": true, "device": 2, "type": "BO", "address": 4 }
      }
    ],
    [
      "light-11",
      {
        "name": "会客厅廊灯",
        "channel": "IO",
        "type": "light",
        "relay": { "enable": true, "device": 2, "type": "BO", "address": 5 },
        "dimmer": { "type": "AO", "device": 1, "address": 1 },
        "max": "10"
      }
    ],
    [
      "light-12",
      {
        "name": "会客厅筒灯",
        "channel": "IO",
        "type": "light",
        "relay": { "enable": true, "device": 2, "type": "BO", "address": 6 },
        "dimmer": { "type": "AO", "device": 1, "address": 2 },
        "max": "10"
      }
    ],
    [
      "light-13",
      {
        "name": "会客厅柜前灯",
        "channel": "IO",
        "type": "light",
        "relay": { "enable": true, "device": 3, "type": "BO", "address": 1 },
        "dimmer": { "type": "AO", "device": 2, "address": 1 },
        "max": "10"
      }
    ],
    [
      "light-14",
      {
        "name": "病房廊灯",
        "channel": "IO",
        "type": "light",
        "relay": { "enable": true, "device": 3, "type": "BO", "address": 2 },
        "dimmer": { "type": "AO", "device": 2, "address": 2 },
        "max": "10"
      }
    ],
    [
      "light-15",
      {
        "name": "病房筒灯",
        "channel": "IO",
        "type": "light",
        "relay": { "enable": true, "device": 3, "type": "BO", "address": 3 },
        "dimmer": { "type": "AO", "device": 3, "address": 1 },
        "max": "10"
      }
    ],
    [
      "light-16",
      {
        "name": "病房柜前灯",
        "channel": "IO",
        "type": "light",
        "relay": { "enable": true, "device": 3, "type": "BO", "address": 4 },
        "dimmer": { "type": "AO", "device": 3, "address": 2 },
        "max": "10"
      }
    ],
    [
      "light-17",
      {
        "name": "病房阅读灯",
        "channel": "IO",
        "type": "light",
        "relay": { "enable": true, "device": 3, "type": "BO", "address": 5 },
        "dimmer": { "type": "AO", "device": 4, "address": 1 },
        "max": "10"
      }
    ],
    [
      "ac-1",
      {
        "name": "病房空调",
        "channel": "Serial485",
        "type": "ac",
        "bus": 0,
        "address": 2,
        "Mac": "",
        "endpoint": "",
        "id": "ac-1",
        "Model": "HY-GTH-86-4fanspeed"
      }
    ],
    [
      "ac-2",
      {
        "name": "空调空调",
        "channel": "Serial485",
        "type": "ac",
        "bus": 0,
        "address": 3,
        "Mac": "",
        "endpoint": "",
        "id": "ac-2",
        "Model": "HY-GTH-86-4fanspeed"
      }
    ],
    [
      "sensor-1",
      {
        "name": "7合一传感器",
        "channel": "Serial485",
        "type": "sensor",
        "bus": 0,
        "address": 1,
        "Mac": "",
        "endpoint": "",
        "id": "sensor1",
        "Model": "KSM"
      }
    ],
    [
      "customizedDevice-1",
      {
        "name": "病房窗帘",
        "type": "customizedDevice",
        "channel": "Serial485-Customized",
        "bus": 1,
        "id": "customizedDevice-1",
        "serialCommand": {
          "enable": true,
          "stateTexts": [
            {
              "value": 1,
              "name": "开",
              "tx": "55 FE 01 03 01 89 14",
              "timeout": "200"
            },
            {
              "value": 2,
              "name": "关",
              "tx": "55 FE 01 03 02 C9 15",
              "timeout": "200"
            }
          ]
        }
      }
    ],
    [
      "customizedDevice-2",
      {
        "name": "病房纱窗",
        "type": "customizedDevice",
        "channel": "Serial485-Customized",
        "bus": 1,
        "id": "customizedDevice-2",
        "serialCommand": {
          "enable": true,
          "stateTexts": [
            {
              "value": 1,
              "name": "开",
              "tx": "55 FE 02 03 01 79 14",
              "timeout": "200"
            },
            {
              "value": 2,
              "name": "关",
              "tx": "55 FE 02 03 02 39 15",
              "timeout": "200"
            }
          ]
        }
      }
    ],
    [
      "customizedDevice-5",
      {
        "name": "会客厅窗帘",
        "type": "customizedDevice",
        "channel": "Serial485-Customized",
        "bus": 1,
        "id": "customizedDevice-5",
        "serialCommand": {
          "enable": true,
          "stateTexts": [
            {
              "value": 1,
              "name": "开",
              "tx": "55 FE 03 03 02 68 D5",
              "timeout": "200"
            },
            {
              "value": 2,
              "name": "关",
              "tx": "55 FE 03 03 01 28 D4",
              "timeout": "200"
            }
          ]
        }
      }
    ],
    [
      "customizedDevice-6",
      {
        "name": "会客厅纱窗",
        "type": "customizedDevice",
        "channel": "Serial485-Customized",
        "bus": 1,
        "id": "customizedDevice-6",
        "serialCommand": {
          "enable": true,
          "stateTexts": [
            {
              "value": 1,
              "name": "开",
              "tx": "55 FE 04 03 02 D9 14",
              "timeout": "200"
            },
            {
              "value": 2,
              "name": "关",
              "tx": "55 FE 04 03 01 99 15",
              "timeout": "200"
            }
          ]
        }
      }
    ],
    [
      "customizedDevice-7",
      {
        "name": "会客厅窗帘2",
        "type": "customizedDevice",
        "channel": "Serial485-Customized",
        "bus": 1,
        "id": "customizedDevice-7",
        "serialCommand": {
          "enable": true,
          "stateTexts": [
            {
              "value": 1,
              "name": "开",
              "tx": "55 FE 05 03 01 C8 D5",
              "timeout": "200"
            },
            {
              "value": 2,
              "name": "关",
              "tx": "55 FE 05 03 02 88 D4",
              "timeout": "200"
            }
          ]
        }
      }
    ],
    [
      "customizedDevice-8",
      {
        "name": "会客厅纱窗2",
        "type": "customizedDevice",
        "channel": "Serial485-Customized",
        "bus": 1,
        "id": "customizedDevice-8",
        "serialCommand": {
          "enable": true,
          "stateTexts": [
            {
              "value": 1,
              "name": "开",
              "tx": "55 FE 06 03 01 38 D5",
              "timeout": "200"
            },
            {
              "value": 2,
              "name": "关",
              "tx": "55 FE 06 03 02 78 D4",
              "timeout": "200"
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
        "name": "查房",
        "targets": [
          {
            "name": "light-6",
            "target": "on",
            "comments": "target 可以是 on 、 off 、数字"
          },
          {
            "name": "light-7",
            "target": "on",
            "dimmerAble": false,
            "comments": "target可以是 open 、 close 、 stop"
          },
          {
            "name": "light-8",
            "target": "on",
            "dimmerAble": false,
            "comments": "target可以是 open 、 close 、 stop"
          },
          {
            "name": "light-9",
            "target": "on",
            "dimmerAble": false,
            "comments": "target可以是 open 、 close 、 stop"
          },
          {
            "name": "light-14",
            "target": "on",
            "dimmerAble": false,
            "comments": "target可以是 open 、 close 、 stop"
          },
          {
            "name": "light-15",
            "target": "on",
            "dimmerAble": false,
            "comments": "target可以是 open 、 close 、 stop"
          },
          {
            "name": "light-16",
            "target": "on",
            "dimmerAble": false,
            "comments": "target可以是 open 、 close 、 stop"
          },
          {
            "name": "light-17",
            "target": "on",
            "dimmerAble": false,
            "comments": "target可以是 open 、 close 、 stop"
          },
          {
            "name": "customizedDevice-1",
            "target": 1,
            "dimmerAble": false,
            "comments": "target可以是 open 、 close 、 stop"
          },
          {
            "name": "customizedDevice-2",
            "target": 1,
            "dimmerAble": false,
            "comments": "target可以是 open 、 close 、 stop"
          }
        ]
      }
    ],
    [
      "scene-2",
      {
        "name": "休息",
        "targets": [
          {
            "name": "light-1",
            "target": "off",
            "comments": "target 可以是 on 、 off 、数字"
          },
          {
            "name": "light-2",
            "target": "off",
            "dimmerAble": false,
            "comments": "target可以是 open 、 close 、 stop"
          },
          {
            "name": "light-3",
            "target": "off",
            "dimmerAble": false,
            "comments": "target可以是 open 、 close 、 stop"
          },
          {
            "name": "light-4",
            "target": "off",
            "dimmerAble": false,
            "comments": "target可以是 open 、 close 、 stop"
          },
          {
            "name": "light-5",
            "target": "off",
            "dimmerAble": false,
            "comments": "target可以是 open 、 close 、 stop"
          },
          {
            "name": "light-6",
            "target": "off",
            "dimmerAble": false,
            "comments": "target可以是 open 、 close 、 stop"
          },
          {
            "name": "light-7",
            "target": "off",
            "dimmerAble": false,
            "comments": "target可以是 open 、 close 、 stop"
          },
          {
            "name": "light-8",
            "target": "off",
            "dimmerAble": false,
            "comments": "target可以是 open 、 close 、 stop"
          },
          {
            "name": "light-9",
            "target": "off",
            "dimmerAble": false,
            "comments": "target可以是 open 、 close 、 stop"
          },
          {
            "name": "light-10",
            "target": "on",
            "dimmerAble": false,
            "comments": "target可以是 open 、 close 、 stop"
          },
          {
            "name": "light-11",
            "target": "off",
            "dimmerAble": false,
            "comments": "target可以是 open 、 close 、 stop"
          },
          {
            "name": "light-12",
            "target": "off",
            "dimmerAble": false,
            "comments": "target可以是 open 、 close 、 stop"
          },
          {
            "name": "light-13",
            "target": "off",
            "dimmerAble": false,
            "comments": "target可以是 open 、 close 、 stop"
          },
          {
            "name": "light-14",
            "target": "off",
            "dimmerAble": false,
            "comments": "target可以是 open 、 close 、 stop"
          },
          {
            "name": "light-15",
            "target": "off",
            "dimmerAble": false,
            "comments": "target可以是 open 、 close 、 stop"
          },
          {
            "name": "light-16",
            "target": "off",
            "dimmerAble": false,
            "comments": "target可以是 open 、 close 、 stop"
          },
          {
            "name": "light-17",
            "target": "off",
            "dimmerAble": false,
            "comments": "target可以是 open 、 close 、 stop"
          },
          {
            "name": "customizedDevice-1",
            "target": 2,
            "dimmerAble": false,
            "comments": "target可以是 open 、 close 、 stop"
          },
          {
            "name": "customizedDevice-2",
            "target": 2,
            "dimmerAble": false,
            "comments": "target可以是 open 、 close 、 stop"
          }
        ]
      }
    ],
    [
      "scene-3",
      {
        "name": "总控开",
        "targets": [
          {
            "name": "light-6",
            "target": "on",
            "comments": "target 可以是 on 、 off 、数字"
          },
          {
            "name": "light-7",
            "target": "on",
            "dimmerAble": false,
            "comments": "target可以是 open 、 close 、 stop"
          },
          {
            "name": "light-8",
            "target": "on",
            "dimmerAble": false,
            "comments": "target可以是 open 、 close 、 stop"
          },
          {
            "name": "light-9",
            "target": "on",
            "dimmerAble": false,
            "comments": "target可以是 open 、 close 、 stop"
          },
          {
            "name": "light-10",
            "target": "on",
            "dimmerAble": false,
            "comments": "target可以是 open 、 close 、 stop"
          },
          {
            "name": "light-14",
            "target": "on",
            "dimmerAble": false,
            "comments": "target可以是 open 、 close 、 stop"
          },
          {
            "name": "light-15",
            "target": "on",
            "dimmerAble": false,
            "comments": "target可以是 open 、 close 、 stop"
          },
          {
            "name": "light-16",
            "target": "on",
            "dimmerAble": false,
            "comments": "target可以是 open 、 close 、 stop"
          },
          {
            "name": "light-17",
            "target": "on",
            "dimmerAble": false,
            "comments": "target可以是 open 、 close 、 stop"
          }
        ]
      }
    ],
    [
      "scene-4",
      {
        "name": "总控关",
        "targets": [
          {
            "name": "light-6",
            "target": "off",
            "comments": "target 可以是 on 、 off 、数字"
          },
          {
            "name": "light-7",
            "target": "off",
            "dimmerAble": false,
            "comments": "target可以是 open 、 close 、 stop"
          },
          {
            "name": "light-8",
            "target": "off",
            "dimmerAble": false,
            "comments": "target可以是 open 、 close 、 stop"
          },
          {
            "name": "light-9",
            "target": "off",
            "dimmerAble": false,
            "comments": "target可以是 open 、 close 、 stop"
          },
          {
            "name": "light-10",
            "target": "off",
            "dimmerAble": false,
            "comments": "target可以是 open 、 close 、 stop"
          },
          {
            "name": "light-14",
            "target": "off",
            "dimmerAble": false,
            "comments": "target可以是 open 、 close 、 stop"
          },
          {
            "name": "light-15",
            "target": "off",
            "dimmerAble": false,
            "comments": "target可以是 open 、 close 、 stop"
          },
          {
            "name": "light-16",
            "target": "off",
            "dimmerAble": false,
            "comments": "target可以是 open 、 close 、 stop"
          },
          {
            "name": "light-17",
            "target": "off",
            "dimmerAble": false,
            "comments": "target可以是 open 、 close 、 stop"
          }
        ]
      }
    ],
    [
      "scene-5",
      {
        "name": "会客",
        "targets": [
          {
            "name": "light-3",
            "target": "on",
            "comments": "target 可以是 on 、 off 、数字"
          },
          {
            "name": "light-4",
            "target": "on",
            "dimmerAble": false,
            "comments": "target可以是 open 、 close 、 stop"
          },
          {
            "name": "light-5",
            "target": "on",
            "dimmerAble": false,
            "comments": "target可以是 open 、 close 、 stop"
          },
          {
            "name": "light-11",
            "target": "on",
            "dimmerAble": false,
            "comments": "target可以是 open 、 close 、 stop"
          },
          {
            "name": "light-12",
            "target": "on",
            "dimmerAble": false,
            "comments": "target可以是 open 、 close 、 stop"
          },
          {
            "name": "light-13",
            "target": "on",
            "dimmerAble": false,
            "comments": "target可以是 open 、 close 、 stop"
          },
          {
            "name": "customizedDevice-5",
            "target": 1,
            "dimmerAble": false,
            "comments": "target可以是 open 、 close 、 stop"
          },
          {
            "name": "customizedDevice-7",
            "target": 1,
            "dimmerAble": false,
            "comments": "target可以是 open 、 close 、 stop"
          }
        ]
      }
    ],
    [
      "scene-6",
      {
        "name": "休息-会客",
        "targets": [
          {
            "name": "light-3",
            "target": "off",
            "comments": "target 可以是 on 、 off 、数字"
          },
          {
            "name": "light-4",
            "target": "off",
            "dimmerAble": false,
            "comments": "target可以是 open 、 close 、 stop"
          },
          {
            "name": "light-5",
            "target": "off",
            "dimmerAble": false,
            "comments": "target可以是 open 、 close 、 stop"
          },
          {
            "name": "light-11",
            "target": "off",
            "dimmerAble": false,
            "comments": "target可以是 open 、 close 、 stop"
          },
          {
            "name": "light-12",
            "target": "off",
            "dimmerAble": false,
            "comments": "target可以是 open 、 close 、 stop"
          },
          {
            "name": "light-13",
            "target": "off",
            "dimmerAble": false,
            "comments": "target可以是 open 、 close 、 stop"
          },
          {
            "name": "customizedDevice-5",
            "target": 2,
            "dimmerAble": false,
            "comments": "target可以是 open 、 close 、 stop"
          },
          {
            "name": "customizedDevice-5",
            "target": 2,
            "dimmerAble": false,
            "comments": "target可以是 open 、 close 、 stop"
          }
        ]
      }
    ],
    [
      "scene-7",
      {
        "name": "病房窗帘开",
        "targets": [
          {
            "name": "customizedDevice-1",
            "target": 1,
            "comments": "target 可以是 on 、 off 、数字"
          }
        ]
      }
    ],
    [
      "scene-8",
      {
        "name": "病房窗帘关",
        "targets": [
          {
            "name": "customizedDevice-1",
            "target": 2,
            "comments": "target 可以是 on 、 off 、数字"
          }
        ]
      }
    ],
    [
      "scene-9",
      {
        "name": "病房纱窗开",
        "targets": [
          {
            "name": "customizedDevice-2",
            "target": 1,
            "comments": "target 可以是 on 、 off 、数字"
          }
        ]
      }
    ],
    [
      "scene-10",
      {
        "name": "病房纱窗关",
        "targets": [
          {
            "name": "customizedDevice-2",
            "target": 2,
            "comments": "target 可以是 on 、 off 、数字"
          }
        ]
      }
    ],
    [
      "scene-11",
      {
        "name": "会客厅窗帘开",
        "targets": [
          {
            "name": "customizedDevice-5",
            "target": 1,
            "comments": "target 可以是 on 、 off 、数字"
          }
        ]
      }
    ],
    [
      "scene-12",
      {
        "name": "会客厅窗帘关",
        "targets": [
          {
            "name": "customizedDevice-5",
            "target": 2,
            "comments": "target 可以是 on 、 off 、数字"
          }
        ]
      }
    ],
    [
      "scene-13",
      {
        "name": "会客厅纱窗开",
        "targets": [
          {
            "name": "customizedDevice-6",
            "target": 1,
            "comments": "target 可以是 on 、 off 、数字"
          }
        ]
      }
    ],
    [
      "scene-14",
      {
        "name": "会客厅纱窗关",
        "targets": [
          {
            "name": "customizedDevice-6",
            "target": 2,
            "comments": "target 可以是 on 、 off 、数字"
          }
        ]
      }
    ],
    [
      "scene-15",
      {
        "name": "会客厅窗帘2开",
        "targets": [
          {
            "name": "customizedDevice-7",
            "target": 1,
            "comments": "target 可以是 on 、 off 、数字"
          }
        ]
      }
    ],
    [
      "scene-16",
      {
        "name": "会客厅窗帘2关",
        "targets": [
          {
            "name": "customizedDevice-7",
            "target": 2,
            "comments": "target 可以是 on 、 off 、数字"
          }
        ]
      }
    ],
    [
      "scene-17",
      {
        "name": "会客厅纱窗2开",
        "targets": [
          {
            "name": "customizedDevice-8",
            "target": 1,
            "comments": "target 可以是 on 、 off 、数字"
          }
        ]
      }
    ],
    [
      "scene-18",
      {
        "name": "会客厅纱窗2关",
        "targets": [
          {
            "name": "customizedDevice-8",
            "target": 2,
            "comments": "target 可以是 on 、 off 、数字"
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
          "device": 2,
          "type": "DI",
          "address": 1,
          "Model": "Laffey",
          "property": "SWITCH-1"
        }
      ],
      "output": [{ "type": "output", "name": ["light-14"] }]
    },
    {
      "funtion": "toggleLight",
      "input": [
        {
          "channel": "Serial485",
          "device": 2,
          "type": "DI",
          "address": 1,
          "Model": "Laffey",
          "property": "SWITCH-2"
        }
      ],
      "output": [{ "type": "output", "name": ["light-8", "light-9"] }]
    },
    {
      "funtion": "toggleLight",
      "input": [
        {
          "channel": "Serial485",
          "device": 2,
          "type": "DI",
          "address": 3,
          "Model": "Laffey",
          "property": "SWITCH-1"
        }
      ],
      "output": [{ "type": "output", "name": ["light-17"] }]
    },
    {
      "funtion": "triggerScene",
      "input": [
        {
          "channel": "Serial485",
          "device": 2,
          "type": "DI",
          "address": 3,
          "Model": "Laffey",
          "property": "SWITCH-2"
        }
      ],
      "output": [{ "type": "scene", "name": "scene-1" }]
    },
    {
      "funtion": "toggleScene",
      "input": [
        {
          "channel": "Serial485",
          "device": 2,
          "type": "DI",
          "address": 4,
          "Model": "Laffey",
          "property": "SWITCH-1"
        }
      ],
      "output": [
        { "type": "scene", "name": "scene-3" },
        { "type": "scene", "name": "scene-4" }
      ]
    },
    {
      "funtion": "toggleLight",
      "input": [
        {
          "channel": "Serial485",
          "device": 2,
          "type": "DI",
          "address": 5,
          "Model": "Laffey",
          "property": "SWITCH-1"
        }
      ],
      "output": [{ "type": "output", "name": ["light-11"] }]
    },
    {
      "funtion": "toggleLight",
      "input": [
        {
          "channel": "Serial485",
          "device": 2,
          "type": "DI",
          "address": 5,
          "Model": "Laffey",
          "property": "SWITCH-2"
        }
      ],
      "output": [{ "type": "output", "name": ["light-1", "light-2"] }]
    },
    {
      "funtion": "triggerScene",
      "input": [
        {
          "channel": "Serial485",
          "device": 2,
          "type": "DI",
          "address": 6,
          "Model": "Laffey",
          "property": "SWITCH-1"
        }
      ],
      "output": [{ "type": "scene", "name": "scene-2" }]
    },
    {
      "funtion": "triggerScene",
      "input": [
        {
          "channel": "Serial485",
          "device": 2,
          "type": "DI",
          "address": 6,
          "Model": "Laffey",
          "property": "SWITCH-2"
        }
      ],
      "output": [{ "type": "scene", "name": "scene-1" }]
    },
    {
      "funtion": "triggerScene",
      "input": [
        {
          "channel": "Serial485",
          "device": 2,
          "type": "DI",
          "address": 8,
          "Model": "Laffey",
          "property": "SWITCH-1"
        }
      ],
      "output": [{ "type": "scene", "name": "scene-5" }]
    },
    {
      "funtion": "triggerScene",
      "input": [
        {
          "channel": "Serial485",
          "device": 2,
          "type": "DI",
          "address": 8,
          "Model": "Laffey",
          "property": "SWITCH-2"
        }
      ],
      "output": [{ "type": "scene", "name": "scene-6" }]
    },
    {
      "funtion": "triggerScene",
      "input": [
        {
          "channel": "Serial485",
          "device": 2,
          "type": "DI",
          "address": 2,
          "Model": "Laffey",
          "property": "SWITCH-1"
        }
      ],
      "output": [{ "type": "scene", "name": "scene-7" }]
    },
    {
      "funtion": "triggerScene",
      "input": [
        {
          "channel": "Serial485",
          "device": 2,
          "type": "DI",
          "address": 2,
          "Model": "Laffey",
          "property": "SWITCH-2"
        }
      ],
      "output": [{ "type": "scene", "name": "scene-8" }]
    },
    {
      "funtion": "triggerScene",
      "input": [
        {
          "channel": "Serial485",
          "device": 2,
          "type": "DI",
          "address": 2,
          "Model": "Laffey",
          "property": "SWITCH-3"
        }
      ],
      "output": [{ "type": "scene", "name": "scene-9" }]
    },
    {
      "funtion": "triggerScene",
      "input": [
        {
          "channel": "Serial485",
          "device": 2,
          "type": "DI",
          "address": 2,
          "Model": "Laffey",
          "property": "SWITCH-4"
        }
      ],
      "output": [{ "type": "scene", "name": "scene-10" }]
    },
    {
      "funtion": "triggerScene",
      "input": [
        {
          "channel": "Serial485",
          "device": 2,
          "type": "DI",
          "address": 7,
          "Model": "Laffey",
          "property": "SWITCH-1"
        }
      ],
      "output": [{ "type": "scene", "name": "scene-11" }]
    },
    {
      "funtion": "triggerScene",
      "input": [
        {
          "channel": "Serial485",
          "device": 2,
          "type": "DI",
          "address": 7,
          "Model": "Laffey",
          "property": "SWITCH-2"
        }
      ],
      "output": [{ "type": "scene", "name": "scene-12" }]
    },
    {
      "funtion": "triggerScene",
      "input": [
        {
          "channel": "Serial485",
          "device": 2,
          "type": "DI",
          "address": 7,
          "Model": "Laffey",
          "property": "SWITCH-3"
        }
      ],
      "output": [{ "type": "scene", "name": "scene-13" }]
    },
    {
      "funtion": "triggerScene",
      "input": [
        {
          "channel": "Serial485",
          "device": 2,
          "type": "DI",
          "address": 7,
          "Model": "Laffey",
          "property": "SWITCH-4"
        }
      ],
      "output": [{ "type": "scene", "name": "scene-14" }]
    },
    {
      "funtion": "triggerScene",
      "input": [
        {
          "channel": "Serial485",
          "device": 2,
          "type": "DI",
          "address": 7,
          "Model": "Laffey",
          "property": "SWITCH-1"
        }
      ],
      "output": [{ "type": "scene", "name": "scene-15" }]
    },
    {
      "funtion": "triggerScene",
      "input": [
        {
          "channel": "Serial485",
          "device": 2,
          "type": "DI",
          "address": 7,
          "Model": "Laffey",
          "property": "SWITCH-2"
        }
      ],
      "output": [{ "type": "scene", "name": "scene-16" }]
    },
    {
      "funtion": "triggerScene",
      "input": [
        {
          "channel": "Serial485",
          "device": 2,
          "type": "DI",
          "address": 7,
          "Model": "Laffey",
          "property": "SWITCH-3"
        }
      ],
      "output": [{ "type": "scene", "name": "scene-17" }]
    },
    {
      "funtion": "triggerScene",
      "input": [
        {
          "channel": "Serial485",
          "device": 2,
          "type": "DI",
          "address": 7,
          "Model": "Laffey",
          "property": "SWITCH-4"
        }
      ],
      "output": [{ "type": "scene", "name": "scene-18" }]
    }
  ],
  "conditions": [],
  "ifttt": [],
  "room": "F3EL-ZHBF-04",
  "meetingRoomConfig": {
    "humanLeaveDelayMinutes": 15,
    "meetingPrepareAheadMinutes": 10,
    "onlyTriggerWhenIdle": 1,
    "meetingLogicEnable": 1
  },
  "bacnet": { "instance": 74203, "name": "F3EL-ZHBF-04", "net": 203 },
  "Serial485-Baud": [
    { "label": 2400, "value": 2400 },
    { "label": 4800, "value": 4800 },
    { "label": 9600, "value": 9600 },
    { "label": 14400, "value": 14400 },
    { "label": 19200, "value": 19200 },
    { "label": 38400, "value": 38400 },
    { "label": 57600, "value": 57600 },
    { "label": 115200, "value": 115200 }
  ],
  "Serial485-DataBit": [
    { "label": 5, "value": 5 },
    { "label": 6, "value": 6 },
    { "label": 7, "value": 7 },
    { "label": 8, "value": 8 }
  ],
  "Serial485-StopBit": [
    { "label": 1, "value": 1 },
    { "label": 1.5, "value": 1.5 },
    { "label": 2, "value": 2 }
  ],
  "Serial485-Parity": [
    { "label": "None", "value": "None" },
    { "label": "Odd", "value": "Odd" },
    { "label": "Even", "value": "Even" },
    { "label": "Mark", "value": "Mark" },
    { "label": "Space", "value": "Space" }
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
      "Baud": 38400,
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
      "label": "存在传感器-EDQ254",
      "value": "EDQ254",
      "type": "human-sensor",
      "properties": [
        "WorkState",
        "LightLumin",
        "Indicator",
        "SensorRange",
        "DelayTimer",
        "LuminThreshold",
        "LuminDiff",
        "DevicePositioning"
      ]
    },
    {
      "label": "和祐温控器-四档风",
      "value": "HY-GTH-86-4fanspeed",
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
      "label": "和祐温控器-三档风",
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
      "IOs": { "AO": 0, "DI": 3, "DO": 3 }
    },
    {
      "value": "MK6602",
      "label": "悟空IO-MK6602",
      "IOs": { "AO": 2, "DI": 6, "DO": 6 }
    }
  ],
  "IO": [
    { "device": 1, "enable": true, "Model": "MK6602" },
    { "device": 2, "enable": true, "Model": "MK6602" },
    { "device": 3, "enable": true, "Model": "MK6602" },
    { "device": 4, "enable": true, "Model": "MK6602" },
    { "device": 5, "enable": true, "Model": "MK6602" },
    { "device": 6, "enable": false, "Model": "MK6602" },
    { "device": 7, "enable": false, "Model": "MK6602" },
    { "device": 8, "enable": false, "Model": "MK6602" },
    { "device": 9, "enable": false, "Model": "MK6602" },
    { "device": 10, "enable": false, "Model": "MK6602" },
    { "device": 11, "enable": false, "Model": "MK6602" },
    { "device": 12, "enable": false, "Model": "MK6602" },
    { "device": 13, "enable": false, "Model": "MK6602" },
    { "device": 14, "enable": false, "Model": "MK6602" },
    { "device": 15, "enable": false, "Model": "MK6602" }
  ],
  "sanitize": [],
  "Zigbee-List": [],
  "apiVersion": 1,
  "model": "WUWARD",
  "ethernet": {
    "address": "172.28.74.203",
    "netmask": "255.255.255.0",
    "gateway": "172.28.74.254",
    "mac": "aa:90:df:a4:e0:42",
    "plugin": { "ETH1": true, "ETH2": false }
  },
  "zigbeeOpenNet": false,
  "wifi": { "ssid": "", "address": "", "connected": false, "status": "on" }
};
