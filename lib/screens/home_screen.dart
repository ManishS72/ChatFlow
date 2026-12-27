import 'dart:io';

import 'package:flutter/material.dart';
import 'package:chatflow/pages/add_story_page.dart';
import 'package:chatflow/screens/story_viewer_screen.dart';

import 'chat_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<String> names = [
    'My Story',
    'Rohit',
    'Alok',
    'Abhishek',
    'Tushar',
    'Avinash',
    'Momo',
  ];

  String searchQuery = '';
  File? myStoryImage;

  Future<void> openMyStory() async {
    if (myStoryImage == null) {
      final image = await Navigator.push<File>(
        context,
        MaterialPageRoute(builder: (context) => AddStoryPage()),
      );

      if (!mounted || image == null) return;

      setState(() {
        myStoryImage = image;
      });

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) =>
              StoryViewerScreen(image: image, username: 'My Story'),
        ),
      );
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) =>
              StoryViewerScreen(image: myStoryImage!, username: 'My Story'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredNames = names
        .where((name) => name != 'My Story')
        .where((name) => name.toLowerCase().contains(searchQuery.toLowerCase()))
        .toList();

    return Scaffold(
      backgroundColor: Color(0xFF0B102B),

      appBar: AppBar(
        backgroundColor: Color(0xFF111936),
        elevation: 0,
        automaticallyImplyLeading: false,

        title: Row(
          children: [
            Icon(
              Icons.chat_bubble_rounded,
              color: Colors.purpleAccent,
              size: 32,
            ),
            SizedBox(width: 10),
            Text(
              'ChatFlow',
              style: TextStyle(
                color: Colors.white,
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),

        actions: [
          IconButton(
            onPressed: () {},
            icon: Icon(Icons.camera_alt_outlined, color: Colors.white),
          ),
          IconButton(
            onPressed: () {},
            icon: Icon(Icons.more_vert, color: Colors.white),
          ),
          SizedBox(width: 5),
        ],
      ),

      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 15),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Search Bar
            Container(
              decoration: BoxDecoration(
                color: Color(0xFF192440),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Colors.white10),
              ),

              child: TextField(
                onChanged: (value) {
                  setState(() {
                    searchQuery = value;
                  });
                },

                style: TextStyle(color: Colors.white, fontSize: 14),

                decoration: InputDecoration(
                  hintText: 'Search chats...',
                  hintStyle: TextStyle(color: Colors.white54, fontSize: 14),
                  prefixIcon: Icon(Icons.search, color: Colors.purpleAccent),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 15),
                ),
              ),
            ),

            SizedBox(height: 25),

            // Stories Heading
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Online Stories',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                Text(
                  'View all',
                  style: TextStyle(color: Colors.purpleAccent, fontSize: 13),
                ),
              ],
            ),

            SizedBox(height: 18),

            // Stories List
            SizedBox(
              height: 110,

              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: names.length,

                itemBuilder: (context, index) {
                  bool isMyStory = index == 0;

                  return GestureDetector(
                    onTap: isMyStory ? openMyStory : null,

                    child: Padding(
                      padding: EdgeInsets.only(right: 17),

                      child: Column(
                        children: [
                          Container(
                            padding: EdgeInsets.all(3),

                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                colors: isMyStory
                                    ? [Colors.grey, Colors.grey.shade600]
                                    : [
                                        Colors.purpleAccent,
                                        Colors.blueAccent,
                                        Colors.pinkAccent,
                                      ],
                              ),
                            ),

                            child: CircleAvatar(
                              radius: 32,
                              backgroundColor: Color(0xFF222D4D),

                              backgroundImage: isMyStory && myStoryImage != null
                                  ? FileImage(myStoryImage!)
                                  : null,

                              child: isMyStory && myStoryImage != null
                                  ? null
                                  : Text(
                                      names[index][0],
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 22,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                            ),
                          ),

                          SizedBox(height: 8),

                          Text(
                            names[index],
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            SizedBox(height: 18),

            // Recent Chats Heading
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Recent Chats',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                Text(
                  '${filteredNames.length} Chats',
                  style: TextStyle(color: Colors.white54, fontSize: 12),
                ),
              ],
            ),

            SizedBox(height: 12),

            // Recent Chats List
            Expanded(
              child: filteredNames.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.search_off,
                            color: Colors.white30,
                            size: 45,
                          ),
                          SizedBox(height: 10),
                          Text(
                            'No chats found',
                            style: TextStyle(
                              color: Colors.white54,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: filteredNames.length,

                      itemBuilder: (context, index) {
                        final name = filteredNames[index];

                        return InkWell(
                          borderRadius: BorderRadius.circular(16),

                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ChatScreen(),
                              ),
                            );
                          },

                          child: Container(
                            margin: EdgeInsets.only(bottom: 10),

                            padding: EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 13,
                            ),

                            decoration: BoxDecoration(
                              color: Color(0xFF151F3D),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.05),
                              ),
                            ),

                            child: Row(
                              children: [
                                // Profile Avatar
                                Stack(
                                  children: [
                                    CircleAvatar(
                                      radius: 26,
                                      backgroundColor: Colors.deepPurple,
                                      child: Text(
                                        name[0],
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 19,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),

                                    Positioned(
                                      right: 0,
                                      bottom: 0,
                                      child: Container(
                                        height: 12,
                                        width: 12,
                                        decoration: BoxDecoration(
                                          color: Colors.greenAccent,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: Color(0xFF151F3D),
                                            width: 2,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),

                                SizedBox(width: 13),

                                // Chat Details
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        name,
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 15,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),

                                      SizedBox(height: 6),

                                      Text(
                                        'Hey! How are you?',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: Colors.white54,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                // Time and Unread Badge
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      '10:30 AM',
                                      style: TextStyle(
                                        color: Colors.white38,
                                        fontSize: 10,
                                      ),
                                    ),

                                    SizedBox(height: 9),

                                    Container(
                                      height: 21,
                                      width: 21,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: Colors.purpleAccent,
                                        shape: BoxShape.circle,
                                      ),
                                      child: Text(
                                        '2',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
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
