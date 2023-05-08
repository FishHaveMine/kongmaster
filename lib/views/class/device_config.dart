class DeviceConfig {
  String? _model;
  int? _room;
  Bacnet? _bacnet;
  bool? _reboot;
  Ip? _ip;
  Wifi? _wifi;
  List<Serial485>? _serial485;
  List<IO>? _iO;
  List<Serial485Baud>? _serial485Baud;
  List<Serial485DataBit>? _serial485DataBit;
  List<Serial485StopBit>? _serial485StopBit;
  List<Serial485Parity>? _serial485Parity;
  List<Serial485Model>? _serial485Model;
  List<ZigbeeList>? _zigbeeList;

  DeviceConfig(
      {String? model,
      int? room,
      Bacnet? bacnet,
      bool? reboot,
      Ip? ip,
      Wifi? wifi,
      List<Serial485>? serial485,
      List<IO>? iO,
      List<Serial485Baud>? serial485Baud,
      List<Serial485DataBit>? serial485DataBit,
      List<Serial485StopBit>? serial485StopBit,
      List<Serial485Parity>? serial485Parity,
      List<Serial485Model>? serial485Model,
      List<ZigbeeList>? zigbeeList}) {
    if (model != null) {
      this._model = model;
    }
    if (room != null) {
      this._room = room;
    }
    if (bacnet != null) {
      this._bacnet = bacnet;
    }
    if (reboot != null) {
      this._reboot = reboot;
    }
    if (ip != null) {
      this._ip = ip;
    }
    if (wifi != null) {
      this._wifi = wifi;
    }
    if (serial485 != null) {
      this._serial485 = serial485;
    }
    if (iO != null) {
      this._iO = iO;
    }
    if (serial485Baud != null) {
      this._serial485Baud = serial485Baud;
    }
    if (serial485DataBit != null) {
      this._serial485DataBit = serial485DataBit;
    }
    if (serial485StopBit != null) {
      this._serial485StopBit = serial485StopBit;
    }
    if (serial485Parity != null) {
      this._serial485Parity = serial485Parity;
    }
    if (serial485Model != null) {
      this._serial485Model = serial485Model;
    }
    if (zigbeeList != null) {
      this._zigbeeList = zigbeeList;
    }
  }

  String? get model => _model;
  set model(String? model) => _model = model;
  int? get room => _room;
  set room(int? room) => _room = room;
  Bacnet? get bacnet => _bacnet;
  set bacnet(Bacnet? bacnet) => _bacnet = bacnet;
  bool? get reboot => _reboot;
  set reboot(bool? reboot) => _reboot = reboot;
  Ip? get ip => _ip;
  set ip(Ip? ip) => _ip = ip;
  Wifi? get wifi => _wifi;
  set wifi(Wifi? wifi) => _wifi = wifi;
  List<Serial485>? get serial485 => _serial485;
  set serial485(List<Serial485>? serial485) => _serial485 = serial485;
  List<IO>? get iO => _iO;
  set iO(List<IO>? iO) => _iO = iO;
  List<Serial485Baud>? get serial485Baud => _serial485Baud;
  set serial485Baud(List<Serial485Baud>? serial485Baud) =>
      _serial485Baud = serial485Baud;
  List<Serial485DataBit>? get serial485DataBit => _serial485DataBit;
  set serial485DataBit(List<Serial485DataBit>? serial485DataBit) =>
      _serial485DataBit = serial485DataBit;
  List<Serial485StopBit>? get serial485StopBit => _serial485StopBit;
  set serial485StopBit(List<Serial485StopBit>? serial485StopBit) =>
      _serial485StopBit = serial485StopBit;
  List<Serial485Parity>? get serial485Parity => _serial485Parity;
  set serial485Parity(List<Serial485Parity>? serial485Parity) =>
      _serial485Parity = serial485Parity;
  List<Serial485Model>? get serial485Model => _serial485Model;
  set serial485Model(List<Serial485Model>? serial485Model) =>
      _serial485Model = serial485Model;
  List<ZigbeeList>? get zigbeeList => _zigbeeList;
  set zigbeeList(List<ZigbeeList>? zigbeeList) => _zigbeeList = zigbeeList;

  DeviceConfig.fromJson(Map<String, dynamic> json) {
    _model = json['model'];
    _room = json['room'];
    _bacnet =
        json['bacnet'] != null ? new Bacnet.fromJson(json['bacnet']) : null;
    _reboot = json['reboot'];
    _ip = json['ip'] != null ? new Ip.fromJson(json['ip']) : null;
    _wifi = json['wifi'] != null ? new Wifi.fromJson(json['wifi']) : null;
    if (json['Serial485'] != null) {
      _serial485 = <Serial485>[];
      json['Serial485'].forEach((v) {
        _serial485!.add(new Serial485.fromJson(v));
      });
    }
    if (json['IO'] != null) {
      _iO = <IO>[];
      json['IO'].forEach((v) {
        _iO!.add(new IO.fromJson(v));
      });
    }
    if (json['Serial485-Baud'] != null) {
      _serial485Baud = <Serial485Baud>[];
      json['Serial485-Baud'].forEach((v) {
        _serial485Baud!.add(new Serial485Baud.fromJson(v));
      });
    }
    if (json['Serial485-DataBit'] != null) {
      _serial485DataBit = <Serial485DataBit>[];
      json['Serial485-DataBit'].forEach((v) {
        _serial485DataBit!.add(new Serial485DataBit.fromJson(v));
      });
    }
    if (json['Serial485-StopBit'] != null) {
      _serial485StopBit = <Serial485StopBit>[];
      json['Serial485-StopBit'].forEach((v) {
        _serial485StopBit!.add(new Serial485StopBit.fromJson(v));
      });
    }
    if (json['Serial485-Parity'] != null) {
      _serial485Parity = <Serial485Parity>[];
      json['Serial485-Parity'].forEach((v) {
        _serial485Parity!.add(new Serial485Parity.fromJson(v));
      });
    }
    if (json['Serial485-Model'] != null) {
      _serial485Model = <Serial485Model>[];
      json['Serial485-Model'].forEach((v) {
        _serial485Model!.add(new Serial485Model.fromJson(v));
      });
    }
    if (json['Zigbee-List'] != null) {
      _zigbeeList = <ZigbeeList>[];
      json['Zigbee-List'].forEach((v) {
        _zigbeeList!.add(new ZigbeeList.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['model'] = this._model;
    data['room'] = this._room;
    if (this._bacnet != null) {
      data['bacnet'] = this._bacnet!.toJson();
    }
    data['reboot'] = this._reboot;
    if (this._ip != null) {
      data['ip'] = this._ip!.toJson();
    }
    if (this._wifi != null) {
      data['wifi'] = this._wifi!.toJson();
    }
    if (this._serial485 != null) {
      data['Serial485'] = this._serial485!.map((v) => v.toJson()).toList();
    }
    if (this._iO != null) {
      data['IO'] = this._iO!.map((v) => v.toJson()).toList();
    }
    if (this._serial485Baud != null) {
      data['Serial485-Baud'] =
          this._serial485Baud!.map((v) => v.toJson()).toList();
    }
    if (this._serial485DataBit != null) {
      data['Serial485-DataBit'] =
          this._serial485DataBit!.map((v) => v.toJson()).toList();
    }
    if (this._serial485StopBit != null) {
      data['Serial485-StopBit'] =
          this._serial485StopBit!.map((v) => v.toJson()).toList();
    }
    if (this._serial485Parity != null) {
      data['Serial485-Parity'] =
          this._serial485Parity!.map((v) => v.toJson()).toList();
    }
    if (this._serial485Model != null) {
      data['Serial485-Model'] =
          this._serial485Model!.map((v) => v.toJson()).toList();
    }
    if (this._zigbeeList != null) {
      data['Zigbee-List'] = this._zigbeeList!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Bacnet {
  int? _instance;
  String? _name;

  Bacnet({int? instance, String? name}) {
    if (instance != null) {
      this._instance = instance;
    }
    if (name != null) {
      this._name = name;
    }
  }

  int? get instance => _instance;
  set instance(int? instance) => _instance = instance;
  String? get name => _name;
  set name(String? name) => _name = name;

  Bacnet.fromJson(Map<String, dynamic> json) {
    _instance = json['instance'];
    _name = json['name'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['instance'] = this._instance;
    data['name'] = this._name;
    return data;
  }
}

class Ip {
  String? _address;
  String? _mask;
  String? _gateway;

  Ip({String? address, String? mask, String? gateway}) {
    if (address != null) {
      this._address = address;
    }
    if (mask != null) {
      this._mask = mask;
    }
    if (gateway != null) {
      this._gateway = gateway;
    }
  }

  String? get address => _address;
  set address(String? address) => _address = address;
  String? get mask => _mask;
  set mask(String? mask) => _mask = mask;
  String? get gateway => _gateway;
  set gateway(String? gateway) => _gateway = gateway;

  Ip.fromJson(Map<String, dynamic> json) {
    _address = json['address'];
    _mask = json['mask'];
    _gateway = json['gateway'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['address'] = this._address;
    data['mask'] = this._mask;
    data['gateway'] = this._gateway;
    return data;
  }
}

class Wifi {
  String? _ssid;

  Wifi({String? ssid}) {
    if (ssid != null) {
      this._ssid = ssid;
    }
  }

  String? get ssid => _ssid;
  set ssid(String? ssid) => _ssid = ssid;

  Wifi.fromJson(Map<String, dynamic> json) {
    _ssid = json['ssid'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['ssid'] = this._ssid;
    return data;
  }
}

class Serial485 {
  String? _name;
  String? _port;
  int? _baud;
  int? _dataBit;
  int? _stopBit;
  String? _parity;
  String? _model;
  List<int>? _enable;

  Serial485(
      {String? name,
      String? port,
      int? baud,
      int? dataBit,
      int? stopBit,
      String? parity,
      String? model,
      List<int>? enable}) {
    if (name != null) {
      this._name = name;
    }
    if (port != null) {
      this._port = port;
    }
    if (baud != null) {
      this._baud = baud;
    }
    if (dataBit != null) {
      this._dataBit = dataBit;
    }
    if (stopBit != null) {
      this._stopBit = stopBit;
    }
    if (parity != null) {
      this._parity = parity;
    }
    if (model != null) {
      this._model = model;
    }
    if (enable != null) {
      this._enable = enable;
    }
  }

  String? get name => _name;
  set name(String? name) => _name = name;
  String? get port => _port;
  set port(String? port) => _port = port;
  int? get baud => _baud;
  set baud(int? baud) => _baud = baud;
  int? get dataBit => _dataBit;
  set dataBit(int? dataBit) => _dataBit = dataBit;
  int? get stopBit => _stopBit;
  set stopBit(int? stopBit) => _stopBit = stopBit;
  String? get parity => _parity;
  set parity(String? parity) => _parity = parity;
  String? get model => _model;
  set model(String? model) => _model = model;
  List<int>? get enable => _enable;
  set enable(List<int>? enable) => _enable = enable;

  Serial485.fromJson(Map<String, dynamic> json) {
    _name = json['Name'];
    _port = json['Port'];
    _baud = json['Baud'];
    _dataBit = json['DataBit'];
    _stopBit = json['StopBit'];
    _parity = json['Parity'];
    _model = json['Model'];
    _enable = json['Enable'].cast<int>();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['Name'] = this._name;
    data['Port'] = this._port;
    data['Baud'] = this._baud;
    data['DataBit'] = this._dataBit;
    data['StopBit'] = this._stopBit;
    data['Parity'] = this._parity;
    data['Model'] = this._model;
    data['Enable'] = this._enable;
    return data;
  }
}

class IO {
  int? _device;
  bool? _enable;

  IO({int? device, bool? enable}) {
    if (device != null) {
      this._device = device;
    }
    if (enable != null) {
      this._enable = enable;
    }
  }

  int? get device => _device;
  set device(int? device) => _device = device;
  bool? get enable => _enable;
  set enable(bool? enable) => _enable = enable;

  IO.fromJson(Map<String, dynamic> json) {
    _device = json['device'];
    _enable = json['enable'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['device'] = this._device;
    data['enable'] = this._enable;
    return data;
  }
}

class Serial485Baud {
  int? _label;
  int? _value;

  Serial485Baud({int? label, int? value}) {
    if (label != null) {
      this._label = label;
    }
    if (value != null) {
      this._value = value;
    }
  }

  int? get label => _label;
  set label(int? label) => _label = label;
  int? get value => _value;
  set value(int? value) => _value = value;

  Serial485Baud.fromJson(Map<String, dynamic> json) {
    _label = json['label'];
    _value = json['value'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['label'] = this._label;
    data['value'] = this._value;
    return data;
  }
}



class Serial485DataBit {
  int? _label;
  int? _value;

  Serial485DataBit({int? label, int? value}) {
    if (label != null) {
      this._label = label;
    }
    if (value != null) {
      this._value = value;
    }
  }

  int? get label => _label;
  set label(int? label) => _label = label;
  int? get value => _value;
  set value(int? value) => _value = value;

  Serial485DataBit.fromJson(Map<String, dynamic> json) {
    _label = json['label'];
    _value = json['value'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['label'] = this._label;
    data['value'] = this._value;
    return data;
  }
}


class Serial485StopBit {
  double? _label;
  double? _value;

  Serial485StopBit({double? label, double? value}) {
    if (label != null) {
      this._label = label;
    }
    if (value != null) {
      this._value = value;
    }
  }

  double? get label => _label;
  set label(double? label) => _label = label;
  double? get value => _value;
  set value(double? value) => _value = value;

  Serial485StopBit.fromJson(Map<String, dynamic> json) {
    _label = json['label'];
    _value = json['value'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['label'] = this._label;
    data['value'] = this._value;
    return data;
  }
}

class Serial485Parity {
  String? _label;
  String? _value;

  Serial485Parity({String? label, String? value}) {
    if (label != null) {
      this._label = label;
    }
    if (value != null) {
      this._value = value;
    }
  }

  String? get label => _label;
  set label(String? label) => _label = label;
  String? get value => _value;
  set value(String? value) => _value = value;

  Serial485Parity.fromJson(Map<String, dynamic> json) {
    _label = json['label'];
    _value = json['value'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['label'] = this._label;
    data['value'] = this._value;
    return data;
  }
}

class Serial485Model {
  String? _label;
  String? _value;
  String? _type;
  bool? _dimmer;

  Serial485Model({String? label, String? value, String? type, bool? dimmer}) {
    if (label != null) {
      this._label = label;
    }
    if (value != null) {
      this._value = value;
    }
    if (type != null) {
      this._type = type;
    }
    if (dimmer != null) {
      this._dimmer = dimmer;
    }
  }

  String? get label => _label;
  set label(String? label) => _label = label;
  String? get value => _value;
  set value(String? value) => _value = value;
  String? get type => _type;
  set type(String? type) => _type = type;
  bool? get dimmer => _dimmer;
  set dimmer(bool? dimmer) => _dimmer = dimmer;

  Serial485Model.fromJson(Map<String, dynamic> json) {
    _label = json['label'];
    _value = json['value'];
    _type = json['type'];
    _dimmer = json['dimmer'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['label'] = this._label;
    data['value'] = this._value;
    data['type'] = this._type;
    data['dimmer'] = this._dimmer;
    return data;
  }
}

class ZigbeeList {
  String? _mac;
  String? _name;
  String? _type;
  bool? _dimmer;
  int? _endpoints;

  ZigbeeList(
      {String? mac, String? name, String? type, bool? dimmer, int? endpoints}) {
    if (mac != null) {
      this._mac = mac;
    }
    if (name != null) {
      this._name = name;
    }
    if (type != null) {
      this._type = type;
    }
    if (dimmer != null) {
      this._dimmer = dimmer;
    }
    if (endpoints != null) {
      this._endpoints = endpoints;
    }
  }

  String? get mac => _mac;
  set mac(String? mac) => _mac = mac;
  String? get name => _name;
  set name(String? name) => _name = name;
  String? get type => _type;
  set type(String? type) => _type = type;
  bool? get dimmer => _dimmer;
  set dimmer(bool? dimmer) => _dimmer = dimmer;
  int? get endpoints => _endpoints;
  set endpoints(int? endpoints) => _endpoints = endpoints;

  ZigbeeList.fromJson(Map<String, dynamic> json) {
    _mac = json['Mac'];
    _name = json['Name'];
    _type = json['type'];
    _dimmer = json['dimmer'];
    _endpoints = json['endpoints'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['Mac'] = this._mac;
    data['Name'] = this._name;
    data['type'] = this._type;
    data['dimmer'] = this._dimmer;
    data['endpoints'] = this._endpoints;
    return data;
  }
}
