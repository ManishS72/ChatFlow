class MessageModel {
  final String text;
  final String senderId;
  final DateTime time;
  final String status;

  MessageModel({
    required this.text,
    required this.senderId,
    required this.time,
    required this.status,
  });
}
