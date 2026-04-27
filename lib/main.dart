import 'package:flutter/material.dart';
import 'package:resume_builder/home_screen.dart';
import 'package:resume_builder/multistep_from.dart';
import 'home_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Resume Builder',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Color(0xFF003366)),
        useMaterial3: true,
      ),
      home: MultistepFrom(),
    );
  }
}

