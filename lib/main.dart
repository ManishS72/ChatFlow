import 'package:chatflow/screens/calls_screen.dart';
import 'package:chatflow/screens/chat_screen.dart';
import 'package:chatflow/screens/contact_screen.dart';
import 'package:chatflow/screens/forgot_screen.dart';
import 'package:chatflow/screens/home_screen.dart';
import 'package:chatflow/screens/login_screen.dart';
import 'package:chatflow/screens/profile_screen.dart';
import 'package:chatflow/screens/signup_screen.dart';
import 'package:chatflow/screens/splash_screen.dart';
import 'package:chatflow/screens/story_viewer_screen.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform);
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
      home: SignupScreen(),
    );
  }
}
