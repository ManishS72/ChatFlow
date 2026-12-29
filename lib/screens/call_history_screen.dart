import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CallHistoryScreen extends StatefulWidget {
  CallHistoryScreen({super.key});

  @override
  State<CallHistoryScreen> createState() => _CallHistoryScreenState();
}

class _CallHistoryScreenState extends State<CallHistoryScreen> {
  Color backgroundColor = Color(0xFF0B102B);
  Color cardColor = Color(0xFF171D40);
  Color primaryColor = Color(0xFF7C4DFF);

  FirebaseAuth auth = FirebaseAuth.instance;
  FirebaseFirestore firestore = FirebaseFirestore.instance;

  TextEditingController searchController = TextEditingController();

  String searchQuery = '';

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // GET CALL HISTORY
  Stream<QuerySnapshot<Map<String, dynamic>>> getCallHistory() {
    User? user = auth.currentUser;

    if (user == null) {
      return const Stream.empty();
    }

    return firestore
        .collection('calls')
        .where('participants', arrayContains: user.uid)
        .snapshots();
  }

  // GET OTHER USER NAME
  String getOtherUserName(Map<String, dynamic> data, String currentUserId) {
    if (data['callerId'] == currentUserId) {
      return (data['receiverName'] ?? 'Unknown User').toString();
    }

    return (data['callerName'] ?? 'Unknown User').toString();
  }

  // GET CALL TYPE
  String getCallType(Map<String, dynamic> data, String currentUserId) {
    if (data['status'] == 'rejected') {
      return 'Missed Call';
    }

    if (data['callerId'] == currentUserId) {
      return 'Outgoing Call';
    }

    return 'Incoming Call';
  }

  // CALL ICON
  IconData getCallIcon(String type) {
    if (type == 'Outgoing Call') {
      return Icons.call_made_rounded;
    }

    if (type == 'Incoming Call') {
      return Icons.call_received_rounded;
    }

    return Icons.call_missed_rounded;
  }

  // CALL COLOR
  Color getCallColor(String type) {
    if (type == 'Missed Call') {
      return Colors.redAccent;
    }

    if (type == 'Outgoing Call') {
      return Colors.greenAccent;
    }

    return Colors.blueAccent;
  }

  // FORMAT DATE
  String formatDate(dynamic timestamp) {
    if (timestamp is! Timestamp) {
      return 'Date unavailable';
    }

    DateTime date = timestamp.toDate();
    DateTime now = DateTime.now();

    DateTime today = DateTime(now.year, now.month, now.day);

    DateTime callDate = DateTime(date.year, date.month, date.day);

    int difference = today.difference(callDate).inDays;

    String time =
        '${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}';

    if (difference == 0) {
      return 'Today, $time';
    }

    if (difference == 1) {
      return 'Yesterday, $time';
    }

    return '${date.day}/${date.month}/${date.year}, $time';
  }

  @override
  Widget build(BuildContext context) {
    User? currentUser = auth.currentUser;

    if (currentUser == null) {
      return Scaffold(
        backgroundColor: backgroundColor,
        body: Center(
          child: Text(
            'Please login to view call history',
            style: TextStyle(color: Colors.white),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: backgroundColor,

      appBar: AppBar(
        backgroundColor: backgroundColor,
        title: Text(
          'Calls',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),

      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: TextField(
              controller: searchController,
              style: TextStyle(color: Colors.white),

              onChanged: (value) {
                setState(() {
                  searchQuery = value.toLowerCase().trim();
                });
              },

              decoration: InputDecoration(
                hintText: 'Search calls...',
                hintStyle: TextStyle(color: Colors.white54),
                prefixIcon: Icon(Icons.search, color: Colors.white54),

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
          ),

          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: getCallHistory(),

              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(
                    child: CircularProgressIndicator(color: primaryColor),
                  );
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: Text(
                        'Unable to load call history.\n${snapshot.error}',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white70),
                      ),
                    ),
                  );
                }

                List<QueryDocumentSnapshot<Map<String, dynamic>>> documents =
                    snapshot.data?.docs.toList() ?? [];

                documents.sort((a, b) {
                  dynamic aTime = a.data()['createdAt'];
                  dynamic bTime = b.data()['createdAt'];

                  DateTime aDate = aTime is Timestamp
                      ? aTime.toDate()
                      : DateTime.fromMillisecondsSinceEpoch(0);

                  DateTime bDate = bTime is Timestamp
                      ? bTime.toDate()
                      : DateTime.fromMillisecondsSinceEpoch(0);

                  return bDate.compareTo(aDate);
                });

                List<QueryDocumentSnapshot<Map<String, dynamic>>>
                filteredCalls = documents.where((doc) {
                  Map<String, dynamic> data = doc.data();

                  String name = getOtherUserName(
                    data,
                    currentUser.uid,
                  ).toLowerCase();

                  String type = getCallType(
                    data,
                    currentUser.uid,
                  ).toLowerCase();

                  return name.contains(searchQuery) ||
                      type.contains(searchQuery);
                }).toList();

                if (filteredCalls.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.call_outlined,
                          size: 65,
                          color: Colors.white.withValues(alpha: 0.3),
                        ),

                        SizedBox(height: 15),

                        Text(
                          searchQuery.isNotEmpty
                              ? 'No matching calls found'
                              : 'No call history yet',
                          style: TextStyle(color: Colors.white70, fontSize: 16),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  itemCount: filteredCalls.length,

                  itemBuilder: (context, index) {
                    Map<String, dynamic> data = filteredCalls[index].data();

                    String name = getOtherUserName(data, currentUser.uid);

                    String type = getCallType(data, currentUser.uid);

                    String date = formatDate(data['createdAt']);

                    Color color = getCallColor(type);

                    return Container(
                      margin: EdgeInsets.only(bottom: 12),
                      padding: EdgeInsets.all(14),

                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(16),
                      ),

                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 25,
                            backgroundColor: primaryColor,
                            child: Text(
                              name.isNotEmpty ? name[0].toUpperCase() : 'U',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 20,
                              ),
                            ),
                          ),

                          SizedBox(width: 13),

                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 16,
                                  ),
                                ),

                                SizedBox(height: 6),

                                Row(
                                  children: [
                                    Icon(
                                      getCallIcon(type),
                                      color: color,
                                      size: 17,
                                    ),

                                    SizedBox(width: 6),

                                    Text(
                                      type,
                                      style: TextStyle(
                                        color: color,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),

                                SizedBox(height: 5),

                                Text(
                                  date,
                                  style: TextStyle(
                                    color: Colors.white54,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          Icon(
                            Icons.call_rounded,
                            color: primaryColor,
                            size: 22,
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
