import 'dart:io';

import 'package:flutter/material.dart';

class StoryViewerScreen extends StatelessWidget {
  const StoryViewerScreen({
    super.key,
    required this.image,
    required this.username,
  });

  final File image;
  final String username;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,

      body: Stack(
        children: [
          Positioned.fill(child: Image.file(image, fit: BoxFit.cover)),
          Positioned(
            top: 40,
            left: 15,
            right: 15,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  children: [
                    Text(
                      username,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize:18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),

                Text(
                  "Just now",
                style: TextStyle(
                  color: Colors.white70,
                  fontSize:12,
                ),),

                SizedBox(width: 10),
                IconButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  icon: Icon(Icons.close),
                ),
              ],
            ),
          ),

          Positioned(
            bottom:25,
            left:15,
            right:15,
            child: TextField(
              decoration: InputDecoration(
                hintText:"Reply to story. . .",
                hintStyle: TextStyle(
                  color: Colors.white,
                ),
                suffixIcon: Icon(Icons.send),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
