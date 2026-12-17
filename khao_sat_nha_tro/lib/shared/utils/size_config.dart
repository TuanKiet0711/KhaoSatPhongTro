import 'package:flutter/material.dart';

class SizeConfig {
  static double _screenWidth = 414;
  static double _screenHeight = 860;
  static double _blockHorizontal = 4.14;
  static double _blockVertical = 8.6;

  void init(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    _screenWidth = mediaQuery.size.width;
    _screenHeight = mediaQuery.size.height;
    _blockHorizontal = _screenWidth / 100;
    _blockVertical = _screenHeight / 100;
  }

  double get screenWidth => _screenWidth;
  double get screenHeight => _screenHeight;
  double get blockHorizontal => _blockHorizontal;
  double get blockVertical => _blockVertical;
}
