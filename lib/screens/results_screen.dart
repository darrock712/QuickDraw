import 'dart:typed_data';

import 'package:cse340_final/providers/drawing_provider.dart';
import 'package:cse340_final/providers/game_provider.dart';
import 'package:cse340_final/screens/image_screen.dart';
import 'package:cse340_final/screens/start_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cse340_final/views/rules.dart';

// Class for ResultsScreen extends StatelessWidget
class ResultsScreen extends StatelessWidget {
   
   // Constructor for Results Screen
    const ResultsScreen({super.key});

  // Builds method for ResultsScreen, displaying the score, image chosen, right image and drawing
  // Parameters:
  //  - BuildContext context
    @override
  Widget build(BuildContext context) {
    // Intializes the game provider
    // Not listening: loading the next round must not change this one while it slides away.
    final gameProvider = Provider.of<GameProvider>(context, listen: false);
    final drawingProvider = Provider.of<DrawingProvider>(context, listen: false);

    // Checks whether the guess was correct or not
    final isCorrect = gameProvider.correctImage == gameProvider.guessedImage;
    final currScore = gameProvider.score;

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: Colors.white,
          appBar: AppBar(
            backgroundColor: Colors.white,
              // Displays the resutls
              title: Padding(
              padding: const EdgeInsets.fromLTRB(8,8,0,0),
              child: Text('Results!', style: GoogleFonts.roboto(textStyle: 
                  const TextStyle(fontWeight: FontWeight.w200, fontSize: 40))),
            ),
            leadingWidth: 0,
              leading: const SizedBox.shrink()
            ),
            drawer: const Drawer(
              child: Rules(),
            ),
          body: SingleChildScrollView(padding: const EdgeInsets.all(20),
          // Adds the column displaying a correct screen or a wrong screen
          child: Column(
            children: [
      
              // If it is correct, shows the correct image only
            if (isCorrect) ...[ // Spread Operator to insert all values of a list into a diff list
              _guessMessage(Colors.green, 'You guessed the right one!', currScore + 1),
              const SizedBox(height: 20),
              gameProvider.correctImage ?? const CircularProgressIndicator(),
            // Otherwise, go on to show both images
             ] else ...[
                _guessMessage(Colors.red, 'Good guess, better luck next time!', currScore),
      
                // Buffer Box
                const SizedBox(height: 20),
                _wrongGuessImages(gameProvider)
             ],
      
              // Buffer Box
              const SizedBox(height: 20),
      
              // Displays the user's drawing
              Text('Your Drawing: ', textAlign: TextAlign.center, 
              style: GoogleFonts.roboto(textStyle: 
                    const TextStyle(fontWeight: FontWeight.w300, fontSize: 25, ))),
              const SizedBox(height: 10),
      
              _displayDrawing(drawingProvider),
              
              _displayActionButtons(gameProvider, drawingProvider, isCorrect, context),
              
              Padding(
                padding: const EdgeInsets.fromLTRB(0, 20, 0, 0),
                child: Container(
                  decoration: const BoxDecoration(border: Border(top: BorderSide(), bottom: BorderSide())),
                  child: Text('Tip: Click the info button to read the rules again', textAlign: TextAlign.start, 
                  style: GoogleFonts.roboto(textStyle: 
                        const TextStyle(fontWeight: FontWeight.w300, fontSize: 15, ))),
                ),
              ),  
              ],
          )
          ) 
      ),
    );
    
  }

  // Displays to user about their guess (correct or wrong) and score
  // Parameters:
  //   - Color of the message (red for wrong, green for right)
  //   - String message to display
  //   - int current score
    Widget _guessMessage(Color messageColor, String message, int score) {
    return Semantics(
      explicitChildNodes: true,
      child: Container(
        decoration: BoxDecoration(border: Border.all(color: messageColor,)),
        child: Column(children: [
          // Display message to the user about their wrong guess
          Text(message,
          textAlign: TextAlign.center,
          style: GoogleFonts.roboto(textStyle: 
          TextStyle(fontWeight: FontWeight.w300, fontSize: 30, color: messageColor))
          ),
          const SizedBox(height: 20),
      
          Text('Current Score: $score',
          textAlign: TextAlign.center,
          style: GoogleFonts.roboto(textStyle: 
          TextStyle(fontWeight: FontWeight.w300, fontSize: 30, color: messageColor)),
        ),
        ],),
      ),
    );
  }

  // display guessed image and correct image from the gameProvider if the guess was wrong. 
  Widget _wrongGuessImages(GameProvider gameProvider) {
    return Column (
      children: [
      // User's Image Display
        Text('Your Guess:',
      textAlign: TextAlign.center,
      style: GoogleFonts.roboto(textStyle: 
      const TextStyle(fontWeight: FontWeight.w300, fontSize: 25, ))),
      const SizedBox(height: 10),
      if (gameProvider.guessedImage != null)
        gameProvider.guessedImage!,

      // Buffer Box (That's fun to say)
      const SizedBox(height: 15),

      // Correct Image Display
      Text('Correct Answer:',
      textAlign: TextAlign.center,
      style: GoogleFonts.roboto(textStyle: 
      const TextStyle(fontWeight: FontWeight.w300, fontSize: 25, ))),
      const SizedBox(height: 10),
      gameProvider.correctImage ?? const CircularProgressIndicator(),
      ],
    );
  }

  // Handles changing the drawing in the DrawingProvider to a displayable image
  Widget _displayDrawing(DrawingProvider drawingProvider) {
    return
      FutureBuilder<Uint8List?>(
        future: drawingProvider.convertDrawingToImage(),
        builder: (context, snapshot) {
          // Checks if the snapshot (the image of the drawing is gathered)
          if (snapshot.connectionState == ConnectionState.waiting) { // If still waiting display loading indicator
            return const CircularProgressIndicator();
          } else if (snapshot.hasData) { // Otherwise display image
            return Container(
              decoration: BoxDecoration(border: Border.all()),
              child: Image.memory(snapshot.data!, semanticLabel: "Player's Drawing",));
          } else { // If unable to find anything display that no drawing is avaiable
            return const Text('No drawing available');
          }
        },
      );
  }

  // displays new game or try again/new round buttons as well as rules button
  // Parameters: 
  //   - GameProvider and DrawingProvider
  //   - bool isCorrect for if the guess was correct
  //   - BuildContext context
  Widget _displayActionButtons(GameProvider gameProvider, DrawingProvider drawingProvider, bool isCorrect, BuildContext context) {
    // Displays the two buttons for the user to continue
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Semantics(
        label: 'New Game Button',
        // Shows the button to display whether for "Next Round"  or "Try Again"
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextButton(
              style: TextButton.styleFrom(shape: const RoundedRectangleBorder(side: BorderSide())),
              onPressed: () {
                drawingProvider.startover();
                gameProvider.getImage();
                gameProvider.resetScore();
                Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const StartScreen()),);
              },
              child: Text('New Game',style: GoogleFonts.roboto(textStyle: 
                const TextStyle(fontWeight: FontWeight.w500, fontSize: 15, color: Colors.black))
              ),
            ),
          ),
        ),

        // Builds and displays the information button
        Builder(
          builder: (context) {
            return IconButton(
              padding: const EdgeInsets.all(15),
              iconSize: 50,
              icon: const Icon(
                Icons.info_outline,
                semanticLabel: 'Info',
                color: Colors.black,
              ),
              onPressed: () {
                Scaffold.of(context).openDrawer();
              },
            );
          }
        ),
        // Builds and displays button to contnue
        Semantics(
        label: 'Continue Button',
        // Shows the button to display whether for "Next Round"  or "Try Again"
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextButton(
              style: TextButton.styleFrom(shape: const RoundedRectangleBorder(side: BorderSide())),
              onPressed: () {
                drawingProvider.startover();
                gameProvider.getImage();
                gameProvider.updateScore(isCorrect);
                Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const ImageScreen()),);
              },
              child: Text(isCorrect ? 'Next Round' : 'Try Again',
                style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 15, color: Colors.black)
              ),
            ),
          ),
        ),
      ],
    );
  }
}