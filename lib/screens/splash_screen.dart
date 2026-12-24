import 'package:flutter/material.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      body: SafeArea(
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            color: Color(0xFF0B102B),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(Icons.chat_bubble_rounded,
              size: 90,
              color: Colors.purple,
            ),

            SizedBox(height:20),

            Text(
              "ChatFlow",
              style: TextStyle(
                color: Colors.white,
                fontSize:32,
                fontWeight: FontWeight.bold,
              ),
            ),

            SizedBox(height:10),

            Text(
              "Connect. Chat, Share",
              style: TextStyle(
                color: Colors.grey,
                fontSize:16,
              ),
            ),
            ],
          ),
        ),
      ),
    );
  }
}