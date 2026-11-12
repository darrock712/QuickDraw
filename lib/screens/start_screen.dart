import 'package:flutter/material.dart';
import 'package:cse340_final/views/rules.dart';
import 'package:cse340_final/screens/image_screen.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:ui'as ui;


// Class for StartScreen extends StatelessWidget
class StartScreen extends StatelessWidget {

  // Constructor for StartScreen
  const StartScreen({super.key});

 
  // Build method for drawing Screen app, displaying the title, info and play button, 
  // and the starting display of a copied cat
  // Parameters:
  //   - BuildContext context
  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
      
        // Displays background for the screen
        backgroundColor: Colors.transparent,
            appBar: AppBar(
              backgroundColor: Colors.white,
              title:  Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column( crossAxisAlignment: CrossAxisAlignment.start,children: [
      
                  // Displays the title in gradient style colored based off of the rainbow
                  Text('Copycat Canvas', style: GoogleFonts.roboto(textStyle: TextStyle(fontSize: 40, fontWeight: FontWeight.w300, 
                            foreground: Paint()
                          ..shader = ui.Gradient.linear(
                            const Offset(0, 20),
                            const Offset(150, 20),
                            <Color>[Colors.red,Colors.orange, Colors.yellow, Colors.green, Colors.blue, Colors.purple],
                            <double> [0.0, 0.2, 0.4, 0.6, 0.8, 1.0])),),),
      
                // Displays a helpful tip for the user
                Text('Click on the "Info" button to learn how to play!', style: GoogleFonts.roboto(textStyle: 
                const TextStyle(fontWeight: FontWeight.w300, fontSize: 15))),
                ],
                ),
                ),
              toolbarHeight: 90,
              leadingWidth: 0,
              leading: const SizedBox.shrink()
            ),
      
            // Displays rules drawer
            drawer: const Drawer(
              child: Rules(),
            ),
      
            // Displays the central picture of the start screen (a copied cat)
            body: Builder(
              builder: (context) {
                return Semantics(
                  image: true,
                  label: 'Brown and white cat looking up at viewer with black squiggly tracing on top',
                  child: Container(
                    decoration: const BoxDecoration(
                      border: Border(
                        top: BorderSide(width: 1, color: Colors.white),
                        left: BorderSide(width: 20, color: Colors.white),
                        right: BorderSide(width: 20, color: Colors.white),
                        bottom: BorderSide(width: 20, color: Colors.white),
                      ),
                      image: DecorationImage(image: AssetImage('assets/startScreenBkgd.jpg'),
                    fit: BoxFit.cover))
                    ,
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: Row(
                        children: [
      
                          // Displays the information button
                          Expanded(child: IconButton(
                            iconSize: 90,
                            icon: const Icon(
                              Icons.info_outline,
                              semanticLabel: 'Info',
                              color: Colors.white,
                            ),
                            onPressed: () {
                              Scaffold.of(context).openDrawer();
                            },
                            ),
                          ),
                          const Expanded( child: SizedBox()), 
      
                          // Displays the play button  
                          Expanded(child: IconButton(
                            iconSize: 120,
                            icon: const Icon(
                              Icons.play_arrow_outlined,
                              semanticLabel: 'Play',
                              color: Colors.white,),
                            onPressed: (){
                              Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const ImageScreen()),);
                            }, 
                            ),
                          ),
                        ],)
                      ),
                  ),
                );
              }
            ),
      ),
    );
  }
}



