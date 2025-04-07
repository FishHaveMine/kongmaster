const dgram = require('dgram');
const { join } = require('path');

const server = dgram.createSocket('udp4');

server.on('error', (err) => {
  console.log(`Server error:\n${err.stack}`);
  server.close();
});

function reanNum (max, min) {
  return Math.floor(Math.random() * (max - min) + max)
}
var common = {
  common: {
    isAutoLock:1,
    bgColor:1
  }
};
var devices = {
  'deviceList': [
    { "n": "hello1", "idx": 300100 },
    { "n": "hello2", "idx": 300200 },
    { "n": "hello1", "idx": 300300 },
    { "n": "hello2", "idx": 300400 },
    { "n": "hello1", "idx": 300500 },
    { "n": "hello2", "idx": 300600 },
    { "n": "hello1", "idx": 300700 },
    { "n": "hello2", "idx": 300800 },
    { "n": "hello1", "idx": 300900 },
    { "n": "hello2", "idx": 301000 },
    { "n": "sensor", "idx": 1100100 },
    { "n": "light0", "idx": 1200200 }
  ]
  // [
  //   // { "idx": 2, "n": "22", "t": 2, "a": 1 },
  //   // { "idx": 3, "n": "33", "t": 2, "a": 2 },
  //   // { "idx": 4, "n": "", "t": 3, "a": 1 },
  //   // { "idx": 5, "n": "", "t": 3, "a": 2 },
  //   // { "idx": 6, "n": "", "t": 10, "a": 1 },
  //   // { "idx": 7, "n": "", "t": 11, "a": 1 },
  //   // { "idx": 8, "n": "", "t": 12, "a": 1, "a2": 0 },
  //   // { "idx": 9, "n": "", "t": 12, "a": 1, "a2": 1 },
  //   // { "idx": 10, "n": "", "t": 12, "a": 2, "a2": 0 },
  //   // { "idx": 11, "n": "", "t": 12, "a": 2, "a2": 1 }
  // ]
};
var scenes = {
  'sceneList': 
  [
    // {
    //   "idx": 1,
    //   "n": "on",
    //   "des": "on1",
    //   "turnon": [1, 2, 3, 4, 5],
    //   "turnoff": [6,7,8]
    // },
    // {
    //   "idx": 2,
    //   "des": "on1",
    //   "n": "off"
    // },
    // {
    //   "idx": 3,
    //   "des": "on1",
    //   "n": "eco"
    // },
    // {
    //   "idx": 4,
    //   "des": "on1",
    //   "n": "selfdefine-1"
    // },
    // {
    //   "idx": 5,
    //   "des": "on1",
    //   "n": "selfdefine-2"
    // },
    // {
    //   "idx": 6,
    //   "des": "on1",
    //   "n": "selfdefine-3"
    // }
  ]
};
var schedule = {
  'scheduleList': null
  // [
  //   // {"n":"测试1","t":"10:50","wdays":255,"scIdx":1}
  //   // { "n": "schedule1", "time": "10:50", "weekdays": "1234567", "sceneIdx": 1 },
  //   // { "n": "schedule2", "time": "10:50", "weekdays": "1234", "sceneIdx": 2 },
  // ]
};

// gettoken	获取token
// get_device_status	获取设备状态
// device_control	控制设备
// set_config_common	设置common配置
// set_config_deviceList	设置设备列表
// set_config_sceneList	设置情景配置
// set_config_scheduleList	设置日程配置
// get_config_common	获取common配置
// get_config_deviceList	获取设备列表
// get_config_sceneList	获取情景配置
// get_config_scheduleList	获取日程配置
// get_ac_list	获取空调列表
// search_ac_bus	搜索空调总线

const crypto = require('crypto');

// 生成指定长度的随机字符串
function generateRandomString (length) {
  const bytes = crypto.randomBytes(length);
  return bytes.toString('hex');
}

// 生成指定长度的随机数字字符串
function generateRandomNumberString (length) {
  const bytes = crypto.randomBytes(length);
  const number = parseInt(bytes.toString('hex'), 16);
  return number.toString().substr(0, length);
}

var loginport = 0;
var ota_rx_lenpre = 0; // 固件已经收到长度
server.on('message', (msg, rinfo) => {
    // Respond to broadcast
    var bus = 1;
    const decoder = new TextDecoder('utf-8');
    msg = decoder.decode(msg)
    var msgType = JSON.parse(msg);
    var response = '';
  console.log(`Received message from ${rinfo.address}:${rinfo.port}: ${loginport}  ${loginport != rinfo.port && msgType['op'] !="gettoken"}`);


  var OTAURL = '';
  var ota_total_len = -1;  //固件总长度
  var ota_rx_len = -1; // 固件已经收到长度
  if (msg != 'Hello, DDS!') {
    const random = Math.floor(Math.random() * 3) + 1;

    switch (msgType['op']) {
      case 'gettoken':
        loginport = rinfo.port;
        response = JSON.stringify({
          op: 'gettoken',
          seq: msgType['seq'],type:"dds_vrf",
          name: 'xxxx', // 假设一个固定的 name 值
          isAck: 1,
          data: {},
          token: generateRandomString(7),
          sign: 'xxxxxxxx'
        });
        break;

      case 'get_device_status':
      
        msgType['data'] = {
          "deviceList":
            [
              // { "idx": 300100, "online": 1, "onoff": Math.random() > 0.5 ? 1 : 0, "mode": 6, "temp": Math.floor(Math.random() * (30 - 16) + 30), "fan": 1, "swing": 0, "error": 5 },
              // { "idx": 300200, "online": 1, "onoff": Math.random() > 0.5 ? 1 : 0, "mode": 1, "temp": Math.floor(Math.random() * (30 - 16) + 30), "fan": 1, "swing": 0, "error": 80 },
              {
                "idx": 1100100, "online": 1,
                "humidity": reanNum(100, 1),
                "temperature": reanNum(100, 1),
                "tvoc": reanNum(100, 1),
                "hcho": reanNum(100, 1),
                "co2": reanNum(100, 1),
                "pm25": reanNum(100, 1),
                "pm1": reanNum(100, 1),
                "pm10": reanNum(100, 1),
                "co": reanNum(100, 1),
                "tco2": reanNum(100, 1)
              },

              // { "idx": 1200200, "online": 1, "onoff": Math.random() > 0.5 ? 1 : 0, "power": Math.floor(Math.random() * (30 - 16) + 30), "totalEnergy": Math.floor(Math.random() * (30 - 16) + 30) },

              // {"idx":1100100,"online":1,"humidity":56,"temperature":29,"co":0,"tco2":0}
            ]
        };
        msgType['isAck'] = 1;
        response = JSON.stringify(msgType);
        break;

      case 'get_current_scene':
        msgType["scIdx"] = 1;
        msgType['isAck'] = 1;
        response = JSON.stringify(msgType);
        break;


      case 'set_current_scene':
        msgType['scIdx'] = msgType['data']['scIdx'];
        msgType['isAck'] = 1;
        response = JSON.stringify(msgType);
        break;

      case 'device_control':
        // response = JSON.stringify({
        //   ...msgType,
        //   data: {
        //     deviceList: [
        //       { idx: 0, onoff: 1, mode: 1, temp: 25.5, fan: 1 },
        //       { idx: 1, onoff: 1, mode: 1, temp: 25.5, fan: 1 },
        //       { idx: 2, onoff: 1, mode: 1, temp: 25.5, fan: 1 },
        //       { idx: 3, onoff: 1, mode: 1, temp: 25.5, fan: 1 },
        //       { idx: 4, onoff: 1, mode: 1, temp: 25.5, fan: 1 },
        //       { idx: 5, onoff: 1, mode: 1, temp: 25.5, fan: 1 },
        //       { idx: 20, onoff: 1 },
        //       { idx: 21, onoff: 1 },
        //       { idx: 22, onoff: 1 },
        //       { idx: 23, onoff: 1 },
        //       { idx: 24, onoff: 1 }
        //     ]
        //   }
        // });
        msgType['isAck'] = 1;
        response = JSON.stringify(msgType);
        break;
      case 'set_config_common':
        common = msgType['data'];
        msgType['data'] = {};
        msgType['isAck'] = 1;
        response = JSON.stringify(msgType);
        break;
      case 'set_config_deviceList':
        devices['deviceList'] = msgType['data']['deviceList'];
        msgType['data'] = {};
        msgType['isAck'] = 1;
        response = JSON.stringify(msgType);
        break;
      case 'set_config_sceneList':
        scenes['sceneList'] = msgType['data']['sceneList'];
        msgType['data'] = {};
        msgType['isAck'] = 1;
        response = JSON.stringify(msgType);
        break;
      case 'set_config_scheduleList':
        schedule['scheduleList'] = msgType['data']['scheduleList'];
        msgType['data'] = {};
        msgType['isAck'] = 1;
        response = JSON.stringify(msgType);
        break;
      case 'get_config_common':
        msgType['data'] = common;
        msgType['isAck'] = 1;
        response = JSON.stringify(msgType);
        break;
      case 'get_config_deviceList':
        msgType['data'] = devices;
        msgType['isAck'] = 1;
        response = JSON.stringify(msgType);
        break;
      case 'get_config_sceneList':
        msgType['data'] = scenes;
        msgType['isAck'] = 1;
        response = JSON.stringify(msgType);
        break;
      case 'get_config_scheduleList':
        msgType['data'] = schedule;
        msgType['isAck'] = 1;
        response = JSON.stringify(msgType);
        break;

      case 'get_ac_list':
        var xye_count = Math.floor(Math.random() * (100 - 10) + 100);
        var xye_list = [];
        for (let i = 0; i < xye_count; i++) {
          xye_list.push(Math.floor(Math.random() * (100 - 10) + 100))
        }
        var x1x2_count = Math.floor(Math.random() * (100 - 10) + 100);
        var x1x2_list = [];
        for (let i = 0; i < x1x2_count; i++) {
          x1x2_list.push(Math.floor(Math.random() * (100 - 10) + 100))
        }
        var wkq_count = Math.floor(Math.random() * (100 - 10) + 100);
        var wkq_list = [];
        for (let i = 0; i < wkq_count; i++) {
          wkq_list.push(Math.floor(Math.random() * (100 - 10) + 100))
        }

        (msgType['xye_count'] = xye_count),
          (msgType['xye_list'] = [...xye_list]),
          (msgType['x1x2_count'] = x1x2_count),
          (msgType['x1x2_list'] = [...x1x2_list]),
          (msgType['wkq_count'] = wkq_count),
          (msgType['wkq_list'] = [...wkq_list]),
          (msgType['isAck'] = 1);
        response = JSON.stringify(msgType);
        break;

      case 'search_ac_bus':
        msgType['isAck'] = 1;
        response = JSON.stringify(msgType);
        break;
      case 'getdatetime':
        const now = new Date();
          msgType['isAck'] = 1;
          msgType['year'] = now.getFullYear(),
            msgType['month'] = now.getMonth() + 1,
              msgType['day'] =  now.getDate(),
                msgType['wday'] = now.getDay(),
                  msgType['hour'] =  now.getHours(),
                    msgType['minute'] =  now.getMinutes(),
                      msgType['second'] =  now.getSeconds()
          response = JSON.stringify(msgType);
          break;
      case 'setdatetime':
            msgType['isAck'] = 1;
            response = JSON.stringify(msgType);
            break;
      case 'ota':
          if(msgType['url'] == 'getstatus'){
            //  #define OTA_FAIL -1
            //  #define OTA_IDLE  0
            //  #define OTA_BUSY  1
            //  #define OTA_OK	  2
            ota_rx_lenpre = ota_rx_lenpre+0.1
            console.log(ota_rx_lenpre)
            msgType["version"] = "1.3.63.20240626";
            msgType["ota_status"] = -1;
            msgType["ota_total_len"] = 849776;
            msgType["ota_rx_len"] = 849776*ota_rx_lenpre;
          } else {
            OTAURL = msgType['url'];
            msgType['error_ota_busy'] =  0;
            ota_total_len = 849776;
            ota_rx_len = 0;
            ota_rx_lenpre = 0;
          }
          msgType['isAck'] = 1;
          response = JSON.stringify(msgType);
          break;
      default:
        break;
    }
  }

  if(loginport != rinfo.port && msgType['op'] !="gettoken" ){
    response = JSON.stringify({"errorCode":3,"errorMsg":""});
  }
  server.send(
    response,
    // 0,
    // response.length,
    rinfo.port,
    rinfo.address,
    (err) => {
      if (err) {
        console.log(
          `Error sending response to ${rinfo.address}:${rinfo.port}: ${err}`
        );
      } else {
        console.log(
          `Sent response to ${rinfo.address}:${rinfo.port}: ${response}`
        );
      }
    }
  );
});

server.on('listening', () => {
  const address = server.address();
  console.log(`Server listening on ${address.address}:${address.port}`);
});

server.bind(8101, () => {
  server.setBroadcast(true);
});


