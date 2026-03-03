import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdManager {
  static String get bannerAdUnitId {
    if (kReleaseMode) {
       // Replace with real unit ID
       return Platform.isAndroid ? 'ca-app-pub-xxxxxxxxxxxxxxxx/xxxxxxxxxx' : 'ca-app-pub-xxxxxxxxxxxxxxxx/xxxxxxxxxx';
    }
    return Platform.isAndroid
        ? 'ca-app-pub-3940256099942544/6300978111' // Test Ad Unit ID
        : 'ca-app-pub-3940256099942544/2934735716';
  }

  static String get rewardedAdUnitId {
    if (kReleaseMode) {
       // Replace with real unit ID
       return Platform.isAndroid ? 'ca-app-pub-xxxxxxxxxxxxxxxx/xxxxxxxxxx' : 'ca-app-pub-xxxxxxxxxxxxxxxx/xxxxxxxxxx';
    }
    return Platform.isAndroid
        ? 'ca-app-pub-3940256099942544/5224354917' // Test Ad Unit ID
        : 'ca-app-pub-3940256099942544/1712485313';
  }

  static Future<void> initAds() async {
    await MobileAds.instance.initialize();
  }
}
