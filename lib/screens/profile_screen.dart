import 'dart:io';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Color backgroundColor = Color(0xFF0B102B);
  Color cardColor = Color(0xFF171D40);
  Color primaryColor = Color(0xFF7C4DFF);

  final ImagePicker imagePicker = ImagePicker();

  bool isUploading = false;

  User? get currentUser => FirebaseAuth.instance.currentUser;

  // PICK AND UPLOAD PROFILE IMAGE
  Future<void> changeProfilePicture() async {
    if (isUploading) return;

    try {
      final XFile? image = await imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      if (image == null || !mounted) return;

      User? user = currentUser;

      if (user == null) return;

      setState(() {
        isUploading = true;
      });

      File imageFile = File(image.path);

      Reference storageReference = FirebaseStorage.instance
          .ref()
          .child('profile_images')
          .child(user.uid)
          .child('profile.jpg');

      await storageReference.putFile(
        imageFile,
        SettableMetadata(contentType: 'image/jpeg'),
      );

      String imageUrl = await storageReference.getDownloadURL();

      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .update({
        'photoUrl': imageUrl,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      await user.updatePhotoURL(imageUrl);
      await user.reload();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Profile picture updated successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Profile picture upload failed: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isUploading = false;
        });
      }
    }
  }

  // LOGOUT
  Future<void> logout() async {
    try {
      await FirebaseAuth.instance.signOut();

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => LoginScreen()),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Logout failed: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  // EDIT PROFILE
  Future<void> showEditProfile(Map<String, dynamic> data) async {
    TextEditingController firstNameController = TextEditingController(
      text: data['firstName'] ?? '',
    );

    TextEditingController lastNameController = TextEditingController(
      text: data['lastName'] ?? '',
    );

    bool isSaving = false;

    try {
      await showDialog(
        context: context,
        builder: (dialogContext) {
          return StatefulBuilder(
            builder: (context, setDialogState) {
              return AlertDialog(
                backgroundColor: cardColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                title: Text(
                  'Edit Profile',
                  style: TextStyle(color: Colors.white),
                ),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: firstNameController,
                      style: TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        labelText: 'First Name',
                        labelStyle: TextStyle(color: Colors.white60),
                        filled: true,
                        fillColor: backgroundColor,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    SizedBox(height: 15),
                    TextField(
                      controller: lastNameController,
                      style: TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        labelText: 'Last Name',
                        labelStyle: TextStyle(color: Colors.white60),
                        filled: true,
                        fillColor: backgroundColor,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: isSaving
                        ? null
                        : () {
                            Navigator.pop(dialogContext);
                          },
                    child: Text('Cancel'),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                    ),
                    onPressed: isSaving
                        ? null
                        : () async {
                            String firstName =
                                firstNameController.text.trim();

                            String lastName =
                                lastNameController.text.trim();

                            if (firstName.isEmpty || lastName.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Please enter your full name'),
                                ),
                              );
                              return;
                            }

                            User? user = currentUser;

                            if (user == null) return;

                            setDialogState(() {
                              isSaving = true;
                            });

                            try {
                              await FirebaseFirestore.instance
                                  .collection('users')
                                  .doc(user.uid)
                                  .update({
                                'firstName': firstName,
                                'lastName': lastName,
                                'fullName': '$firstName $lastName',
                                'updatedAt':
                                    FieldValue.serverTimestamp(),
                              });

                              await user.updateDisplayName(
                                '$firstName $lastName',
                              );

                              if (!dialogContext.mounted) return;

                              Navigator.pop(dialogContext);

                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Profile updated successfully',
                                    ),
                                  ),
                                );
                              }
                            } catch (e) {
                              setDialogState(() {
                                isSaving = false;
                              });

                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Profile update failed: $e'),
                                ),
                              );
                            }
                          },
                    child: isSaving
                        ? SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : Text(
                            'Save',
                            style: TextStyle(color: Colors.white),
                          ),
                  ),
                ],
              );
            },
          );
        },
      );
    } finally {
      firstNameController.dispose();
      lastNameController.dispose();
    }
  }

  // PROFILE ITEM
  Widget profileItem({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: 15),
      padding: EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          Icon(icon, color: primaryColor, size: 25),
          SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: Colors.white60,
                    fontSize: 12,
                  ),
                ),
                SizedBox(height: 6),
                SelectableText(
                  value,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // PROFILE PICTURE
  Widget profilePicture(String name, String photoUrl) {
    return Stack(
      children: [
        CircleAvatar(
          radius: 60,
          backgroundColor: primaryColor,
          backgroundImage:
              photoUrl.isNotEmpty ? NetworkImage(photoUrl) : null,
          child: photoUrl.isEmpty
              ? Text(
                  name.isNotEmpty ? name[0].toUpperCase() : 'U',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 45,
                    fontWeight: FontWeight.bold,
                  ),
                )
              : null,
        ),
        if (isUploading)
          Positioned.fill(
            child: CircleAvatar(
              radius: 60,
              backgroundColor: Colors.black54,
              child: CircularProgressIndicator(
                color: Colors.white,
              ),
            ),
          ),
        Positioned(
          bottom: 0,
          right: 0,
          child: GestureDetector(
            onTap: isUploading ? null : changeProfilePicture,
            child: CircleAvatar(
              radius: 20,
              backgroundColor: primaryColor,
              child: Icon(
                Icons.camera_alt,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    User? user = currentUser;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,
        title: Text(
          'My Profile',
          style: TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: user == null
          ? Center(
              child: Text(
                'Please login first',
                style: TextStyle(color: Colors.white),
              ),
            )
          : StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .doc(user.uid)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      'Failed to load profile',
                      style: TextStyle(color: Colors.white70),
                    ),
                  );
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(
                    child: CircularProgressIndicator(
                      color: primaryColor,
                    ),
                  );
                }

                if (!snapshot.hasData || !snapshot.data!.exists) {
                  return Center(
                    child: Text(
                      'Profile not found',
                      style: TextStyle(color: Colors.white70),
                    ),
                  );
                }

                Map<String, dynamic> data = snapshot.data!.data()!;

                String name =
                    (data['fullName'] ?? 'ChatFlow User').toString();

                String email =
                    (data['email'] ?? user.email ?? '').toString();

                String photoUrl =
                    (data['photoUrl'] ?? '').toString();

                dynamic createdAt = data['createdAt'];

                String joinedDate = 'Unknown';

                if (createdAt is Timestamp) {
                  DateTime date = createdAt.toDate();
                  joinedDate = '${date.day}/${date.month}/${date.year}';
                }

                return SingleChildScrollView(
                  padding: EdgeInsets.all(20),
                  child: Column(
                    children: [
                      SizedBox(height: 20),

                      profilePicture(name, photoUrl),

                      SizedBox(height: 20),

                      Text(
                        name,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 25,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      SizedBox(height: 8),

                      Text(
                        email,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white60,
                          fontSize: 14,
                        ),
                      ),

                      SizedBox(height: 35),

                      profileItem(
                        icon: Icons.person_outline,
                        title: 'Full Name',
                        value: name,
                      ),

                      profileItem(
                        icon: Icons.email_outlined,
                        title: 'Email Address',
                        value: email,
                      ),

                      profileItem(
                        icon: Icons.fingerprint,
                        title: 'User ID',
                        value: user.uid,
                      ),

                      profileItem(
                        icon: Icons.calendar_month_outlined,
                        title: 'Joined ChatFlow',
                        value: joinedDate,
                      ),

                      SizedBox(height: 10),

                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            showEditProfile(data);
                          },
                          icon: Icon(
                            Icons.edit,
                            color: Colors.white,
                          ),
                          label: Text(
                            'Edit Profile',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),
                        ),
                      ),

                      SizedBox(height: 15),

                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: OutlinedButton.icon(
                          onPressed: logout,
                          icon: Icon(
                            Icons.logout,
                            color: Colors.redAccent,
                          ),
                          label: Text(
                            'Logout',
                            style: TextStyle(
                              color: Colors.redAccent,
                              fontSize: 16,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: Colors.redAccent),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),
                        ),
                      ),

                      SizedBox(height: 25),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
