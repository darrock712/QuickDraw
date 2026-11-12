import 'package:flutter/material.dart';

import '../draw_actions.dart';


// This is used to represent a single continuous path drawn by the user, 
// for example, if they put their finger down, wiggled it around, and let go.
class StrokeAction extends DrawAction {
  // List of points of stroke
  final List<Offset> points;
  // Color of stroke
  final Color color;

  // Constructor for stroke action
  StrokeAction(this.points, this.color);
}
