import 'dart:async';

import 'package:cse340_final/models/tools.dart';
import 'package:cse340_final/providers/drawing_provider.dart';
import 'package:cse340_final/views/draw_area.dart';
import 'package:cse340_final/views/guessing.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:ui' as ui;

// Class for DrawScreen for the App, extends a Stateful Widget
class DrawScreen extends StatefulWidget {

  // Constructor for DrawScreen
  const DrawScreen({super.key});

  @override
  DrawScreenState createState() => DrawScreenState();

}

// Class for DrawScreenState, handles the data about the current drawing
class DrawScreenState extends State<DrawScreen> {
  late final Timer _countDownTimer;
  int secsLeft = 20;
  bool drawingInProgress = true;

  final ScrollController scrollController = ScrollController();

  // Handles the countdown for the drawing, updates the information of the DrawingScreenState
  @override
  void initState() {
    super.initState();
    _countDownTimer = Timer.periodic(const Duration(seconds: 1), (t){
      if(secsLeft <= 0) {
        setState(() {
          _countDownTimer.cancel();
          drawingInProgress = false;
          context.read<DrawingProvider>().toolSelected = Tools.none;
        });
      } else {
        setState(() {
          secsLeft--;
        });
      }
    });
  }

  // Disploses of the countdown
  @override
  void dispose() {
    super.dispose();
    _countDownTimer.cancel();
  }

  // Build method for drawing Screen app, handles displaying title, canvas and tools
  // Parameters:
  //   - BuildContext context
  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Consumer<DrawingProvider>(
        builder: (context, drawingProvider, child) =>
        Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            backgroundColor: Colors.white,
            toolbarHeight: 60,
            automaticallyImplyLeading: false,
            title:  Padding(
              padding: const EdgeInsets.fromLTRB(8,8,0,0),
      
              // Displays the title of the App in a gradient style
              child: Text('Copycat Canvas', style: GoogleFonts.roboto(textStyle: TextStyle(fontSize: 40, fontWeight: FontWeight.w300, 
                            foreground: Paint()
                          ..shader = ui.Gradient.linear(
                            const Offset(0, 20),
                            const Offset(150, 20),
                            <Color>[Colors.red,Colors.orange, Colors.yellow, Colors.green, Colors.blue, Colors.purple],
                            <double> [0.0, 0.2, 0.4, 0.6, 0.8, 1.0])),),),
            ),
          ),
          // Displays the timer for the drawing (while the drawing is in progress)
          body: Stack(
            children: [
              if(drawingInProgress)
                Positioned(
                  top: 10,
                  right: 10,
                  child: Row(
                    children: [
                      const Icon(Icons.timer_outlined, size: 44, semanticLabel: 'Timer icon',),
                      Text('$secsLeft', style: GoogleFonts.roboto(textStyle: 
                const TextStyle(fontWeight: FontWeight.w300, fontSize: 20)),
                      semanticsLabel: '$secsLeft seconds left',)
                    ]
                  )
                ),
      
                // Displays and handles the current canvas/drawing area
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  palette(context, drawingProvider),
                  RepaintBoundary(
                    child: Container(
                      decoration: BoxDecoration(border: Border.all(color: Colors.black)),
                      child: Semantics( label: 'Drawing Area. Hold and drag to draw.',
                        child: const DrawArea(width: 350, height: 400)),
                    )
                  ),
      
                  // Displays the done early button if the drawing is ongoing
                  if (drawingInProgress)
                    TextButton(
                      style: TextButton.styleFrom(shape: const RoundedRectangleBorder(side: BorderSide())),
                      onPressed: () {
                        setState(() {
                        _countDownTimer.cancel();
                        drawingInProgress = false;
                        context.read<DrawingProvider>().toolSelected = Tools.none;
                      });}, 
                      child: const Text('I\'m done early 😎', 
                        style: TextStyle(fontWeight: FontWeight.w500, fontSize: 15, color: Colors.black))
                    )
                ],
              ),
            ],
          ),
        )),
    );
  }
  
  // Handles the Pallete Widget for the tools and colors to utilize
  // Parameters
  //     - BuildContext context
  //     - DrawingProvider drawingProvider
  Widget palette(BuildContext context, DrawingProvider drawingProvider) {
    return SizedBox(
      height: 190,
      child: drawingInProgress
        ? Column(
          children: [
            // Displays row of tools
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [_buildToolButton(
                name: 'Line',
                icon: Icons.timeline_sharp,
                tool: Tools.line,
                provider: drawingProvider,
              ),
              _buildToolButton(
                name: 'Stroke',
                icon: Icons.brush,
                tool: Tools.stroke,
                provider: drawingProvider,
              ),
              _buildToolButton(
                name: 'Oval',
                icon: Icons.circle,
                tool: Tools.oval,
                provider: drawingProvider,
              ),
              const VerticalDivider(),
              _clearButton(context),
              _undoButton(context),
              _redoButton(context)
            ],
            ),

            // Displays the row of colorws
            SingleChildScrollView(
              controller: scrollController,
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                _buildColorButton('Black', Colors.black, drawingProvider),
                _buildColorButton('Brown', Colors.brown, drawingProvider),
                _buildColorButton('Grey', Colors.grey, drawingProvider),
                _buildColorButton('Red', Colors.red, drawingProvider),
                _buildColorButton('Orange', Colors.orange, drawingProvider),
                _buildColorButton('Yellow', Colors.yellow, drawingProvider),
                _buildColorButton('Green', Colors.green, drawingProvider),
                _buildColorButton('Blue', Colors.blue, drawingProvider),
                _buildColorButton('Purple', Colors.purple, drawingProvider),
                _buildColorButton('Pink', Colors.pink, drawingProvider),
                
                ],
              ),
            ),

            // Displays scroll arrow for colors
            Row(
                mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                   Semantics(
                    label: 'Scroll left to see more colors',
                     child: IconButton(icon: const Icon(Icons.arrow_left), 
                        iconSize: 44,
                        onPressed: () => _scrollPalette(scrollController, -100), 
                        tooltip: 'left arrow'
                      ),
                   ),
                   Text('Scroll Colors', style: GoogleFonts.roboto(textStyle: 
                        const TextStyle(fontWeight: FontWeight.w300, fontSize: 20))),
                   Semantics(
                    label: 'Scroll right to see more colors',
                     child: IconButton(icon: const Icon(Icons.arrow_right), 
                     iconSize: 44,
                        onPressed: () => _scrollPalette(scrollController, 100), 
                        tooltip: 'right arrow'
                      ),
                   ),],),
          ],
        )

        // Displays text showing the drawing is over
      :  Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [Semantics(explicitChildNodes: true,
              child: Column(
                children: [
                  Text('Drawing is over!', style: GoogleFonts.roboto(textStyle: 
                        const TextStyle(fontWeight: FontWeight.w300, fontSize: 20))),
                  Text('Pass the phone to the guesser.', style: GoogleFonts.roboto(textStyle: 
                        const TextStyle(fontWeight: FontWeight.w300, fontSize: 20))),
                ],
              ),
            )],
          ),
          // Handles and builds the guessing portion of the game, displays button to press to utilize
          Builder(
            builder: (BuildContext context) {
              // Displays guess button
              return !drawingInProgress ? Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextButton(
                  style: TextButton.styleFrom(shape: const CircleBorder(side: BorderSide(width: 2) ,eccentricity: .9),
                    iconColor: Colors.black),
                  child: const Icon(
                    Icons.question_mark_rounded,
                    semanticLabel: 'Guess',
                    size: 70,
                  ),
                  // Displays bottom sheet of possible images after button is pressed
                  onPressed: () {
                    showModalBottomSheet(context: context, isScrollControlled: true,
                    useSafeArea: true,
                    showDragHandle: true,
                    builder: (context) => const Guessing());
                  },
                ),
              ) : const SizedBox.shrink();
            },
          )
        ],
      )
    );
  }

  // Method to scroll the palette with a ScrollController and how much to scroll
  void _scrollPalette(ScrollController controller, double offset) {
    controller.animateTo(
      controller.offset + offset,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  // undoButton Widget to undo an action and takes in a BuildContext context
  Widget _undoButton(BuildContext context) {
    return IconButton(
      iconSize: 44,
      key: const Key('Undo'),
      icon: const Icon(Icons.undo, semanticLabel: 'Undo',),
      // only show undo if undo is allowed
      onPressed: context.watch<DrawingProvider>().pastActions.isNotEmpty 
        ? () {
          context.read<DrawingProvider>().undo();
        }
        : null,
      disabledColor: Colors.grey,
      color: context.watch<DrawingProvider>().pastActions.isNotEmpty
        ? null
        : Colors.grey
    );
  }

  // undoButton Widget to undo an action and takes in a BuildContext context
  Widget _clearButton(BuildContext context) {
    return IconButton(
      iconSize: 44,
      key: const Key('Clear'),
      icon: const Icon(Icons.clear, semanticLabel: 'Clear',),
      onPressed: () {
        context.read<DrawingProvider>().clear();
      }
    );
  }

  // redoButton Widget to redo an action and takes in a BuildContext context
  Widget _redoButton(BuildContext context) {
    return IconButton(
      iconSize: 44,
      key: const Key('Redo'),
      icon: const Icon(Icons.redo, semanticLabel: 'Redo',),
      // only show redo if redo is allowed
      onPressed: context.watch<DrawingProvider>().futureActions.isNotEmpty 
        ? () {
          context.read<DrawingProvider>().redo();
        }
        : null,
      disabledColor: Colors.grey,
      color: context.watch<DrawingProvider>().futureActions.isNotEmpty
        ? null
        : Colors.grey
    );
  }

    // Method to build the tool button widget
  // Parameters:
  //   - String name of tool
  //   - IconData icon for the tool
  //   - Tools tool
  //   - DrawingProvider provider
  Widget _buildToolButton(
      {required String name,
      required IconData icon,
      required Tools tool,
      required DrawingProvider provider}) {
    return InkWell(
      key: Key(name),
      onTap: () {
        if (provider.toolSelected == tool) {
          // Toggle tool selection
          provider.toolSelected = Tools.none;
        } else {
          provider.toolSelected = tool;
        }
      },
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            Icon(
              icon,
              color: provider.toolSelected == tool ? Colors.blue : Colors.black,
              size: 30,
            ),
            Text(
              name, 
              style: TextStyle(
                color: provider.toolSelected == tool ? Colors.blue: Colors.black
              )
            ),
            Semantics(
              label: 'Tool: $name',
              selected: provider.toolSelected == tool,
              child: Container()
            )
          ]
        )
      )
    );
  }

  // Method to build the color button widget
  // Parameters:
  //   - String name of color
  //   - Color color
  //   - DrawingProvider provider
  Widget _buildColorButton(String name, Color color, DrawingProvider provider) {
    return InkWell(
      key: Key(name),
      onTap: () { provider.colorSelected = color; },
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          children: [
            Semantics(
              label: 'Color $name',
              child: CircleAvatar(
                backgroundColor: color,
                radius: 20,
                child: provider.colorSelected == color 
                  ? const Icon(Icons.check, color: Colors.white, semanticLabel: 'Selected Color',) : null
              ),
            ),
          ]
        )
      )
    );
  }
}



