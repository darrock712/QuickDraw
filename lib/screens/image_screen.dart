import 'package:cse340_final/providers/game_provider.dart';
import 'package:cse340_final/screens/draw_screen.dart';
import 'package:flutter/material.dart';
import 'dart:async';

import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';


// Class for ImageScreen extends StatefulWidget
class ImageScreen extends StatefulWidget {

  // Constructor for ImageScreen
  const ImageScreen({super.key});

  @override
  ImageScreenState createState() => ImageScreenState();
}

// Class for the ImageScreenState
class ImageScreenState extends State<ImageScreen> {
   Timer? _countDownTimer;
   int secsLeft = 5;

  // Method that handles the beginning of the timer and counter
  // after it hits 0 it navigates to DrawScreen
   void startTimer() {
    _countDownTimer ??= Timer.periodic(const Duration(seconds: 1), (t) {
        if(secsLeft - 1 == 0) {
          _countDownTimer?.cancel();
          _countDownTimer = null;
          Navigator.pushReplacement(context, MaterialPageRoute(
          builder: (context) => const DrawScreen()),);
        } else {
          setState(() {
            secsLeft--;
          });
        }
      });
   }

  // Method that handles disposing the timer
  @override
  void dispose() {
    super.dispose();
    _countDownTimer?.cancel();
  }

  // Builds method for ImageScreen
  // Parameters:
  //  - BuildContext context
  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        // Displays a message to show the user their image
        appBar: AppBar(
              backgroundColor: Colors.white,
              title:  Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 0, 0),
                child: Text('Your Image:', style: GoogleFonts.roboto(textStyle: 
                const TextStyle(fontWeight: FontWeight.w200, fontSize: 40))),
              ),
              toolbarHeight: 60,
              leadingWidth: 0,
              leading: const SizedBox.shrink()
            ),
        backgroundColor: Colors.white,
        body: Consumer<GameProvider>(
      
          // Handles building and displaying the image
          builder: (context, gameProvider, child) {
            if (gameProvider.isLoading) { // If it currently loading show a loading indicator
              return const Center(child: CircularProgressIndicator());
            } 
            // Otherwise start the timer
            if (!gameProvider.isLoading && _countDownTimer == null) {
              startTimer();
            }
      
            // Intializes imageToDisplay Variable
            final imageToDisplay = gameProvider.correctImage;
      
            return Center(child:
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Displays image if processed
                    if (imageToDisplay != null)
                      Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: SizedBox(child: imageToDisplay,),
                      ) 
                      // Displays loading indicator if the image is processing
                    else 
                      const CircularProgressIndicator(),
                    
                    const SizedBox(height: 20),
                    // Displays the seconds left to draw
                    Text('Start drawing in $secsLeft', style: GoogleFonts.roboto(textStyle: 
                const TextStyle(fontWeight: FontWeight.w300, fontSize: 20))),
                  ],
                ),
      
            );
          }
        ),
      ),
    );
  }
}
