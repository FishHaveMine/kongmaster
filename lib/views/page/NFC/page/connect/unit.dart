import 'dart:math';

import 'package:flutter/services.dart';

import 'connectModel.dart';

const toReadTheSensorType = [
  'MKS-TH-NK2W1',
  'MKS-TH-FK2W1-180-B',
  'MK0011-P1-FM',
  'MK4511-P1',
  'MKS-T-FP1W1-100-B',
  'MKS-T-FP1W1-XXX-B',
  "MKS-TH-FK2W1-XXX-B"
];

/// 转换工具
class HexUtils {
  static int hexToInt(String hex) {
    int val;
    if (hex.toUpperCase().contains("0X")) {
      String desString = hex.substring(2);
      val = int.tryParse("0x$desString")!;
    } else {
      val = int.tryParse("0x$hex")!;
    }
    return val;
  }

  static String uint8ToHex(Uint8List byteArr) {
    if (byteArr == null || byteArr.length == 0) {
      return "";
    }
    Uint8List result = Uint8List(byteArr.length << 1);
    var hexTable = [
      '0',
      '1',
      '2',
      '3',
      '4',
      '5',
      '6',
      '7',
      '8',
      '9',
      'A',
      'B',
      'C',
      'D',
      'E',
      'F'
    ]; //16进制字符表
    for (var i = 0; i < byteArr.length; i++) {
      var bit = byteArr[i]; //取传入的byteArr的每一位
      var index = bit >> 4 & 15; //右移4位,取剩下四位
      var i2 = i << 1; //byteArr的每一位对应结果的两位,所以对于结果的操作位数要乘2
      result[i2] = hexTable[index].codeUnitAt(0); //左边的值取字符表,转为Unicode放进resut数组
      index = bit & 15; //取右边四位
      result[i2 + 1] =
          hexTable[index].codeUnitAt(0); //右边的值取字符表,转为Unicode放进resut数组
    }
    return String.fromCharCodes(result); //Unicode转回为对应字符,生成字符串返回
  }
}

int generateRandomByte() {
  Random random = Random.secure();
  int byte = random.nextInt(256);
  return byte;
}

/// NFC  token 校验方法：
List<int> ciphertext_to_binary = List.generate(48, (i) => 0, growable: false);

Uint8List decode_printcipher(
    Uint8List ciphertext, Uint8List longKey, Uint8List shortKey) // 解密函数
{
  Uint8List plaintext = Uint8List(6);
  Uint8List token = Uint8List(6);
  List<Uint8List> a = [];
  for (var i = 0; i < 6; i++) {
    a.add(Uint8List(8));
  }
  int i, j;
  int t;
  int k; // k是用在sbox中的
  int num; // 主循环
  Uint8List longKeyToBinary = Uint8List(48);
  Uint8List temp = Uint8List(48);
  Uint8List shortKeyToBinary = Uint8List(32);
  Uint8List revCounter = Uint8List.fromList([1, 0, 0, 1, 0, 0]);
  Uint8List tempRevCounter = Uint8List(6);

  //----------------------------------ciphertext-------------------------------------------------//
  for (i = 0; i < 6; ++i) //
  {
    //
    for (j = 0; j < 8; ++j) //
    {
      //  该作用是把密文以二进制保存在数组中ciphertext
      a[i][8 - 1 - j] = ciphertext[i] % 2; //  a[7]应该是二进制最低位，a[0]最高位
      ciphertext[i] = (ciphertext[i] / 2).toInt(); //
    } //
  } //

  for (i = 0; i < 6; ++i) {
    for (j = 0; j < 8; ++j) {
      ciphertext_to_binary[i * 8 + j] = a[i][j];
    }
  }

  //-------------------------------------long_key----------------------------------------------//
  for (i = 0; i < 6; ++i) //
  {
    //
    for (j = 0; j < 8; ++j) //
    {
      //  该作用是把密文以二进制保存在数组中long_key
      a[i][8 - 1 - j] = longKey[i] % 2; //
      longKey[i] = (longKey[i] / 2).toInt(); //
    } //
  } //

  for (i = 0; i < 6; ++i) {
    for (j = 0; j < 8; ++j) {
      longKeyToBinary[i * 8 + j] = a[i][j];
    }
  }

  //-------------------------------- short_key-------------------------------------------------//
  for (i = 0; i < 4; ++i) //
  {
    //
    for (j = 0; j < 8; ++j) //
    {
      //  该作用是把密文以二进制保存在数组中short_key
      a[i][8 - 1 - j] = shortKey[i] % 2; //
      shortKey[i] = (shortKey[i] / 2).toInt(); //
    } //
  } //

  for (i = 0; i < 4; ++i) {
    for (j = 0; j < 8; ++j) {
      shortKeyToBinary[i * 8 + j] = a[i][j];
    }
  }

  for (num = 0; num < 48; num++) {
    for (k = 0; k < 16; k++) {
      if ((shortKeyToBinary[k * 2] == 0) &&
          (shortKeyToBinary[k * 2 + 1] == 0)) {
        if ((ciphertext_to_binary[k * 3] == 0) &&
            (ciphertext_to_binary[k * 3 + 1] == 0) &&
            (ciphertext_to_binary[k * 3 + 2] == 0)) {
          temp[k * 3] = 0;
          temp[k * 3 + 1] = 0;
          temp[k * 3 + 2] = 0;
        }
        if ((ciphertext_to_binary[k * 3] == 0) &&
            (ciphertext_to_binary[k * 3 + 1] == 0) &&
            (ciphertext_to_binary[k * 3 + 2] == 1)) {
          temp[k * 3] = 0;
          temp[k * 3 + 1] = 0;
          temp[k * 3 + 2] = 1;
        }
        if ((ciphertext_to_binary[k * 3] == 0) &&
            (ciphertext_to_binary[k * 3 + 1] == 1) &&
            (ciphertext_to_binary[k * 3 + 2] == 0)) {
          temp[k * 3] = 1;
          temp[k * 3 + 1] = 1;
          temp[k * 3 + 2] = 1;
        }
        if ((ciphertext_to_binary[k * 3] == 0) &&
            (ciphertext_to_binary[k * 3 + 1] == 1) &&
            (ciphertext_to_binary[k * 3 + 2] == 1)) {
          temp[k * 3] = 0;
          temp[k * 3 + 1] = 1;
          temp[k * 3 + 2] = 0;
        }
        if ((ciphertext_to_binary[k * 3] == 1) &&
            (ciphertext_to_binary[k * 3 + 1] == 0) &&
            (ciphertext_to_binary[k * 3 + 2] == 0)) {
          temp[k * 3] = 1;
          temp[k * 3 + 1] = 0;
          temp[k * 3 + 2] = 1;
        }
        if ((ciphertext_to_binary[k * 3] == 1) &&
            (ciphertext_to_binary[k * 3 + 1] == 0) &&
            (ciphertext_to_binary[k * 3 + 2] == 1)) {
          temp[k * 3] = 1;
          temp[k * 3 + 1] = 1;
          temp[k * 3 + 2] = 0;
        }
        if ((ciphertext_to_binary[k * 3] == 1) &&
            (ciphertext_to_binary[k * 3 + 1] == 1) &&
            (ciphertext_to_binary[k * 3 + 2] == 0)) {
          temp[k * 3] = 0;
          temp[k * 3 + 1] = 1;
          temp[k * 3 + 2] = 1;
        }
        if ((ciphertext_to_binary[k * 3] == 1) &&
            (ciphertext_to_binary[k * 3 + 1] == 1) &&
            (ciphertext_to_binary[k * 3 + 2] == 1)) {
          temp[k * 3] = 1;
          temp[k * 3 + 1] = 0;
          temp[k * 3 + 2] = 0;
        }
      }
      //////////////////////////////01
      if ((shortKeyToBinary[k * 2] == 0) &&
          (shortKeyToBinary[k * 2 + 1] == 1)) {
        if ((ciphertext_to_binary[k * 3] == 0) &&
            (ciphertext_to_binary[k * 3 + 1] == 0) &&
            (ciphertext_to_binary[k * 3 + 2] == 0)) {
          temp[k * 3] = 0;
          temp[k * 3 + 1] = 0;
          temp[k * 3 + 2] = 0;
        }
        if ((ciphertext_to_binary[k * 3] == 0) &&
            (ciphertext_to_binary[k * 3 + 1] == 0) &&
            (ciphertext_to_binary[k * 3 + 2] == 1)) {
          temp[k * 3] = 0;
          temp[k * 3 + 1] = 0;
          temp[k * 3 + 2] = 1;
        }
        if ((ciphertext_to_binary[k * 3] == 0) &&
            (ciphertext_to_binary[k * 3 + 1] == 1) &&
            (ciphertext_to_binary[k * 3 + 2] == 0)) {
          temp[k * 3] = 1;
          temp[k * 3 + 1] = 1;
          temp[k * 3 + 2] = 1;
        }
        if ((ciphertext_to_binary[k * 3] == 0) &&
            (ciphertext_to_binary[k * 3 + 1] == 1) &&
            (ciphertext_to_binary[k * 3 + 2] == 1)) {
          temp[k * 3] = 1;
          temp[k * 3 + 1] = 0;
          temp[k * 3 + 2] = 0;
        }
        if ((ciphertext_to_binary[k * 3] == 1) &&
            (ciphertext_to_binary[k * 3 + 1] == 0) &&
            (ciphertext_to_binary[k * 3 + 2] == 0)) {
          temp[k * 3] = 0;
          temp[k * 3 + 1] = 1;
          temp[k * 3 + 2] = 1;
        }
        if ((ciphertext_to_binary[k * 3] == 1) &&
            (ciphertext_to_binary[k * 3 + 1] == 0) &&
            (ciphertext_to_binary[k * 3 + 2] == 1)) {
          temp[k * 3] = 1;
          temp[k * 3 + 1] = 1;
          temp[k * 3 + 2] = 0;
        }
        if ((ciphertext_to_binary[k * 3] == 1) &&
            (ciphertext_to_binary[k * 3 + 1] == 1) &&
            (ciphertext_to_binary[k * 3 + 2] == 0)) {
          temp[k * 3] = 1;
          temp[k * 3 + 1] = 0;
          temp[k * 3 + 2] = 1;
        }
        if ((ciphertext_to_binary[k * 3] == 1) &&
            (ciphertext_to_binary[k * 3 + 1] == 1) &&
            (ciphertext_to_binary[k * 3 + 2] == 1)) {
          temp[k * 3] = 0;
          temp[k * 3 + 1] = 1;
          temp[k * 3 + 2] = 0;
        }
      }
      //////////////////////////////////////////10
      if ((shortKeyToBinary[k * 2] == 1) &&
          (shortKeyToBinary[k * 2 + 1] == 0)) {
        if ((ciphertext_to_binary[k * 3] == 0) &&
            (ciphertext_to_binary[k * 3 + 1] == 0) &&
            (ciphertext_to_binary[k * 3 + 2] == 0)) {
          temp[k * 3] = 0;
          temp[k * 3 + 1] = 0;
          temp[k * 3 + 2] = 0;
        }
        if ((ciphertext_to_binary[k * 3] == 0) &&
            (ciphertext_to_binary[k * 3 + 1] == 0) &&
            (ciphertext_to_binary[k * 3 + 2] == 1)) {
          temp[k * 3] = 0;
          temp[k * 3 + 1] = 1;
          temp[k * 3 + 2] = 0;
        }
        if ((ciphertext_to_binary[k * 3] == 0) &&
            (ciphertext_to_binary[k * 3 + 1] == 1) &&
            (ciphertext_to_binary[k * 3 + 2] == 0)) {
          temp[k * 3] = 1;
          temp[k * 3 + 1] = 1;
          temp[k * 3 + 2] = 1;
        }
        if ((ciphertext_to_binary[k * 3] == 0) &&
            (ciphertext_to_binary[k * 3 + 1] == 1) &&
            (ciphertext_to_binary[k * 3 + 2] == 1)) {
          temp[k * 3] = 0;
          temp[k * 3 + 1] = 0;
          temp[k * 3 + 2] = 1;
        }
        if ((ciphertext_to_binary[k * 3] == 1) &&
            (ciphertext_to_binary[k * 3 + 1] == 0) &&
            (ciphertext_to_binary[k * 3 + 2] == 0)) {
          temp[k * 3] = 1;
          temp[k * 3 + 1] = 1;
          temp[k * 3 + 2] = 0;
        }
        if ((ciphertext_to_binary[k * 3] == 1) &&
            (ciphertext_to_binary[k * 3 + 1] == 0) &&
            (ciphertext_to_binary[k * 3 + 2] == 1)) {
          temp[k * 3] = 1;
          temp[k * 3 + 1] = 0;
          temp[k * 3 + 2] = 1;
        }
        if ((ciphertext_to_binary[k * 3] == 1) &&
            (ciphertext_to_binary[k * 3 + 1] == 1) &&
            (ciphertext_to_binary[k * 3 + 2] == 0)) {
          temp[k * 3] = 0;
          temp[k * 3 + 1] = 1;
          temp[k * 3 + 2] = 1;
        }
        if ((ciphertext_to_binary[k * 3] == 1) &&
            (ciphertext_to_binary[k * 3 + 1] == 1) &&
            (ciphertext_to_binary[k * 3 + 2] == 1)) {
          temp[k * 3] = 1;
          temp[k * 3 + 1] = 0;
          temp[k * 3 + 2] = 0;
        }
      }
      ////////////////////////////////////////////11
      if ((shortKeyToBinary[k * 2] == 1) &&
          (shortKeyToBinary[k * 2 + 1] == 1)) {
        if ((ciphertext_to_binary[k * 3] == 0) &&
            (ciphertext_to_binary[k * 3 + 1] == 0) &&
            (ciphertext_to_binary[k * 3 + 2] == 0)) {
          temp[k * 3] = 0;
          temp[k * 3 + 1] = 0;
          temp[k * 3 + 2] = 0;
        }
        if ((ciphertext_to_binary[k * 3] == 0) &&
            (ciphertext_to_binary[k * 3 + 1] == 0) &&
            (ciphertext_to_binary[k * 3 + 2] == 1)) {
          temp[k * 3] = 1;
          temp[k * 3 + 1] = 0;
          temp[k * 3 + 2] = 0;
        }
        if ((ciphertext_to_binary[k * 3] == 0) &&
            (ciphertext_to_binary[k * 3 + 1] == 1) &&
            (ciphertext_to_binary[k * 3 + 2] == 0)) {
          temp[k * 3] = 1;
          temp[k * 3 + 1] = 1;
          temp[k * 3 + 2] = 1;
        }
        if ((ciphertext_to_binary[k * 3] == 0) &&
            (ciphertext_to_binary[k * 3 + 1] == 1) &&
            (ciphertext_to_binary[k * 3 + 2] == 1)) {
          temp[k * 3] = 0;
          temp[k * 3 + 1] = 1;
          temp[k * 3 + 2] = 0;
        }
        if ((ciphertext_to_binary[k * 3] == 1) &&
            (ciphertext_to_binary[k * 3 + 1] == 0) &&
            (ciphertext_to_binary[k * 3 + 2] == 0)) {
          temp[k * 3] = 1;
          temp[k * 3 + 1] = 0;
          temp[k * 3 + 2] = 1;
        }
        if ((ciphertext_to_binary[k * 3] == 1) &&
            (ciphertext_to_binary[k * 3 + 1] == 0) &&
            (ciphertext_to_binary[k * 3 + 2] == 1)) {
          temp[k * 3] = 0;
          temp[k * 3 + 1] = 1;
          temp[k * 3 + 2] = 1;
        }
        if ((ciphertext_to_binary[k * 3] == 1) &&
            (ciphertext_to_binary[k * 3 + 1] == 1) &&
            (ciphertext_to_binary[k * 3 + 2] == 0)) {
          temp[k * 3] = 1;
          temp[k * 3 + 1] = 1;
          temp[k * 3 + 2] = 0;
        }
        if ((ciphertext_to_binary[k * 3] == 1) &&
            (ciphertext_to_binary[k * 3 + 1] == 1) &&
            (ciphertext_to_binary[k * 3 + 2] == 1)) {
          temp[k * 3] = 0;
          temp[k * 3 + 1] = 0;
          temp[k * 3 + 2] = 1;
        }
      }
    }

    //  printf("%x %x %x %x %x %x %x %x %x %x %x %x %x %x %x %x %x %x %x %x %x %x %x %x \n",temp[0],temp[1],temp[2],temp[3],temp[4],temp[5],temp[6],temp[7],temp[8],temp[9],temp[10],temp[11],temp[12],temp[13],temp[14],temp[15],temp[40],temp[41],temp[42],temp[43],temp[44],temp[45],temp[46],temp[47]);

    // 下面的函数是对RC的逆运算
    t = 1 ^ revCounter[0] ^ revCounter[5];
    tempRevCounter[0] = revCounter[1];
    tempRevCounter[1] = revCounter[2];
    tempRevCounter[2] = revCounter[3];
    tempRevCounter[3] = revCounter[4];
    tempRevCounter[4] = revCounter[5];
    tempRevCounter[5] = t;

    for (i = 0; i < 6; i++) {
      revCounter[i] = tempRevCounter[i]; // rev_counter[5]是最高位
    }

    temp[47] = revCounter[0] ^ temp[47];
    temp[46] = revCounter[1] ^ temp[46];
    temp[45] = revCounter[2] ^ temp[45];
    temp[44] = revCounter[3] ^ temp[44];
    temp[43] = revCounter[4] ^ temp[43];
    temp[42] = revCounter[5] ^ temp[42];

    //	  printf("%x %x %x %x %x %x %x %x %x %x %x %x %x %x %x %x %x %x %x %x %x %x %x %x \n",temp[0],temp[1],temp[2],temp[3],temp[4],temp[5],temp[6],temp[7],temp[8],temp[9],temp[10],temp[11],temp[12],temp[13],temp[14],temp[15],temp[40],temp[41],temp[42],temp[43],temp[44],temp[45],temp[46],temp[47]);
    // 下面是对linear diffusion的逆运算
    ciphertext_to_binary[0] = temp[0];
    ciphertext_to_binary[1] = temp[3];
    ciphertext_to_binary[2] = temp[6];
    ciphertext_to_binary[3] = temp[9];
    ciphertext_to_binary[4] = temp[12];
    ciphertext_to_binary[5] = temp[15];
    ciphertext_to_binary[6] = temp[18];
    ciphertext_to_binary[7] = temp[21];
    ciphertext_to_binary[8] = temp[24];
    ciphertext_to_binary[9] = temp[27];
    ciphertext_to_binary[10] = temp[30];
    ciphertext_to_binary[11] = temp[33];
    ciphertext_to_binary[12] = temp[36];
    ciphertext_to_binary[13] = temp[39];
    ciphertext_to_binary[14] = temp[42];
    ciphertext_to_binary[15] = temp[45];
    ciphertext_to_binary[16] = temp[1];
    ciphertext_to_binary[17] = temp[4];
    ciphertext_to_binary[18] = temp[7];
    ciphertext_to_binary[19] = temp[10];
    ciphertext_to_binary[20] = temp[13];
    ciphertext_to_binary[21] = temp[16];
    ciphertext_to_binary[22] = temp[19];
    ciphertext_to_binary[23] = temp[22];
    ciphertext_to_binary[24] = temp[25];
    ciphertext_to_binary[25] = temp[28];
    ciphertext_to_binary[26] = temp[31];
    ciphertext_to_binary[27] = temp[34];
    ciphertext_to_binary[28] = temp[37];
    ciphertext_to_binary[29] = temp[40];
    ciphertext_to_binary[30] = temp[43];
    ciphertext_to_binary[31] = temp[46];
    ciphertext_to_binary[32] = temp[2];
    ciphertext_to_binary[33] = temp[5];
    ciphertext_to_binary[34] = temp[8];
    ciphertext_to_binary[35] = temp[11];
    ciphertext_to_binary[36] = temp[14];
    ciphertext_to_binary[37] = temp[17];
    ciphertext_to_binary[38] = temp[20];
    ciphertext_to_binary[39] = temp[23];
    ciphertext_to_binary[40] = temp[26];
    ciphertext_to_binary[41] = temp[29];
    ciphertext_to_binary[42] = temp[32];
    ciphertext_to_binary[43] = temp[35];
    ciphertext_to_binary[44] = temp[38];
    ciphertext_to_binary[45] = temp[41];
    ciphertext_to_binary[46] = temp[44];
    ciphertext_to_binary[47] = temp[47];

    for (i = 0; i < 48; i++) {
      ciphertext_to_binary[i] = ciphertext_to_binary[i] ^ longKeyToBinary[i];
    }
  }

  for (i = 0; i < 6; i++) {
    for (j = 0; j < 8; j++) {
      plaintext[i] = (plaintext[i] << 1) + ciphertext_to_binary[i * 8 + j];
    }
  }
  for (i = 0; i < 6; i++) {
    token[i] = plaintext[5 - i]; // 做下反向获得token
  }
  return token;
}
