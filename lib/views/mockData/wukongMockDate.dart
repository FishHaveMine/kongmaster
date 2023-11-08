var mockDate = {
   "IO": [
      {
          "device": 1,
          "enable": false
      },
      {
          "device": 2,
          "enable": false
      },
      {
          "device": 3,
          "enable": false
      },
      {
          "device": 4,
          "enable": false
      },
      {
          "device": 5,
          "enable": false
      },
      {
          "device": 6,
          "enable": false
      },
      {
          "device": 7,
          "enable": false
      },
      {
          "device": 8,
          "enable": true
      }
  ],
  "output": [
      [
          "light-1",
          {
              "name": "未命名灯1",
              "channel": "IO",
              "type": "light",
              "relay": {
                  "enable": true,
                  "device": 8,
                  "type": "BO",
                  "address": 1
              },
              "dimmer": {
                  "enable": false,
                  "device": 1,
                  "type": "AO",
                  "address": 1
              },
              "id": "light-1",
              "bus": 0,
              "address": 0,
              "Mac": "",
              "endpoint": 0
          }
      ],
      [
          "light-2",
          {
              "name": "未命名灯2",
              "channel": "IO",
              "type": "light",
              "relay": {
                  "enable": true,
                  "device": 8,
                  "type": "BO",
                  "address": 2
              },
              "dimmer": {
                  "enable": false,
                  "device": 1,
                  "type": "AO",
                  "address": 1
              },
              "id": "light-2",
              "bus": 0,
              "address": 0,
              "Mac": "",
              "endpoint": 0
          }
      ],
      [
          "light-3",
          {
              "name": "未命名灯3",
              "channel": "IO",
              "type": "light",
              "relay": {
                  "enable": true,
                  "device": 8,
                  "type": "BO",
                  "address": 3
              },
              "dimmer": {
                  "enable": false,
                  "device": 1,
                  "type": "AO",
                  "address": 1
              },
              "id": "light-3",
              "bus": 0,
              "address": 0,
              "Mac": "",
              "endpoint": 0
          }
      ],
      [
          "light-4",
          {
              "name": "无障碍卫生间-廊灯",
              "channel": "IO",
              "type": "light",
              "relay": {
                  "enable": true,
                  "device": 3,
                  "type": "BO",
                  "address": 1
              },
              "dimmer": {
                  "enable": false,
                  "device": 1,
                  "type": "AO",
                  "address": 1
              },
              "id": "light-4",
              "bus": 0,
              "address": 0,
              "Mac": "",
              "endpoint": 0
          }
      ],
      [
          "light-5",
          {
              "name": "无障碍卫生间-卫灯",
              "channel": "IO",
              "type": "light",
              "relay": {
                  "enable": true,
                  "device": 3,
                  "type": "BO",
                  "address": 2
              },
              "dimmer": {
                  "enable": false,
                  "device": 1,
                  "type": "AO",
                  "address": 1
              },
              "id": "light-5",
              "bus": 0,
              "address": 0,
              "Mac": "",
              "endpoint": 0
          }
      ],
      [
          "light-6",
          {
              "name": "无障碍卫生间-换气扇",
              "channel": "IO",
              "type": "light",
              "relay": {
                  "enable": true,
                  "device": 3,
                  "type": "BO",
                  "address": 3
              },
              "dimmer": {
                  "enable": false,
                  "device": 1,
                  "type": "AO",
                  "address": 1
              },
              "id": "light-6",
              "bus": 0,
              "address": 0,
              "Mac": "",
              "endpoint": 0
          }
      ],
      [
          "light-7",
          {
              "name": "客厅-筒灯",
              "channel": "IO",
              "type": "light",
              "relay": {
                  "enable": true,
                  "device": 3,
                  "type": "BO",
                  "address": 4
              },
              "dimmer": {
                  "enable": true,
                  "device": 1,
                  "type": "AO",
                  "address": 1
              },
              "max": "10",
              "id": "light-7",
              "bus": 0,
              "address": 0,
              "Mac": "",
              "endpoint": 0
          }
      ],
      [
          "light-8",
          {
              "name": "客厅-吊灯",
              "channel": "IO",
              "type": "light",
              "relay": {
                  "enable": true,
                  "device": 3,
                  "type": "BO",
                  "address": 5
              },
              "dimmer": {
                  "enable": true,
                  "device": 1,
                  "type": "AO",
                  "address": 2
              },
              "max": "10",
              "id": "light-8",
              "bus": 0,
              "address": 0,
              "Mac": "",
              "endpoint": 0
          }
      ],
      [
          "light-9",
          {
              "name": "客厅-藏灯",
              "channel": "IO",
              "type": "light",
              "relay": {
                  "enable": true,
                  "device": 3,
                  "type": "BO",
                  "address": 6
              },
              "dimmer": {
                  "enable": true,
                  "device": 2,
                  "type": "AO",
                  "address": 1
              },
              "max": "10",
              "id": "light-9",
              "bus": 0,
              "address": 0,
              "Mac": "",
              "endpoint": 0
          }
      ],
      [
          "light-10",
          {
              "name": "病区-筒灯",
              "channel": "IO",
              "type": "light",
              "relay": {
                  "enable": true,
                  "device": 4,
                  "type": "BO",
                  "address": 1
              },
              "dimmer": {
                  "enable": true,
                  "device": 4,
                  "type": "AO",
                  "address": 1
              },
              "max": "10",
              "id": "light-10",
              "bus": 0,
              "address": 0,
              "Mac": "",
              "endpoint": 0
          }
      ],
      [
          "light-11",
          {
              "name": "病区-灯盘",
              "channel": "IO",
              "type": "light",
              "relay": {
                  "enable": true,
                  "device": 4,
                  "type": "BO",
                  "address": 2
              },
              "dimmer": {
                  "enable": true,
                  "device": 4,
                  "type": "AO",
                  "address": 2
              },
              "max": "10",
              "id": "light-11",
              "bus": 0,
              "address": 0,
              "Mac": "",
              "endpoint": 0
          }
      ],
      [
          "light-12",
          {
              "name": "病区-灯带",
              "channel": "IO",
              "type": "light",
              "relay": {
                  "enable": true,
                  "device": 4,
                  "type": "BO",
                  "address": 3
              },
              "dimmer": {
                  "enable": true,
                  "device": 2,
                  "type": "AO",
                  "address": 2
              },
              "max": "10",
              "id": "light-12",
              "bus": 0,
              "address": 0,
              "Mac": "",
              "endpoint": 0
          }
      ],
      [
          "light-13",
          {
              "name": "病区-阅读灯",
              "channel": "IO",
              "type": "light",
              "relay": {
                  "enable": true,
                  "device": 4,
                  "type": "BO",
                  "address": 4
              },
              "dimmer": {
                  "enable": true,
                  "device": 3,
                  "type": "AO",
                  "address": 1
              },
              "max": "10",
              "id": "light-13",
              "bus": 0,
              "address": 0,
              "Mac": "",
              "endpoint": 0
          }
      ],
      [
          "light-14",
          {
              "name": "病区-夜灯",
              "channel": "IO",
              "type": "light",
              "relay": {
                  "enable": true,
                  "device": 4,
                  "type": "BO",
                  "address": 5
              },
              "dimmer": {
                  "enable": true,
                  "device": 3,
                  "type": "AO",
                  "address": 2
              },
              "max": "10",
              "id": "light-14",
              "bus": 0,
              "address": 0,
              "Mac": "",
              "endpoint": 0
          }
      ],
      [
          "light-15",
          {
              "name": "未命名灯15",
              "channel": "IO",
              "type": "light",
              "relay": {
                  "enable": true,
                  "device": 8,
                  "type": "BO",
                  "address": 6
              },
              "dimmer": {
                  "enable": false,
                  "device": 1,
                  "type": "AO",
                  "address": 1
              },
              "id": "light-15",
              "bus": 0,
              "address": 0,
              "Mac": "",
              "endpoint": 0
          }
      ],
      [
          "curtain-0",
          {
              "name": "病区-纱帘",
              "channel": "IO",
              "type": "curtain",
              "open": {
                  "enable": true,
                  "device": 1,
                  "type": "BO",
                  "address": 1
              },
              "close": {
                  "enable": true,
                  "device": 1,
                  "type": "BO",
                  "address": 2
              },
              "delay": 15,
              "bus": 0,
              "address": 1,
              "Mac": "BD3245234",
              "endpoint": 1,
              "id": "curtain-0"
          }
      ],
      [
          "curtain-1",
          {
              "name": "病区-布帘",
              "channel": "IO",
              "type": "curtain",
              "open": {
                  "enable": true,
                  "device": 1,
                  "type": "BO",
                  "address": 3
              },
              "close": {
                  "enable": true,
                  "device": 1,
                  "type": "BO",
                  "address": 4
              },
              "delay": 15,
              "bus": 0,
              "address": 1,
              "Mac": "BD3245234",
              "endpoint": 1,
              "id": "curtain-1"
          }
      ],
      [
          "curtain-2",
          {
              "name": "客厅-纱帘",
              "channel": "IO",
              "type": "curtain",
              "open": {
                  "enable": true,
                  "device": 1,
                  "type": "BO",
                  "address": 5
              },
              "close": {
                  "enable": true,
                  "device": 1,
                  "type": "BO",
                  "address": 6
              },
              "delay": 15,
              "bus": 0,
              "address": 1,
              "Mac": "BD3245234",
              "endpoint": 1,
              "id": "curtain-2"
          }
      ],
      [
          "curtain-3",
          {
              "name": "客厅-布帘",
              "channel": "IO",
              "type": "curtain",
              "open": {
                  "enable": true,
                  "device": 2,
                  "type": "BO",
                  "address": 1
              },
              "close": {
                  "enable": true,
                  "device": 2,
                  "type": "BO",
                  "address": 2
              },
              "delay": 15,
              "bus": 0,
              "address": 1,
              "Mac": "BD3245234",
              "endpoint": 1,
              "id": "curtain-3"
          }
      ],
      [
          "curtain-4",
          {
              "name": "纱",
              "type": "curtain",
              "channel": "IO",
              "open": {
                  "enable": true,
                  "device": 8,
                  "type": "BO",
                  "address": 5
              },
              "close": {
                  "enable": true,
                  "device": 8,
                  "type": "BO",
                  "address": 6
              },
              "delay": 5
          }
      ],
      [
          "curtain-5",
          {
              "name": "布",
              "type": "curtain",
              "channel": "IO",
              "open": {
                  "enable": true,
                  "device": 8,
                  "type": "BO",
                  "address": 3
              },
              "close": {
                  "enable": true,
                  "device": 8,
                  "type": "BO",
                  "address": 4
              },
              "delay": 5
          }
      ],
      [
          "ac-1",
          {
              "name": "测试空调",
              "type": "ac",
              "channel": "Zigbee",
              "Mac": "DC8E95FFFE138920",
              "endpoint": 1
          }
      ]
  ],
  "scene": [
      [
          "查房",
          {
              "name": "查房",
              "targets": [
                  {
                      "name": "light-10",
                      "target": 100,
                      "DimmerAble": true
                  },
                  {
                      "name": "light-11",
                      "target": 100,
                      "DimmerAble": true
                  },
                  {
                      "name": "light-12",
                      "target": 100,
                      "DimmerAble": true
                  },
                  {
                      "name": "curtain-3",
                      "target": "open",
                  },
                  {
                      "name": "curtain-1",
                      "target": "open",
                  }
              ]
          }
      ],
      ],
  "input": [
      {
          "funtion": "toggleLight",
          "input": [
              {
                  "channel": "Zigbee",
                  "device": 0,
                  "type": "BI",
                  "address": 0,
                  "endpoint": 2,
                  "Mac": "9035EAFFFE842ADD"
              }
          ],
          "output": [
              {
                  "type": "output",
                  "name": "light-15"
              }
          ]
      }
  ],
  "conditions": [],
  "ifttt": [],
  "room": "2202",
  "bacnet": {
      "instance": "19903",
      "name": "WU-WARD-Unit"
  },
  "Serial485": [
      {
          "Name": "BUS-1",
          "Port": "/dev/ttySU0",
          "Baud": 9600,
          "DataBit": 8,
          "StopBit": 1,
          "Parity": "None",
          "Model": "KJRP86",
          "Enable": [
              8
          ],
          "type": "ac",
          "name": "BUS-1",
          "text": "BUS-1",
          "value": 0
      },
      {
          "Name": "BUS-2",
          "Port": "/dev/ttySU1",
          "Baud": 9600,
          "DataBit": 8,
          "StopBit": 1,
          "Parity": "None",
          "Model": "KSM",
          "Enable": [
              1,
              2,
              7
          ],
          "type": "env-sensor",
          "name": "BUS-2",
          "text": "BUS-2",
          "value": 1
      },
      {
          "Name": "BUS-3",
          "Port": "/dev/ttySU2",
          "Baud": 9600,
          "DataBit": 8,
          "StopBit": 1,
          "Parity": "None",
          "Model": "",
          "Enable": [],
          "type": "",
          "dimmer": false,
          "name": "BUS-3",
          "text": "BUS-3",
          "value": 2
      }
  ],
  "Serial485-Baud": [
      {
          "label": 2400,
          "value": 2400
      },
      {
          "label": 4800,
          "value": 4800
      },
      {
          "label": 9600,
          "value": 9600
      },
      {
          "label": 14400,
          "value": 14400
      },
      {
          "label": 19200,
          "value": 19200
      },
      {
          "label": 38400,
          "value": 38400
      },
      {
          "label": 57600,
          "value": 57600
      },
      {
          "label": 115200,
          "value": 115200
      }
  ],
  "Serial485-DataBit": [
      {
          "label": 5,
          "value": 5
      },
      {
          "label": 6,
          "value": 6
      },
      {
          "label": 7,
          "value": 7
      },
      {
          "label": 8,
          "value": 8
      }
  ],
  "Serial485-StopBit": [
      {
          "label": 1,
          "value": 1
      },
      {
          "label": 1.5,
          "value": 1.5
      },
      {
          "label": 2,
          "value": 2
      }
  ],
  "Serial485-Parity": [
      {
          "label": "None",
          "value": "None"
      },
      {
          "label": "Odd",
          "value": "Odd"
      },
      {
          "label": "Even",
          "value": "Even"
      },
      {
          "label": "Mark",
          "value": "Mark"
      },
      {
          "label": "Space",
          "value": "Space"
      }
  ],
  "Serial485-Model": [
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
              "valve2Status"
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
              "CH2O"
          ]
      },
      {
          "label": "电量表-DDSU666.004",
          "value": "DDSU666.004",
          "type": "ele-meter",
          "properties": [
              "Voltage",
              "Current",
              "EP"
          ]
      }
  ],
  "WU-IO-Model": [
      {
          "value": "MK6602",
          "label": "悟空IO-MK6602",
          "IOs": {
              "AO": 2,
              "DI": 6,
              "DO": 6
          }
      }
  ],
  "Zigbee-List": [
      {
          "Mac": "7CB94C78C4AC0000",
          "Name": "midea.switch.010.003",
          "type": "switch",
          "dimmer": false,
          "endpoints": 2,
          "Instance": 2999004,
          "modelName": "midea.switch.010.003",
          "properties": [
              [
                  "OnOff"
              ],
              [
                  "OnOff"
              ]
          ]
      },
      {
          "Mac": "9035EAFFFE842ADD",
          "Name": "midea.switch.010.003-2",
          "type": "switch",
          "dimmer": false,
          "endpoints": 2,
          "Instance": 2999005,
          "modelName": "midea.switch.010.003",
          "properties": [
              [
                  "OnOff"
              ],
              [
                  "OnOff"
              ]
          ]
      },
      {
          "Mac": "DC8E95FFFE138920",
          "Name": "midea.cacAirHeat.001.003",
          "type": "ac",
          "dimmer": false,
          "endpoints": 3,
          "Instance": 2999001,
          "modelName": "midea.cacAirHeat.001.003",
          "properties": [
              [
                  "OnOff",
                  "SystemMode",
                  "OcuppiedHeatingSetpoint",
                  "LocalTemperature",
                  "AcErrorCode",
                  "FanMode"
              ],
              [
                  "OnOff",
                  "OcuppiedHeatingSetpoint"
              ],
              [
                  "OnOff",
                  "FanMode"
              ]
          ]
      },
      {
          "Mac": "04CD15FFFEBA6222",
          "Name": "midea.curtain.002.003",
          "type": "curtain",
          "dimmer": false,
          "endpoints": 2,
          "Instance": 2999002,
          "modelName": "midea.curtain.002.003",
          "properties": [
              [
                  "OnOff"
              ],
              [
                  "OnOff"
              ]
          ]
      }
  ],
  "model": "WUWARD",
  "ethernet": {
      "address": "192.168.100.185",
      "netmask": "255.255.255.0",
      "gateway": "192.168.100.1",
      "plugin": {
          "ETH1": false,
          "ETH2": false
      }
  },
  "zigbeeOpenNet": false,
  "wifi": {
      "ssid": "MK-001",
      "address": "",
      "connected": false,
      "status": "on"
  }
};
