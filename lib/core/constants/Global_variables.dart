import 'package:flutter/widgets.dart';

class GlobalVariables {
  static double screenWidth = 0;
  static double screenHeight = 0;
  static double statusBarHeight = 0;

  static void init(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    screenWidth = mediaQuery.size.width;
    screenHeight = mediaQuery.size.height;
    statusBarHeight = mediaQuery.padding.top;
  }
}
