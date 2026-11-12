import 'package:cse340_final/models/draw_actions/draw_actions.dart';
import 'package:cse340_final/models/tools.dart';
import 'package:cse340_final/providers/drawing_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'drawing_painter.dart';

// Class for the DrawArea which extends a StatelessWidget
class DrawArea extends StatelessWidget {
  // Constructor for DrawArea
  // parameters:
  //   - double width of drawing area
  //   - double height of drawing area
  const DrawArea({super.key, required this.width, required this.height});

  // width and height of drawing area
  final double width, height;

  // Build method for DrawArea which takes in a BuildContext context
  @override
  Widget build(BuildContext context) {
    return Consumer<DrawingProvider>(
      builder: (context, drawingProvider, unchangingChild) {
        return CustomPaint(
          size: Size(width, height),
          painter: DrawingPainter(drawingProvider),
          child: GestureDetector(
              onPanStart: (details) => _panStart(details, drawingProvider),
              onPanUpdate: (details) => _panUpdate(details, drawingProvider),
              onPanEnd: (details) => _panEnd(details, drawingProvider),
              child: Container(
                  width: width,
                  height: height,
                  color: Colors.transparent,
                  child: unchangingChild)),
        );
      },
    );
  }

  // Method to handle the start of the drawing gesture (ex. finger touch)
  // Parameters:
  //   - DragStartDetails details
  //   - DrawingProvider drawProvider
  void _panStart(DragStartDetails details, DrawingProvider drawingProvider) {
    final currentTool = drawingProvider.toolSelected;

    switch (currentTool) {
      case Tools.none:
        drawingProvider.pendingAction = NullAction();
        break;
      case Tools.line:
        drawingProvider.pendingAction = LineAction(
          details.localPosition,
          details.localPosition,
          drawingProvider.colorSelected,
        );
        break;
      case Tools.oval:
        drawingProvider.pendingAction = OvalAction(
          details.localPosition,
          details.localPosition,
          drawingProvider.colorSelected,
        );
        break;
      case Tools.stroke:
        drawingProvider.pendingAction = StrokeAction(
          [details.localPosition],
          drawingProvider.colorSelected,
        );
        break;
    }
  }

  // Method to handle the update of the drawing gesture (ex. finger dragging)
  // Parameters:
  //   - DragStartDetails details
  //   - DrawingProvider drawProvider
  void _panUpdate(DragUpdateDetails details, DrawingProvider drawingProvider) {
    final currentTool = drawingProvider.toolSelected;

    switch (currentTool) {
      case Tools.none:
        break;
      case Tools.line:
        final pendingAction = drawingProvider.pendingAction as LineAction;
        drawingProvider.pendingAction = LineAction(
          pendingAction.point1,
          details.localPosition,
          pendingAction.color,
        );
        break;
      case Tools.oval:
        final pendingAction = drawingProvider.pendingAction as OvalAction;
        drawingProvider.pendingAction = OvalAction(
          pendingAction.point1,
          details.localPosition,
          pendingAction.color,
        );
        break;
      case Tools.stroke:
        final pendingAction = drawingProvider.pendingAction as StrokeAction;
        final updatedPoints = List<Offset>.from(pendingAction.points)..add(details.localPosition);
        drawingProvider.pendingAction = StrokeAction(
          updatedPoints,
          pendingAction.color,
        );
        break;
    }
  }

  // Method to handle the ending of the drawing gesture (ex. finger lifting)
  // Parameters:
  //   - DragStartDetails details
  //   - DrawingProvider drawProvider
  void _panEnd(DragEndDetails details, DrawingProvider drawingProvider) {
    final currentTool = drawingProvider.toolSelected;

    switch (currentTool) {
      case Tools.none:
        break;
      case Tools.line:
        final pendingAction = drawingProvider.pendingAction as LineAction;
        drawingProvider.add(pendingAction);
        break;
      case Tools.oval:
        final pendingAction = drawingProvider.pendingAction as OvalAction;
        drawingProvider.add(pendingAction);
        break;
      case Tools.stroke:
        final pendingAction = drawingProvider.pendingAction as StrokeAction;
        drawingProvider.add(pendingAction);
        break;
    }

    // Reset pending action
    drawingProvider.pendingAction = NullAction();
  }
}
