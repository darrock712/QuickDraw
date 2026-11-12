import 'dart:typed_data';

import 'package:cse340_final/views/drawing_painter.dart';
import 'package:flutter/material.dart';

import '../models/draw_actions/draw_actions.dart';
import '../models/drawing.dart';
import '../models/tools.dart';
import 'dart:ui' as ui;

// Provider for the drawing that extends ChangeNotifier
class DrawingProvider extends ChangeNotifier {
  // Drawing drawing
  Drawing?
      _drawing; // used to create a cached drawing via replay of past actions
  // Current action to be applied
  DrawAction _pendingAction = NullAction();
  // Current selected tool
  Tools _toolSelected = Tools.stroke;
  // Current selected color
  Color _colorSelected = Colors.black;

  // List of DrawAction past drawing actions
  final List<DrawAction> _pastActions;
  // List of "future" actions for redo pruposes
  final List<DrawAction> _futureActions;

  // DrawingProvider constructor
  // Parameters:
  //   - Double width of drawing
  //   - Double height of drawing
  DrawingProvider()
      : _pastActions = [],
        _futureActions = [];

  // Method to get drawing
  // Returns:
  //   - Drawing
  Drawing get drawing {
    if (_drawing == null) {
      _createCachedDrawing();
    }
    return _drawing!;
  }

  // Set the pending action (current action to be drawn)
  // Parameter:
  //   - DrawingAction action to use as pending action
  set pendingAction(DrawAction action) {
    _pendingAction = action;
    // Invalidate cached drawing so it can be recreated
    _invalidateAndNotify();
  }

  // Method to get pendingAction
  // Returns:
  //   - DrawAction pending action
  DrawAction get pendingAction => _pendingAction;

  // Set the currently selected tool (e.g., line, oval, etc.)
  // Parameter:
  //   - Tools tool to set as current tool
  set toolSelected(Tools aTool) {
    _toolSelected = aTool;
    // Invalidate cached drawing so it can be recreated with new tool
    _invalidateAndNotify();
  }

  // Method to get selected tool
  // Returns:
  //   - Tools selected tool
  Tools get toolSelected => _toolSelected;

  // Method to set selected color (method called when color is changed)
  // Parameter:
  //   - Color selected color to set
  set colorSelected(Color color) {
    _colorSelected = color;
    // Invalidate cached drawing so it can be recreated with new tool
    _invalidateAndNotify();
  }

  // Method to get selected color
  // Returns:
  //   - Color selected color
  Color get colorSelected => _colorSelected;

  // Method to get past actions
  // Returns:
  //   - List<DrawAction> past drawing actions
  List<DrawAction> get pastActions => _pastActions;

  // Method to get future actions for redo
  // Returns:
  //   - List<DrawAction> future drawing actions
  List<DrawAction> get futureActions => _futureActions;

  // Method to create a cached drawing
  void _createCachedDrawing() {
    _drawing = Drawing(_pastActions, width: 400, height: 400);
  }

  // Invalidate the cached drawing by setting it to 'null' and notifies
  // to trigger a UI rebuild
  void _invalidateAndNotify() {
    _drawing = null;
    notifyListeners();
  }

  // Add a new action and clear redo list
  // Parameters:
  //   - DrawAction action to add
  void add(DrawAction action) {
    _pastActions.add(action);
    _futureActions.clear();
    _invalidateAndNotify();
  }

  // Undo last action if there were past actions
  // Action can be redone
  void undo() {
    if (_pastActions.isNotEmpty) {
      final DrawAction undo = _pastActions.removeLast();
      _futureActions.add(undo);
      _invalidateAndNotify();
    }
  }

  // Redo last action if there were actions to redo
  // Action can be undone
  void redo() {
    if (_futureActions.isNotEmpty) {
      final DrawAction redo = _futureActions.removeLast();
      _pastActions.add(redo);
      _invalidateAndNotify();
    }
  }

  // Clear all drawing actions and reset drawing
  // This action is undoable.
  void clear() {
    _pastActions.add(ClearAction());
    _futureActions.clear();
    _invalidateAndNotify();
  }

  // Clear past and future actions and cached actions
  // to make a completely new and blank drawing
  void startover() {
    _pastActions.clear();
    _futureActions.clear();
    _toolSelected = Tools.stroke;
    _colorSelected = Colors.black;
    _invalidateAndNotify();
  }

  // Convert the drawing canvas to an image using a recorder
  Future<Uint8List?> convertDrawingToImage() async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder, Rect.fromPoints(const Offset(0, 0), const Offset(400, 400)));
    final painter = DrawingPainter(this);

    painter.paint(canvas, const Size(400, 400));

    final picture = recorder.endRecording();
    final img = await picture.toImage(400, 400);
    final byteData = await img.toByteData(format: ui.ImageByteFormat.png);

    return byteData?.buffer.asUint8List();
  }
}
