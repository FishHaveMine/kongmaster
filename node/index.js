var express = require('express');
// const client = require('./ioc-axios')
var Mock = require('mockjs'); //引入mock模块
var app = express();
app.all("*", function (req, res, next) {
  res.header("Access-Control-Allow-Origin", "*");
  //允许的header类型
  res.header("Access-Control-Allow-Headers", "content-type");
  //跨域允许的请求方式
  res.header("Access-Control-Allow-Methods", "DELETE,PUT,POST,GET,OPTIONS");
  if (req.method.toLowerCase() == 'options')
    res.sendStatus(200);  //让options尝试请求快速结束
  else
    next();
}
)
var baseObj = {
  "alarmStat": [
    {
      "detail": [
        {
          "advice": "\u8bf7\u8054\u7cfb\u552e\u540e\u5de5\u7a0b\u5e08\u786e\u8ba4\u6545\u969c\u539f\u56e0\u3002",
          "label": "\u51b7\u5374\u6c34\u65ad\u6c34\u4fdd\u62a4",
          "time": [
            {
              "label": "2023-09-06",
              "value": 1
            },
            {
              "label": "2023-09-07",
              "value": 1
            },
            {
              "label": "2023-09-08",
              "value": 1
            },
            {
              "label": "2023-09-21",
              "value": 1
            },
            {
              "label": "2023-10-08",
              "value": 1
            }
          ],
          "type": "\u6c34\u7cfb\u7edf\u6545\u969c",
          "value": 5
        }
      ],
      "label": "\u62a5\u544a\u671f\u673a\u7ec4\u62a5\u8b66",
      "value": 5
    },
    {
      "detail": [],
      "label": "\u62a5\u544a\u671f\u673a\u7ec4\u9884\u8b66",
      "value": 0
    }
  ],
  "copStat": {
    "avgCOP": 6.3,
    "detail": [
      {
        "avgPLR": 0.747,
        "cop": 5.7,
        "label": "2023-08-26"
      },
      {
        "avgPLR": 0.545,
        "cop": 6.7,
        "label": "2023-09-01"
      },
      {
        "avgPLR": 0.772,
        "cop": 5.9,
        "label": "2023-09-06"
      },
      {
        "avgPLR": 0.656,
        "cop": 6.8,
        "label": "2023-09-07"
      },
      {
        "avgPLR": 0.806,
        "cop": 6.4,
        "label": "2023-09-08"
      },
      {
        "avgPLR": 0.462,
        "cop": 6.8,
        "label": "2023-09-10"
      },
      {
        "avgPLR": 0.415,
        "cop": 6.4,
        "label": "2023-09-11"
      },
      {
        "avgPLR": 0.349,
        "cop": 6.1,
        "label": "2023-09-12"
      },
      {
        "avgPLR": 0.452,
        "cop": 6.3,
        "label": "2023-09-14"
      },
      {
        "avgPLR": 0.391,
        "cop": 6.3,
        "label": "2023-09-15"
      },
      {
        "avgPLR": 0.424,
        "cop": 6.9,
        "label": "2023-09-16"
      },
      {
        "avgPLR": 0.619,
        "cop": 6.6,
        "label": "2023-09-17"
      },
      {
        "avgPLR": 0.659,
        "cop": 6.3,
        "label": "2023-09-18"
      },
      {
        "avgPLR": 0.733,
        "cop": 6.7,
        "label": "2023-09-20"
      },
      {
        "avgPLR": 0.457,
        "cop": 6.5,
        "label": "2023-09-21"
      },
      {
        "avgPLR": 0.485,
        "cop": 6.8,
        "label": "2023-09-22"
      },
      {
        "avgPLR": 0.666,
        "cop": 6.3,
        "label": "2023-09-23"
      },
      {
        "avgPLR": 0.824,
        "cop": 6.1,
        "label": "2023-09-24"
      },
      {
        "avgPLR": 0.657,
        "cop": 6.1,
        "label": "2023-09-25"
      },
      {
        "avgPLR": 0.591,
        "cop": 5.8,
        "label": "2023-09-27"
      },
      {
        "avgPLR": 0.616,
        "cop": 5.6,
        "label": "2023-09-28"
      },
      {
        "avgPLR": 0.736,
        "cop": 6.1,
        "label": "2023-09-29"
      },
      {
        "avgPLR": 0.708,
        "cop": 5.5,
        "label": "2023-09-30"
      },
      {
        "avgPLR": 0.568,
        "cop": 6.4,
        "label": "2023-10-01"
      },
      {
        "avgPLR": 0.67,
        "cop": 6.3,
        "label": "2023-10-02"
      },
      {
        "avgPLR": 0.62,
        "cop": 5.6,
        "label": "2023-10-03"
      },
      {
        "avgPLR": 0.863,
        "cop": 6.1,
        "label": "2023-10-04"
      },
      {
        "avgPLR": 0.731,
        "cop": 6.8,
        "label": "2023-10-05"
      },
      {
        "avgPLR": 0.406,
        "cop": 6.2,
        "label": "2023-10-06"
      },
      {
        "avgPLR": 0.269,
        "cop": 6.1,
        "label": "2023-10-07"
      },
      {
        "avgPLR": 0.688,
        "cop": 5.9,
        "label": "2023-10-08"
      },
      {
        "avgPLR": 0.647,
        "cop": 6.4,
        "label": "2023-11-04"
      }
    ],
    "referCop": 6.0
  },
  "diagnosisIndex": [
    {
      "description": "",
      "label": "\u5e73\u5747\u6027\u80fd\u7cfb\u6570(\u6570\u503c\u4ec5\u4f9b\u53c2\u8003)",
      "reference": 6.0,
      "value": 6.3
    },
    {
      "description": "\u6bd4\u4e0a\u5468\u671f\u589e\u52a0 kWh",
      "label": "\u603b\u8017\u7535\u91cf\uff08kWh\uff09",
      "reference": "",
      "value": 70682.0
    },
    {
      "description": "\u4f9b\u51b7\u54c1\u8d28\u8f83\u597d\uff0c\u8be6\u89c12.3.2\u8282",
      "label": "\u4f9b\u51b7\u54c1\u8d28(\u4f9b\u51b7\u4e0d\u826f\u65f6\u95f4\u5360\u6bd4)",
      "reference": "0~30%",
      "value": 0.25
    },
    {
      "description": "\u5355\u4f4d\u5236\u51b7\u91cf\u4ef7\u683c",
      "label": "\u4f9b\u51b7\u6210\u672c\uff08rmb/kWh\uff09",
      "reference": "0.12~0.16",
      "value": ""
    }
  ],
  "energyStat": [
    {
      "label": "2023-06-10~2023-11-30",
      "value": [
        {
          "label": "\u672c\u5468\u671f\u8017\u7535\u91cf",
          "value": 70682
        },
        {
          "label": "\u672c\u5468\u671f\u5236\u51b7\u91cf",
          "value": 442784
        }
      ]
    },
    {
      "label": "2022-12-18~2023-06-09",
      "value": [
        {
          "label": "\u4e0a\u5468\u671f\u8017\u7535\u91cf",
          "value": null
        },
        {
          "label": "\u4e0a\u5468\u671f\u5236\u51b7\u91cf",
          "value": null
        }
      ]
    }
  ],
  "operationIndex": [
    {
      "label": "\u603b\u8fd0\u884c\u65f6\u957f",
      "value": 268
    },
    {
      "label": "\u603b\u542f\u52a8\u6b21\u6570",
      "value": [
        90
      ]
    },
    {
      "label": "\u5e73\u5747\u5236\u51b7\u91cf\uff08\u51b7\u5428/RT\uff09",
      "value": 469
    },
    {
      "label": "\u5e73\u5747\u8d1f\u8377\u767e\u5206\u6bd4",
      "value": 60.1
    },
    {
      "label": "\u5e73\u5747\u84b8\u53d1\u5668\u51fa\u6c34\u6e29\u5ea6\uff08\u2103\uff09",
      "value": 8.1
    },
    {
      "label": "\u5e73\u5747\u51b7\u51dd\u5668\u8fdb\u6c34\u6e29\u5ea6\uff08\u2103\uff09",
      "value": 26.9
    },
    {
      "label": "\u5e73\u5747\u51fa\u6c34\u6e29\u5ea6\u504f\u5dee\uff08\u2103\uff09",
      "value": 0.4
    }
  ],
  "partHealthIndex": {
    "data": [
      {
        "impact": "",
        "label": "\u51b7\u51dd\u5668",
        "reason": "",
        "solution": "",
        "status": "\u6362\u70ed\u6027\u80fd\u826f\u597d",
        "value": [
          {
            "lable": "2023-08-26",
            "value": 100.0
          },
          {
            "lable": "2023-09-01",
            "value": 100.0
          },
          {
            "lable": "2023-09-06",
            "value": 100.0
          },
          {
            "lable": "2023-09-07",
            "value": 100.0
          },
          {
            "lable": "2023-09-08",
            "value": 100.0
          },
          {
            "lable": "2023-09-10",
            "value": 100.0
          },
          {
            "lable": "2023-09-11",
            "value": 99.2
          },
          {
            "lable": "2023-09-12",
            "value": 98.4
          },
          {
            "lable": "2023-09-14",
            "value": 99.8
          },
          {
            "lable": "2023-09-15",
            "value": 98.3
          },
          {
            "lable": "2023-09-16",
            "value": 98.9
          },
          {
            "lable": "2023-09-17",
            "value": 99.3
          },
          {
            "lable": "2023-09-18",
            "value": 99.5
          },
          {
            "lable": "2023-09-20",
            "value": 98.2
          },
          {
            "lable": "2023-09-21",
            "value": 96.3
          },
          {
            "lable": "2023-09-22",
            "value": 97.8
          },
          {
            "lable": "2023-09-23",
            "value": 99.1
          },
          {
            "lable": "2023-09-24",
            "value": 99.1
          },
          {
            "lable": "2023-09-25",
            "value": 98.8
          },
          {
            "lable": "2023-09-27",
            "value": 99.0
          },
          {
            "lable": "2023-09-28",
            "value": 98.6
          },
          {
            "lable": "2023-09-29",
            "value": 97.1
          },
          {
            "lable": "2023-09-30",
            "value": 97.9
          },
          {
            "lable": "2023-10-01",
            "value": 93.8
          },
          {
            "lable": "2023-10-02",
            "value": 93.9
          },
          {
            "lable": "2023-10-03",
            "value": 95.9
          },
          {
            "lable": "2023-10-04",
            "value": 94.0
          },
          {
            "lable": "2023-10-05",
            "value": 89.3
          },
          {
            "lable": "2023-10-06",
            "value": 87.8
          },
          {
            "lable": "2023-10-07",
            "value": 80.2
          },
          {
            "lable": "2023-10-08",
            "value": 93.8
          },
          {
            "lable": "2023-11-04",
            "value": 84.8
          }
        ]
      },
      {
        "impact": "",
        "label": "\u84b8\u53d1\u5668",
        "reason": "",
        "solution": "",
        "status": "\u6362\u70ed\u6027\u80fd\u826f\u597d",
        "value": [
          {
            "lable": "2023-08-26",
            "value": 98.2
          },
          {
            "lable": "2023-09-01",
            "value": 94.7
          },
          {
            "lable": "2023-09-06",
            "value": 95.4
          },
          {
            "lable": "2023-09-07",
            "value": 94.0
          },
          {
            "lable": "2023-09-08",
            "value": 92.8
          },
          {
            "lable": "2023-09-10",
            "value": 95.6
          },
          {
            "lable": "2023-09-11",
            "value": 95.9
          },
          {
            "lable": "2023-09-12",
            "value": 94.7
          },
          {
            "lable": "2023-09-14",
            "value": 94.3
          },
          {
            "lable": "2023-09-15",
            "value": 92.8
          },
          {
            "lable": "2023-09-16",
            "value": 94.9
          },
          {
            "lable": "2023-09-17",
            "value": 94.7
          },
          {
            "lable": "2023-09-18",
            "value": 95.3
          },
          {
            "lable": "2023-09-20",
            "value": 92.8
          },
          {
            "lable": "2023-09-21",
            "value": 92.4
          },
          {
            "lable": "2023-09-22",
            "value": 93.2
          },
          {
            "lable": "2023-09-23",
            "value": 93.6
          },
          {
            "lable": "2023-09-24",
            "value": 93.9
          },
          {
            "lable": "2023-09-25",
            "value": 97.7
          },
          {
            "lable": "2023-09-27",
            "value": 96.0
          },
          {
            "lable": "2023-09-28",
            "value": 96.4
          },
          {
            "lable": "2023-09-29",
            "value": 96.7
          },
          {
            "lable": "2023-09-30",
            "value": 98.0
          },
          {
            "lable": "2023-10-01",
            "value": 94.6
          },
          {
            "lable": "2023-10-02",
            "value": 93.5
          },
          {
            "lable": "2023-10-03",
            "value": 95.8
          },
          {
            "lable": "2023-10-04",
            "value": 92.6
          },
          {
            "lable": "2023-10-05",
            "value": 90.6
          },
          {
            "lable": "2023-10-06",
            "value": 87.8
          },
          {
            "lable": "2023-10-07",
            "value": 79.0
          },
          {
            "lable": "2023-10-08",
            "value": 93.9
          },
          {
            "lable": "2023-11-04",
            "value": 92.4
          }
        ]
      },
      {
        "impact": "",
        "label": "\u538b\u7f29\u673a",
        "reason": "",
        "solution": "",
        "status": "\u8fd0\u884c\u6548\u7387\u4f18\u826f",
        "value": [
          {
            "lable": "2023-08-26",
            "value": 100.0
          },
          {
            "lable": "2023-09-01",
            "value": 100.0
          },
          {
            "lable": "2023-09-06",
            "value": 100.0
          },
          {
            "lable": "2023-09-07",
            "value": 100.0
          },
          {
            "lable": "2023-09-08",
            "value": 100.0
          },
          {
            "lable": "2023-09-10",
            "value": 100.0
          },
          {
            "lable": "2023-09-11",
            "value": 100.0
          },
          {
            "lable": "2023-09-12",
            "value": 100.0
          },
          {
            "lable": "2023-09-14",
            "value": 100.0
          },
          {
            "lable": "2023-09-15",
            "value": 100.0
          },
          {
            "lable": "2023-09-16",
            "value": 100.0
          },
          {
            "lable": "2023-09-17",
            "value": 100.0
          },
          {
            "lable": "2023-09-18",
            "value": 100.0
          },
          {
            "lable": "2023-09-20",
            "value": 100.0
          },
          {
            "lable": "2023-09-21",
            "value": 100.0
          },
          {
            "lable": "2023-09-22",
            "value": 100.0
          },
          {
            "lable": "2023-09-23",
            "value": 100.0
          },
          {
            "lable": "2023-09-24",
            "value": 100.0
          },
          {
            "lable": "2023-09-25",
            "value": 100.0
          },
          {
            "lable": "2023-09-27",
            "value": 100.0
          },
          {
            "lable": "2023-09-28",
            "value": 100.0
          },
          {
            "lable": "2023-09-29",
            "value": 100.0
          },
          {
            "lable": "2023-09-30",
            "value": 100.0
          },
          {
            "lable": "2023-10-01",
            "value": 100.0
          },
          {
            "lable": "2023-10-02",
            "value": 100.0
          },
          {
            "lable": "2023-10-03",
            "value": 100.0
          },
          {
            "lable": "2023-10-04",
            "value": 100.0
          },
          {
            "lable": "2023-10-05",
            "value": 100.0
          },
          {
            "lable": "2023-10-06",
            "value": 100.0
          },
          {
            "lable": "2023-10-07",
            "value": 100.0
          },
          {
            "lable": "2023-10-08",
            "value": 100.0
          },
          {
            "lable": "2023-11-04",
            "value": 100.0
          }
        ]
      },
      {
        "detail": [
          {
            "COP": 6.3,
            "avg_evap_lwt": 14.4,
            "count": 6,
            "powerR": 100.0
          },
          {
            "COP": 6.4,
            "avg_evap_lwt": 14.4,
            "count": 1,
            "powerR": 100.0
          },
          {
            "COP": 6.3,
            "avg_evap_lwt": 13.6,
            "count": 2,
            "powerR": 99.0
          },
          {
            "COP": 6.3,
            "avg_evap_lwt": 13.3,
            "count": 4,
            "powerR": 98.0
          },
          {
            "COP": 6.2,
            "avg_evap_lwt": 12.9,
            "count": 3,
            "powerR": 97.0
          },
          {
            "COP": 6.2,
            "avg_evap_lwt": 13.1,
            "count": 1,
            "powerR": 98.0
          },
          {
            "COP": 6.2,
            "avg_evap_lwt": 12.5,
            "count": 2,
            "powerR": 96.0
          },
          {
            "COP": 5.8,
            "avg_evap_lwt": 9.9,
            "count": 1,
            "powerR": 89.0
          },
          {
            "COP": 5.6,
            "avg_evap_lwt": 7.9,
            "count": 1,
            "powerR": 86.0
          },
          {
            "COP": 5.7,
            "avg_evap_lwt": 7.8,
            "count": 1,
            "powerR": 76.0
          },
          {
            "COP": 5.7,
            "avg_evap_lwt": 7.6,
            "count": 1,
            "powerR": 78.0
          },
          {
            "COP": 5.7,
            "avg_evap_lwt": 7.5,
            "count": 2,
            "powerR": 77.0
          },
          {
            "COP": 5.6,
            "avg_evap_lwt": 7.3,
            "count": 1,
            "powerR": 76.0
          },
          {
            "COP": 5.6,
            "avg_evap_lwt": 7.2,
            "count": 1,
            "powerR": 75.0
          },
          {
            "COP": 5.6,
            "avg_evap_lwt": 7.1,
            "count": 1,
            "powerR": 74.0
          },
          {
            "COP": 5.6,
            "avg_evap_lwt": 7.0,
            "count": 4,
            "powerR": 73.0
          },
          {
            "COP": 5.5,
            "avg_evap_lwt": 7.5,
            "count": 6,
            "powerR": 71.0
          },
          {
            "COP": 5.4,
            "avg_evap_lwt": 8.1,
            "count": 155,
            "powerR": 69.0
          },
          {
            "COP": 5.3,
            "avg_evap_lwt": 7.2,
            "count": 3,
            "powerR": 70.0
          },
          {
            "COP": 5.3,
            "avg_evap_lwt": 7.1,
            "count": 12,
            "powerR": 69.0
          },
          {
            "COP": 5.3,
            "avg_evap_lwt": 6.4,
            "count": 7,
            "powerR": 66.0
          },
          {
            "COP": 5.3,
            "avg_evap_lwt": 6.4,
            "count": 37,
            "powerR": 68.0
          },
          {
            "COP": 5.3,
            "avg_evap_lwt": 6.3,
            "count": 24,
            "powerR": 67.0
          },
          {
            "COP": 5.8,
            "avg_evap_lwt": 7.9,
            "count": 1,
            "powerR": 88.0
          },
          {
            "COP": 5.8,
            "avg_evap_lwt": 7.8,
            "count": 1,
            "powerR": 86.0
          },
          {
            "COP": 5.8,
            "avg_evap_lwt": 7.9,
            "count": 1,
            "powerR": 81.0
          },
          {
            "COP": 5.9,
            "avg_evap_lwt": 8.0,
            "count": 5,
            "powerR": 76.0
          },
          {
            "COP": 5.9,
            "avg_evap_lwt": 7.9,
            "count": 6,
            "powerR": 73.0
          },
          {
            "COP": 5.8,
            "avg_evap_lwt": 7.5,
            "count": 2,
            "powerR": 73.0
          },
          {
            "COP": 5.8,
            "avg_evap_lwt": 7.5,
            "count": 2,
            "powerR": 72.0
          },
          {
            "COP": 5.8,
            "avg_evap_lwt": 7.3,
            "count": 2,
            "powerR": 71.0
          },
          {
            "COP": 5.8,
            "avg_evap_lwt": 7.2,
            "count": 3,
            "powerR": 70.0
          },
          {
            "COP": 5.7,
            "avg_evap_lwt": 8.3,
            "count": 4,
            "powerR": 69.0
          },
          {
            "COP": 5.6,
            "avg_evap_lwt": 8.3,
            "count": 40,
            "powerR": 67.0
          },
          {
            "COP": 5.6,
            "avg_evap_lwt": 8.3,
            "count": 68,
            "powerR": 68.0
          },
          {
            "COP": 5.5,
            "avg_evap_lwt": 8.5,
            "count": 76,
            "powerR": 68.0
          },
          {
            "COP": 5.4,
            "avg_evap_lwt": 6.6,
            "count": 55,
            "powerR": 66.0
          },
          {
            "COP": 5.5,
            "avg_evap_lwt": 7.5,
            "count": 7,
            "powerR": 66.0
          },
          {
            "COP": 5.4,
            "avg_evap_lwt": 6.5,
            "count": 22,
            "powerR": 65.0
          },
          {
            "COP": 5.5,
            "avg_evap_lwt": 6.9,
            "count": 57,
            "powerR": 65.0
          },
          {
            "COP": 5.4,
            "avg_evap_lwt": 7.7,
            "count": 36,
            "powerR": 67.0
          },
          {
            "COP": 5.4,
            "avg_evap_lwt": 6.4,
            "count": 5,
            "powerR": 64.0
          },
          {
            "COP": 6.8,
            "avg_evap_lwt": 7.9,
            "count": 100,
            "powerR": 53.0
          },
          {
            "COP": 6.8,
            "avg_evap_lwt": 7.8,
            "count": 35,
            "powerR": 54.0
          },
          {
            "COP": 6.8,
            "avg_evap_lwt": 7.8,
            "count": 28,
            "powerR": 52.0
          },
          {
            "COP": 6.8,
            "avg_evap_lwt": 7.7,
            "count": 11,
            "powerR": 51.0
          },
          {
            "COP": 6.8,
            "avg_evap_lwt": 7.7,
            "count": 15,
            "powerR": 50.0
          },
          {
            "COP": 6.7,
            "avg_evap_lwt": 7.9,
            "count": 13,
            "powerR": 50.0
          },
          {
            "COP": 6.7,
            "avg_evap_lwt": 7.5,
            "count": 8,
            "powerR": 49.0
          },
          {
            "COP": 6.5,
            "avg_evap_lwt": 7.9,
            "count": 5,
            "powerR": 47.0
          },
          {
            "COP": 6.6,
            "avg_evap_lwt": 8.1,
            "count": 18,
            "powerR": 47.0
          },
          {
            "COP": 6.5,
            "avg_evap_lwt": 9.2,
            "count": 11,
            "powerR": 46.0
          },
          {
            "COP": 6.4,
            "avg_evap_lwt": 8.8,
            "count": 27,
            "powerR": 46.0
          },
          {
            "COP": 6.3,
            "avg_evap_lwt": 7.7,
            "count": 13,
            "powerR": 45.0
          },
          {
            "COP": 6.4,
            "avg_evap_lwt": 6.9,
            "count": 11,
            "powerR": 45.0
          },
          {
            "COP": 6.3,
            "avg_evap_lwt": 7.9,
            "count": 14,
            "powerR": 44.0
          },
          {
            "COP": 6.3,
            "avg_evap_lwt": 7.6,
            "count": 34,
            "powerR": 43.0
          },
          {
            "COP": 6.4,
            "avg_evap_lwt": 7.2,
            "count": 31,
            "powerR": 44.0
          },
          {
            "COP": 6.2,
            "avg_evap_lwt": 7.5,
            "count": 37,
            "powerR": 42.0
          },
          {
            "COP": 6.4,
            "avg_evap_lwt": 8.3,
            "count": 19,
            "powerR": 43.0
          },
          {
            "COP": 6.5,
            "avg_evap_lwt": 7.0,
            "count": 66,
            "powerR": 45.0
          },
          {
            "COP": 6.5,
            "avg_evap_lwt": 8.6,
            "count": 21,
            "powerR": 44.0
          },
          {
            "COP": 6.6,
            "avg_evap_lwt": 8.6,
            "count": 7,
            "powerR": 45.0
          },
          {
            "COP": 7.0,
            "avg_evap_lwt": 9.4,
            "count": 18,
            "powerR": 49.0
          },
          {
            "COP": 7.1,
            "avg_evap_lwt": 8.8,
            "count": 26,
            "powerR": 50.0
          },
          {
            "COP": 7.0,
            "avg_evap_lwt": 7.8,
            "count": 34,
            "powerR": 50.0
          },
          {
            "COP": 7.1,
            "avg_evap_lwt": 7.8,
            "count": 8,
            "powerR": 51.0
          },
          {
            "COP": 7.0,
            "avg_evap_lwt": 7.4,
            "count": 12,
            "powerR": 53.0
          },
          {
            "COP": 7.0,
            "avg_evap_lwt": 7.3,
            "count": 9,
            "powerR": 56.0
          },
          {
            "COP": 7.1,
            "avg_evap_lwt": 7.6,
            "count": 8,
            "powerR": 56.0
          },
          {
            "COP": 7.0,
            "avg_evap_lwt": 7.6,
            "count": 26,
            "powerR": 52.0
          },
          {
            "COP": 7.0,
            "avg_evap_lwt": 7.6,
            "count": 25,
            "powerR": 51.0
          },
          {
            "COP": 6.9,
            "avg_evap_lwt": 7.7,
            "count": 13,
            "powerR": 51.0
          },
          {
            "COP": 6.9,
            "avg_evap_lwt": 7.5,
            "count": 40,
            "powerR": 52.0
          },
          {
            "COP": 6.9,
            "avg_evap_lwt": 7.7,
            "count": 35,
            "powerR": 53.0
          },
          {
            "COP": 6.9,
            "avg_evap_lwt": 7.1,
            "count": 10,
            "powerR": 54.0
          },
          {
            "COP": 7.0,
            "avg_evap_lwt": 8.2,
            "count": 7,
            "powerR": 54.0
          },
          {
            "COP": 7.0,
            "avg_evap_lwt": 7.9,
            "count": 30,
            "powerR": 58.0
          },
          {
            "COP": 6.9,
            "avg_evap_lwt": 7.0,
            "count": 25,
            "powerR": 56.0
          },
          {
            "COP": 6.9,
            "avg_evap_lwt": 7.3,
            "count": 14,
            "powerR": 57.0
          },
          {
            "COP": 6.8,
            "avg_evap_lwt": 7.0,
            "count": 5,
            "powerR": 56.0
          },
          {
            "COP": 6.9,
            "avg_evap_lwt": 7.3,
            "count": 5,
            "powerR": 55.0
          },
          {
            "COP": 6.9,
            "avg_evap_lwt": 7.7,
            "count": 3,
            "powerR": 58.0
          },
          {
            "COP": 7.1,
            "avg_evap_lwt": 7.6,
            "count": 10,
            "powerR": 55.0
          },
          {
            "COP": 7.1,
            "avg_evap_lwt": 7.8,
            "count": 4,
            "powerR": 53.0
          },
          {
            "COP": 7.1,
            "avg_evap_lwt": 7.8,
            "count": 2,
            "powerR": 57.0
          },
          {
            "COP": 7.0,
            "avg_evap_lwt": 7.9,
            "count": 36,
            "powerR": 57.0
          },
          {
            "COP": 7.1,
            "avg_evap_lwt": 7.3,
            "count": 5,
            "powerR": 58.0
          },
          {
            "COP": 7.1,
            "avg_evap_lwt": 7.9,
            "count": 6,
            "powerR": 54.0
          },
          {
            "COP": 7.1,
            "avg_evap_lwt": 7.9,
            "count": 6,
            "powerR": 59.0
          },
          {
            "COP": 7.0,
            "avg_evap_lwt": 7.9,
            "count": 4,
            "powerR": 55.0
          },
          {
            "COP": 7.0,
            "avg_evap_lwt": 7.5,
            "count": 8,
            "powerR": 60.0
          },
          {
            "COP": 7.1,
            "avg_evap_lwt": 7.0,
            "count": 8,
            "powerR": 61.0
          },
          {
            "COP": 7.1,
            "avg_evap_lwt": 7.4,
            "count": 5,
            "powerR": 60.0
          },
          {
            "COP": 7.1,
            "avg_evap_lwt": 7.9,
            "count": 6,
            "powerR": 62.0
          },
          {
            "COP": 7.2,
            "avg_evap_lwt": 7.1,
            "count": 1,
            "powerR": 61.0
          },
          {
            "COP": 7.0,
            "avg_evap_lwt": 7.4,
            "count": 5,
            "powerR": 61.0
          },
          {
            "COP": 7.0,
            "avg_evap_lwt": 7.5,
            "count": 4,
            "powerR": 62.0
          },
          {
            "COP": 6.0,
            "avg_evap_lwt": 7.9,
            "count": 18,
            "powerR": 96.0
          },
          {
            "COP": 6.1,
            "avg_evap_lwt": 8.4,
            "count": 3,
            "powerR": 97.0
          },
          {
            "COP": 6.0,
            "avg_evap_lwt": 8.3,
            "count": 20,
            "powerR": 98.0
          },
          {
            "COP": 6.0,
            "avg_evap_lwt": 8.2,
            "count": 20,
            "powerR": 97.0
          },
          {
            "COP": 6.1,
            "avg_evap_lwt": 9.5,
            "count": 2,
            "powerR": 100.0
          },
          {
            "COP": 6.1,
            "avg_evap_lwt": 10.3,
            "count": 5,
            "powerR": 101.0
          },
          {
            "COP": 6.0,
            "avg_evap_lwt": 8.8,
            "count": 7,
            "powerR": 99.0
          },
          {
            "COP": 6.0,
            "avg_evap_lwt": 9.1,
            "count": 11,
            "powerR": 100.0
          },
          {
            "COP": 5.9,
            "avg_evap_lwt": 8.4,
            "count": 8,
            "powerR": 99.0
          },
          {
            "COP": 5.9,
            "avg_evap_lwt": 8.1,
            "count": 44,
            "powerR": 95.0
          },
          {
            "COP": 5.9,
            "avg_evap_lwt": 8.4,
            "count": 40,
            "powerR": 96.0
          },
          {
            "COP": 5.9,
            "avg_evap_lwt": 8.3,
            "count": 25,
            "powerR": 98.0
          },
          {
            "COP": 5.9,
            "avg_evap_lwt": 8.3,
            "count": 46,
            "powerR": 97.0
          },
          {
            "COP": 5.8,
            "avg_evap_lwt": 9.1,
            "count": 7,
            "powerR": 100.0
          },
          {
            "COP": 5.7,
            "avg_evap_lwt": 8.9,
            "count": 7,
            "powerR": 100.0
          },
          {
            "COP": 5.7,
            "avg_evap_lwt": 8.7,
            "count": 26,
            "powerR": 99.0
          },
          {
            "COP": 5.7,
            "avg_evap_lwt": 8.5,
            "count": 47,
            "powerR": 98.0
          },
          {
            "COP": 5.7,
            "avg_evap_lwt": 8.5,
            "count": 1,
            "powerR": 97.0
          },
          {
            "COP": 6.6,
            "avg_evap_lwt": 8.0,
            "count": 7,
            "powerR": 61.0
          },
          {
            "COP": 6.6,
            "avg_evap_lwt": 8.1,
            "count": 6,
            "powerR": 60.0
          },
          {
            "COP": 6.3,
            "avg_evap_lwt": 9.7,
            "count": 25,
            "powerR": 42.0
          },
          {
            "COP": 6.5,
            "avg_evap_lwt": 9.6,
            "count": 41,
            "powerR": 43.0
          },
          {
            "COP": 6.6,
            "avg_evap_lwt": 9.6,
            "count": 11,
            "powerR": 44.0
          },
          {
            "COP": 6.7,
            "avg_evap_lwt": 8.9,
            "count": 27,
            "powerR": 44.0
          },
          {
            "COP": 6.7,
            "avg_evap_lwt": 9.4,
            "count": 5,
            "powerR": 45.0
          },
          {
            "COP": 6.8,
            "avg_evap_lwt": 8.6,
            "count": 60,
            "powerR": 45.0
          },
          {
            "COP": 6.8,
            "avg_evap_lwt": 9.9,
            "count": 60,
            "powerR": 46.0
          },
          {
            "COP": 6.9,
            "avg_evap_lwt": 9.2,
            "count": 125,
            "powerR": 46.0
          },
          {
            "COP": 7.0,
            "avg_evap_lwt": 8.8,
            "count": 25,
            "powerR": 47.0
          },
          {
            "COP": 7.1,
            "avg_evap_lwt": 8.6,
            "count": 3,
            "powerR": 47.0
          },
          {
            "COP": 7.0,
            "avg_evap_lwt": 9.9,
            "count": 64,
            "powerR": 48.0
          },
          {
            "COP": 6.6,
            "avg_evap_lwt": 8.7,
            "count": 52,
            "powerR": 43.0
          },
          {
            "COP": 6.5,
            "avg_evap_lwt": 9.3,
            "count": 71,
            "powerR": 42.0
          },
          {
            "COP": 6.3,
            "avg_evap_lwt": 8.6,
            "count": 18,
            "powerR": 39.0
          },
          {
            "COP": 6.4,
            "avg_evap_lwt": 9.0,
            "count": 48,
            "powerR": 41.0
          },
          {
            "COP": 6.4,
            "avg_evap_lwt": 8.8,
            "count": 13,
            "powerR": 40.0
          },
          {
            "COP": 6.2,
            "avg_evap_lwt": 9.1,
            "count": 31,
            "powerR": 39.0
          },
          {
            "COP": 6.3,
            "avg_evap_lwt": 9.5,
            "count": 25,
            "powerR": 40.0
          },
          {
            "COP": 6.1,
            "avg_evap_lwt": 7.6,
            "count": 47,
            "powerR": 38.0
          },
          {
            "COP": 6.1,
            "avg_evap_lwt": 7.7,
            "count": 76,
            "powerR": 39.0
          },
          {
            "COP": 6.3,
            "avg_evap_lwt": 9.2,
            "count": 17,
            "powerR": 41.0
          },
          {
            "COP": 7.1,
            "avg_evap_lwt": 8.3,
            "count": 5,
            "powerR": 52.0
          },
          {
            "COP": 6.9,
            "avg_evap_lwt": 8.2,
            "count": 15,
            "powerR": 49.0
          },
          {
            "COP": 6.9,
            "avg_evap_lwt": 9.8,
            "count": 41,
            "powerR": 48.0
          },
          {
            "COP": 7.1,
            "avg_evap_lwt": 9.6,
            "count": 10,
            "powerR": 49.0
          },
          {
            "COP": 7.2,
            "avg_evap_lwt": 8.6,
            "count": 12,
            "powerR": 50.0
          },
          {
            "COP": 7.3,
            "avg_evap_lwt": 8.2,
            "count": 2,
            "powerR": 50.0
          },
          {
            "COP": 7.3,
            "avg_evap_lwt": 8.4,
            "count": 1,
            "powerR": 53.0
          },
          {
            "COP": 7.0,
            "avg_evap_lwt": 8.1,
            "count": 4,
            "powerR": 59.0
          },
          {
            "COP": 6.9,
            "avg_evap_lwt": 8.0,
            "count": 9,
            "powerR": 62.0
          },
          {
            "COP": 7.0,
            "avg_evap_lwt": 8.1,
            "count": 1,
            "powerR": 63.0
          },
          {
            "COP": 6.3,
            "avg_evap_lwt": 8.0,
            "count": 8,
            "powerR": 88.0
          },
          {
            "COP": 6.4,
            "avg_evap_lwt": 8.0,
            "count": 4,
            "powerR": 87.0
          },
          {
            "COP": 6.3,
            "avg_evap_lwt": 8.0,
            "count": 5,
            "powerR": 87.0
          },
          {
            "COP": 6.4,
            "avg_evap_lwt": 8.0,
            "count": 3,
            "powerR": 88.0
          },
          {
            "COP": 6.3,
            "avg_evap_lwt": 8.0,
            "count": 4,
            "powerR": 86.0
          },
          {
            "COP": 6.4,
            "avg_evap_lwt": 8.0,
            "count": 33,
            "powerR": 86.0
          },
          {
            "COP": 6.5,
            "avg_evap_lwt": 8.0,
            "count": 16,
            "powerR": 85.0
          },
          {
            "COP": 6.5,
            "avg_evap_lwt": 8.0,
            "count": 20,
            "powerR": 84.0
          },
          {
            "COP": 6.5,
            "avg_evap_lwt": 8.0,
            "count": 12,
            "powerR": 83.0
          },
          {
            "COP": 6.5,
            "avg_evap_lwt": 8.0,
            "count": 12,
            "powerR": 82.0
          },
          {
            "COP": 6.6,
            "avg_evap_lwt": 8.0,
            "count": 6,
            "powerR": 82.0
          },
          {
            "COP": 6.6,
            "avg_evap_lwt": 8.0,
            "count": 1,
            "powerR": 86.0
          },
          {
            "COP": 6.6,
            "avg_evap_lwt": 8.0,
            "count": 16,
            "powerR": 80.0
          },
          {
            "COP": 6.6,
            "avg_evap_lwt": 8.0,
            "count": 11,
            "powerR": 81.0
          },
          {
            "COP": 6.5,
            "avg_evap_lwt": 8.0,
            "count": 10,
            "powerR": 81.0
          },
          {
            "COP": 6.6,
            "avg_evap_lwt": 8.0,
            "count": 22,
            "powerR": 79.0
          },
          {
            "COP": 6.7,
            "avg_evap_lwt": 8.0,
            "count": 3,
            "powerR": 81.0
          },
          {
            "COP": 6.7,
            "avg_evap_lwt": 8.0,
            "count": 3,
            "powerR": 82.0
          },
          {
            "COP": 6.6,
            "avg_evap_lwt": 8.0,
            "count": 14,
            "powerR": 78.0
          },
          {
            "COP": 6.6,
            "avg_evap_lwt": 8.1,
            "count": 2,
            "powerR": 83.0
          },
          {
            "COP": 6.7,
            "avg_evap_lwt": 8.0,
            "count": 5,
            "powerR": 80.0
          },
          {
            "COP": 6.7,
            "avg_evap_lwt": 8.1,
            "count": 2,
            "powerR": 79.0
          },
          {
            "COP": 6.6,
            "avg_evap_lwt": 7.9,
            "count": 17,
            "powerR": 77.0
          },
          {
            "COP": 6.7,
            "avg_evap_lwt": 7.9,
            "count": 12,
            "powerR": 77.0
          },
          {
            "COP": 6.7,
            "avg_evap_lwt": 8.0,
            "count": 3,
            "powerR": 78.0
          },
          {
            "COP": 6.8,
            "avg_evap_lwt": 8.0,
            "count": 1,
            "powerR": 78.0
          },
          {
            "COP": 6.9,
            "avg_evap_lwt": 8.0,
            "count": 1,
            "powerR": 77.0
          },
          {
            "COP": 6.8,
            "avg_evap_lwt": 8.0,
            "count": 14,
            "powerR": 74.0
          },
          {
            "COP": 6.7,
            "avg_evap_lwt": 7.8,
            "count": 6,
            "powerR": 71.0
          },
          {
            "COP": 6.8,
            "avg_evap_lwt": 8.0,
            "count": 3,
            "powerR": 77.0
          },
          {
            "COP": 6.9,
            "avg_evap_lwt": 8.1,
            "count": 1,
            "powerR": 76.0
          },
          {
            "COP": 6.9,
            "avg_evap_lwt": 8.0,
            "count": 23,
            "powerR": 72.0
          },
          {
            "COP": 6.9,
            "avg_evap_lwt": 8.0,
            "count": 10,
            "powerR": 73.0
          },
          {
            "COP": 6.9,
            "avg_evap_lwt": 8.0,
            "count": 11,
            "powerR": 70.0
          },
          {
            "COP": 6.9,
            "avg_evap_lwt": 8.0,
            "count": 1,
            "powerR": 75.0
          },
          {
            "COP": 7.1,
            "avg_evap_lwt": 9.0,
            "count": 14,
            "powerR": 48.0
          },
          {
            "COP": 7.2,
            "avg_evap_lwt": 7.9,
            "count": 2,
            "powerR": 48.0
          },
          {
            "COP": 7.0,
            "avg_evap_lwt": 8.7,
            "count": 17,
            "powerR": 46.0
          },
          {
            "COP": 6.8,
            "avg_evap_lwt": 8.8,
            "count": 31,
            "powerR": 44.0
          },
          {
            "COP": 6.7,
            "avg_evap_lwt": 8.6,
            "count": 24,
            "powerR": 43.0
          },
          {
            "COP": 6.9,
            "avg_evap_lwt": 8.3,
            "count": 28,
            "powerR": 45.0
          },
          {
            "COP": 6.6,
            "avg_evap_lwt": 8.6,
            "count": 18,
            "powerR": 42.0
          },
          {
            "COP": 6.1,
            "avg_evap_lwt": 7.7,
            "count": 4,
            "powerR": 98.0
          },
          {
            "COP": 6.1,
            "avg_evap_lwt": 7.3,
            "count": 5,
            "powerR": 95.0
          },
          {
            "COP": 6.6,
            "avg_evap_lwt": 8.1,
            "count": 1,
            "powerR": 84.0
          },
          {
            "COP": 6.4,
            "avg_evap_lwt": 8.0,
            "count": 19,
            "powerR": 84.0
          },
          {
            "COP": 6.4,
            "avg_evap_lwt": 8.0,
            "count": 30,
            "powerR": 85.0
          },
          {
            "COP": 6.5,
            "avg_evap_lwt": 8.0,
            "count": 6,
            "powerR": 86.0
          },
          {
            "COP": 6.4,
            "avg_evap_lwt": 8.0,
            "count": 8,
            "powerR": 83.0
          },
          {
            "COP": 6.5,
            "avg_evap_lwt": 8.0,
            "count": 18,
            "powerR": 80.0
          },
          {
            "COP": 6.4,
            "avg_evap_lwt": 8.0,
            "count": 3,
            "powerR": 82.0
          },
          {
            "COP": 6.9,
            "avg_evap_lwt": 8.0,
            "count": 9,
            "powerR": 50.0
          },
          {
            "COP": 6.9,
            "avg_evap_lwt": 8.0,
            "count": 37,
            "powerR": 68.0
          },
          {
            "COP": 6.9,
            "avg_evap_lwt": 8.0,
            "count": 13,
            "powerR": 69.0
          },
          {
            "COP": 6.8,
            "avg_evap_lwt": 8.0,
            "count": 16,
            "powerR": 69.0
          },
          {
            "COP": 6.8,
            "avg_evap_lwt": 8.0,
            "count": 47,
            "powerR": 70.0
          },
          {
            "COP": 5.9,
            "avg_evap_lwt": 7.4,
            "count": 6,
            "powerR": 100.0
          },
          {
            "COP": 6.0,
            "avg_evap_lwt": 7.9,
            "count": 33,
            "powerR": 95.0
          },
          {
            "COP": 6.1,
            "avg_evap_lwt": 7.1,
            "count": 12,
            "powerR": 96.0
          },
          {
            "COP": 6.1,
            "avg_evap_lwt": 7.4,
            "count": 7,
            "powerR": 93.0
          },
          {
            "COP": 6.2,
            "avg_evap_lwt": 7.1,
            "count": 1,
            "powerR": 95.0
          },
          {
            "COP": 6.1,
            "avg_evap_lwt": 7.3,
            "count": 3,
            "powerR": 92.0
          },
          {
            "COP": 6.1,
            "avg_evap_lwt": 7.7,
            "count": 6,
            "powerR": 94.0
          },
          {
            "COP": 6.0,
            "avg_evap_lwt": 8.0,
            "count": 59,
            "powerR": 91.0
          },
          {
            "COP": 6.6,
            "avg_evap_lwt": 7.8,
            "count": 9,
            "powerR": 76.0
          },
          {
            "COP": 6.7,
            "avg_evap_lwt": 7.9,
            "count": 9,
            "powerR": 75.0
          },
          {
            "COP": 6.7,
            "avg_evap_lwt": 7.9,
            "count": 28,
            "powerR": 74.0
          },
          {
            "COP": 6.6,
            "avg_evap_lwt": 7.5,
            "count": 2,
            "powerR": 74.0
          },
          {
            "COP": 6.7,
            "avg_evap_lwt": 7.1,
            "count": 1,
            "powerR": 73.0
          },
          {
            "COP": 6.7,
            "avg_evap_lwt": 7.9,
            "count": 6,
            "powerR": 72.0
          },
          {
            "COP": 7.3,
            "avg_evap_lwt": 10.1,
            "count": 1,
            "powerR": 43.0
          },
          {
            "COP": 7.4,
            "avg_evap_lwt": 10.1,
            "count": 1,
            "powerR": 44.0
          },
          {
            "COP": 7.0,
            "avg_evap_lwt": 10.1,
            "count": 1,
            "powerR": 41.0
          },
          {
            "COP": 6.6,
            "avg_evap_lwt": 9.3,
            "count": 3,
            "powerR": 38.0
          },
          {
            "COP": 6.7,
            "avg_evap_lwt": 9.9,
            "count": 1,
            "powerR": 38.0
          },
          {
            "COP": 6.6,
            "avg_evap_lwt": 8.5,
            "count": 4,
            "powerR": 37.0
          },
          {
            "COP": 6.7,
            "avg_evap_lwt": 10.0,
            "count": 3,
            "powerR": 39.0
          },
          {
            "COP": 7.1,
            "avg_evap_lwt": 10.1,
            "count": 1,
            "powerR": 42.0
          },
          {
            "COP": 6.8,
            "avg_evap_lwt": 10.0,
            "count": 5,
            "powerR": 39.0
          },
          {
            "COP": 6.9,
            "avg_evap_lwt": 9.9,
            "count": 1,
            "powerR": 40.0
          },
          {
            "COP": 6.2,
            "avg_evap_lwt": 8.8,
            "count": 16,
            "powerR": 41.0
          },
          {
            "COP": 6.9,
            "avg_evap_lwt": 10.0,
            "count": 59,
            "powerR": 47.0
          },
          {
            "COP": 6.8,
            "avg_evap_lwt": 8.3,
            "count": 8,
            "powerR": 48.0
          },
          {
            "COP": 6.4,
            "avg_evap_lwt": 8.8,
            "count": 19,
            "powerR": 47.0
          },
          {
            "COP": 6.3,
            "avg_evap_lwt": 8.3,
            "count": 16,
            "powerR": 46.0
          },
          {
            "COP": 6.1,
            "avg_evap_lwt": 7.0,
            "count": 19,
            "powerR": 41.0
          },
          {
            "COP": 6.5,
            "avg_evap_lwt": 9.1,
            "count": 28,
            "powerR": 41.0
          },
          {
            "COP": 6.4,
            "avg_evap_lwt": 10.0,
            "count": 65,
            "powerR": 42.0
          },
          {
            "COP": 6.7,
            "avg_evap_lwt": 9.9,
            "count": 4,
            "powerR": 46.0
          },
          {
            "COP": 6.2,
            "avg_evap_lwt": 8.7,
            "count": 62,
            "powerR": 40.0
          },
          {
            "COP": 6.2,
            "avg_evap_lwt": 7.4,
            "count": 5,
            "powerR": 43.0
          },
          {
            "COP": 6.1,
            "avg_evap_lwt": 6.7,
            "count": 41,
            "powerR": 42.0
          },
          {
            "COP": 6.6,
            "avg_evap_lwt": 8.9,
            "count": 2,
            "powerR": 41.0
          },
          {
            "COP": 6.4,
            "avg_evap_lwt": 8.3,
            "count": 6,
            "powerR": 39.0
          },
          {
            "COP": 6.3,
            "avg_evap_lwt": 9.0,
            "count": 6,
            "powerR": 38.0
          },
          {
            "COP": 6.1,
            "avg_evap_lwt": 9.7,
            "count": 34,
            "powerR": 36.0
          },
          {
            "COP": 6.2,
            "avg_evap_lwt": 9.7,
            "count": 10,
            "powerR": 36.0
          },
          {
            "COP": 6.2,
            "avg_evap_lwt": 9.5,
            "count": 26,
            "powerR": 37.0
          },
          {
            "COP": 6.1,
            "avg_evap_lwt": 9.4,
            "count": 19,
            "powerR": 35.0
          },
          {
            "COP": 6.0,
            "avg_evap_lwt": 8.2,
            "count": 4,
            "powerR": 35.0
          },
          {
            "COP": 6.0,
            "avg_evap_lwt": 8.0,
            "count": 10,
            "powerR": 34.0
          },
          {
            "COP": 6.2,
            "avg_evap_lwt": 9.0,
            "count": 31,
            "powerR": 38.0
          },
          {
            "COP": 6.1,
            "avg_evap_lwt": 8.1,
            "count": 22,
            "powerR": 37.0
          },
          {
            "COP": 6.0,
            "avg_evap_lwt": 8.7,
            "count": 7,
            "powerR": 36.0
          },
          {
            "COP": 6.1,
            "avg_evap_lwt": 9.7,
            "count": 32,
            "powerR": 34.0
          },
          {
            "COP": 6.0,
            "avg_evap_lwt": 9.5,
            "count": 13,
            "powerR": 33.0
          },
          {
            "COP": 6.2,
            "avg_evap_lwt": 9.8,
            "count": 6,
            "powerR": 34.0
          },
          {
            "COP": 6.0,
            "avg_evap_lwt": 9.4,
            "count": 44,
            "powerR": 32.0
          },
          {
            "COP": 6.1,
            "avg_evap_lwt": 9.8,
            "count": 18,
            "powerR": 33.0
          },
          {
            "COP": 6.2,
            "avg_evap_lwt": 8.3,
            "count": 4,
            "powerR": 35.0
          },
          {
            "COP": 6.3,
            "avg_evap_lwt": 7.9,
            "count": 3,
            "powerR": 35.0
          },
          {
            "COP": 6.1,
            "avg_evap_lwt": 9.7,
            "count": 20,
            "powerR": 32.0
          },
          {
            "COP": 6.0,
            "avg_evap_lwt": 9.4,
            "count": 20,
            "powerR": 31.0
          },
          {
            "COP": 6.2,
            "avg_evap_lwt": 9.9,
            "count": 1,
            "powerR": 33.0
          },
          {
            "COP": 6.4,
            "avg_evap_lwt": 8.4,
            "count": 2,
            "powerR": 48.0
          },
          {
            "COP": 6.5,
            "avg_evap_lwt": 8.4,
            "count": 1,
            "powerR": 49.0
          },
          {
            "COP": 6.5,
            "avg_evap_lwt": 8.3,
            "count": 5,
            "powerR": 50.0
          },
          {
            "COP": 6.4,
            "avg_evap_lwt": 8.3,
            "count": 4,
            "powerR": 51.0
          },
          {
            "COP": 6.4,
            "avg_evap_lwt": 8.1,
            "count": 14,
            "powerR": 52.0
          },
          {
            "COP": 6.3,
            "avg_evap_lwt": 8.2,
            "count": 6,
            "powerR": 52.0
          },
          {
            "COP": 6.3,
            "avg_evap_lwt": 8.1,
            "count": 13,
            "powerR": 53.0
          },
          {
            "COP": 6.2,
            "avg_evap_lwt": 8.1,
            "count": 28,
            "powerR": 54.0
          },
          {
            "COP": 6.2,
            "avg_evap_lwt": 8.1,
            "count": 13,
            "powerR": 55.0
          },
          {
            "COP": 6.2,
            "avg_evap_lwt": 8.1,
            "count": 2,
            "powerR": 53.0
          },
          {
            "COP": 6.4,
            "avg_evap_lwt": 8.5,
            "count": 1,
            "powerR": 50.0
          },
          {
            "COP": 6.3,
            "avg_evap_lwt": 8.3,
            "count": 3,
            "powerR": 47.0
          },
          {
            "COP": 6.3,
            "avg_evap_lwt": 8.2,
            "count": 1,
            "powerR": 48.0
          },
          {
            "COP": 7.2,
            "avg_evap_lwt": 9.9,
            "count": 1,
            "powerR": 52.0
          },
          {
            "COP": 6.1,
            "avg_evap_lwt": 7.5,
            "count": 2,
            "powerR": 84.0
          },
          {
            "COP": 6.1,
            "avg_evap_lwt": 6.9,
            "count": 3,
            "powerR": 78.0
          },
          {
            "COP": 6.2,
            "avg_evap_lwt": 7.5,
            "count": 8,
            "powerR": 82.0
          },
          {
            "COP": 6.1,
            "avg_evap_lwt": 7.0,
            "count": 1,
            "powerR": 77.0
          },
          {
            "COP": 6.1,
            "avg_evap_lwt": 7.0,
            "count": 6,
            "powerR": 82.0
          },
          {
            "COP": 6.1,
            "avg_evap_lwt": 7.0,
            "count": 4,
            "powerR": 80.0
          },
          {
            "COP": 6.1,
            "avg_evap_lwt": 7.0,
            "count": 2,
            "powerR": 83.0
          },
          {
            "COP": 6.1,
            "avg_evap_lwt": 7.1,
            "count": 1,
            "powerR": 79.0
          },
          {
            "COP": 6.2,
            "avg_evap_lwt": 7.1,
            "count": 1,
            "powerR": 78.0
          },
          {
            "COP": 6.2,
            "avg_evap_lwt": 8.0,
            "count": 51,
            "powerR": 84.0
          },
          {
            "COP": 6.2,
            "avg_evap_lwt": 8.0,
            "count": 43,
            "powerR": 83.0
          },
          {
            "COP": 6.2,
            "avg_evap_lwt": 7.5,
            "count": 4,
            "powerR": 80.0
          },
          {
            "COP": 6.1,
            "avg_evap_lwt": 7.0,
            "count": 3,
            "powerR": 81.0
          },
          {
            "COP": 6.2,
            "avg_evap_lwt": 7.8,
            "count": 7,
            "powerR": 81.0
          },
          {
            "COP": 6.5,
            "avg_evap_lwt": 8.0,
            "count": 6,
            "powerR": 62.0
          },
          {
            "COP": 6.6,
            "avg_evap_lwt": 8.0,
            "count": 63,
            "powerR": 62.0
          },
          {
            "COP": 6.6,
            "avg_evap_lwt": 8.0,
            "count": 53,
            "powerR": 63.0
          },
          {
            "COP": 6.6,
            "avg_evap_lwt": 8.0,
            "count": 1,
            "powerR": 64.0
          },
          {
            "COP": 6.7,
            "avg_evap_lwt": 8.0,
            "count": 16,
            "powerR": 61.0
          },
          {
            "COP": 6.7,
            "avg_evap_lwt": 8.1,
            "count": 8,
            "powerR": 60.0
          },
          {
            "COP": 6.8,
            "avg_evap_lwt": 8.0,
            "count": 8,
            "powerR": 59.0
          },
          {
            "COP": 6.8,
            "avg_evap_lwt": 8.0,
            "count": 5,
            "powerR": 58.0
          },
          {
            "COP": 6.8,
            "avg_evap_lwt": 8.0,
            "count": 7,
            "powerR": 61.0
          },
          {
            "COP": 6.7,
            "avg_evap_lwt": 7.9,
            "count": 7,
            "powerR": 58.0
          },
          {
            "COP": 6.8,
            "avg_evap_lwt": 8.0,
            "count": 7,
            "powerR": 60.0
          },
          {
            "COP": 6.8,
            "avg_evap_lwt": 8.1,
            "count": 10,
            "powerR": 63.0
          },
          {
            "COP": 6.8,
            "avg_evap_lwt": 8.1,
            "count": 8,
            "powerR": 62.0
          },
          {
            "COP": 6.7,
            "avg_evap_lwt": 8.0,
            "count": 5,
            "powerR": 59.0
          },
          {
            "COP": 6.6,
            "avg_evap_lwt": 7.8,
            "count": 2,
            "powerR": 58.0
          },
          {
            "COP": 6.7,
            "avg_evap_lwt": 8.0,
            "count": 12,
            "powerR": 62.0
          },
          {
            "COP": 6.8,
            "avg_evap_lwt": 8.1,
            "count": 11,
            "powerR": 64.0
          },
          {
            "COP": 6.6,
            "avg_evap_lwt": 7.7,
            "count": 1,
            "powerR": 57.0
          },
          {
            "COP": 6.7,
            "avg_evap_lwt": 7.8,
            "count": 2,
            "powerR": 57.0
          },
          {
            "COP": 6.7,
            "avg_evap_lwt": 7.7,
            "count": 4,
            "powerR": 55.0
          },
          {
            "COP": 6.7,
            "avg_evap_lwt": 7.7,
            "count": 1,
            "powerR": 56.0
          },
          {
            "COP": 6.7,
            "avg_evap_lwt": 7.8,
            "count": 5,
            "powerR": 54.0
          },
          {
            "COP": 6.6,
            "avg_evap_lwt": 7.8,
            "count": 8,
            "powerR": 54.0
          },
          {
            "COP": 6.6,
            "avg_evap_lwt": 7.7,
            "count": 6,
            "powerR": 53.0
          },
          {
            "COP": 6.7,
            "avg_evap_lwt": 7.9,
            "count": 19,
            "powerR": 53.0
          },
          {
            "COP": 6.6,
            "avg_evap_lwt": 7.8,
            "count": 5,
            "powerR": 52.0
          },
          {
            "COP": 6.7,
            "avg_evap_lwt": 8.0,
            "count": 36,
            "powerR": 52.0
          },
          {
            "COP": 6.6,
            "avg_evap_lwt": 7.8,
            "count": 2,
            "powerR": 51.0
          },
          {
            "COP": 6.7,
            "avg_evap_lwt": 8.0,
            "count": 33,
            "powerR": 51.0
          },
          {
            "COP": 6.6,
            "avg_evap_lwt": 7.9,
            "count": 1,
            "powerR": 50.0
          },
          {
            "COP": 6.2,
            "avg_evap_lwt": 7.8,
            "count": 1,
            "powerR": 67.0
          },
          {
            "COP": 6.2,
            "avg_evap_lwt": 8.0,
            "count": 13,
            "powerR": 66.0
          },
          {
            "COP": 6.3,
            "avg_evap_lwt": 7.7,
            "count": 1,
            "powerR": 67.0
          },
          {
            "COP": 6.3,
            "avg_evap_lwt": 7.8,
            "count": 2,
            "powerR": 65.0
          },
          {
            "COP": 6.2,
            "avg_evap_lwt": 8.0,
            "count": 27,
            "powerR": 65.0
          },
          {
            "COP": 6.2,
            "avg_evap_lwt": 8.0,
            "count": 30,
            "powerR": 64.0
          },
          {
            "COP": 6.2,
            "avg_evap_lwt": 7.8,
            "count": 5,
            "powerR": 60.0
          },
          {
            "COP": 6.2,
            "avg_evap_lwt": 7.8,
            "count": 4,
            "powerR": 59.0
          },
          {
            "COP": 6.3,
            "avg_evap_lwt": 8.0,
            "count": 50,
            "powerR": 60.0
          },
          {
            "COP": 6.2,
            "avg_evap_lwt": 7.9,
            "count": 6,
            "powerR": 58.0
          },
          {
            "COP": 6.2,
            "avg_evap_lwt": 7.8,
            "count": 3,
            "powerR": 57.0
          },
          {
            "COP": 6.3,
            "avg_evap_lwt": 8.0,
            "count": 86,
            "powerR": 57.0
          },
          {
            "COP": 6.3,
            "avg_evap_lwt": 8.0,
            "count": 56,
            "powerR": 56.0
          },
          {
            "COP": 6.3,
            "avg_evap_lwt": 8.0,
            "count": 74,
            "powerR": 58.0
          },
          {
            "COP": 6.2,
            "avg_evap_lwt": 7.9,
            "count": 4,
            "powerR": 56.0
          },
          {
            "COP": 6.4,
            "avg_evap_lwt": 8.0,
            "count": 5,
            "powerR": 57.0
          },
          {
            "COP": 6.3,
            "avg_evap_lwt": 8.0,
            "count": 14,
            "powerR": 55.0
          },
          {
            "COP": 6.4,
            "avg_evap_lwt": 8.0,
            "count": 4,
            "powerR": 55.0
          },
          {
            "COP": 6.4,
            "avg_evap_lwt": 7.9,
            "count": 9,
            "powerR": 53.0
          },
          {
            "COP": 6.3,
            "avg_evap_lwt": 8.0,
            "count": 11,
            "powerR": 54.0
          },
          {
            "COP": 6.1,
            "avg_evap_lwt": 7.8,
            "count": 74,
            "powerR": 54.0
          },
          {
            "COP": 6.4,
            "avg_evap_lwt": 13.1,
            "count": 2,
            "powerR": 98.0
          },
          {
            "COP": 6.8,
            "avg_evap_lwt": 8.0,
            "count": 6,
            "powerR": 71.0
          },
          {
            "COP": 6.9,
            "avg_evap_lwt": 8.1,
            "count": 4,
            "powerR": 74.0
          },
          {
            "COP": 6.8,
            "avg_evap_lwt": 8.0,
            "count": 22,
            "powerR": 67.0
          },
          {
            "COP": 6.8,
            "avg_evap_lwt": 8.0,
            "count": 22,
            "powerR": 68.0
          },
          {
            "COP": 6.8,
            "avg_evap_lwt": 8.0,
            "count": 23,
            "powerR": 66.0
          },
          {
            "COP": 6.8,
            "avg_evap_lwt": 8.0,
            "count": 32,
            "powerR": 65.0
          },
          {
            "COP": 6.9,
            "avg_evap_lwt": 8.0,
            "count": 13,
            "powerR": 67.0
          },
          {
            "COP": 6.9,
            "avg_evap_lwt": 8.0,
            "count": 20,
            "powerR": 66.0
          },
          {
            "COP": 6.9,
            "avg_evap_lwt": 8.0,
            "count": 12,
            "powerR": 64.0
          },
          {
            "COP": 6.9,
            "avg_evap_lwt": 8.0,
            "count": 7,
            "powerR": 65.0
          },
          {
            "COP": 7.0,
            "avg_evap_lwt": 8.0,
            "count": 2,
            "powerR": 68.0
          },
          {
            "COP": 7.0,
            "avg_evap_lwt": 8.0,
            "count": 1,
            "powerR": 67.0
          },
          {
            "COP": 6.9,
            "avg_evap_lwt": 8.0,
            "count": 6,
            "powerR": 63.0
          },
          {
            "COP": 6.9,
            "avg_evap_lwt": 8.0,
            "count": 6,
            "powerR": 71.0
          },
          {
            "COP": 6.7,
            "avg_evap_lwt": 8.0,
            "count": 17,
            "powerR": 70.0
          },
          {
            "COP": 6.7,
            "avg_evap_lwt": 8.0,
            "count": 1,
            "powerR": 69.0
          },
          {
            "COP": 6.4,
            "avg_evap_lwt": 8.0,
            "count": 10,
            "powerR": 81.0
          },
          {
            "COP": 6.4,
            "avg_evap_lwt": 8.0,
            "count": 25,
            "powerR": 80.0
          },
          {
            "COP": 6.4,
            "avg_evap_lwt": 8.0,
            "count": 2,
            "powerR": 79.0
          },
          {
            "COP": 6.5,
            "avg_evap_lwt": 8.0,
            "count": 20,
            "powerR": 79.0
          },
          {
            "COP": 6.4,
            "avg_evap_lwt": 8.0,
            "count": 1,
            "powerR": 78.0
          },
          {
            "COP": 6.5,
            "avg_evap_lwt": 8.0,
            "count": 24,
            "powerR": 78.0
          },
          {
            "COP": 6.4,
            "avg_evap_lwt": 7.9,
            "count": 4,
            "powerR": 77.0
          },
          {
            "COP": 6.5,
            "avg_evap_lwt": 8.0,
            "count": 4,
            "powerR": 76.0
          },
          {
            "COP": 6.5,
            "avg_evap_lwt": 8.0,
            "count": 5,
            "powerR": 77.0
          },
          {
            "COP": 6.4,
            "avg_evap_lwt": 8.0,
            "count": 3,
            "powerR": 76.0
          },
          {
            "COP": 6.5,
            "avg_evap_lwt": 8.2,
            "count": 6,
            "powerR": 74.0
          },
          {
            "COP": 6.5,
            "avg_evap_lwt": 8.1,
            "count": 2,
            "powerR": 73.0
          },
          {
            "COP": 6.0,
            "avg_evap_lwt": 7.1,
            "count": 14,
            "powerR": 37.0
          },
          {
            "COP": 6.0,
            "avg_evap_lwt": 7.2,
            "count": 13,
            "powerR": 38.0
          },
          {
            "COP": 6.1,
            "avg_evap_lwt": 7.4,
            "count": 58,
            "powerR": 40.0
          },
          {
            "COP": 6.0,
            "avg_evap_lwt": 7.1,
            "count": 15,
            "powerR": 39.0
          },
          {
            "COP": 6.0,
            "avg_evap_lwt": 6.5,
            "count": 10,
            "powerR": 40.0
          },
          {
            "COP": 5.9,
            "avg_evap_lwt": 6.7,
            "count": 2,
            "powerR": 39.0
          },
          {
            "COP": 6.0,
            "avg_evap_lwt": 6.5,
            "count": 4,
            "powerR": 41.0
          },
          {
            "COP": 5.9,
            "avg_evap_lwt": 6.3,
            "count": 1,
            "powerR": 40.0
          },
          {
            "COP": 6.8,
            "avg_evap_lwt": 8.0,
            "count": 8,
            "powerR": 49.0
          },
          {
            "COP": 6.7,
            "avg_evap_lwt": 8.1,
            "count": 7,
            "powerR": 48.0
          },
          {
            "COP": 6.6,
            "avg_evap_lwt": 8.0,
            "count": 11,
            "powerR": 46.0
          },
          {
            "COP": 6.7,
            "avg_evap_lwt": 8.0,
            "count": 13,
            "powerR": 47.0
          },
          {
            "COP": 6.8,
            "avg_evap_lwt": 7.9,
            "count": 1,
            "powerR": 55.0
          },
          {
            "COP": 6.2,
            "avg_evap_lwt": 6.7,
            "count": 1,
            "powerR": 51.0
          },
          {
            "COP": 6.4,
            "avg_evap_lwt": 8.2,
            "count": 2,
            "powerR": 54.0
          },
          {
            "COP": 6.5,
            "avg_evap_lwt": 8.2,
            "count": 1,
            "powerR": 54.0
          },
          {
            "COP": 6.5,
            "avg_evap_lwt": 8.1,
            "count": 14,
            "powerR": 64.0
          },
          {
            "COP": 6.4,
            "avg_evap_lwt": 8.0,
            "count": 17,
            "powerR": 64.0
          },
          {
            "COP": 6.5,
            "avg_evap_lwt": 8.1,
            "count": 6,
            "powerR": 65.0
          },
          {
            "COP": 6.5,
            "avg_evap_lwt": 8.2,
            "count": 6,
            "powerR": 66.0
          },
          {
            "COP": 6.5,
            "avg_evap_lwt": 8.4,
            "count": 2,
            "powerR": 67.0
          },
          {
            "COP": 6.0,
            "avg_evap_lwt": 8.0,
            "count": 5,
            "powerR": 86.0
          },
          {
            "COP": 6.0,
            "avg_evap_lwt": 8.0,
            "count": 1,
            "powerR": 85.0
          },
          {
            "COP": 6.0,
            "avg_evap_lwt": 8.0,
            "count": 3,
            "powerR": 87.0
          },
          {
            "COP": 5.9,
            "avg_evap_lwt": 8.0,
            "count": 3,
            "powerR": 86.0
          },
          {
            "COP": 5.9,
            "avg_evap_lwt": 8.0,
            "count": 9,
            "powerR": 87.0
          },
          {
            "COP": 5.8,
            "avg_evap_lwt": 8.0,
            "count": 3,
            "powerR": 87.0
          },
          {
            "COP": 5.9,
            "avg_evap_lwt": 8.0,
            "count": 1,
            "powerR": 88.0
          },
          {
            "COP": 5.8,
            "avg_evap_lwt": 8.0,
            "count": 1,
            "powerR": 91.0
          },
          {
            "COP": 5.9,
            "avg_evap_lwt": 8.1,
            "count": 1,
            "powerR": 89.0
          },
          {
            "COP": 5.8,
            "avg_evap_lwt": 8.0,
            "count": 1,
            "powerR": 90.0
          },
          {
            "COP": 6.4,
            "avg_evap_lwt": 8.0,
            "count": 22,
            "powerR": 66.0
          },
          {
            "COP": 6.4,
            "avg_evap_lwt": 8.0,
            "count": 44,
            "powerR": 65.0
          },
          {
            "COP": 6.4,
            "avg_evap_lwt": 8.0,
            "count": 50,
            "powerR": 68.0
          },
          {
            "COP": 6.5,
            "avg_evap_lwt": 8.0,
            "count": 1,
            "powerR": 68.0
          },
          {
            "COP": 6.4,
            "avg_evap_lwt": 8.0,
            "count": 10,
            "powerR": 67.0
          },
          {
            "COP": 6.5,
            "avg_evap_lwt": 8.2,
            "count": 4,
            "powerR": 70.0
          },
          {
            "COP": 6.4,
            "avg_evap_lwt": 8.0,
            "count": 1,
            "powerR": 70.0
          },
          {
            "COP": 6.4,
            "avg_evap_lwt": 8.1,
            "count": 8,
            "powerR": 69.0
          },
          {
            "COP": 6.3,
            "avg_evap_lwt": 8.0,
            "count": 14,
            "powerR": 68.0
          },
          {
            "COP": 6.3,
            "avg_evap_lwt": 7.9,
            "count": 1,
            "powerR": 70.0
          },
          {
            "COP": 6.4,
            "avg_evap_lwt": 8.0,
            "count": 3,
            "powerR": 71.0
          },
          {
            "COP": 6.3,
            "avg_evap_lwt": 8.0,
            "count": 2,
            "powerR": 66.0
          },
          {
            "COP": 6.4,
            "avg_evap_lwt": 8.1,
            "count": 2,
            "powerR": 72.0
          },
          {
            "COP": 6.3,
            "avg_evap_lwt": 8.0,
            "count": 10,
            "powerR": 69.0
          },
          {
            "COP": 5.9,
            "avg_evap_lwt": 8.0,
            "count": 5,
            "powerR": 74.0
          },
          {
            "COP": 5.8,
            "avg_evap_lwt": 7.6,
            "count": 1,
            "powerR": 76.0
          },
          {
            "COP": 5.2,
            "avg_evap_lwt": 8.1,
            "count": 2,
            "powerR": 100.0
          },
          {
            "COP": 5.1,
            "avg_evap_lwt": 8.1,
            "count": 3,
            "powerR": 98.0
          },
          {
            "COP": 5.1,
            "avg_evap_lwt": 8.1,
            "count": 4,
            "powerR": 100.0
          },
          {
            "COP": 5.1,
            "avg_evap_lwt": 8.1,
            "count": 3,
            "powerR": 99.0
          },
          {
            "COP": 5.1,
            "avg_evap_lwt": 8.4,
            "count": 8,
            "powerR": 96.0
          },
          {
            "COP": 5.1,
            "avg_evap_lwt": 8.4,
            "count": 8,
            "powerR": 97.0
          },
          {
            "COP": 6.7,
            "avg_evap_lwt": 8.0,
            "count": 4,
            "powerR": 76.0
          },
          {
            "COP": 6.5,
            "avg_evap_lwt": 8.2,
            "count": 6,
            "powerR": 75.0
          },
          {
            "COP": 6.3,
            "avg_evap_lwt": 8.0,
            "count": 12,
            "powerR": 82.0
          },
          {
            "COP": 6.3,
            "avg_evap_lwt": 8.0,
            "count": 2,
            "powerR": 79.0
          },
          {
            "COP": 6.3,
            "avg_evap_lwt": 8.0,
            "count": 40,
            "powerR": 81.0
          },
          {
            "COP": 6.3,
            "avg_evap_lwt": 8.0,
            "count": 8,
            "powerR": 83.0
          },
          {
            "COP": 6.3,
            "avg_evap_lwt": 8.0,
            "count": 7,
            "powerR": 84.0
          },
          {
            "COP": 6.2,
            "avg_evap_lwt": 8.0,
            "count": 1,
            "powerR": 79.0
          },
          {
            "COP": 6.3,
            "avg_evap_lwt": 8.0,
            "count": 8,
            "powerR": 80.0
          },
          {
            "COP": 6.2,
            "avg_evap_lwt": 8.0,
            "count": 9,
            "powerR": 86.0
          },
          {
            "COP": 6.2,
            "avg_evap_lwt": 8.0,
            "count": 9,
            "powerR": 85.0
          },
          {
            "COP": 6.2,
            "avg_evap_lwt": 8.0,
            "count": 15,
            "powerR": 87.0
          },
          {
            "COP": 6.2,
            "avg_evap_lwt": 8.0,
            "count": 6,
            "powerR": 88.0
          },
          {
            "COP": 6.1,
            "avg_evap_lwt": 8.0,
            "count": 17,
            "powerR": 87.0
          },
          {
            "COP": 6.1,
            "avg_evap_lwt": 8.0,
            "count": 12,
            "powerR": 88.0
          },
          {
            "COP": 6.1,
            "avg_evap_lwt": 8.0,
            "count": 5,
            "powerR": 90.0
          },
          {
            "COP": 6.1,
            "avg_evap_lwt": 8.0,
            "count": 2,
            "powerR": 89.0
          },
          {
            "COP": 6.1,
            "avg_evap_lwt": 8.0,
            "count": 6,
            "powerR": 91.0
          },
          {
            "COP": 6.0,
            "avg_evap_lwt": 8.0,
            "count": 34,
            "powerR": 90.0
          },
          {
            "COP": 6.0,
            "avg_evap_lwt": 8.0,
            "count": 36,
            "powerR": 92.0
          },
          {
            "COP": 6.0,
            "avg_evap_lwt": 8.0,
            "count": 8,
            "powerR": 88.0
          },
          {
            "COP": 6.0,
            "avg_evap_lwt": 8.0,
            "count": 33,
            "powerR": 94.0
          },
          {
            "COP": 6.0,
            "avg_evap_lwt": 8.0,
            "count": 8,
            "powerR": 89.0
          },
          {
            "COP": 6.0,
            "avg_evap_lwt": 8.0,
            "count": 48,
            "powerR": 93.0
          },
          {
            "COP": 5.4,
            "avg_evap_lwt": 10.5,
            "count": 1,
            "powerR": 100.0
          },
          {
            "COP": 5.4,
            "avg_evap_lwt": 10.4,
            "count": 1,
            "powerR": 98.0
          },
          {
            "COP": 5.9,
            "avg_evap_lwt": 7.2,
            "count": 8,
            "powerR": 57.0
          },
          {
            "COP": 6.0,
            "avg_evap_lwt": 7.6,
            "count": 9,
            "powerR": 56.0
          },
          {
            "COP": 6.0,
            "avg_evap_lwt": 7.4,
            "count": 8,
            "powerR": 57.0
          },
          {
            "COP": 6.1,
            "avg_evap_lwt": 7.8,
            "count": 27,
            "powerR": 56.0
          },
          {
            "COP": 6.1,
            "avg_evap_lwt": 7.8,
            "count": 114,
            "powerR": 55.0
          },
          {
            "COP": 6.1,
            "avg_evap_lwt": 7.8,
            "count": 3,
            "powerR": 57.0
          },
          {
            "COP": 6.1,
            "avg_evap_lwt": 7.7,
            "count": 2,
            "powerR": 53.0
          },
          {
            "COP": 6.0,
            "avg_evap_lwt": 7.4,
            "count": 3,
            "powerR": 55.0
          },
          {
            "COP": 6.1,
            "avg_evap_lwt": 8.0,
            "count": 109,
            "powerR": 64.0
          },
          {
            "COP": 6.1,
            "avg_evap_lwt": 8.0,
            "count": 48,
            "powerR": 63.0
          },
          {
            "COP": 6.1,
            "avg_evap_lwt": 7.9,
            "count": 13,
            "powerR": 62.0
          },
          {
            "COP": 6.1,
            "avg_evap_lwt": 7.1,
            "count": 3,
            "powerR": 61.0
          },
          {
            "COP": 6.1,
            "avg_evap_lwt": 7.7,
            "count": 6,
            "powerR": 60.0
          },
          {
            "COP": 6.1,
            "avg_evap_lwt": 7.9,
            "count": 25,
            "powerR": 58.0
          },
          {
            "COP": 6.1,
            "avg_evap_lwt": 7.9,
            "count": 8,
            "powerR": 59.0
          },
          {
            "COP": 6.0,
            "avg_evap_lwt": 7.8,
            "count": 4,
            "powerR": 58.0
          },
          {
            "COP": 6.0,
            "avg_evap_lwt": 7.9,
            "count": 1,
            "powerR": 60.0
          },
          {
            "COP": 6.0,
            "avg_evap_lwt": 7.9,
            "count": 1,
            "powerR": 59.0
          },
          {
            "COP": 5.9,
            "avg_evap_lwt": 7.7,
            "count": 25,
            "powerR": 58.0
          },
          {
            "COP": 5.9,
            "avg_evap_lwt": 7.7,
            "count": 28,
            "powerR": 59.0
          },
          {
            "COP": 5.9,
            "avg_evap_lwt": 7.7,
            "count": 11,
            "powerR": 60.0
          },
          {
            "COP": 5.9,
            "avg_evap_lwt": 8.0,
            "count": 2,
            "powerR": 61.0
          },
          {
            "COP": 5.8,
            "avg_evap_lwt": 7.5,
            "count": 26,
            "powerR": 60.0
          },
          {
            "COP": 5.9,
            "avg_evap_lwt": 7.9,
            "count": 2,
            "powerR": 62.0
          },
          {
            "COP": 5.8,
            "avg_evap_lwt": 7.9,
            "count": 96,
            "powerR": 61.0
          },
          {
            "COP": 5.8,
            "avg_evap_lwt": 8.0,
            "count": 86,
            "powerR": 62.0
          },
          {
            "COP": 5.7,
            "avg_evap_lwt": 7.0,
            "count": 35,
            "powerR": 61.0
          },
          {
            "COP": 5.8,
            "avg_evap_lwt": 8.0,
            "count": 32,
            "powerR": 63.0
          },
          {
            "COP": 5.7,
            "avg_evap_lwt": 7.9,
            "count": 1,
            "powerR": 60.0
          },
          {
            "COP": 5.7,
            "avg_evap_lwt": 7.4,
            "count": 104,
            "powerR": 62.0
          },
          {
            "COP": 5.8,
            "avg_evap_lwt": 8.8,
            "count": 8,
            "powerR": 64.0
          },
          {
            "COP": 5.7,
            "avg_evap_lwt": 7.6,
            "count": 40,
            "powerR": 63.0
          },
          {
            "COP": 5.8,
            "avg_evap_lwt": 8.3,
            "count": 3,
            "powerR": 65.0
          },
          {
            "COP": 5.7,
            "avg_evap_lwt": 7.5,
            "count": 24,
            "powerR": 64.0
          },
          {
            "COP": 5.6,
            "avg_evap_lwt": 7.2,
            "count": 17,
            "powerR": 62.0
          },
          {
            "COP": 5.6,
            "avg_evap_lwt": 6.7,
            "count": 6,
            "powerR": 61.0
          },
          {
            "COP": 5.6,
            "avg_evap_lwt": 7.2,
            "count": 21,
            "powerR": 63.0
          },
          {
            "COP": 5.4,
            "avg_evap_lwt": 7.9,
            "count": 50,
            "powerR": 68.0
          },
          {
            "COP": 5.4,
            "avg_evap_lwt": 8.1,
            "count": 122,
            "powerR": 70.0
          },
          {
            "COP": 5.7,
            "avg_evap_lwt": 8.7,
            "count": 9,
            "powerR": 65.0
          },
          {
            "COP": 5.7,
            "avg_evap_lwt": 9.0,
            "count": 26,
            "powerR": 66.0
          },
          {
            "COP": 5.7,
            "avg_evap_lwt": 9.5,
            "count": 38,
            "powerR": 67.0
          },
          {
            "COP": 5.6,
            "avg_evap_lwt": 8.1,
            "count": 23,
            "powerR": 66.0
          },
          {
            "COP": 5.6,
            "avg_evap_lwt": 7.5,
            "count": 19,
            "powerR": 65.0
          },
          {
            "COP": 5.6,
            "avg_evap_lwt": 8.4,
            "count": 31,
            "powerR": 69.0
          },
          {
            "COP": 5.5,
            "avg_evap_lwt": 8.7,
            "count": 14,
            "powerR": 67.0
          },
          {
            "COP": 5.5,
            "avg_evap_lwt": 8.3,
            "count": 42,
            "powerR": 69.0
          },
          {
            "COP": 5.5,
            "avg_evap_lwt": 8.2,
            "count": 18,
            "powerR": 70.0
          },
          {
            "COP": 5.4,
            "avg_evap_lwt": 8.1,
            "count": 51,
            "powerR": 71.0
          },
          {
            "COP": 5.6,
            "avg_evap_lwt": 8.3,
            "count": 4,
            "powerR": 70.0
          },
          {
            "COP": 5.7,
            "avg_evap_lwt": 9.6,
            "count": 26,
            "powerR": 68.0
          },
          {
            "COP": 5.2,
            "avg_evap_lwt": 8.9,
            "count": 2,
            "powerR": 96.0
          },
          {
            "COP": 5.9,
            "avg_evap_lwt": 8.0,
            "count": 4,
            "powerR": 75.0
          },
          {
            "COP": 5.9,
            "avg_evap_lwt": 8.0,
            "count": 1,
            "powerR": 78.0
          },
          {
            "COP": 6.0,
            "avg_evap_lwt": 7.9,
            "count": 5,
            "powerR": 74.0
          },
          {
            "COP": 6.0,
            "avg_evap_lwt": 8.0,
            "count": 2,
            "powerR": 75.0
          },
          {
            "COP": 6.0,
            "avg_evap_lwt": 8.0,
            "count": 2,
            "powerR": 76.0
          },
          {
            "COP": 6.0,
            "avg_evap_lwt": 7.9,
            "count": 16,
            "powerR": 73.0
          },
          {
            "COP": 6.0,
            "avg_evap_lwt": 7.8,
            "count": 4,
            "powerR": 72.0
          },
          {
            "COP": 6.0,
            "avg_evap_lwt": 7.9,
            "count": 2,
            "powerR": 71.0
          },
          {
            "COP": 6.0,
            "avg_evap_lwt": 7.8,
            "count": 8,
            "powerR": 70.0
          },
          {
            "COP": 6.0,
            "avg_evap_lwt": 7.8,
            "count": 5,
            "powerR": 69.0
          },
          {
            "COP": 6.0,
            "avg_evap_lwt": 7.8,
            "count": 7,
            "powerR": 68.0
          },
          {
            "COP": 6.0,
            "avg_evap_lwt": 7.8,
            "count": 7,
            "powerR": 66.0
          },
          {
            "COP": 6.0,
            "avg_evap_lwt": 7.9,
            "count": 4,
            "powerR": 65.0
          },
          {
            "COP": 6.0,
            "avg_evap_lwt": 7.9,
            "count": 1,
            "powerR": 67.0
          },
          {
            "COP": 6.0,
            "avg_evap_lwt": 7.9,
            "count": 4,
            "powerR": 64.0
          },
          {
            "COP": 6.0,
            "avg_evap_lwt": 7.9,
            "count": 1,
            "powerR": 63.0
          },
          {
            "COP": 6.1,
            "avg_evap_lwt": 8.0,
            "count": 5,
            "powerR": 66.0
          },
          {
            "COP": 6.2,
            "avg_evap_lwt": 8.0,
            "count": 11,
            "powerR": 63.0
          },
          {
            "COP": 6.2,
            "avg_evap_lwt": 7.9,
            "count": 16,
            "powerR": 62.0
          },
          {
            "COP": 6.1,
            "avg_evap_lwt": 8.0,
            "count": 8,
            "powerR": 65.0
          },
          {
            "COP": 6.2,
            "avg_evap_lwt": 7.9,
            "count": 1,
            "powerR": 61.0
          },
          {
            "COP": 5.4,
            "avg_evap_lwt": 8.0,
            "count": 48,
            "powerR": 72.0
          },
          {
            "COP": 5.4,
            "avg_evap_lwt": 8.0,
            "count": 1,
            "powerR": 73.0
          },
          {
            "COP": 5.5,
            "avg_evap_lwt": 8.0,
            "count": 2,
            "powerR": 72.0
          },
          {
            "COP": 5.3,
            "avg_evap_lwt": 7.7,
            "count": 2,
            "powerR": 71.0
          },
          {
            "COP": 6.4,
            "avg_evap_lwt": 8.0,
            "count": 4,
            "powerR": 56.0
          },
          {
            "COP": 6.3,
            "avg_evap_lwt": 8.0,
            "count": 51,
            "powerR": 59.0
          },
          {
            "COP": 6.4,
            "avg_evap_lwt": 8.1,
            "count": 1,
            "powerR": 58.0
          },
          {
            "COP": 6.3,
            "avg_evap_lwt": 8.0,
            "count": 2,
            "powerR": 61.0
          },
          {
            "COP": 6.5,
            "avg_evap_lwt": 8.2,
            "count": 1,
            "powerR": 40.0
          },
          {
            "COP": 6.9,
            "avg_evap_lwt": 8.3,
            "count": 1,
            "powerR": 44.0
          },
          {
            "COP": 7.4,
            "avg_evap_lwt": 8.2,
            "count": 1,
            "powerR": 50.0
          },
          {
            "COP": 7.2,
            "avg_evap_lwt": 8.1,
            "count": 1,
            "powerR": 57.0
          },
          {
            "COP": 7.2,
            "avg_evap_lwt": 8.2,
            "count": 1,
            "powerR": 59.0
          },
          {
            "COP": 6.9,
            "avg_evap_lwt": 8.0,
            "count": 3,
            "powerR": 61.0
          },
          {
            "COP": 5.9,
            "avg_evap_lwt": 8.3,
            "count": 1,
            "powerR": 101.0
          },
          {
            "COP": 5.9,
            "avg_evap_lwt": 8.0,
            "count": 25,
            "powerR": 94.0
          },
          {
            "COP": 6.2,
            "avg_evap_lwt": 8.0,
            "count": 4,
            "powerR": 93.0
          },
          {
            "COP": 6.2,
            "avg_evap_lwt": 8.0,
            "count": 6,
            "powerR": 91.0
          },
          {
            "COP": 6.2,
            "avg_evap_lwt": 8.0,
            "count": 1,
            "powerR": 92.0
          },
          {
            "COP": 6.2,
            "avg_evap_lwt": 8.0,
            "count": 5,
            "powerR": 90.0
          },
          {
            "COP": 6.2,
            "avg_evap_lwt": 8.0,
            "count": 6,
            "powerR": 89.0
          },
          {
            "COP": 6.3,
            "avg_evap_lwt": 8.0,
            "count": 2,
            "powerR": 89.0
          },
          {
            "COP": 5.8,
            "avg_evap_lwt": 7.3,
            "count": 2,
            "powerR": 59.0
          },
          {
            "COP": 5.6,
            "avg_evap_lwt": 7.3,
            "count": 57,
            "powerR": 64.0
          },
          {
            "COP": 5.5,
            "avg_evap_lwt": 7.0,
            "count": 50,
            "powerR": 64.0
          },
          {
            "COP": 5.5,
            "avg_evap_lwt": 6.8,
            "count": 5,
            "powerR": 63.0
          },
          {
            "COP": 5.3,
            "avg_evap_lwt": 6.6,
            "count": 1,
            "powerR": 65.0
          },
          {
            "COP": 6.3,
            "avg_evap_lwt": 7.8,
            "count": 2,
            "powerR": 64.0
          },
          {
            "COP": 6.5,
            "avg_evap_lwt": 8.3,
            "count": 1,
            "powerR": 69.0
          },
          {
            "COP": 6.5,
            "avg_evap_lwt": 8.2,
            "count": 2,
            "powerR": 71.0
          },
          {
            "COP": 6.5,
            "avg_evap_lwt": 8.2,
            "count": 2,
            "powerR": 72.0
          },
          {
            "COP": 6.3,
            "avg_evap_lwt": 8.1,
            "count": 2,
            "powerR": 85.0
          },
          {
            "COP": 5.9,
            "avg_evap_lwt": 8.0,
            "count": 6,
            "powerR": 92.0
          },
          {
            "COP": 6.1,
            "avg_evap_lwt": 7.9,
            "count": 1,
            "powerR": 86.0
          },
          {
            "COP": 5.9,
            "avg_evap_lwt": 8.0,
            "count": 8,
            "powerR": 93.0
          },
          {
            "COP": 5.8,
            "avg_evap_lwt": 8.0,
            "count": 1,
            "powerR": 92.0
          },
          {
            "COP": 5.8,
            "avg_evap_lwt": 8.0,
            "count": 1,
            "powerR": 95.0
          },
          {
            "COP": 5.9,
            "avg_evap_lwt": 8.0,
            "count": 1,
            "powerR": 91.0
          },
          {
            "COP": 6.6,
            "avg_evap_lwt": 8.0,
            "count": 1,
            "powerR": 75.0
          },
          {
            "COP": 7.0,
            "avg_evap_lwt": 8.1,
            "count": 1,
            "powerR": 69.0
          },
          {
            "COP": 6.8,
            "avg_evap_lwt": 8.0,
            "count": 2,
            "powerR": 72.0
          },
          {
            "COP": 6.8,
            "avg_evap_lwt": 8.0,
            "count": 12,
            "powerR": 73.0
          },
          {
            "COP": 6.8,
            "avg_evap_lwt": 8.0,
            "count": 5,
            "powerR": 76.0
          },
          {
            "COP": 6.8,
            "avg_evap_lwt": 8.0,
            "count": 16,
            "powerR": 75.0
          },
          {
            "COP": 5.9,
            "avg_evap_lwt": 6.4,
            "count": 8,
            "powerR": 33.0
          },
          {
            "COP": 5.9,
            "avg_evap_lwt": 6.4,
            "count": 3,
            "powerR": 34.0
          },
          {
            "COP": 5.9,
            "avg_evap_lwt": 6.6,
            "count": 5,
            "powerR": 30.0
          },
          {
            "COP": 5.9,
            "avg_evap_lwt": 6.7,
            "count": 6,
            "powerR": 29.0
          },
          {
            "COP": 5.9,
            "avg_evap_lwt": 7.3,
            "count": 3,
            "powerR": 25.0
          },
          {
            "COP": 5.9,
            "avg_evap_lwt": 8.0,
            "count": 5,
            "powerR": 26.0
          },
          {
            "COP": 6.0,
            "avg_evap_lwt": 8.1,
            "count": 6,
            "powerR": 26.0
          },
          {
            "COP": 6.1,
            "avg_evap_lwt": 8.2,
            "count": 5,
            "powerR": 27.0
          },
          {
            "COP": 6.1,
            "avg_evap_lwt": 8.2,
            "count": 2,
            "powerR": 28.0
          },
          {
            "COP": 6.2,
            "avg_evap_lwt": 8.2,
            "count": 6,
            "powerR": 28.0
          },
          {
            "COP": 6.3,
            "avg_evap_lwt": 8.3,
            "count": 3,
            "powerR": 29.0
          },
          {
            "COP": 6.3,
            "avg_evap_lwt": 8.0,
            "count": 7,
            "powerR": 30.0
          },
          {
            "COP": 6.4,
            "avg_evap_lwt": 8.1,
            "count": 9,
            "powerR": 30.0
          },
          {
            "COP": 6.4,
            "avg_evap_lwt": 8.1,
            "count": 25,
            "powerR": 31.0
          },
          {
            "COP": 6.5,
            "avg_evap_lwt": 8.2,
            "count": 1,
            "powerR": 31.0
          },
          {
            "COP": 6.5,
            "avg_evap_lwt": 8.1,
            "count": 16,
            "powerR": 32.0
          },
          {
            "COP": 6.1,
            "avg_evap_lwt": 6.5,
            "count": 19,
            "powerR": 43.0
          },
          {
            "COP": 6.2,
            "avg_evap_lwt": 6.7,
            "count": 18,
            "powerR": 44.0
          },
          {
            "COP": 6.1,
            "avg_evap_lwt": 6.7,
            "count": 10,
            "powerR": 44.0
          },
          {
            "COP": 6.2,
            "avg_evap_lwt": 6.7,
            "count": 45,
            "powerR": 45.0
          },
          {
            "COP": 6.2,
            "avg_evap_lwt": 6.7,
            "count": 7,
            "powerR": 46.0
          },
          {
            "COP": 6.5,
            "avg_evap_lwt": 7.6,
            "count": 1,
            "powerR": 30.0
          },
          {
            "COP": 6.3,
            "avg_evap_lwt": 6.9,
            "count": 1,
            "powerR": 32.0
          },
          {
            "COP": 6.2,
            "avg_evap_lwt": 6.8,
            "count": 2,
            "powerR": 32.0
          },
          {
            "COP": 5.9,
            "avg_evap_lwt": 6.3,
            "count": 7,
            "powerR": 31.0
          },
          {
            "COP": 6.3,
            "avg_evap_lwt": 7.8,
            "count": 1,
            "powerR": 26.0
          },
          {
            "COP": 6.4,
            "avg_evap_lwt": 7.7,
            "count": 1,
            "powerR": 27.0
          },
          {
            "COP": 6.3,
            "avg_evap_lwt": 7.4,
            "count": 5,
            "powerR": 28.0
          },
          {
            "COP": 6.3,
            "avg_evap_lwt": 7.5,
            "count": 1,
            "powerR": 27.0
          },
          {
            "COP": 6.0,
            "avg_evap_lwt": 6.7,
            "count": 2,
            "powerR": 29.0
          },
          {
            "COP": 6.0,
            "avg_evap_lwt": 6.5,
            "count": 5,
            "powerR": 30.0
          },
          {
            "COP": 5.9,
            "avg_evap_lwt": 6.2,
            "count": 3,
            "powerR": 32.0
          },
          {
            "COP": 6.4,
            "avg_evap_lwt": 7.7,
            "count": 1,
            "powerR": 26.0
          },
          {
            "COP": 6.4,
            "avg_evap_lwt": 7.6,
            "count": 1,
            "powerR": 28.0
          },
          {
            "COP": 6.1,
            "avg_evap_lwt": 6.7,
            "count": 2,
            "powerR": 30.0
          },
          {
            "COP": 5.9,
            "avg_evap_lwt": 6.7,
            "count": 3,
            "powerR": 28.0
          },
          {
            "COP": 6.2,
            "avg_evap_lwt": 7.5,
            "count": 1,
            "powerR": 21.0
          },
          {
            "COP": 6.1,
            "avg_evap_lwt": 7.4,
            "count": 1,
            "powerR": 22.0
          },
          {
            "COP": 6.1,
            "avg_evap_lwt": 7.3,
            "count": 1,
            "powerR": 23.0
          },
          {
            "COP": 6.0,
            "avg_evap_lwt": 7.2,
            "count": 2,
            "powerR": 23.0
          },
          {
            "COP": 6.0,
            "avg_evap_lwt": 7.2,
            "count": 2,
            "powerR": 24.0
          },
          {
            "COP": 6.0,
            "avg_evap_lwt": 6.8,
            "count": 1,
            "powerR": 27.0
          },
          {
            "COP": 5.9,
            "avg_evap_lwt": 6.7,
            "count": 5,
            "powerR": 27.0
          },
          {
            "COP": 6.6,
            "avg_evap_lwt": 8.0,
            "count": 1,
            "powerR": 32.0
          },
          {
            "COP": 6.4,
            "avg_evap_lwt": 7.8,
            "count": 1,
            "powerR": 32.0
          },
          {
            "COP": 6.5,
            "avg_evap_lwt": 7.7,
            "count": 1,
            "powerR": 33.0
          },
          {
            "COP": 6.5,
            "avg_evap_lwt": 7.8,
            "count": 5,
            "powerR": 34.0
          },
          {
            "COP": 6.3,
            "avg_evap_lwt": 7.1,
            "count": 1,
            "powerR": 34.0
          },
          {
            "COP": 6.2,
            "avg_evap_lwt": 10.5,
            "count": 1,
            "powerR": 101.0
          },
          {
            "COP": 6.1,
            "avg_evap_lwt": 10.3,
            "count": 1,
            "powerR": 102.0
          },
          {
            "COP": 5.9,
            "avg_evap_lwt": 7.3,
            "count": 1,
            "powerR": 70.0
          },
          {
            "COP": 5.8,
            "avg_evap_lwt": 7.0,
            "count": 1,
            "powerR": 68.0
          },
          {
            "COP": 5.8,
            "avg_evap_lwt": 6.9,
            "count": 3,
            "powerR": 67.0
          },
          {
            "COP": 5.8,
            "avg_evap_lwt": 6.8,
            "count": 1,
            "powerR": 66.0
          },
          {
            "COP": 5.5,
            "avg_evap_lwt": 6.3,
            "count": 3,
            "powerR": 62.0
          },
          {
            "COP": 5.5,
            "avg_evap_lwt": 6.1,
            "count": 1,
            "powerR": 61.0
          },
          {
            "COP": 6.4,
            "avg_evap_lwt": 7.8,
            "count": 1,
            "powerR": 73.0
          },
          {
            "COP": 5.8,
            "avg_evap_lwt": 6.4,
            "count": 2,
            "powerR": 57.0
          },
          {
            "COP": 5.8,
            "avg_evap_lwt": 6.3,
            "count": 5,
            "powerR": 56.0
          },
          {
            "COP": 5.9,
            "avg_evap_lwt": 6.4,
            "count": 1,
            "powerR": 56.0
          },
          {
            "COP": 5.0,
            "avg_evap_lwt": 7.9,
            "count": 1,
            "powerR": 89.0
          },
          {
            "COP": 5.0,
            "avg_evap_lwt": 7.8,
            "count": 1,
            "powerR": 90.0
          },
          {
            "COP": 6.7,
            "avg_evap_lwt": 8.0,
            "count": 1,
            "powerR": 37.0
          },
          {
            "COP": 6.6,
            "avg_evap_lwt": 8.0,
            "count": 5,
            "powerR": 36.0
          },
          {
            "COP": 6.7,
            "avg_evap_lwt": 8.0,
            "count": 1,
            "powerR": 36.0
          },
          {
            "COP": 6.6,
            "avg_evap_lwt": 8.0,
            "count": 9,
            "powerR": 35.0
          },
          {
            "COP": 6.7,
            "avg_evap_lwt": 8.0,
            "count": 3,
            "powerR": 35.0
          },
          {
            "COP": 6.6,
            "avg_evap_lwt": 8.0,
            "count": 4,
            "powerR": 34.0
          },
          {
            "COP": 6.5,
            "avg_evap_lwt": 8.2,
            "count": 1,
            "powerR": 36.0
          },
          {
            "COP": 6.5,
            "avg_evap_lwt": 8.2,
            "count": 1,
            "powerR": 38.0
          },
          {
            "COP": 6.6,
            "avg_evap_lwt": 7.7,
            "count": 1,
            "powerR": 55.0
          },
          {
            "COP": 6.5,
            "avg_evap_lwt": 7.7,
            "count": 2,
            "powerR": 53.0
          },
          {
            "COP": 6.5,
            "avg_evap_lwt": 7.8,
            "count": 2,
            "powerR": 55.0
          },
          {
            "COP": 6.5,
            "avg_evap_lwt": 7.8,
            "count": 1,
            "powerR": 52.0
          }
        ],
        "label": "\u673a\u7ec4\u6027\u80fd\u7cfb\u6570\u4e0e\u8d1f\u8377\u7387\u7684\u6563\u70b9\u56fe",
        "value": [
          {
            "max_COP": 7.4,
            "max_evap_lwt": 15.0,
            "max_powerR": 102.0,
            "min_COP": 5.0,
            "min_evap_lwt": 6.1,
            "min_powerR": 21.0
          }
        ]
      },
      {
        "label": "\u62a5\u544a\u671f\u6298\u7b97\u6ee1\u8d1f\u8377\u84b8\u53d1\u5668\u7aef\u6e29\u5dee\u53d8\u5316",
        "value": [
          {
            "label": "2023-06-10",
            "value": null
          },
          {
            "label": "2023-06-11",
            "value": null
          },
          {
            "label": "2023-06-12",
            "value": null
          },
          {
            "label": "2023-06-13",
            "value": null
          },
          {
            "label": "2023-06-14",
            "value": null
          },
          {
            "label": "2023-06-15",
            "value": null
          },
          {
            "label": "2023-06-16",
            "value": null
          },
          {
            "label": "2023-06-17",
            "value": null
          },
          {
            "label": "2023-06-18",
            "value": null
          },
          {
            "label": "2023-06-19",
            "value": null
          },
          {
            "label": "2023-06-20",
            "value": null
          },
          {
            "label": "2023-06-21",
            "value": null
          },
          {
            "label": "2023-06-22",
            "value": null
          },
          {
            "label": "2023-06-23",
            "value": null
          },
          {
            "label": "2023-06-24",
            "value": null
          },
          {
            "label": "2023-06-25",
            "value": null
          },
          {
            "label": "2023-06-26",
            "value": null
          },
          {
            "label": "2023-06-27",
            "value": null
          },
          {
            "label": "2023-06-28",
            "value": null
          },
          {
            "label": "2023-06-29",
            "value": null
          },
          {
            "label": "2023-06-30",
            "value": null
          },
          {
            "label": "2023-07-01",
            "value": null
          },
          {
            "label": "2023-07-02",
            "value": null
          },
          {
            "label": "2023-07-03",
            "value": null
          },
          {
            "label": "2023-07-04",
            "value": null
          },
          {
            "label": "2023-07-05",
            "value": null
          },
          {
            "label": "2023-07-06",
            "value": null
          },
          {
            "label": "2023-07-07",
            "value": null
          },
          {
            "label": "2023-07-08",
            "value": null
          },
          {
            "label": "2023-07-09",
            "value": null
          },
          {
            "label": "2023-07-10",
            "value": null
          },
          {
            "label": "2023-07-11",
            "value": null
          },
          {
            "label": "2023-07-12",
            "value": null
          },
          {
            "label": "2023-07-13",
            "value": null
          },
          {
            "label": "2023-07-14",
            "value": null
          },
          {
            "label": "2023-07-15",
            "value": null
          },
          {
            "label": "2023-07-16",
            "value": null
          },
          {
            "label": "2023-07-17",
            "value": null
          },
          {
            "label": "2023-07-18",
            "value": null
          },
          {
            "label": "2023-07-19",
            "value": null
          },
          {
            "label": "2023-07-20",
            "value": null
          },
          {
            "label": "2023-07-21",
            "value": null
          },
          {
            "label": "2023-07-22",
            "value": null
          },
          {
            "label": "2023-07-23",
            "value": null
          },
          {
            "label": "2023-07-24",
            "value": null
          },
          {
            "label": "2023-07-25",
            "value": null
          },
          {
            "label": "2023-07-26",
            "value": null
          },
          {
            "label": "2023-07-27",
            "value": null
          },
          {
            "label": "2023-07-28",
            "value": null
          },
          {
            "label": "2023-07-29",
            "value": null
          },
          {
            "label": "2023-07-30",
            "value": null
          },
          {
            "label": "2023-07-31",
            "value": null
          },
          {
            "label": "2023-08-01",
            "value": null
          },
          {
            "label": "2023-08-02",
            "value": null
          },
          {
            "label": "2023-08-03",
            "value": null
          },
          {
            "label": "2023-08-04",
            "value": null
          },
          {
            "label": "2023-08-05",
            "value": null
          },
          {
            "label": "2023-08-06",
            "value": null
          },
          {
            "label": "2023-08-07",
            "value": null
          },
          {
            "label": "2023-08-08",
            "value": null
          },
          {
            "label": "2023-08-09",
            "value": null
          },
          {
            "label": "2023-08-10",
            "value": null
          },
          {
            "label": "2023-08-11",
            "value": null
          },
          {
            "label": "2023-08-12",
            "value": null
          },
          {
            "label": "2023-08-13",
            "value": null
          },
          {
            "label": "2023-08-14",
            "value": null
          },
          {
            "label": "2023-08-15",
            "value": null
          },
          {
            "label": "2023-08-16",
            "value": null
          },
          {
            "label": "2023-08-17",
            "value": null
          },
          {
            "label": "2023-08-18",
            "value": null
          },
          {
            "label": "2023-08-19",
            "value": null
          },
          {
            "label": "2023-08-20",
            "value": null
          },
          {
            "label": "2023-08-21",
            "value": null
          },
          {
            "label": "2023-08-22",
            "value": null
          },
          {
            "label": "2023-08-23",
            "value": null
          },
          {
            "label": "2023-08-24",
            "value": null
          },
          {
            "label": "2023-08-25",
            "value": null
          },
          {
            "label": "2023-08-26",
            "value": 1.2
          },
          {
            "label": "2023-08-27",
            "value": null
          },
          {
            "label": "2023-08-28",
            "value": null
          },
          {
            "label": "2023-08-29",
            "value": null
          },
          {
            "label": "2023-08-30",
            "value": null
          },
          {
            "label": "2023-08-31",
            "value": null
          },
          {
            "label": "2023-09-01",
            "value": 1.4
          },
          {
            "label": "2023-09-02",
            "value": null
          },
          {
            "label": "2023-09-03",
            "value": null
          },
          {
            "label": "2023-09-04",
            "value": null
          },
          {
            "label": "2023-09-05",
            "value": null
          },
          {
            "label": "2023-09-06",
            "value": 1.4
          },
          {
            "label": "2023-09-07",
            "value": 1.5
          },
          {
            "label": "2023-09-08",
            "value": 1.6
          },
          {
            "label": "2023-09-09",
            "value": null
          },
          {
            "label": "2023-09-10",
            "value": 1.3
          },
          {
            "label": "2023-09-11",
            "value": 1.3
          },
          {
            "label": "2023-09-12",
            "value": 1.4
          },
          {
            "label": "2023-09-13",
            "value": null
          },
          {
            "label": "2023-09-14",
            "value": 1.5
          },
          {
            "label": "2023-09-15",
            "value": 1.5
          },
          {
            "label": "2023-09-16",
            "value": 1.4
          },
          {
            "label": "2023-09-17",
            "value": 1.4
          },
          {
            "label": "2023-09-18",
            "value": 1.3
          },
          {
            "label": "2023-09-19",
            "value": null
          },
          {
            "label": "2023-09-20",
            "value": 1.6
          },
          {
            "label": "2023-09-21",
            "value": 1.6
          },
          {
            "label": "2023-09-22",
            "value": 1.5
          },
          {
            "label": "2023-09-23",
            "value": 1.5
          },
          {
            "label": "2023-09-24",
            "value": 1.5
          },
          {
            "label": "2023-09-25",
            "value": 1.2
          },
          {
            "label": "2023-09-26",
            "value": null
          },
          {
            "label": "2023-09-27",
            "value": 1.3
          },
          {
            "label": "2023-09-28",
            "value": 1.3
          },
          {
            "label": "2023-09-29",
            "value": 1.3
          },
          {
            "label": "2023-09-30",
            "value": 1.2
          },
          {
            "label": "2023-10-01",
            "value": 1.5
          },
          {
            "label": "2023-10-02",
            "value": 1.6
          },
          {
            "label": "2023-10-03",
            "value": 1.4
          },
          {
            "label": "2023-10-04",
            "value": 1.6
          },
          {
            "label": "2023-10-05",
            "value": 1.7
          },
          {
            "label": "2023-10-06",
            "value": 1.8
          },
          {
            "label": "2023-10-07",
            "value": 2.4
          },
          {
            "label": "2023-10-08",
            "value": 1.5
          },
          {
            "label": "2023-10-09",
            "value": null
          },
          {
            "label": "2023-10-10",
            "value": null
          },
          {
            "label": "2023-10-11",
            "value": null
          },
          {
            "label": "2023-10-12",
            "value": null
          },
          {
            "label": "2023-10-13",
            "value": null
          },
          {
            "label": "2023-10-14",
            "value": null
          },
          {
            "label": "2023-10-15",
            "value": null
          },
          {
            "label": "2023-10-16",
            "value": null
          },
          {
            "label": "2023-10-17",
            "value": null
          },
          {
            "label": "2023-10-18",
            "value": null
          },
          {
            "label": "2023-10-19",
            "value": null
          },
          {
            "label": "2023-10-20",
            "value": null
          },
          {
            "label": "2023-10-21",
            "value": null
          },
          {
            "label": "2023-10-22",
            "value": null
          },
          {
            "label": "2023-10-23",
            "value": null
          },
          {
            "label": "2023-10-24",
            "value": null
          },
          {
            "label": "2023-10-25",
            "value": null
          },
          {
            "label": "2023-10-26",
            "value": null
          },
          {
            "label": "2023-10-27",
            "value": null
          },
          {
            "label": "2023-10-28",
            "value": null
          },
          {
            "label": "2023-10-29",
            "value": null
          },
          {
            "label": "2023-10-30",
            "value": null
          },
          {
            "label": "2023-10-31",
            "value": null
          },
          {
            "label": "2023-11-01",
            "value": null
          },
          {
            "label": "2023-11-02",
            "value": null
          },
          {
            "label": "2023-11-03",
            "value": null
          },
          {
            "label": "2023-11-04",
            "value": 1.5
          },
          {
            "label": "2023-11-05",
            "value": null
          },
          {
            "label": "2023-11-06",
            "value": null
          },
          {
            "label": "2023-11-07",
            "value": null
          },
          {
            "label": "2023-11-08",
            "value": null
          },
          {
            "label": "2023-11-09",
            "value": null
          },
          {
            "label": "2023-11-10",
            "value": null
          },
          {
            "label": "2023-11-11",
            "value": null
          },
          {
            "label": "2023-11-12",
            "value": null
          },
          {
            "label": "2023-11-13",
            "value": null
          },
          {
            "label": "2023-11-14",
            "value": null
          },
          {
            "label": "2023-11-15",
            "value": null
          },
          {
            "label": "2023-11-16",
            "value": null
          },
          {
            "label": "2023-11-17",
            "value": null
          },
          {
            "label": "2023-11-18",
            "value": null
          },
          {
            "label": "2023-11-19",
            "value": null
          },
          {
            "label": "2023-11-20",
            "value": null
          },
          {
            "label": "2023-11-21",
            "value": null
          },
          {
            "label": "2023-11-22",
            "value": null
          },
          {
            "label": "2023-11-23",
            "value": null
          },
          {
            "label": "2023-11-24",
            "value": null
          },
          {
            "label": "2023-11-25",
            "value": null
          },
          {
            "label": "2023-11-26",
            "value": null
          },
          {
            "label": "2023-11-27",
            "value": null
          },
          {
            "label": "2023-11-28",
            "value": null
          },
          {
            "label": "2023-11-29",
            "value": null
          },
          {
            "label": "2023-11-30",
            "value": null
          }
        ]
      },
      {
        "label": "\u62a5\u544a\u671f\u6298\u7b97\u6ee1\u8d1f\u8377\u51b7\u51dd\u5668\u7aef\u6e29\u5dee\u53d8\u5316",
        "value": [
          {
            "label": "2023-06-10",
            "value": null
          },
          {
            "label": "2023-06-11",
            "value": null
          },
          {
            "label": "2023-06-12",
            "value": null
          },
          {
            "label": "2023-06-13",
            "value": null
          },
          {
            "label": "2023-06-14",
            "value": null
          },
          {
            "label": "2023-06-15",
            "value": null
          },
          {
            "label": "2023-06-16",
            "value": null
          },
          {
            "label": "2023-06-17",
            "value": null
          },
          {
            "label": "2023-06-18",
            "value": null
          },
          {
            "label": "2023-06-19",
            "value": null
          },
          {
            "label": "2023-06-20",
            "value": null
          },
          {
            "label": "2023-06-21",
            "value": null
          },
          {
            "label": "2023-06-22",
            "value": null
          },
          {
            "label": "2023-06-23",
            "value": null
          },
          {
            "label": "2023-06-24",
            "value": null
          },
          {
            "label": "2023-06-25",
            "value": null
          },
          {
            "label": "2023-06-26",
            "value": null
          },
          {
            "label": "2023-06-27",
            "value": null
          },
          {
            "label": "2023-06-28",
            "value": null
          },
          {
            "label": "2023-06-29",
            "value": null
          },
          {
            "label": "2023-06-30",
            "value": null
          },
          {
            "label": "2023-07-01",
            "value": null
          },
          {
            "label": "2023-07-02",
            "value": null
          },
          {
            "label": "2023-07-03",
            "value": null
          },
          {
            "label": "2023-07-04",
            "value": null
          },
          {
            "label": "2023-07-05",
            "value": null
          },
          {
            "label": "2023-07-06",
            "value": null
          },
          {
            "label": "2023-07-07",
            "value": null
          },
          {
            "label": "2023-07-08",
            "value": null
          },
          {
            "label": "2023-07-09",
            "value": null
          },
          {
            "label": "2023-07-10",
            "value": null
          },
          {
            "label": "2023-07-11",
            "value": null
          },
          {
            "label": "2023-07-12",
            "value": null
          },
          {
            "label": "2023-07-13",
            "value": null
          },
          {
            "label": "2023-07-14",
            "value": null
          },
          {
            "label": "2023-07-15",
            "value": null
          },
          {
            "label": "2023-07-16",
            "value": null
          },
          {
            "label": "2023-07-17",
            "value": null
          },
          {
            "label": "2023-07-18",
            "value": null
          },
          {
            "label": "2023-07-19",
            "value": null
          },
          {
            "label": "2023-07-20",
            "value": null
          },
          {
            "label": "2023-07-21",
            "value": null
          },
          {
            "label": "2023-07-22",
            "value": null
          },
          {
            "label": "2023-07-23",
            "value": null
          },
          {
            "label": "2023-07-24",
            "value": null
          },
          {
            "label": "2023-07-25",
            "value": null
          },
          {
            "label": "2023-07-26",
            "value": null
          },
          {
            "label": "2023-07-27",
            "value": null
          },
          {
            "label": "2023-07-28",
            "value": null
          },
          {
            "label": "2023-07-29",
            "value": null
          },
          {
            "label": "2023-07-30",
            "value": null
          },
          {
            "label": "2023-07-31",
            "value": null
          },
          {
            "label": "2023-08-01",
            "value": null
          },
          {
            "label": "2023-08-02",
            "value": null
          },
          {
            "label": "2023-08-03",
            "value": null
          },
          {
            "label": "2023-08-04",
            "value": null
          },
          {
            "label": "2023-08-05",
            "value": null
          },
          {
            "label": "2023-08-06",
            "value": null
          },
          {
            "label": "2023-08-07",
            "value": null
          },
          {
            "label": "2023-08-08",
            "value": null
          },
          {
            "label": "2023-08-09",
            "value": null
          },
          {
            "label": "2023-08-10",
            "value": null
          },
          {
            "label": "2023-08-11",
            "value": null
          },
          {
            "label": "2023-08-12",
            "value": null
          },
          {
            "label": "2023-08-13",
            "value": null
          },
          {
            "label": "2023-08-14",
            "value": null
          },
          {
            "label": "2023-08-15",
            "value": null
          },
          {
            "label": "2023-08-16",
            "value": null
          },
          {
            "label": "2023-08-17",
            "value": null
          },
          {
            "label": "2023-08-18",
            "value": null
          },
          {
            "label": "2023-08-19",
            "value": null
          },
          {
            "label": "2023-08-20",
            "value": null
          },
          {
            "label": "2023-08-21",
            "value": null
          },
          {
            "label": "2023-08-22",
            "value": null
          },
          {
            "label": "2023-08-23",
            "value": null
          },
          {
            "label": "2023-08-24",
            "value": null
          },
          {
            "label": "2023-08-25",
            "value": null
          },
          {
            "label": "2023-08-26",
            "value": 1.4
          },
          {
            "label": "2023-08-27",
            "value": null
          },
          {
            "label": "2023-08-28",
            "value": null
          },
          {
            "label": "2023-08-29",
            "value": null
          },
          {
            "label": "2023-08-30",
            "value": null
          },
          {
            "label": "2023-08-31",
            "value": null
          },
          {
            "label": "2023-09-01",
            "value": 1.4
          },
          {
            "label": "2023-09-02",
            "value": null
          },
          {
            "label": "2023-09-03",
            "value": null
          },
          {
            "label": "2023-09-04",
            "value": null
          },
          {
            "label": "2023-09-05",
            "value": null
          },
          {
            "label": "2023-09-06",
            "value": 1.4
          },
          {
            "label": "2023-09-07",
            "value": 1.4
          },
          {
            "label": "2023-09-08",
            "value": 1.4
          },
          {
            "label": "2023-09-09",
            "value": null
          },
          {
            "label": "2023-09-10",
            "value": 1.4
          },
          {
            "label": "2023-09-11",
            "value": 1.5
          },
          {
            "label": "2023-09-12",
            "value": 1.6
          },
          {
            "label": "2023-09-13",
            "value": null
          },
          {
            "label": "2023-09-14",
            "value": 1.4
          },
          {
            "label": "2023-09-15",
            "value": 1.7
          },
          {
            "label": "2023-09-16",
            "value": 1.6
          },
          {
            "label": "2023-09-17",
            "value": 1.5
          },
          {
            "label": "2023-09-18",
            "value": 1.5
          },
          {
            "label": "2023-09-19",
            "value": null
          },
          {
            "label": "2023-09-20",
            "value": 1.7
          },
          {
            "label": "2023-09-21",
            "value": 1.9
          },
          {
            "label": "2023-09-22",
            "value": 1.7
          },
          {
            "label": "2023-09-23",
            "value": 1.5
          },
          {
            "label": "2023-09-24",
            "value": 1.5
          },
          {
            "label": "2023-09-25",
            "value": 1.6
          },
          {
            "label": "2023-09-26",
            "value": null
          },
          {
            "label": "2023-09-27",
            "value": 1.5
          },
          {
            "label": "2023-09-28",
            "value": 1.6
          },
          {
            "label": "2023-09-29",
            "value": 1.8
          },
          {
            "label": "2023-09-30",
            "value": 1.7
          },
          {
            "label": "2023-10-01",
            "value": 2.3
          },
          {
            "label": "2023-10-02",
            "value": 2.3
          },
          {
            "label": "2023-10-03",
            "value": 2.0
          },
          {
            "label": "2023-10-04",
            "value": 2.3
          },
          {
            "label": "2023-10-05",
            "value": 2.9
          },
          {
            "label": "2023-10-06",
            "value": 3.0
          },
          {
            "label": "2023-10-07",
            "value": 3.8
          },
          {
            "label": "2023-10-08",
            "value": 2.3
          },
          {
            "label": "2023-10-09",
            "value": null
          },
          {
            "label": "2023-10-10",
            "value": null
          },
          {
            "label": "2023-10-11",
            "value": null
          },
          {
            "label": "2023-10-12",
            "value": null
          },
          {
            "label": "2023-10-13",
            "value": null
          },
          {
            "label": "2023-10-14",
            "value": null
          },
          {
            "label": "2023-10-15",
            "value": null
          },
          {
            "label": "2023-10-16",
            "value": null
          },
          {
            "label": "2023-10-17",
            "value": null
          },
          {
            "label": "2023-10-18",
            "value": null
          },
          {
            "label": "2023-10-19",
            "value": null
          },
          {
            "label": "2023-10-20",
            "value": null
          },
          {
            "label": "2023-10-21",
            "value": null
          },
          {
            "label": "2023-10-22",
            "value": null
          },
          {
            "label": "2023-10-23",
            "value": null
          },
          {
            "label": "2023-10-24",
            "value": null
          },
          {
            "label": "2023-10-25",
            "value": null
          },
          {
            "label": "2023-10-26",
            "value": null
          },
          {
            "label": "2023-10-27",
            "value": null
          },
          {
            "label": "2023-10-28",
            "value": null
          },
          {
            "label": "2023-10-29",
            "value": null
          },
          {
            "label": "2023-10-30",
            "value": null
          },
          {
            "label": "2023-10-31",
            "value": null
          },
          {
            "label": "2023-11-01",
            "value": null
          },
          {
            "label": "2023-11-02",
            "value": null
          },
          {
            "label": "2023-11-03",
            "value": null
          },
          {
            "label": "2023-11-04",
            "value": 3.5
          },
          {
            "label": "2023-11-05",
            "value": null
          },
          {
            "label": "2023-11-06",
            "value": null
          },
          {
            "label": "2023-11-07",
            "value": null
          },
          {
            "label": "2023-11-08",
            "value": null
          },
          {
            "label": "2023-11-09",
            "value": null
          },
          {
            "label": "2023-11-10",
            "value": null
          },
          {
            "label": "2023-11-11",
            "value": null
          },
          {
            "label": "2023-11-12",
            "value": null
          },
          {
            "label": "2023-11-13",
            "value": null
          },
          {
            "label": "2023-11-14",
            "value": null
          },
          {
            "label": "2023-11-15",
            "value": null
          },
          {
            "label": "2023-11-16",
            "value": null
          },
          {
            "label": "2023-11-17",
            "value": null
          },
          {
            "label": "2023-11-18",
            "value": null
          },
          {
            "label": "2023-11-19",
            "value": null
          },
          {
            "label": "2023-11-20",
            "value": null
          },
          {
            "label": "2023-11-21",
            "value": null
          },
          {
            "label": "2023-11-22",
            "value": null
          },
          {
            "label": "2023-11-23",
            "value": null
          },
          {
            "label": "2023-11-24",
            "value": null
          },
          {
            "label": "2023-11-25",
            "value": null
          },
          {
            "label": "2023-11-26",
            "value": null
          },
          {
            "label": "2023-11-27",
            "value": null
          },
          {
            "label": "2023-11-28",
            "value": null
          },
          {
            "label": "2023-11-29",
            "value": null
          },
          {
            "label": "2023-11-30",
            "value": null
          }
        ]
      }
    ],
    "description": "\u672c\u5468\u671f\u6362\u70ed\u5668\u7aef\u6e29\u5dee\u6b63\u5e38\u3002"
  },
  "performanceState": [
    [
      {
        "label": "\u672c\u5468\u671f\u7efc\u5408\u5065\u5eb7\u5f97\u5206",
        "value": 91
      },
      {
        "label": "\u4e0a\u5468\u671f\u7efc\u5408\u5065\u5eb7\u5f97\u5206",
        "value": null
      },
      {
        "label": "\u538b\u7f29\u673a\u5065\u5eb7\u5f97\u5206",
        "value": 100
      },
      {
        "label": "\u84b8\u53d1\u5668\u5065\u5eb7\u5f97\u5206",
        "value": 93
      },
      {
        "label": "\u51b7\u51dd\u5668\u5065\u5eb7\u5f97\u5206",
        "value": 96
      },
      {
        "label": "\u62a5\u544a\u671f\u671f\u672b\u7efc\u5408\u5065\u5eb7\u5ea6\u6263\u5206",
        "value": [
          {
            "label": "\u5b89\u5168\u6027\u6263\u5206",
            "value": 0.0
          },
          {
            "label": "\u8282\u80fd\u6027\u6263\u5206",
            "value": 1.7
          },
          {
            "label": "\u529f\u80fd\u6027\u6263\u5206",
            "value": 0.0
          }
        ]
      },
      {
        "label": "\u62a5\u544a\u671f\u5065\u5eb7\u5f97\u5206",
        "value": [
          {
            "label": "2023-06-10",
            "value": null
          },
          {
            "label": "2023-06-11",
            "value": null
          },
          {
            "label": "2023-06-12",
            "value": null
          },
          {
            "label": "2023-06-13",
            "value": null
          },
          {
            "label": "2023-06-14",
            "value": null
          },
          {
            "label": "2023-06-15",
            "value": null
          },
          {
            "label": "2023-06-16",
            "value": null
          },
          {
            "label": "2023-06-17",
            "value": null
          },
          {
            "label": "2023-06-18",
            "value": null
          },
          {
            "label": "2023-06-19",
            "value": null
          },
          {
            "label": "2023-06-20",
            "value": null
          },
          {
            "label": "2023-06-21",
            "value": null
          },
          {
            "label": "2023-06-22",
            "value": null
          },
          {
            "label": "2023-06-23",
            "value": null
          },
          {
            "label": "2023-06-24",
            "value": null
          },
          {
            "label": "2023-06-25",
            "value": null
          },
          {
            "label": "2023-06-26",
            "value": null
          },
          {
            "label": "2023-06-27",
            "value": null
          },
          {
            "label": "2023-06-28",
            "value": null
          },
          {
            "label": "2023-06-29",
            "value": null
          },
          {
            "label": "2023-06-30",
            "value": null
          },
          {
            "label": "2023-07-01",
            "value": null
          },
          {
            "label": "2023-07-02",
            "value": null
          },
          {
            "label": "2023-07-03",
            "value": null
          },
          {
            "label": "2023-07-04",
            "value": null
          },
          {
            "label": "2023-07-05",
            "value": null
          },
          {
            "label": "2023-07-06",
            "value": null
          },
          {
            "label": "2023-07-07",
            "value": null
          },
          {
            "label": "2023-07-08",
            "value": null
          },
          {
            "label": "2023-07-09",
            "value": null
          },
          {
            "label": "2023-07-10",
            "value": null
          },
          {
            "label": "2023-07-11",
            "value": null
          },
          {
            "label": "2023-07-12",
            "value": null
          },
          {
            "label": "2023-07-13",
            "value": null
          },
          {
            "label": "2023-07-14",
            "value": null
          },
          {
            "label": "2023-07-15",
            "value": null
          },
          {
            "label": "2023-07-16",
            "value": null
          },
          {
            "label": "2023-07-17",
            "value": null
          },
          {
            "label": "2023-07-18",
            "value": null
          },
          {
            "label": "2023-07-19",
            "value": null
          },
          {
            "label": "2023-07-20",
            "value": null
          },
          {
            "label": "2023-07-21",
            "value": null
          },
          {
            "label": "2023-07-22",
            "value": null
          },
          {
            "label": "2023-07-23",
            "value": null
          },
          {
            "label": "2023-07-24",
            "value": null
          },
          {
            "label": "2023-07-25",
            "value": null
          },
          {
            "label": "2023-07-26",
            "value": null
          },
          {
            "label": "2023-07-27",
            "value": null
          },
          {
            "label": "2023-07-28",
            "value": null
          },
          {
            "label": "2023-07-29",
            "value": null
          },
          {
            "label": "2023-07-30",
            "value": null
          },
          {
            "label": "2023-07-31",
            "value": null
          },
          {
            "label": "2023-08-01",
            "value": null
          },
          {
            "label": "2023-08-02",
            "value": null
          },
          {
            "label": "2023-08-03",
            "value": null
          },
          {
            "label": "2023-08-04",
            "value": null
          },
          {
            "label": "2023-08-05",
            "value": null
          },
          {
            "label": "2023-08-06",
            "value": null
          },
          {
            "label": "2023-08-07",
            "value": null
          },
          {
            "label": "2023-08-08",
            "value": null
          },
          {
            "label": "2023-08-09",
            "value": null
          },
          {
            "label": "2023-08-10",
            "value": null
          },
          {
            "label": "2023-08-11",
            "value": null
          },
          {
            "label": "2023-08-12",
            "value": null
          },
          {
            "label": "2023-08-13",
            "value": null
          },
          {
            "label": "2023-08-14",
            "value": null
          },
          {
            "label": "2023-08-15",
            "value": null
          },
          {
            "label": "2023-08-16",
            "value": null
          },
          {
            "label": "2023-08-17",
            "value": null
          },
          {
            "label": "2023-08-18",
            "value": null
          },
          {
            "label": "2023-08-19",
            "value": null
          },
          {
            "label": "2023-08-20",
            "value": null
          },
          {
            "label": "2023-08-21",
            "value": null
          },
          {
            "label": "2023-08-22",
            "value": null
          },
          {
            "label": "2023-08-23",
            "value": null
          },
          {
            "label": "2023-08-24",
            "value": null
          },
          {
            "label": "2023-08-25",
            "value": null
          },
          {
            "label": "2023-08-26",
            "value": 92.5
          },
          {
            "label": "2023-08-27",
            "value": null
          },
          {
            "label": "2023-08-28",
            "value": null
          },
          {
            "label": "2023-08-29",
            "value": null
          },
          {
            "label": "2023-08-30",
            "value": null
          },
          {
            "label": "2023-08-31",
            "value": null
          },
          {
            "label": "2023-09-01",
            "value": 98.4
          },
          {
            "label": "2023-09-02",
            "value": null
          },
          {
            "label": "2023-09-03",
            "value": null
          },
          {
            "label": "2023-09-04",
            "value": null
          },
          {
            "label": "2023-09-05",
            "value": null
          },
          {
            "label": "2023-09-06",
            "value": 74.7
          },
          {
            "label": "2023-09-07",
            "value": 85.1
          },
          {
            "label": "2023-09-08",
            "value": 85.0
          },
          {
            "label": "2023-09-09",
            "value": null
          },
          {
            "label": "2023-09-10",
            "value": 95.6
          },
          {
            "label": "2023-09-11",
            "value": 93.3
          },
          {
            "label": "2023-09-12",
            "value": 91.8
          },
          {
            "label": "2023-09-13",
            "value": null
          },
          {
            "label": "2023-09-14",
            "value": 78.1
          },
          {
            "label": "2023-09-15",
            "value": 78.1
          },
          {
            "label": "2023-09-16",
            "value": 93.7
          },
          {
            "label": "2023-09-17",
            "value": 99.5
          },
          {
            "label": "2023-09-18",
            "value": 99.6
          },
          {
            "label": "2023-09-19",
            "value": null
          },
          {
            "label": "2023-09-20",
            "value": 99.3
          },
          {
            "label": "2023-09-21",
            "value": 80.3
          },
          {
            "label": "2023-09-22",
            "value": 96.4
          },
          {
            "label": "2023-09-23",
            "value": 99.5
          },
          {
            "label": "2023-09-24",
            "value": 99.5
          },
          {
            "label": "2023-09-25",
            "value": 99.7
          },
          {
            "label": "2023-09-26",
            "value": null
          },
          {
            "label": "2023-09-27",
            "value": 99.4
          },
          {
            "label": "2023-09-28",
            "value": 93.3
          },
          {
            "label": "2023-09-29",
            "value": 99.5
          },
          {
            "label": "2023-09-30",
            "value": 99.7
          },
          {
            "label": "2023-10-01",
            "value": 98.4
          },
          {
            "label": "2023-10-02",
            "value": 99.1
          },
          {
            "label": "2023-10-03",
            "value": 94.1
          },
          {
            "label": "2023-10-04",
            "value": 99.0
          },
          {
            "label": "2023-10-05",
            "value": 98.5
          },
          {
            "label": "2023-10-06",
            "value": 91.4
          },
          {
            "label": "2023-10-07",
            "value": 52.9
          },
          {
            "label": "2023-10-08",
            "value": 76.2
          },
          {
            "label": "2023-10-09",
            "value": null
          },
          {
            "label": "2023-10-10",
            "value": null
          },
          {
            "label": "2023-10-11",
            "value": null
          },
          {
            "label": "2023-10-12",
            "value": null
          },
          {
            "label": "2023-10-13",
            "value": null
          },
          {
            "label": "2023-10-14",
            "value": null
          },
          {
            "label": "2023-10-15",
            "value": null
          },
          {
            "label": "2023-10-16",
            "value": null
          },
          {
            "label": "2023-10-17",
            "value": null
          },
          {
            "label": "2023-10-18",
            "value": null
          },
          {
            "label": "2023-10-19",
            "value": null
          },
          {
            "label": "2023-10-20",
            "value": null
          },
          {
            "label": "2023-10-21",
            "value": null
          },
          {
            "label": "2023-10-22",
            "value": null
          },
          {
            "label": "2023-10-23",
            "value": null
          },
          {
            "label": "2023-10-24",
            "value": null
          },
          {
            "label": "2023-10-25",
            "value": null
          },
          {
            "label": "2023-10-26",
            "value": null
          },
          {
            "label": "2023-10-27",
            "value": null
          },
          {
            "label": "2023-10-28",
            "value": null
          },
          {
            "label": "2023-10-29",
            "value": null
          },
          {
            "label": "2023-10-30",
            "value": null
          },
          {
            "label": "2023-10-31",
            "value": null
          },
          {
            "label": "2023-11-01",
            "value": null
          },
          {
            "label": "2023-11-02",
            "value": null
          },
          {
            "label": "2023-11-03",
            "value": null
          },
          {
            "label": "2023-11-04",
            "value": 98.3
          },
          {
            "label": "2023-11-05",
            "value": null
          },
          {
            "label": "2023-11-06",
            "value": null
          },
          {
            "label": "2023-11-07",
            "value": null
          },
          {
            "label": "2023-11-08",
            "value": null
          },
          {
            "label": "2023-11-09",
            "value": null
          },
          {
            "label": "2023-11-10",
            "value": null
          },
          {
            "label": "2023-11-11",
            "value": null
          },
          {
            "label": "2023-11-12",
            "value": null
          },
          {
            "label": "2023-11-13",
            "value": null
          },
          {
            "label": "2023-11-14",
            "value": null
          },
          {
            "label": "2023-11-15",
            "value": null
          },
          {
            "label": "2023-11-16",
            "value": null
          },
          {
            "label": "2023-11-17",
            "value": null
          },
          {
            "label": "2023-11-18",
            "value": null
          },
          {
            "label": "2023-11-19",
            "value": null
          },
          {
            "label": "2023-11-20",
            "value": null
          },
          {
            "label": "2023-11-21",
            "value": null
          },
          {
            "label": "2023-11-22",
            "value": null
          },
          {
            "label": "2023-11-23",
            "value": null
          },
          {
            "label": "2023-11-24",
            "value": null
          },
          {
            "label": "2023-11-25",
            "value": null
          },
          {
            "label": "2023-11-26",
            "value": null
          },
          {
            "label": "2023-11-27",
            "value": null
          },
          {
            "label": "2023-11-28",
            "value": null
          },
          {
            "label": "2023-11-29",
            "value": null
          },
          {
            "label": "2023-11-30",
            "value": null
          }
        ]
      }
    ],
    [
      {
        "label": "\u538b\u7f29\u673a\u72b6\u6001",
        "value": "\u538b\u7f29\u673a\u8fd0\u884c\u6548\u7387\u4f18\u826f"
      },
      {
        "label": "\u84b8\u53d1\u5668\u72b6\u6001",
        "value": "\u84b8\u53d1\u5668\u6362\u70ed\u6027\u80fd\u4f18\u826f"
      },
      {
        "label": "\u51b7\u51dd\u5668\u72b6\u6001",
        "value": "\u51b7\u51dd\u5668\u6362\u70ed\u6027\u80fd\u4f18\u826f"
      }
    ]
  ],
  "reportTitle": [
    {
      "label": "\u5e8f\u5217\u53f7",
      "value": "000W005112730682A352002000010000"
    },
    {
      "label": "\u9879\u76ee\u540d\u79f0",
      "value": "XXXXXXXX"
    },
    {
      "label": "\u9879\u76ee\u5730\u5740",
      "value": "XXXXXXXX"
    },
    {
      "label": "\u62a5\u544a\u671f",
      "value": "2023\u5e746\u670810\u65e5~2023\u5e7411\u670830\u65e5"
    }
  ],
  "runningStatusStat": [
    {
      "label": "\u8fd0\u884c\u72b6\u6001\u5206\u5e03\u7edf\u8ba1",
      "value": [
        {
          "label": "\u8fd0\u884c",
          "value": 0.36
        },
        {
          "label": "\u6682\u505c",
          "value": 0.05
        },
        {
          "label": "\u5f85\u673a",
          "value": 0.53
        },
        {
          "label": "\u6545\u969c",
          "value": 0.05
        }
      ]
    },
    {
      "label": "\u673a\u7ec4\u8d1f\u8377\u8fd0\u884c\u65f6\u95f4\u5360\u6bd4",
      "value": [
        {
          "label": "0~20%",
          "value": 0.01
        },
        {
          "label": "20%~40%",
          "value": 0.12
        },
        {
          "label": "40%~60%",
          "value": 0.37
        },
        {
          "label": "60%~80%",
          "value": 0.32
        },
        {
          "label": "80%~100%",
          "value": 0.18
        }
      ]
    }
  ],
  "sensorFaultRes": {
    "description": "\u7cfb\u7edf\u4e3b\u8981\u4f20\u611f\u5668\u5728\u62a5\u544a\u671f\u5185\u7684\u6545\u969c\u68c0\u6d4b\u7ed3\u679c\u5747\u4e3a\u6b63\u5e38\uff0c\u8be6\u89c1(\u88682)\u6c47\u603b\u7ed3\u679c",
    "detail": [
      {
        "label": "\u51b7\u51dd\u538b\u529b\u4f20\u611f\u5668",
        "value": "\u6b63\u5e38"
      },
      {
        "label": "\u84b8\u53d1\u538b\u529b\u4f20\u611f\u5668",
        "value": "\u6b63\u5e38"
      },
      {
        "label": "\u51b7\u51dd\u5668\u51fa\u6c34\u6e29\u5ea6\u4f20\u611f\u5668",
        "value": "\u6b63\u5e38"
      },
      {
        "label": "\u51b7\u51dd\u5668\u8fdb\u6c34\u6e29\u5ea6\u4f20\u611f\u5668",
        "value": "\u6b63\u5e38"
      },
      {
        "label": "\u84b8\u53d1\u5668\u8fdb\u6c34\u6e29\u5ea6\u4f20\u611f\u5668",
        "value": "\u6b63\u5e38"
      },
      {
        "label": "\u84b8\u53d1\u5668\u51fa\u6c34\u6e29\u5ea6\u4f20\u611f\u5668",
        "value": "\u6b63\u5e38"
      }
    ]
  },
  "sysSuggestion": {
    "description": "\u672c\u5468\u671f\u51b7\u51bb\u6c34/\u51b7\u5374\u6c34\u8fdb\u51fa\u6c34\u6e29\u5dee\u6b63\u5e38\u3002",
    "value": [
      {
        "label": "\u51b7\u51bb\u8fdb\u51fa\u6c34\u6e29\u5dee\u5206\u5e03",
        "value": [
          {
            "label": "0~2\u2103",
            "value": 0.04
          },
          {
            "label": "2~4\u2103",
            "value": 0.64
          },
          {
            "label": "4~6\u2103",
            "value": 0.27
          },
          {
            "label": "6~8\u2103",
            "value": 0.05
          },
          {
            "label": ">8\u2103",
            "value": 0.0
          }
        ]
      },
      {
        "label": "\u51b7\u5374\u8fdb\u51fa\u6c34\u6e29\u5dee\u5206\u5e03",
        "value": [
          {
            "label": "0~2\u2103",
            "value": 0.0
          },
          {
            "label": "2~4\u2103",
            "value": 0.2
          },
          {
            "label": "4~6\u2103",
            "value": 0.62
          },
          {
            "label": "6~8\u2103",
            "value": 0.18
          },
          {
            "label": ">8\u2103",
            "value": 0.0
          }
        ]
      }
    ]
  },
  "unbalanceRate": {
    "description": "\u4f9b\u9700\u4e0d\u5e73\u8861\u8d85\u8fc7\u00b120%\u7684\u65f6\u95f4\u536025%\u5de6\u53f3\uff0c\u7cfb\u7edf\u4f9b\u51b7\u54c1\u8d28\u8f83\u597d\u3002",
    "value": [
      {
        "label": "-100%~-60%\n\u6781\u5ea6\u4f9b\u5c0f\u4e8e\u6c42",
        "value": 0.0
      },
      {
        "label": "-60%~-20%\n\u4f9b\u5c0f\u4e8e\u6c42",
        "value": 0.01
      },
      {
        "label": "-20%~20%\n\u4f9b\u9700\u5e73\u8861",
        "value": 0.75
      },
      {
        "label": "20%~60%\n\u4f9b\u5927\u4e8e\u6c42",
        "value": 0.13
      },
      {
        "label": "60%~100%\n\u6781\u5ea6\u4f9b\u5927\u4e8e\u6c42",
        "value": 0.1
      }
    ]
  }
}

// // 横向柱形图、折线图 —— 模拟数据接口
// app.get('/report', async function (req, res) {
//   res.json(Mock.mock({
//     "status": 200,
//     "data": [{
//       "xKey|+1": 1, //维度
//       "value1|0-500": 20, //分组
//       "value2|0-500": 20, //分组
//       "value3|0-500": 20, //分组
//       "value4|0-500": 20, //分组
//     }]
//   }));
// });



// 环形图、饼图 —— 模拟数据接口
app.get('/horizontalbarchart', async function (req, res) {
  res.json(Mock.mock({
    "status": 200,
    "data": [
      {
        "sourID1|0-100": 0,
        "sourID2|0-100": 0,
        "sourID3|0-100": 0,
        "sourID4|0-100": 0
      }
    ]
  }));
});


// 分组柱状图、渐变叠加柱状 —— 模拟数据接口
app.get('/groupBarChart', async function (req, res) {
  res.json(Mock.mock({
    "status": 200,
    "data|3-30": [
      {
        "sourID3|0-5500": 0,
        "sourID2|0-5500": 0,
        "sourID1|0-5500": 0,
        "xKey|+1": "@region"
      }
    ]
  }));
});


// 图片列表 —— 模拟数据接口
var Random = Mock.Random;
app.get('/mockImage', async function (req, res) {
  res.json(Mock.mock({
    "status": 200,
    "data|3-30": [
      Random.image('200x200')
    ]
  }));
});

// table组件 —— 模拟数据接口
app.get('/mockTableList', async function (req, res) {
  res.json(Mock.mock({
    "status": 200,
    "data|3-30": [
      {
        "sourID4": '@url',
        "sourID3": '@ip',
        "sourID2": '@region',
        "sourID1": '@cname',
      }
    ]
  }));
});



app.get('/reportTimeLimit', async function (req, res) {
  res.json(Mock.mock({
    "status": 200,
    "data": { sn: "0001003112731516M160502000010000", startdate: "2023-05-01", enddate: "2023-10-10" }
  }));
});


// 分组柱状图、渐变叠加柱状 —— 模拟数据接口
app.get('/getDeviceStatys', async function (req, res) {
  res.json(Mock.mock({
    "status": 200,
    "data|3-30": [
      {
        "id|0-5500": 0,
        "deviceID|0-5500": 0,
        "IP": '@ip',
        "region": '@region',
        "name": '@cname',
        'error': '@boolean()',
        "description": '@paragraph(2, 5)',
      }
    ]
  }));
});



app.listen(3100);