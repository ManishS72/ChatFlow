import 'package:flutter/material.dart';

class CallsScreen extends StatefulWidget {
  const CallsScreen({super.key});

  @override
  State<CallsScreen> createState() => _CallsScreenState();
}

class _CallsScreenState extends State<CallsScreen> {
  final TextEditingController searchController = TextEditingController();

  bool isSearching = false;
  int selectedFilter = 0;

  final List<String> names = ['Akash', 'Simmi', 'Sangita', 'Nikhil', 'Shubham'];

  final List<String> callType = [
    'Incoming',
    'Outgoing',
    'Missed',
    'Outgoing',
    'Incoming',
  ];

  final List<String> callTime = [
    'Today, 10:30 AM',
    'Yesterday, 8:45 PM',
    '25 Dec, 6:20 PM',
    'Today, 11:15 AM',
    'Yesterday, 7:00 PM',
  ];

  final List<String> textButton = ['All', 'Missed', 'Incoming', 'Outgoing'];

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filteredCallNames = names.where((name) {
      final index = names.indexOf(name);

      final matchesSearch = name.toLowerCase().contains(
        searchController.text.toLowerCase(),
      );

      final matchesFilter =
          selectedFilter == 0 ||
          (selectedFilter == 1 && callType[index] == 'Missed') ||
          (selectedFilter == 2 && callType[index] == 'Incoming') ||
          (selectedFilter == 3 && callType[index] == 'Outgoing');

      return matchesSearch && matchesFilter;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color(0xFF0B102B),
        title: isSearching
            ? Row(
                children: [
                  Expanded(
                    child: TextField(
                      autofocus: true,
                      controller: searchController,
                      onChanged: (value) {
                        setState(() {});
                      },
                      style: TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: "Search calls...",
                        hintStyle: TextStyle(color: Colors.white70),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      setState(() {
                        isSearching = false;
                        searchController.clear();
                      });
                    },
                    icon: Icon(Icons.close, color: Colors.white),
                  ),
                ],
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Calls",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      setState(() {
                        isSearching = true;
                      });
                    },
                    icon: Icon(Icons.search, color: Colors.white),
                  ),
                ],
              ),
      ),

      backgroundColor: Color(0xFF0B102B),

      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Recent Calls",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(textButton.length, (index) {
                  return TextButton(
                    onPressed: () {
                      setState(() {
                        selectedFilter = index;
                      });
                    },
                    child: Text(
                      textButton[index],
                      style: TextStyle(
                        color: selectedFilter == index
                            ? Colors.purple
                            : Colors.white,
                        fontSize: 15,
                      ),
                    ),
                  );
                }),
              ),

              SizedBox(height: 12),

              Expanded(
                child: filteredCallNames.isEmpty
                    ? Center(
                        child: Text(
                          "No calls found",
                          style: TextStyle(color: Colors.white),
                        ),
                      )
                    : ListView.builder(
                        itemCount: filteredCallNames.length,
                        itemBuilder: (context, index) {
                          final name = filteredCallNames[index];
                          final originalIndex = names.indexOf(name);
                          final callTypes = callType[originalIndex];

                          return Padding(
                            padding: EdgeInsets.symmetric(vertical: 8),
                            child: Row(
                              children: [
                                Stack(
                                  children: [
                                    CircleAvatar(
                                      radius: 24,
                                      backgroundColor: name == 'Alex'
                                          ? Colors.deepPurple
                                          : name == 'King'
                                          ? Colors.blue
                                          : name == 'Spider'
                                          ? Colors.red
                                          : name == 'Hulk'
                                          ? Colors.green
                                          : Colors.brown,
                                      child: Text(
                                        name[0],
                                        style: TextStyle(color: Colors.white),
                                      ),
                                    ),
                                    Positioned(
                                      bottom: 0,
                                      right: 0,
                                      child: Container(
                                        width: 12,
                                        height: 12,
                                        decoration: BoxDecoration(
                                          color: Colors.green,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: Color(0xFF0B102B),
                                            width: 2,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),

                                SizedBox(width: 12),

                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      name,
                                      style: TextStyle(
                                        color: callTypes == 'Incoming'
                                            ? Colors.green
                                            : callTypes == 'Missed'
                                            ? Colors.red
                                            : Colors.white,
                                        fontSize: 14,
                                      ),
                                    ),
                                    Text(
                                      callTime[originalIndex],
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                      ),
                                    ),
                                    Text(
                                      callTypes,
                                      style: TextStyle(
                                        color: callTypes == 'Incoming'
                                            ? Colors.green
                                            : callTypes == 'Missed'
                                            ? Colors.red
                                            : Colors.white,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ],
                                ),

                                Spacer(),

                                IconButton(
                                  onPressed: () {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text("Calling $name"),
                                        backgroundColor: Colors.green,
                                      ),
                                    );
                                  },
                                  icon: Icon(
                                    callTypes == 'Incoming'
                                        ? Icons.call_received
                                        : callTypes == 'Missed'
                                        ? Icons.call_missed
                                        : Icons.call_made,
                                    color: callTypes == 'Incoming'
                                        ? Colors.green
                                        : Colors.red,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
