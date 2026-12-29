import 'package:flutter/material.dart';
import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    Future.delayed(const Duration(seconds: 3), () {
      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(color: Color(0xFF0B102B)),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Icon(Icons.chat_bubble_rounded, size: 90, color: Colors.purple),

              const SizedBox(height: 20),
                
             RichText(text: TextSpan(
              children: [
                TextSpan(
                  text:"Chat",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize:32,
                  ),
                ),
                TextSpan(
                  text:"Flow",
                  style: TextStyle(
                    color: Colors.purple,
                    fontSize:32,
                    fontWeight: FontWeight.bold,
                  )
                )
              ],
             ),
            ),

             SizedBox(height: 10),

               Text(
                "Connect. Chat, Share",
                style: TextStyle(color: Colors.grey, fontSize: 16),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
