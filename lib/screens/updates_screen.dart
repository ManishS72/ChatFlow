import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../pages/add_story_page.dart';

class UpdatesScreen extends StatelessWidget {
  UpdatesScreen({super.key});

  final Color backgroundColor = Color(0xFF0B102B);
  final Color cardColor = Color(0xFF171D40);
  final Color primaryColor = Color(0xFF7C4DFF);

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return Scaffold(
        backgroundColor: backgroundColor,
        body: Center(
          child: Text(
            'Please login first',
            style: TextStyle(color: Colors.white70),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        foregroundColor: Colors.white,
        title: Text(
          'Updates',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('stories')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Unable to load stories',
                style: TextStyle(color: Colors.white70),
              ),
            );
          }

          if (!snapshot.hasData) {
            return Center(
              child: CircularProgressIndicator(color: primaryColor),
            );
          }

          final now = DateTime.now();

          final stories = snapshot.data!.docs.where((doc) {
            final expiry = doc.data()['expiresAt'] as Timestamp?;
            return expiry != null && expiry.toDate().isAfter(now);
          }).toList();

          final Map<String, List<QueryDocumentSnapshot<Map<String, dynamic>>>>
              groupedStories = {};

          for (final story in stories) {
            final data = story.data();
            final userId = (data['userId'] ?? '').toString();

            if (userId.isEmpty || userId == user.uid) continue;

            groupedStories.putIfAbsent(userId, () => []);
            groupedStories[userId]!.add(story);
          }

          for (final userStories in groupedStories.values) {
            userStories.sort((a, b) {
              final aTime = a.data()['createdAt'] as Timestamp?;
              final bTime = b.data()['createdAt'] as Timestamp?;

              return (aTime?.millisecondsSinceEpoch ?? 0)
                  .compareTo(bTime?.millisecondsSinceEpoch ?? 0);
            });
          }

          return ListView(
            padding: EdgeInsets.all(20),
            children: [
              Text(
                'Recent updates',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 18),

              Row(
                children: [
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => AddStoryPage(),
                        ),
                      );
                    },
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 32,
                          backgroundColor: primaryColor,
                          child: Icon(
                            Icons.add,
                            color: Colors.white,
                            size: 30,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Your Story',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 20),
                  Expanded(
                    child: Text(
                      'Share photos and moments with your friends.',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),

              SizedBox(height: 28),

              Text(
                'Viewed and recent',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 12),

              if (groupedStories.isEmpty)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 25),
                  child: Center(
                    child: Text(
                      'No updates yet',
                      style: TextStyle(color: Colors.white60),
                    ),
                  ),
                ),

              ...groupedStories.entries.map((entry) {
                final userStories = entry.value;
                final firstData = userStories.first.data();

                final userName =
                    (firstData['userName'] ?? 'User').toString();

                final firstImage =
                    (firstData['imageUrl'] ?? '').toString();

                final latestStory = userStories.last.data();
                final latestTime = latestStory['createdAt'] as Timestamp?;

                return ListTile(
                  contentPadding: EdgeInsets.symmetric(vertical: 6),
                  leading: Container(
                    padding: EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: primaryColor,
                        width: 3,
                      ),
                    ),
                    child: CircleAvatar(
                      radius: 27,
                      backgroundColor: cardColor,
                      backgroundImage: firstImage.isNotEmpty
                          ? NetworkImage(firstImage)
                          : null,
                      child: firstImage.isEmpty
                          ? Icon(Icons.person, color: Colors.white)
                          : null,
                    ),
                  ),
                  title: Text(
                    userName,
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    '${userStories.length} photo${userStories.length == 1 ? '' : 's'}',
                    style: TextStyle(color: Colors.white60),
                  ),
                  trailing: Text(
                    latestTime == null
                        ? ''
                        : TimeOfDay.fromDateTime(latestTime.toDate())
                            .format(context),
                    style: TextStyle(
                      color: Colors.white54,
                      fontSize: 11,
                    ),
                  ),
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (dialogContext) {
                        return Dialog(
                          backgroundColor: Colors.black,
                          insetPadding: EdgeInsets.all(10),
                          child: SizedBox(
                            height: 550,
                            child: Stack(
                              children: [
                                PageView.builder(
                                  itemCount: userStories.length,
                                  itemBuilder: (context, index) {
                                    final imageUrl = userStories[index]
                                        .data()['imageUrl']
                                        .toString();

                                    return Image.network(
                                      imageUrl,
                                      fit: BoxFit.contain,
                                      loadingBuilder: (
                                        context,
                                        child,
                                        progress,
                                      ) {
                                        if (progress == null) return child;

                                        return Center(
                                          child: CircularProgressIndicator(
                                            color: primaryColor,
                                          ),
                                        );
                                      },
                                    );
                                  },
                                ),
                                Positioned(
                                  top: 12,
                                  left: 12,
                                  child: Text(
                                    userName,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                Positioned(
                                  top: 5,
                                  right: 5,
                                  child: IconButton(
                                    onPressed: () {
                                      Navigator.pop(dialogContext);
                                    },
                                    icon: Icon(
                                      Icons.close,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                );
              }),
            ],
          );
        },
      ),
    );
  }
}
