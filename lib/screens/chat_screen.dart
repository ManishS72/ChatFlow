import 'package:chatflow/models/message_model.dart';
import 'package:flutter/material.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final ScrollController scrollController = ScrollController();
  final TextEditingController messageController = TextEditingController();
  final List<MessageModel> messages = [];

  void sendMessage() {
    String message = messageController.text;

    if (message.isNotEmpty) {
      setState(() {
        messages.add(
          MessageModel(
            text: message,
            senderId: "currentUser",
            time: DateTime.now(),
            status: "sent",
          ),
        );
      });

      scrollController.animateTo(
        scrollController.position.maxScrollExtent,
        duration: Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );

      messageController.clear();
    }
  }

  void receiveMessage() {
    String message = "Hi Manish";

    if (message.isNotEmpty) {
      setState(() {
        messages.add(
          MessageModel(
            text: message,
            senderId: 'alex',
            time: DateTime.now(),
            status: "delivered",
          ),
        );
      });
      scrollController.animateTo(
        scrollController.position.maxScrollExtent,
        duration: Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  void updateMessageStatus(int index) {
    setState(() {
      if (messages[index].status == "sent") {
        messages[index].status = "delivered";
      } else if (messages[index].status == "delivered") {
        messages[index].status = "seen";
      } else {}
    });
  }

  @override
  void dispose() {
    messageController.dispose();
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Alex Johnson")),
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(color: Color(0xFF0B102B)),
        child: Column(
          children: [
            Expanded(
              child: ListView.builder(
                controller: scrollController,
                itemCount: messages.length,
                itemBuilder: (context, index) {
                  int hour = messages[index].time.hour;
                  int minute = messages[index].time.minute;
                  String status = messages[index].status;

                  bool isMe = messages[index].senderId == 'currentUser';

                  String displayMinute = minute.toString().padLeft(2, '0');

                  String period = hour >= 12 ? 'PM' : 'AM';

                  int displayHour = hour % 12 == 0 ? 12 : hour % 12;
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      mainAxisAlignment: isMe
                          ? MainAxisAlignment.end
                          : MainAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: Container(
                            width: 250,
                            decoration: BoxDecoration(
                              color: isMe ? Colors.purple : Colors.deepPurple,
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    messages[index].text,
                                    style: TextStyle(color: Colors.white),
                                    textAlign: TextAlign.left,
                                  ),

                                  SizedBox(height: 10),

                                  Row(
                                    children: [
                                      Text(
                                        '$displayHour:$displayMinute $period',
                                        style: TextStyle(color: Colors.grey),
                                        textAlign: TextAlign.right,
                                      ),

                                      SizedBox(width: 5),

                                      if (status == "sent" && isMe == true)
                                        Icon(
                                          Icons.check,
                                          color: Colors.white,
                                          size: 16,
                                        ),

                                      if (isMe == true && status == "delivered")
                                        Icon(
                                          Icons.done_all,
                                          size: 16,
                                          color: Colors.white,
                                        ),

                                      if (isMe == true && status == "seen")
                                        Icon(
                                          Icons.done_all,
                                          size: 16,
                                          color: Colors.blue,
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Container(
                width: double.infinity,

                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: messageController,
                        decoration: InputDecoration(
                          hintText: "type a message. . .",
                          hintStyle: TextStyle(color: Colors.white),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                      ),
                    ),

                    SizedBox(width: 10),
                    SizedBox(
                      width: 50,
                      child: IconButton(
                        onPressed: () {
                          sendMessage();
                        },
                        icon: Icon(Icons.send, size: 35, color: Colors.purple),
                      ),
                    ),

                    SizedBox(width: 10),
                    SizedBox(
                      width: 50,
                      child: IconButton(
                        onPressed: () {
                          updateMessageStatus(0);
                        },
                        icon: Icon(
                          Icons.download,
                          size: 35,
                          color: Colors.purple,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
