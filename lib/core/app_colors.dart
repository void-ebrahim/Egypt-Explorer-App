import 'package:flutter/material.dart';

/// All colors used in the app, taken from the design.
/// Change a color here and it changes everywhere.
class AppColors {
  AppColors._(); // prevents creating an instance

  static const Color background = Color(0xFFFFFFFF);
  static const Color navy =
      Color(0xFF14283A); // titles, dark cards, user chat bubbles
  static const Color gold = Color(0xFFD9A13B); // overlines, stars, main buttons
  static const Color beige =
      Color(0xFFF4EDE1); // fields, chips, secondary buttons
  static const Color textGrey = Color(0xFF8A8F98); // secondary text
  static const Color chipText = Color(0xFF5E6168); // unselected chip text
  static const Color border =
      Color(0xFFEEE9E0); // card, divider & nav bar borders
  static const Color white = Color(0xFFFFFFFF);
  static const Color badgeBackground =
      Color(0xD914283A); // navy with ~85% opacity
  static const Color green = Color(0xFF3BA55C); // "online" dot
  static const Color red = Color(0xFFD9534F); // errors, "over budget"
}
