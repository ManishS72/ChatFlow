import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'chat_screen.dart';

class ContactScreen extends StatefulWidget {
  ContactScreen({super.key});

  @override
  State<ContactScreen> createState() => _ContactScreenState();
}

class _ContactScreenState extends State<ContactScreen> {
  TextEditingController searchController = TextEditingController();

  String searchQuery = '';

  Color backgroundColor = Color(0xFF0B102B);
  Color cardColor = Color(0xFF171D40);
  Color primaryColor = Color(0xFF7C4DFF);

  User? get currentUser => FirebaseAuth.instance.currentUser;

  void clearSearch() {
    searchController.clear();

    setState(() {
      searchQuery = '';
    });
  }

  void openChat(String uid, String name) {
    if (uid.isEmpty || currentUser == null) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ChatScreen(receiverId: uid, receiverName: name),
      ),
    );
  }

  @override
  void dispose() {
    searchController.dispose();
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
            'Please login to view contacts',
            style: TextStyle(color: Colors.white70),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: backgroundColor,

      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,
        title: Text(
          'Contacts',
          style: TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: clearSearch,
            icon: Icon(Icons.refresh_rounded, color: primaryColor),
            tooltip: 'Clear Search',
          ),
        ],
      ),

      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.all(20),
              child: TextField(
                controller: searchController,
                onChanged: (value) {
                  setState(() {
                    searchQuery = value.toLowerCase().trim();
                  });
                },
                style: TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Search contacts...',
                  hintStyle: TextStyle(color: Colors.white54),
                  prefixIcon: Icon(Icons.search, color: primaryColor),
                  suffixIcon: searchQuery.isNotEmpty
                      ? IconButton(
                          onPressed: clearSearch,
                          icon: Icon(Icons.close, color: Colors.white54),
                        )
                      : null,
                  filled: true,
                  fillColor: cardColor,
                  contentPadding: EdgeInsets.symmetric(vertical: 16),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),

            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Text(
                    'All Contacts',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Spacer(),
                  Icon(Icons.people_alt_rounded, color: primaryColor),
                ],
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
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.cloud_off_rounded,
                              color: Colors.white54,
                              size: 45,
                            ),
                            SizedBox(height: 15),
                            Text(
                              'Failed to load contacts',
                              style: TextStyle(color: Colors.white70),
                            ),
                          ],
                        ),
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
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.people_outline,
                            color: Colors.white38,
                            size: 55,
                          ),
                          SizedBox(height: 12),
                          Text(
                            'No contacts available',
                            style: TextStyle(color: Colors.white60),
                          ),
                        ],
                      ),
                    );
                  }

                  List<QueryDocumentSnapshot<Map<String, dynamic>>> contacts =
                      snapshot.data!.docs.where((doc) {
                        Map<String, dynamic> data = doc.data();

                        String uid = (data['uid'] ?? doc.id).toString();

                        if (uid == user.uid) return false;

                        String name = (data['fullName'] ?? '').toString();

                        String email = (data['email'] ?? '').toString();

                        return name.toLowerCase().contains(searchQuery) ||
                            email.toLowerCase().contains(searchQuery);
                      }).toList();

                  if (contacts.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.search_off_rounded,
                            color: Colors.white38,
                            size: 50,
                          ),
                          SizedBox(height: 12),
                          Text(
                            searchQuery.isNotEmpty
                                ? 'No matching contacts found'
                                : 'No other users registered',
                            style: TextStyle(color: Colors.white60),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    itemCount: contacts.length,

                    itemBuilder: (context, index) {
                      Map<String, dynamic> data = contacts[index].data();

                      String uid = (data['uid'] ?? contacts[index].id)
                          .toString();

                      String name = (data['fullName'] ?? 'ChatFlow User')
                          .toString();

                      String email = (data['email'] ?? '').toString();

                      return Container(
                        margin: EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: cardColor,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.white.withAlpha(10)),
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
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),

                            subtitle: Text(
                              email,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white60,
                                fontSize: 12,
                              ),
                            ),

                            trailing: Icon(
                              Icons.message_rounded,
                              color: primaryColor,
                            ),

                            onTap: () {
                              openChat(uid, name);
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
