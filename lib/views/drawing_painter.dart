import 'package:cse340_final/models/draw_actions/draw_actions.dart';
import 'package:cse340_final/models/drawing.dart';
import 'package:cse340_final/providers/drawing_provider.dart';
import 'package:flutter/material.dart';

// Painter class for drawing which extends CustomPainter
class DrawingPainter extends CustomPainter {
  // Drawing drawing
  final Drawing _drawing;
  // DrawingProvider provider
  final DrawingProvider _provider;

  // Cosntructor for DrawingPainter
  // Parameter:
  //   - DrawingProvider provider
  DrawingPainter(DrawingProvider provider) : _drawing = provider.drawing, _provider = provider;

  // Method to paint on the canvas
  // Parameters:
  //   - Canvas canvas
  //   - Size size of drawing
  @override
  void paint(Canvas canvas, Size size) {
    final backgroundPaint = Paint()..color = Colors.white;
    final Rect rect = Offset.zero & size;
    canvas.clipRect(rect); // make sure we don't scribble outside the lines.

    canvas.drawRect(rect, backgroundPaint);

    for (final action in _provider.drawing.drawActions){
      _paintAction(canvas, action, size);
    }

    final pendingAction = _provider.pendingAction;
    _paintAction(canvas, pendingAction, size);

  }

  // Method to paint the given action
  // Parameters:
  //   - Canvas canvas
  //   - DrawAction action to paint
  //   - Size size of drawing
  void _paintAction(Canvas canvas, DrawAction action, Size size){
    final Rect rect = Offset.zero & size;

    switch (action) {
        case NullAction _:
          break;
        case ClearAction _:
        final backgroundPaint = Paint()..color = Colors.white;
          canvas.drawRect(rect, backgroundPaint);
          break;
        case final LineAction lineAction:
          final paint = Paint()..color = lineAction.color
          ..strokeWidth = 2;
          canvas.drawLine(lineAction.point1, lineAction.point2, paint);
          break;
        case final StrokeAction strokeAction:
          final paint = Paint()..color = strokeAction.color
          ..strokeWidth = 5
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round;
          // To draw a stroke, draw a lot of lines very close together
          for (int i = 0; i < strokeAction.points.length - 1; i++) {
            final point1 = strokeAction.points[i];
            final point2 = strokeAction.points[i + 1];
            canvas.drawLine(point1, point2, paint);
          }
          break;
        case final OvalAction ovalAction:
          final paint = Paint()
            ..color = ovalAction.color
            ..style = PaintingStyle.stroke
            ..strokeWidth = 5;
          // get rect size of oval (height and width in the shape of a rectangle)
          final rect = Rect.fromPoints(ovalAction.point1, ovalAction.point2);
          canvas.drawOval(rect, paint);
          break;
      }
  }

  // Method to check if painter needs to repaint (if it has changed between the old and current drawing)
  @override
  bool shouldRepaint(covariant DrawingPainter oldDelegate) {
    return oldDelegate._drawing != _drawing;
  }
}
