import 'package:cse340_final/providers/game_provider.dart';
import 'package:cse340_final/screens/results_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';

// Class for Guessing view which extends a StatelessWidget
class Guessing extends StatelessWidget{

  // Constructor for Guessing
  const Guessing({super.key});
  

  // Build method to create the contents of the guessing display
  @override
  Widget build(BuildContext context) {
   final gameProvider = Provider.of<GameProvider>(context); 


   return Semantics(
    explicitChildNodes: true,
     child: Column (children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.arrow_downward),
            Text('Pull Down to See Drawing Again', style: GoogleFonts.roboto(textStyle: 
                const TextStyle(fontWeight: FontWeight.w300, fontSize: 18))),
            const Icon(Icons.arrow_downward),    
      ],),
      const SizedBox(height: 30),
      Text('Hold Down an Image to Guess', style: GoogleFonts.roboto(textStyle: 
      const TextStyle(fontWeight: FontWeight.w300, fontSize: 40)), 
        textAlign: TextAlign.center,),
      Expanded (
        child: ListView.builder(
            itemCount: gameProvider.images.length,
            itemBuilder: (context, index){
        return InkWell(
          child: Semantics(
            onLongPressHint: 'Guess this image on long press',
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: gameProvider.images[index],
            ),
          ),
          onLongPress: () {
          gameProvider.guessImageIndex = index;
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const ResultsScreen()),);
            });
            }
            ),
      )]),
   ); 


  }


}