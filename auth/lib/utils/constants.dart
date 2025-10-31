import 'dart:io';

class Constants {
  static String get uri {
    if (Platform.isAndroid) {
      return 'http://10.0.2.2:3000'; // emulator
    } else {
      // return 'http://192.168.5.140:3000'; // physical phone(my home IP)
      return 'http://192.168.12.105:3000'; // physical phone(office)
    }
  }
}
