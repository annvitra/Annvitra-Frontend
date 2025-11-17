import 'package:annvitra/welcome_screen.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  runApp(const MyApp());
}

const Color primaryColor = Color(0xFF2E7D32);
const Color accentColor = Color(0xFFFFA726);

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return MaterialApp(
      title: 'Annvitra',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: primaryColor,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryColor,
          primary: primaryColor,
          secondary: accentColor,
          // ignore: deprecated_member_use
          background: Colors.grey[50],
        ),
        textTheme: GoogleFonts.poppinsTextTheme(textTheme).copyWith(
          displayLarge: GoogleFonts.poppins(
            textStyle: textTheme.displayLarge,
            fontWeight: FontWeight.bold,
          ),
          displayMedium: GoogleFonts.poppins(
            textStyle: textTheme.displayMedium,
            fontWeight: FontWeight.bold,
          ),
          headlineMedium: GoogleFonts.poppins(
            textStyle: textTheme.headlineMedium,
            fontWeight: FontWeight.w600,
          ),
          titleLarge: GoogleFonts.poppins(
            textStyle: textTheme.titleLarge,
            fontWeight: FontWeight.w600,
          ),
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: GoogleFonts.poppins(
            color: Colors.black87,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
          iconTheme: const IconThemeData(color: primaryColor),
        ),
       
        useMaterial3: true,
      ),
      home: const WelcomeScreen(),
    );
  }
}
