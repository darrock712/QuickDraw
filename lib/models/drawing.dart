import 'draw_actions/draw_actions.dart';

// Drawing class
class Drawing {
  // double width of the drawing
  final double width;
  // double height of the drawing
  final double height;
  // List of DrawActions of actions performed on the drawing
  final List<DrawAction> drawActions;

  // Drawing constructor
  // Parameters:
  //   - List<DrawAction> drawActions
  //   - double drawing width
  //   - double drawing height
  Drawing(this.drawActions, {required this.width, required this.height});
}