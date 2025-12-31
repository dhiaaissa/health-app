import 'user_model.dart';
import 'message_model.dart';

class ConversationModel {
  final String id;
  final List<ChatUser> participants;
  final ChatUser? participant; // The other user in the conversation
  final MessageModel? lastMessage;
  final DateTime lastMessageAt;
  final Map<String, int> unreadCount;
  final bool isActive;
  final String conversationType; // 'direct' or 'group'
  final DateTime createdAt;
  final DateTime updatedAt;

  ConversationModel({
    required this.id,
    required this.participants,
    this.participant,
    this.lastMessage,
    required this.lastMessageAt,
    this.unreadCount = const {},
    this.isActive = true,
    this.conversationType = 'direct',
    required this.createdAt,
    required this.updatedAt,
  });

  factory ConversationModel.fromJson(Map<String, dynamic> json) {
    List<ChatUser> participantsList = [];
    ChatUser? otherParticipant;

    // Parse participants
    if (json['participants'] != null) {
      participantsList = (json['participants'] as List<dynamic>)
          .map((e) => ChatUser.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    // Parse single participant (from conversations list endpoint)
    if (json['participant'] != null) {
      otherParticipant =
          ChatUser.fromJson(json['participant'] as Map<String, dynamic>);
    }

    // Parse unread count
    Map<String, int> unreadMap = {};
    if (json['unreadCount'] != null) {
      if (json['unreadCount'] is Map) {
        (json['unreadCount'] as Map).forEach((key, value) {
          unreadMap[key.toString()] = value is int ? value : int.tryParse(value.toString()) ?? 0;
        });
      } else if (json['unreadCount'] is int) {
        // If it's just a number, use it as the count for the current user
        unreadMap['current'] = json['unreadCount'] as int;
      }
    }

    return ConversationModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      participants: participantsList,
      participant: otherParticipant,
      lastMessage: json['lastMessage'] != null
          ? MessageModel.fromJson(json['lastMessage'] as Map<String, dynamic>)
          : null,
      lastMessageAt: json['lastMessageAt'] != null
          ? DateTime.parse(json['lastMessageAt'].toString())
          : DateTime.now(),
      unreadCount: unreadMap,
      isActive: json['isActive'] ?? true,
      conversationType: json['conversationType']?.toString() ?? 'direct',
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'].toString())
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'].toString())
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'participants': participants.map((e) => e.toJson()).toList(),
      if (participant != null) 'participant': participant!.toJson(),
      if (lastMessage != null) 'lastMessage': lastMessage!.toJson(),
      'lastMessageAt': lastMessageAt.toIso8601String(),
      'unreadCount': unreadCount,
      'isActive': isActive,
      'conversationType': conversationType,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  int getUnreadCount(String userId) {
    return unreadCount[userId] ?? unreadCount['current'] ?? 0;
  }

  ChatUser getOtherParticipant(String currentUserId) {
    if (participant != null) return participant!;
    
    return participants.firstWhere(
      (user) => user.id != currentUserId,
      orElse: () => participants.isNotEmpty ? participants.first : ChatUser(
        id: '',
        name: 'Unknown',
        email: '',
        role: 'patient',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    );
  }

  ConversationModel copyWith({
    String? id,
    List<ChatUser>? participants,
    ChatUser? participant,
    MessageModel? lastMessage,
    DateTime? lastMessageAt,
    Map<String, int>? unreadCount,
    bool? isActive,
    String? conversationType,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ConversationModel(
      id: id ?? this.id,
      participants: participants ?? this.participants,
      participant: participant ?? this.participant,
      lastMessage: lastMessage ?? this.lastMessage,
      lastMessageAt: lastMessageAt ?? this.lastMessageAt,
      unreadCount: unreadCount ?? this.unreadCount,
      isActive: isActive ?? this.isActive,
      conversationType: conversationType ?? this.conversationType,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
