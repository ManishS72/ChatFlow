import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SignupScreen extends StatefulWidget {
  SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final formKey = GlobalKey<FormState>();

  final fnameController = TextEditingController();
  final lnameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final cpasswordController = TextEditingController();

  FirebaseAuth auth = FirebaseAuth.instance;
  FirebaseFirestore firestore = FirebaseFirestore.instance;

  bool isLoading = false;
  bool obscurePassword = true;
  bool obscureConfirmPassword = true;

  Color primaryColor = Color(0xFF7C4DFF);
  Color backgroundColor = Color(0xFF0B102B);
  Color cardColor = Color(0xFF171D40);

     void createAccount() async {
    if (!formKey.currentState!.validate()) {
      return;
    }

    if (isLoading) return;

    setState(() {
      isLoading = true;
    });

    try {
      String fname = fnameController.text.trim();
      String lname = lnameController.text.trim();
      String email = emailController.text.trim().toLowerCase();
      String password = passwordController.text;

      // Create Firebase Authentication account
      UserCredential credential = await auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      User? user = credential.user;

      if (user == null) {
        throw Exception('Account creation failed');
      }

      // Update user display name
      await user.updateDisplayName('$fname $lname');

      // Save user details in Firestore
      await firestore.collection('users').doc(user.uid).set({
        'uid': user.uid,
        'firstName': fname,
        'lastName': lname,
        'fullName': '$fname $lname',
        'email': email,
        'photoUrl': null,
        'isOnline': true,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Account created successfully!'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
    } on FirebaseAuthException catch (e) {
      String message = 'Account creation failed.';

      if (e.code == 'email-already-in-use') {
        message = 'Email is already registered.';
      } else if (e.code == 'weak-password') {
        message = 'Please choose a stronger password.';
      } else if (e.code == 'invalid-email') {
        message = 'Enter a valid email address.';
      } else if (e.code == 'network-request-failed') {
        message = 'Check your internet connection.';
      }

      showMessage(message);
    } on FirebaseException catch (e) {
      showMessage('Firestore error: ${e.message ?? e.code}');
    } catch (e) {
      showMessage('Something went wrong.');
      debugPrint('Signup error: $e');
    }

    if (mounted) {
      setState(() {
        isLoading = false;
      });
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.redAccent),
    );
  }

  Widget buildTextField({
    required String hint,
    required TextEditingController controller,
    required IconData icon,
    bool isPassword = false,
    bool isConfirmPassword = false,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    bool isObscured = false;

    if (isPassword) {
      isObscured = obscurePassword;
    } else if (isConfirmPassword) {
      isObscured = obscureConfirmPassword;
    }

    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: isObscured,
      validator: validator,
      enabled: !isLoading,
      style: TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.white54),
        prefixIcon: Icon(icon, color: primaryColor),
        suffixIcon: isPassword || isConfirmPassword
            ? IconButton(
                icon: Icon(
                  isObscured ? Icons.visibility_off : Icons.visibility,
                  color: Colors.white54,
                ),
                onPressed: () {
                  setState(() {
                    if (isPassword) {
                      obscurePassword = !obscurePassword;
                    } else {
                      obscureConfirmPassword = !obscureConfirmPassword;
                    }
                  });
                },
              )
            : null,
        filled: true,
        fillColor: cardColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: primaryColor, width: 1.5),
        ),
      ),
    );
  }

  Widget buildLabel(String label) {
    return Text(
      label,
      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
    );
  }

  @override
  void dispose() {
    fnameController.dispose();
    lnameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    cpasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(24),
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 30),

                Center(
                  child: Icon(
                    Icons.chat_bubble_rounded,
                    size: 65,
                    color: primaryColor,
                  ),
                ),

                SizedBox(height: 20),

                Center(
                  child: Text(
                    'Create Account',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),

                SizedBox(height: 8),

                Center(
                  child: Text(
                    'Join ChatFlow and connect with friends',
                    style: TextStyle(color: Colors.white60),
                  ),
                ),

                SizedBox(height: 35),

                buildLabel('First Name'),
                SizedBox(height: 8),

                buildTextField(
                  hint: 'Enter first name',
                  controller: fnameController,
                  icon: Icons.person_outline,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter first name';
                    }
                    return null;
                  },
                ),

                SizedBox(height: 18),

                buildLabel('Last Name'),
                SizedBox(height: 8),

                buildTextField(
                  hint: 'Enter last name',
                  controller: lnameController,
                  icon: Icons.person_outline,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter last name';
                    }
                    return null;
                  },
                ),

                SizedBox(height: 18),

                buildLabel('Email'),
                SizedBox(height: 8),

                buildTextField(
                  hint: 'Enter email address',
                  controller: emailController,
                  icon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter email';
                    }

                    if (!RegExp(
                      r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                    ).hasMatch(value.trim())) {
                      return 'Enter a valid email';
                    }

                    return null;
                  },
                ),

                SizedBox(height: 18),

                buildLabel('Password'),
                SizedBox(height: 8),

                buildTextField(
                  hint: 'Create password',
                  controller: passwordController,
                  icon: Icons.lock_outline,
                  isPassword: true,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter password';
                    }

                    if (value.length < 6) {
                      return 'Minimum 6 characters required';
                    }

                    return null;
                  },
                ),

                SizedBox(height: 18),

                buildLabel('Confirm Password'),
                SizedBox(height: 8),

                buildTextField(
                  hint: 'Confirm password',
                  controller: cpasswordController,
                  icon: Icons.lock_outline,
                  isConfirmPassword: true,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please confirm password';
                    }

                    if (value != passwordController.text) {
                      return 'Passwords do not match';
                    }

                    return null;
                  },
                ),

                SizedBox(height: 30),

                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : createAccount,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: isLoading
                        ? SizedBox(
                            height: 24,
                            width: 24,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2.5,
                            ),
                          )
                        : Text(
                            'Create Account',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),

                SizedBox(height: 20),

                Center(
                  child: TextButton(
                    onPressed: isLoading
                        ? null
                        : () {
                            Navigator.pushReplacementNamed(context, '/login');
                          },
                    child: Text(
                      'Already have an account? Login',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ),
                ),

                SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
