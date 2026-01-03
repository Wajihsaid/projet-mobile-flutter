class MessageModel {
  final int id;
  final String content;
  final DateTime? createdAt;
  final int senderId;
  final String senderName;

  MessageModel({
    required this.id,
    required this.content,
    required this.senderId,
    required this.senderName,
    this.createdAt,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    final sender = json['sender'];
    return MessageModel(
      id: json['id'],
      content: json['content'] ?? '',
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt']) : null,
      senderId: sender != null ? sender['id'] : -1,
      senderName: sender != null ? '${sender['prenom']} ${sender['nom']}' : 'User',
    );
  }
}