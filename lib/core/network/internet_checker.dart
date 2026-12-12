import 'dart:io';

import 'package:flutter/foundation.dart';

/// Real-time internet connectivity checker using DNS lookup.
class InternetChecker {
  const InternetChecker();

  Future<bool> hasConnection() async {
    if (kIsWeb) return true;
    try {
      final result = await InternetAddress.lookup('dns.google')
          .timeout(const Duration(seconds: 3));
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } on SocketException catch (_) {
      return false;
    } catch (_) {
      return false;
    }
  }
}
