class Conversation {
  final int id;
  final int? offreId;

  Conversation({required this.id, this.offreId});

  factory Conversation.fromJson(Map<String, dynamic> json) {
    return Conversation(
      id: json['id'],
      offreId: json['offre'] != null ? json['offre']['id'] : null,
    );
  }
}