import 'package:flutter/material.dart';

import '../draw_actions.dart';

// Oval action to draw an oval
class OvalAction extends DrawAction {
  // Center of oval
  final Offset point1;
  // edge of oval
  final Offset point2;
  // Color of oval
  final Color color;

  // Constructor for oval
  OvalAction(this.point1, this.point2, this.color);
}