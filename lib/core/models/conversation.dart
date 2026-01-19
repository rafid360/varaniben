class Conversation {
  final String id;
  final String adId;
  final List<String> participants;
  final LastMessage? lastMessage;
  final ConversationAd? ad;
  final DateTime createdAt;
  final DateTime updatedAt;

  Conversation({
    required this.id,
    required this.adId,
    required this.participants,
    this.lastMessage,
    this.ad,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Conversation.fromJson(Map<String, dynamic> json) {
    return Conversation(
      id: json['_id'] ?? json['id'] ?? '',
      adId: json['adId'] ?? '',
      participants: List<String>.from(json['participants'] ?? []),
      lastMessage: json['lastMessage'] != null
          ? LastMessage.fromJson(json['lastMessage'])
          : null,
      ad: json['ad'] != null ? ConversationAd.fromJson(json['ad']) : null,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'])
          : DateTime.now(),
    );
  }

  String getOtherParticipant(String currentUserId) {
    return participants.firstWhere(
      (p) => p != currentUserId,
      orElse: () => '',
    );
  }

  String get timeAgo {
    final now = DateTime.now();
    final difference = now.difference(updatedAt);

    if (difference.inDays > 30) {
      final months = (difference.inDays / 30).floor();
      return '$months মাস আগে';
    } else if (difference.inDays > 0) {
      return '${difference.inDays} দিন আগে';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} ঘণ্টা আগে';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} মিনিট আগে';
    } else {
      return 'এইমাত্র';
    }
  }
}

class LastMessage {
  final String text;
  final String senderId;
  final DateTime? createdAt;

  LastMessage({
    required this.text,
    required this.senderId,
    this.createdAt,
  });

  factory LastMessage.fromJson(Map<String, dynamic> json) {
    return LastMessage(
      text: json['text'] ?? '',
      senderId: json['senderId'] ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : null,
    );
  }
}

class ConversationAd {
  final String id;
  final String title;
  final List<String> images;
  final int price;
  final String? userId;

  ConversationAd({
    required this.id,
    required this.title,
    required this.images,
    required this.price,
    this.userId,
  });

  factory ConversationAd.fromJson(Map<String, dynamic> json) {
    return ConversationAd(
      id: json['id']?.toString() ?? json['_id']?.toString() ?? '',
      title: json['title'] ?? '',
      images: List<String>.from(json['images'] ?? []),
      price: json['price'] ?? 0,
      userId: json['userId'],
    );
  }

  String get firstImage {
    if (images.isEmpty) return '';
    return images.first;
  }
}
