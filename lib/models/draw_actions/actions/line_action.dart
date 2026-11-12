import 'package:flutter/material.dart';

import '../draw_actions.dart';

// Used to represent a line segment drawn by the user
class LineAction extends DrawAction {
  // first point of line
  final Offset point1;
  // second point of line
  final Offset point2;
  // color of line
  final Color color;

  // Constructor for LineAction
  LineAction(this.point1, this.point2, this.color);
}
