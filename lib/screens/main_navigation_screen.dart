import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'home_screen.dart';
import 'chat_screen.dart';
import 'call_history_screen.dart';
import 'contact_screen.dart';
import 'profile_screen.dart';
import 'updates_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  final Color backgroundColor = Color(0xFF0B102B);
  final Color cardColor = Color(0xFF171D40);
  final Color primaryColor = Color(0xFF7C4DFF);

  int selectedIndex = 0;

  late final List<Widget> screens = [
    recentChatsScreen(),
    UpdatesScreen(),
    CallHistoryScreen(),
    ContactScreen(),
    ProfileScreen(),
  ];

  Widget recentChatsScreen() {
    User? user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return Center(
        child: Text(
          'Please login first',
          style: TextStyle(color: Colors.white70),
        ),
      );
    }

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        title: Text(
          'Recent Chats',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('chats')
            .where('participants', arrayContains: user.uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Unable to load chats',
                style: TextStyle(color: Colors.white70),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: CircularProgressIndicator(color: primaryColor),
            );
          }

          List<QueryDocumentSnapshot<Map<String, dynamic>>> chats =
              snapshot.data?.docs ?? [];

          chats.sort((a, b) {
            Timestamp? timeA = a.data()['lastMessageAt'] as Timestamp?;
            Timestamp? timeB = b.data()['lastMessageAt'] as Timestamp?;

            return (timeB?.millisecondsSinceEpoch ?? 0)
                .compareTo(timeA?.millisecondsSinceEpoch ?? 0);
          });

          if (chats.isEmpty) {
            return Center(
              child: Text(
                'No conversations yet. Start chatting from Home!',
                style: TextStyle(color: Colors.white60),
                textAlign: TextAlign.center,
              ),
            );
          }

          return ListView.builder(
            padding: EdgeInsets.all(16),
            itemCount: chats.length,
            itemBuilder: (context, index) {
              Map<String, dynamic> data = chats[index].data();

              List participants = data['participants'] ?? [];

              String receiverId = participants
                  .firstWhere(
                    (id) => id.toString() != user.uid,
                    orElse: () => '',
                  )
                  .toString();

              Map<String, dynamic> names =
                  Map<String, dynamic>.from(data['participantNames'] ?? {});

              String receiverName =
                  (names[receiverId] ?? 'ChatFlow User').toString();

              String lastMessage =
                  (data['lastMessage'] ?? 'Start conversation').toString();

              Timestamp? timestamp = data['lastMessageAt'] as Timestamp?;

              String time = '';

              if (timestamp != null) {
                DateTime date = timestamp.toDate();
                int hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
                String minute = date.minute.toString().padLeft(2, '0');
                String period = date.hour >= 12 ? 'PM' : 'AM';
                time = '$hour:$minute $period';
              }

              return Container(
                margin: EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ListTile(
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  leading: CircleAvatar(
                    backgroundColor: primaryColor,
                    child: Text(
                      receiverName.isNotEmpty
                          ? receiverName[0].toUpperCase()
                          : 'U',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                  title: Text(
                    receiverName,
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    lastMessage,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: Colors.white60),
                  ),
                  trailing: Text(
                    time,
                    style: TextStyle(color: Colors.white54, fontSize: 11),
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ChatScreen(
                          receiverId: receiverId,
                          receiverName: receiverName,
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }

  void onItemTapped(int index) {
    setState(() {
      selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: IndexedStack(
        index: selectedIndex,
        children: screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: cardColor,
          border: Border(
            top: BorderSide(
              color: Color(0xFF292F55),
              width: 0.5,
            ),
          ),
        ),
        child: SafeArea(
          top: false,
          child: BottomNavigationBar(
            currentIndex: selectedIndex,
            onTap: onItemTapped,
            backgroundColor: cardColor,
            selectedItemColor: primaryColor,
            unselectedItemColor: Colors.white54,
            type: BottomNavigationBarType.fixed,
            elevation: 0,
            showSelectedLabels: true,
            showUnselectedLabels: true,
            selectedFontSize: 11,
            unselectedFontSize: 11,
            items: [
              BottomNavigationBarItem(
                icon: Icon(Icons.home_outlined),
                activeIcon: Icon(Icons.home_rounded),
                label: 'Home',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.donut_large_rounded),
                activeIcon: Icon(Icons.donut_large),
                label: 'Updates',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.call_outlined),
                activeIcon: Icon(Icons.call_rounded),
                label: 'Calls',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.people_outline_rounded),
                activeIcon: Icon(Icons.people_rounded),
                label: 'Contacts',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.person_outline_rounded),
                activeIcon: Icon(Icons.person_rounded),
                label: 'Profile',
              ),
            ],
          ),
        ),
      ),
    );
  }
}





