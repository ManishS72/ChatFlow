import 'package:flutter/material.dart';

class ContactsScreen extends StatefulWidget {
  const ContactsScreen({super.key});

  @override
  State<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends State<ContactsScreen> {
  final TextEditingController searchController = TextEditingController();

  bool isSearching = false;

  final List<Map<String, String>> contacts = [
    {'name': 'Alex Johnson', 'phone': '+91 9876543210'},
    {'name': 'Abhishek Kumar', 'phone': '+91 9876543211'},
    {'name': 'Harry Potter', 'phone': '+91 9876543212'},
    {'name': 'Hulk', 'phone': '+91 9876543213'},
    {'name': 'King', 'phone': '+91 9876543214'},
    {'name': 'Natasha', 'phone': '+91 9876543215'},
    {'name': 'Peter Parker', 'phone': '+91 9876543216'},
    {'name': 'Spider', 'phone': '+91 9876543217'},
    {'name': 'Tony Stark', 'phone': '+91 9876543218'},
    {'name': 'Thor', 'phone': '+91 9876543219'},
  ];

  List<Map<String, String>> get filteredContacts {
    final query = searchController.text.toLowerCase();

    return contacts.where((contact) {
      return contact['name']!.toLowerCase().contains(query) ||
          contact['phone']!.contains(query);
    }).toList();
  }

  void addContact() {
    final nameController = TextEditingController();
    final phoneController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Color(0xFF151B3D),
          title: Text('Add Contact', style: TextStyle(color: Colors.white)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                style: TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Enter name',
                  hintStyle: TextStyle(color: Colors.white54),
                ),
              ),
              SizedBox(height: 12),
              TextField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                style: TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Enter phone number',
                  hintStyle: TextStyle(color: Colors.white54),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final name = nameController.text.trim();
                final phone = phoneController.text.trim();

                if (name.isEmpty || phone.isEmpty) {
                  return;
                }

                setState(() {
                  contacts.add({'name': name, 'phone': phone});

                  contacts.sort((a, b) => a['name']!.compareTo(b['name']!));
                });

                nameController.dispose();
                phoneController.dispose();
                Navigator.pop(context);
              },
              child: Text('Save'),
            ),
          ],
        );
      },
    ).then((_) {
      nameController.dispose();
      phoneController.dispose();
    });
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final displayedContacts = filteredContacts;

    return Scaffold(
      backgroundColor: Color(0xFF0B102B),

      appBar: AppBar(
        backgroundColor: Color(0xFF0B102B),
        title: isSearching
            ? TextField(
                controller: searchController,
                autofocus: true,
                onChanged: (value) {
                  setState(() {});
                },
                style: TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Search contacts...',
                  hintStyle: TextStyle(color: Colors.white70),
                  border: InputBorder.none,
                ),
              )
            : Text(
                'Contacts',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
        actions: [
          IconButton(
            onPressed: () {
              setState(() {
                if (isSearching) {
                  isSearching = false;
                  searchController.clear();
                } else {
                  isSearching = true;
                }
              });
            },
            icon: Icon(
              isSearching ? Icons.close : Icons.search,
              color: Colors.white,
            ),
          ),
          IconButton(
            onPressed: addContact,
            icon: Icon(Icons.person_add_alt_1, color: Colors.white),
          ),
        ],
      ),

      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'My Contacts',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            SizedBox(height: 6),

            Text(
              '${displayedContacts.length} contacts',
              style: TextStyle(color: Colors.white54, fontSize: 13),
            ),

            SizedBox(height: 16),

            Expanded(
              child: displayedContacts.isEmpty
                  ? Center(
                      child: Text(
                        'No contacts found',
                        style: TextStyle(color: Colors.white70),
                      ),
                    )
                  : ListView.builder(
                      itemCount: displayedContacts.length,
                      itemBuilder: (context, index) {
                        final contact = displayedContacts[index];
                        final name = contact['name']!;
                        final phone = contact['phone']!;

                        return Padding(
                          padding: EdgeInsets.symmetric(vertical: 8),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 25,
                                backgroundColor: Colors.deepPurple,
                                child: Text(
                                  name.isNotEmpty ? name[0].toUpperCase() : '?',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),

                              SizedBox(width: 12),

                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      name,
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),

                                    SizedBox(height: 4),

                                    Text(
                                      phone,
                                      style: TextStyle(
                                        color: Colors.white54,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              IconButton(
                                onPressed: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('Calling $name')),
                                  );
                                },
                                icon: Icon(Icons.call, color: Colors.green),
                              ),

                              IconButton(
                                onPressed: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('Opening chat with $name'),
                                    ),
                                  );
                                },
                                icon: Icon(
                                  Icons.chat_bubble_outline,
                                  color: Colors.purpleAccent,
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
    );
  }
}
