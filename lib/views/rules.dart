import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:google_fonts/google_fonts.dart';

// Rules class which extends a StatefulWidget
class Rules extends StatefulWidget {
  
  // Constructor for Rules
  const Rules({super.key});

  // createState which returns a RulesState
  @override 
  RulesState createState() => RulesState();

}

// RulesState which extends State<Rules>
class RulesState extends State<Rules> {

  // to store content of rules.txt
  String rules = '';

  // Fetches contents of rules.txt as a String and sets State 
  // to have rules be the fetched value
  fetchFileData() async{
    String responseText;
    responseText = await rootBundle.loadString('assets/rules.txt');

    setState(() {
      rules = responseText;
    });
  }

  // itit state by fetching data from the rules file
  @override
  void initState() {
    super.initState();
    fetchFileData();
  }

  // Builds the Rules state.
  // Returns a scaffold with title Rules and the body as the text
  // from the rules.txt file in assets
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(backgroundColor: Colors.white,
        title:  Text('Rules', style: GoogleFonts.roboto(textStyle: 
              const TextStyle(fontWeight: FontWeight.w200, fontSize: 40))),
        leadingWidth: 0,
        leading: const SizedBox.shrink(),
      ),
      body: SingleChildScrollView(
        child: Center(child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Text(rules, style: GoogleFonts.roboto(textStyle: 
              const TextStyle(fontWeight: FontWeight.w300, fontSize: 20))),
        )),
      )
    );
  }
}