class MessageModel {
  final String messageId;
  final String senderId;
  final String receiverId;

  final String text;
  final String messageType;

  final String? mediaUrl;
  final String? fileName;
  final String? fileUrl;
  final int? fileSize;

  final DateTime time;

  String status;

  final bool isDeleted;
  final bool isEdited;
  final String? replyToMessageId;
  final String? replyToText;

  MessageModel({
    required this.messageId,
    required this.senderId,
    required this.receiverId,
    this.text = '',
    this.messageType = 'text',
    this.mediaUrl,
    this.fileName,
    this.fileUrl,
    this.fileSize,
    required this.time,
    this.status = 'sent',
    this.isDeleted = false,
    this.isEdited = false,
    this.replyToMessageId,
    this.replyToText,
  });

  Map<String, dynamic> toMap() {
    return {
      'messageId': messageId,
      'senderId': senderId,
      'receiverId': receiverId,
      'text': text,
      'messageType': messageType,
      'mediaUrl': mediaUrl,
      'fileName': fileName,
      'fileUrl': fileUrl,
      'fileSize': fileSize,
      'time': time.toIso8601String(),
      'status': status,
      'isDeleted': isDeleted,
      'isEdited': isEdited,
      'replyToMessageId': replyToMessageId,
      'replyToText': replyToText,
    };
  }

  factory MessageModel.fromMap(Map<String, dynamic> map) {
    return MessageModel(
      messageId: map['messageId'] ?? '',
      senderId: map['senderId'] ?? '',
      receiverId: map['receiverId'] ?? '',
      text: map['text'] ?? '',
      messageType: map['messageType'] ?? 'text',
      mediaUrl: map['mediaUrl'],
      fileName: map['fileName'],
      fileUrl: map['fileUrl'],
      fileSize: map['fileSize'],
      time: map['time'] is String
          ? DateTime.parse(map['time'])
          : (map['time'] as DateTime?) ?? DateTime.now(),
      status: map['status'] ?? 'sent',
      isDeleted: map['isDeleted'] ?? false,
      isEdited: map['isEdited'] ?? false,
      replyToMessageId: map['replyToMessageId'],
      replyToText: map['replyToText'],
    );
  }
}
