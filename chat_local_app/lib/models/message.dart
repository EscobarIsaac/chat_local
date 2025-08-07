class Message {
  final int id;
  String text;
  final bool isMe;
  final String clientId;  // final está bien

  Message({
    required this.id,
    required this.text,
    required this.isMe,
    required this.clientId,
  });

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: json['id'],
      text: json['text'],
      isMe: json['isMe'],
      clientId: json['clientId'] ?? 'unknown',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'text': text,
      'isMe': isMe,
      'clientId': clientId,
    };
  }
}
