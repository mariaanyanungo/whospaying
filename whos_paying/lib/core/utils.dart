import 'package:flutter/material.dart';

class AppUtils {
  static bool shouldReduceAnimations(BuildContext context) {
    return MediaQuery.of(context).disableAnimations;
  }
}
