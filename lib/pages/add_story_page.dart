
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';

class AddStoryPage extends StatefulWidget {
  const AddStoryPage({super.key});

  @override
  State<AddStoryPage> createState() => _AddStoryPageState();
}

class _AddStoryPageState extends State<AddStoryPage> {
  File? selectedImage;
  final ImagePicker picker = ImagePicker();

  void pickImage() async {
    XFile? selected = await picker.pickImage(source: ImageSource.gallery);

    if (selected != null) {
      setState(() {
        selectedImage = File(selected.path);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Add Story", style: TextStyle(color: Colors.white)),
        backgroundColor: Color(0xFF0B102B),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            InkWell(
              onTap: () {
                pickImage();
              },
              child: Container(
                width: 180,
                height: 180,
                decoration: BoxDecoration(
                  color: Color(0xFF151B3D),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: selectedImage == null
                    ? Icon(Icons.add_alert_outlined)
                    : Image.file(selectedImage!, fit: BoxFit.cover),
              ),
            ),

            SizedBox(height: 16),

            Text(
              "Choose from Gallery",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),

            Text(
              "Select a photo to share with your friends",
              style: TextStyle(fontSize: 13, color: Colors.white54),
              textAlign: TextAlign.center,
            ),

            SizedBox(height: 10),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: selectedImage == null
                    ? null
                    : () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text("Story shared successfully!")),
                        );
                        Navigator.pop(context,selectedImage);
                      },
                style: ElevatedButton.styleFrom(backgroundColor: Colors.purple),
                child: Text(
                  "Share Story",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
