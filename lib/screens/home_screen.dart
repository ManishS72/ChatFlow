import 'package:chatflow/pages/add_story_page.dart';
import 'package:chatflow/screens/story_viewer_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'chat_screen.dart';
import 'dart:io';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final names = [
    'My Story',
    'Rohit',
    'Alok',
    'Abhishek',
    'Tushar',
    'Avinash',
    'Momo',
  ];
  int selectedIndex = 0;
  String searchQuery = '';
  File? myStoryImage;

  @override
  Widget build(BuildContext context) {
    final filteredNames = names
        .where((name) => name.toLowerCase().contains(searchQuery.toLowerCase()))
        .toList();
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blueGrey,
        foregroundColor: Colors.white,
        title: Row(
          children: [
            Icon(Icons.chat_bubble_rounded, color: Colors.purple, size: 35),
            SizedBox(width: 10),
            Text(
              "ChatFlow",
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(onPressed: () {}, icon: Icon(Icons.search)),
          IconButton(onPressed: () {}, icon: Icon(Icons.add_rounded)),
          SizedBox(width: 8),
        ],
      ),
      body: Container(
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(color: Color(0xFF0B102B)),
          child: Padding(
            padding: EdgeInsets.all(15),
            child: Column(
              children: [
                TextFormField(
                  onChanged: (value) {
                    setState(() {
                      searchQuery = value;
                    });
                  },
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                  decoration: InputDecoration(
                    hintText: "Search chats",

                    hintStyle: TextStyle(color: Colors.white, fontSize: 20),

                    prefixIcon: Icon(
                      Icons.search,
                      size: 30,
                      color: Colors.white,
                    ),

                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: BorderSide(color: Colors.purple),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),

                SizedBox(height: 20),

                Row(
                  children: [
                    Text(
                      "Online Stories",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 25),

                SizedBox(
  height: 110,
  child: ListView.builder(
    scrollDirection: Axis.horizontal,
    itemCount: names.length,
    itemBuilder: (context, index) {
      return InkWell(
        onTap: index == 0
    ? () async {
        if (myStoryImage == null) {
          final image = await Navigator.push<File>(
            context,
            MaterialPageRoute(
              builder: (context) => AddStoryPage(),
            ),
          );

          if (image != null) {
            setState(() {
              myStoryImage = image;
            });
          }
        } else {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => StoryViewerScreen(
                image: myStoryImage!,
                username: "My Story",
              ),
            ),
          );
        }
      }
    : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Stack(
                children:[ CircleAvatar(
                  radius: 35,
                  backgroundColor: Colors.deepPurple,
                  child: index == 0 && myStoryImage != null
                      ? ClipOval(
                          child: Image.file(
                            myStoryImage!,
                            width: 70,
                            height: 70,
                            fit: BoxFit.cover,
                          ),
                        )
                      : Text(names[index].substring(0, 1)),
                ),
                  if(index == 0)
                  Positioned(child: Container(
                    height:30,
                    width: 30,
                    decoration:BoxDecoration(
                      color: Colors.purple,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Color(0xFF0B102B),
                        width:2,
                      ),
                    ),
                    child: Icon(Icons.add,
                    color: Colors.white,
                    size:25,
                    ),
                  ),
                  ),
                ],
              ),

               SizedBox(height: 5),

              Text(
                names[index],
                style: const TextStyle(color: Colors.white),
              ),
            ],
          ),
        ),
      );
    },
  ),
),

                SizedBox(height: 10),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Recent Chats",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    TextButton(
                      onPressed: () {},
                      child: Text(
                        "See All",
                        style: TextStyle(
                          color: Colors.purple,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 5),

                Expanded(
                  child: ListView.builder(
                    itemCount: names.length,
                    itemBuilder: (context, index) {
                      return InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ChatScreen(),
                            ),
                          );
                        },
                        child: Container(
                          width: double.infinity,
                          margin: EdgeInsets.only(bottom: 10),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Padding(
                            padding: EdgeInsets.all(12),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 25,
                                  child: Text(names[index].substring(0, 1)),
                                ),

                                SizedBox(width: 12),

                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        filteredNames[index],
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),

                                      Text(
                                        "Hey! How are you?",
                                        style: TextStyle(
                                          color: Colors.grey,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                Column(
                                  children: [
                                    Text(
                                      "10:30 AM",
                                      style: TextStyle(color: Colors.grey),
                                    ),

                                    SizedBox(height: 8),

                                    CircleAvatar(
                                      radius: 12,
                                      backgroundColor: Colors.green,
                                      child: Text(
                                        "2",
                                        style: TextStyle(color: Colors.white),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),

      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: Color(0xFF151B3D),
        selectedItemColor: Colors.purple,
        unselectedItemColor: Colors.grey,
        currentIndex: selectedIndex,
        onTap: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.chat), label: "Chats"),

          BottomNavigationBarItem(icon: Icon(Icons.call), label: "Call"),

          BottomNavigationBarItem(icon: Icon(Icons.people), label: "Contacts"),

          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
        ],
      ),
    );
  }
}
