import 'dart:async';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'login_screen.dart';
import 'chat_screen.dart';
import 'calls_screen.dart';

class HomeScreen extends StatefulWidget {
  HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Color backgroundColor = Color(0xFF0B102B);
  Color cardColor = Color(0xFF171D40);
  Color primaryColor = Color(0xFF7C4DFF);

  TextEditingController searchController = TextEditingController();

  String searchQuery = '';

  User? get currentUser => FirebaseAuth.instance.currentUser;

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>?
  incomingCallSubscription;

  bool showingIncomingCall = false;
  Set<String> handledCallIds = {};

  @override
  void initState() {
    super.initState();
    listenIncomingCalls();
  }

  // INCOMING CALL LISTENER
  void listenIncomingCalls() {
    User? user = currentUser;

    if (user == null) return;

    incomingCallSubscription = FirebaseFirestore.instance
        .collection('calls')
        .where('receiverId', isEqualTo: user.uid)
        .where('status', isEqualTo: 'ringing')
        .snapshots()
        .listen(
          (snapshot) {
            if (!mounted || snapshot.docs.isEmpty) return;

            if (showingIncomingCall) return;

            for (var call in snapshot.docs) {
              if (handledCallIds.contains(call.id)) continue;

              handledCallIds.add(call.id);

              Map<String, dynamic> data = call.data();

              showIncomingCallDialog(
                callId: call.id,
                callerName: (data['callerName'] ?? 'ChatFlow User').toString(),
              );

              break;
            }
          },
          onError: (error) {
            debugPrint('Incoming call listener error: $error');
          },
        );
  }

  // INCOMING CALL DIALOG
  Future<void> showIncomingCallDialog({
    required String callId,
    required String callerName,
  }) async {
    if (!mounted || showingIncomingCall) return;

    showingIncomingCall = true;

    bool? result;

    try {
      result = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return AlertDialog(
            backgroundColor: cardColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),

            title: Text(
              'Incoming Voice Call',
              style: TextStyle(color: Colors.white),
            ),

            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 35,
                  backgroundColor: primaryColor,
                  child: Icon(Icons.call, color: Colors.white, size: 30),
                ),

                SizedBox(height: 15),

                Text(
                  '$callerName is calling you',
                  style: TextStyle(color: Colors.white70),
                  textAlign: TextAlign.center,
                ),
              ],
            ),

            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext, false);
                },
                child: Text(
                  'Reject',
                  style: TextStyle(color: Colors.redAccent),
                ),
              ),

              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),

                onPressed: () {
                  Navigator.pop(dialogContext, true);
                },

                icon: Icon(Icons.call),
                label: Text('Accept'),
              ),
            ],
          );
        },
      );
    } catch (e) {
      debugPrint('Incoming call dialog error: $e');
    }

    if (!mounted) return;

    try {
      DocumentReference callRef = FirebaseFirestore.instance
          .collection('calls')
          .doc(callId);

      DocumentSnapshot callSnapshot = await callRef.get();

      if (!callSnapshot.exists) return;

      Map<String, dynamic> callData =
          callSnapshot.data() as Map<String, dynamic>;

      if (callData['status'] != 'ringing') return;

      if (result == true) {
        await callRef.update({
          'status': 'accepted',
          'acceptedAt': FieldValue.serverTimestamp(),
        });

        if (!mounted) return;

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                CallScreen(userName: callerName, callId: callId),
          ),
        );
      } else {
        await callRef.update({
          'status': 'rejected',
          'endedAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      debugPrint('Call action failed: $e');
    } finally {
      showingIncomingCall = false;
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

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Logout failed: $e')));
    }
  }

  @override
  void dispose() {
    searchController.dispose();
    incomingCallSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    User? user = currentUser;

    if (user == null) {
      return Scaffold(
        backgroundColor: backgroundColor,
        body: Center(
          child: Text(
            'Please login first',
            style: TextStyle(color: Colors.white),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: backgroundColor,

      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,

        title: Row(
          children: [
            Icon(Icons.chat_bubble_rounded, color: primaryColor, size: 28),

            SizedBox(width: 10),

            Text(
              'ChatFlow',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 22,
              ),
            ),
          ],
        ),

        actions: [
          IconButton(
            onPressed: logout,
            icon: Icon(Icons.logout_rounded, color: Colors.white70),
            tooltip: 'Logout',
          ),
        ],
      ),

      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.all(20),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Welcome to ChatFlow 👋',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  SizedBox(height: 8),

                  Text(
                    'Connect and chat with your friends',
                    style: TextStyle(color: Colors.white60, fontSize: 14),
                  ),

                  SizedBox(height: 25),

                  TextField(
                    controller: searchController,

                    onChanged: (value) {
                      setState(() {
                        searchQuery = value.toLowerCase().trim();
                      });
                    },

                    style: TextStyle(color: Colors.white),

                    decoration: InputDecoration(
                      hintText: 'Search people...',
                      hintStyle: TextStyle(color: Colors.white54),

                      prefixIcon: Icon(Icons.search, color: primaryColor),

                      suffixIcon: searchQuery.isNotEmpty
                          ? IconButton(
                              onPressed: () {
                                searchController.clear();

                                setState(() {
                                  searchQuery = '';
                                });
                              },
                              icon: Icon(Icons.close, color: Colors.white54),
                            )
                          : null,

                      filled: true,
                      fillColor: cardColor,

                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),

              child: Text(
                'People on ChatFlow',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            SizedBox(height: 15),

            Expanded(
              child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: FirebaseFirestore.instance
                    .collection('users')
                    .snapshots(),

                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Center(
                      child: Text(
                        'Something went wrong',
                        style: TextStyle(color: Colors.white70),
                      ),
                    );
                  }

                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(
                      child: CircularProgressIndicator(color: primaryColor),
                    );
                  }

                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return Center(
                      child: Text(
                        'No users found',
                        style: TextStyle(color: Colors.white60),
                      ),
                    );
                  }

                  List<QueryDocumentSnapshot<Map<String, dynamic>>> users =
                      snapshot.data!.docs.where((doc) {
                        Map<String, dynamic> data = doc.data();

                        String uid = (data['uid'] ?? doc.id).toString();

                        if (uid == user.uid) return false;

                        String name = (data['fullName'] ?? '').toString();

                        String email = (data['email'] ?? '').toString();

                        return name.toLowerCase().contains(searchQuery) ||
                            email.toLowerCase().contains(searchQuery);
                      }).toList();

                  if (users.isEmpty) {
                    return Center(
                      child: Text(
                        'No matching users found',
                        style: TextStyle(color: Colors.white60),
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: EdgeInsets.symmetric(horizontal: 20),

                    itemCount: users.length,

                    itemBuilder: (context, index) {
                      Map<String, dynamic> data = users[index].data();

                      String uid = (data['uid'] ?? users[index].id).toString();

                      String name = (data['fullName'] ?? 'ChatFlow User')
                          .toString();

                      String email = (data['email'] ?? '').toString();

                      return Container(
                        margin: EdgeInsets.only(bottom: 12),

                        decoration: BoxDecoration(
                          color: cardColor,
                          borderRadius: BorderRadius.circular(16),
                        ),

                        child: Material(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(16),

                          child: ListTile(
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 15,
                              vertical: 8,
                            ),

                            leading: CircleAvatar(
                              radius: 25,
                              backgroundColor: primaryColor,

                              child: Text(
                                name.isNotEmpty ? name[0].toUpperCase() : 'U',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),

                            title: Text(
                              name,
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),

                            subtitle: Text(
                              email,
                              style: TextStyle(
                                color: Colors.white60,
                                fontSize: 12,
                              ),
                            ),

                            trailing: Icon(
                              Icons.chat_rounded,
                              color: primaryColor,
                            ),

                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ChatScreen(
                                    receiverId: uid,
                                    receiverName: name,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
