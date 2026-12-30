import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'calls_screen.dart';

class ChatScreen extends StatefulWidget {
  final String receiverId;
  final String receiverName;

  ChatScreen({super.key, required this.receiverId, required this.receiverName});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? messageStatusSubscription;
  Color backgroundColor = Color(0xFF0B102B);
  Color cardColor = Color(0xFF171D40);
  Color primaryColor = Color(0xFF7C4DFF);

  FirebaseAuth auth = FirebaseAuth.instance;
  FirebaseFirestore firestore = FirebaseFirestore.instance;

  TextEditingController messageController = TextEditingController();
  ScrollController scrollController = ScrollController();

  bool isSending = false;
  bool isCalling = false;

  User? get currentUser => auth.currentUser;

  String get chatId {
    List<String> ids = [currentUser!.uid, widget.receiverId];

    ids.sort();

    return ids.join('_');
  }

  DocumentReference<Map<String, dynamic>> get chatReference {
    return firestore.collection('chats').doc(chatId);
  }

  CollectionReference<Map<String, dynamic>> get messagesReference {
    return chatReference.collection('messages');
  }

  // START VOICE CALL
  Future<void> startVoiceCall() async {
    User? user = currentUser;

    if (user == null || isCalling) return;

    setState(() {
      isCalling = true;
    });

    String? callId;

    try {
      DocumentSnapshot userDoc = await firestore
          .collection('users')
          .doc(user.uid)
          .get();

      Map<String, dynamic> userData =
          userDoc.data() as Map<String, dynamic>? ?? {};

      String callerName =
          (userData['fullName'] ??
                  user.displayName ??
                  user.email ??
                  'ChatFlow User')
              .toString();

      DocumentReference callReference = firestore.collection('calls').doc();

      callId = callReference.id;

      await callReference.set({
        'callerId': user.uid,
        'callerName': callerName,
        'receiverId': widget.receiverId,
        'receiverName': widget.receiverName,
        'participants': [user.uid, widget.receiverId],
        'channelName': callReference.id,
        'status': 'ringing',
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => CallScreen(
            userName: widget.receiverName,
            callId: callReference.id,
          ),
        ),
      );
    } catch (e) {
      if (callId != null) {
        try {
          await firestore.collection('calls').doc(callId).update({
            'status': 'ended',
            'endedAt': FieldValue.serverTimestamp(),
          });
        } catch (error) {
          debugPrint('Call status update error: $error');
        }
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Unable to start call: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          isCalling = false;
        });
      }
    }
  }

  // SEND MESSAGE
  Future<void> sendMessage() async {
    User? user = currentUser;

    String message = messageController.text.trim();

    if (user == null || message.isEmpty || isSending) return;

    setState(() {
      isSending = true;
    });

    messageController.clear();

    try {
      DocumentSnapshot userDoc = await firestore
          .collection('users')
          .doc(user.uid)
          .get();

      Map<String, dynamic> userData =
          userDoc.data() as Map<String, dynamic>? ?? {};

      String currentUserName =
          (userData['fullName'] ??
                  user.displayName ??
                  user.email ??
                  'ChatFlow User')
              .toString();

      DocumentReference messageReference = messagesReference.doc();

      WriteBatch batch = firestore.batch();

      batch.set(messageReference, {
        'text': message,
        'senderId': user.uid,
        'receiverId': widget.receiverId,
        'status': 'sent',
        'createdAt': FieldValue.serverTimestamp(),
      });

      batch.set(chatReference, {
        'participants': [user.uid, widget.receiverId],
        'participantNames': {
          user.uid: currentUserName,
          widget.receiverId: widget.receiverName,
        },
        'lastMessage': message,
        'lastMessageAt': FieldValue.serverTimestamp(),
        'lastMessageSenderId': user.uid,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      await batch.commit();

      if (scrollController.hasClients) {
        scrollController.animateTo(
          0,
          duration: Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    } catch (e) {
      messageController.text = message;

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Message could not be sent: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }

    if (mounted) {
      setState(() {
        isSending = false;
      });
    }
  }

  // MESSAGE TIME
  String formatMessageTime(dynamic timestamp) {
    if (timestamp is! Timestamp) return '';

    DateTime date = timestamp.toDate();

    int hour = date.hour > 12
        ? date.hour - 12
        : date.hour == 0
        ? 12
        : date.hour;

    String minute = date.minute.toString().padLeft(2, '0');

    String period = date.hour >= 12 ? 'PM' : 'AM';

    return '$hour:$minute $period';
  }

  // MESSAGE BUBBLE
  Widget buildMessage(Map<String, dynamic> data, String currentUserId) {
    bool isMe = data['senderId'] == currentUserId;

    String message = (data['text'] ?? '').toString();
    String status = (data['status'] ?? 'sent').toString();

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        margin: EdgeInsets.symmetric(vertical: 5),
        padding: EdgeInsets.symmetric(horizontal: 15, vertical: 11),
        decoration: BoxDecoration(
          color: isMe ? primaryColor : cardColor,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(16),
            topRight: Radius.circular(16),
            bottomLeft: Radius.circular(isMe ? 16 : 3),
            bottomRight: Radius.circular(isMe ? 3 : 16),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              message,
              style: TextStyle(color: Colors.white, fontSize: 15, height: 1.4),
            ),
            SizedBox(height: 5),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  formatMessageTime(data['createdAt']),
                  style: TextStyle(color: Colors.white70, fontSize: 10),
                ),
                if (isMe) ...[
                  SizedBox(width: 4),
                  Icon(
                    status == 'read'
                        ? Icons.done_all_rounded
                        : status == 'delivered'
                            ? Icons.done_all_rounded
                            : Icons.done_rounded,
                    size: 15,
                    color: status == 'read'
                        ? Colors.lightBlueAccent
                        : Colors.white70,
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();

    User? user = currentUser;

    if (user != null) {
      messageStatusSubscription = messagesReference.snapshots().listen(
        (snapshot) async {
          for (var doc in snapshot.docs) {
            Map<String, dynamic> data = doc.data();

            if (data['receiverId'] == user.uid &&
                data['status'] != 'read') {
              await doc.reference.update({
                'status': 'read',
                'readAt': FieldValue.serverTimestamp(),
              });
            }
          }
        },
      );
    }
  }

  @override
  void dispose() {
    messageStatusSubscription?.cancel();
    messageController.dispose();
    scrollController.dispose();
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
        backgroundColor: cardColor,
        elevation: 0,
        titleSpacing: 0,
        title: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: primaryColor,
              child: Text(
                widget.receiverName.isNotEmpty
                    ? widget.receiverName[0].toUpperCase()
                    : 'U',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                widget.receiverName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: isCalling ? null : startVoiceCall,
            tooltip: 'Voice Call',
            icon: isCalling
                ? SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Icon(Icons.call_rounded, color: Colors.white),
          ),
          SizedBox(width: 8),
        ],
      ),

      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: messagesReference
                  .orderBy('createdAt', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  debugPrint('Messages error: ${snapshot.error}');

                  return Center(
                    child: Text(
                      'Unable to load messages',
                      style: TextStyle(color: Colors.white70),
                    ),
                  );
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(
                    child: CircularProgressIndicator(color: primaryColor),
                  );
                }

                List<QueryDocumentSnapshot<Map<String, dynamic>>> messages =
                    snapshot.data?.docs ?? [];

                if (messages.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.waving_hand_rounded,
                          color: Color(0xFF9B7BFF),
                          size: 50,
                        ),
                        SizedBox(height: 15),
                        Text(
                          'Start a conversation!',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Send your first message',
                          style: TextStyle(color: Colors.white60),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  controller: scrollController,
                  reverse: true,
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 15),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    return buildMessage(messages[index].data(), user.uid);
                  },
                );
              },
            ),
          ),

          Container(
            padding: EdgeInsets.fromLTRB(12, 10, 12, 15),
            color: cardColor,
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: messageController,
                      minLines: 1,
                      maxLines: 5,
                      style: TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: 'Type a message...',
                        hintStyle: TextStyle(color: Colors.white54),
                        filled: true,
                        fillColor: backgroundColor,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(25),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 10),
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: primaryColor,
                    child: IconButton(
                      onPressed: isSending ? null : sendMessage,
                      icon: isSending
                          ? SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : Icon(Icons.send_rounded, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}




