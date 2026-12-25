import 'package:chatflow/pages/add_story_page.dart';
import 'package:chatflow/screens/chat_screen.dart';
import 'package:chatflow/screens/forgot_screen.dart';
import 'package:chatflow/screens/home_screen.dart';
import 'package:chatflow/screens/login_screen.dart';
import 'package:chatflow/screens/signup_screen.dart';
import 'package:chatflow/screens/splash_screen.dart';
import 'package:chatflow/screens/story_viewer_screen.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

void main(){

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorScheme: .fromSeed(seedColor: Colors.deepPurple)),
      home: HomeScreen()
    );
  }
}
