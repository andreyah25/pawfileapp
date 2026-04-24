import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_fonts/google_fonts.dart';
import 'firebase_options.dart';
import 'pawfile_logo.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  //  Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const PawFileApp());
}

class PawFileApp extends StatelessWidget {
  const PawFileApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'PawFile',

      theme: ThemeData(
        textTheme: GoogleFonts.balsamiqSansTextTheme(),
        scaffoldBackgroundColor: const Color(0xFFFFFFFF),
      ),

      home: const PawLogo(),
    );
  }
}