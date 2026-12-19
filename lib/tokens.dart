import 'package:flutter/material.dart';

/// One place for the numbers the eye feels but does not name. Spacing runs on
/// a 4-point scale, corners come in three sizes, and everything else refers
/// back here instead of inventing a value.
class Sp {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;
}

class R {
  static const double sm = 12;
  static const double md = 20;
  static const double pill = 999;
}

class Elev {
  static const double card = 0.05;
  static const double blur = 18;
  static const Offset offset = Offset(0, 6);
}

/// Standard page padding for every scrolling screen.
const EdgeInsets kPagePadding = EdgeInsets.fromLTRB(Sp.lg, Sp.lg, Sp.lg, Sp.xxl);

/// The minimum a finger needs.
const double kMinTouch = 48;
