import 'user_model.dart';

class MessageModel {
  final String id;
  final String conversationId;
  final ChatUser? sender;
  final String senderId;
  final String content;
  final String messageType; // 'text', 'image', 'file', 'system'
  final MessageAttachment? attachment;
  final List<ReadReceipt> readBy;
  final List<DeliveryReceipt> deliveredTo;
  final bool isEdited;
  final DateTime? editedAt;
  final bool isDeleted;
  final DateTime? deletedAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? tempId; // For optimistic UI updates

  MessageModel({
    required this.id,
    required this.conversationId,
    this.sender,
    required this.senderId,
    required this.content,
    this.messageType = 'text',
    this.attachment,
    this.readBy = const [],
    this.deliveredTo = const [],
    this.isEdited = false,
    this.editedAt,
    this.isDeleted = false,
    this.deletedAt,
    required this.createdAt,
    required this.updatedAt,
    this.tempId,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      conversationId: json['conversation']?.toString() ?? '',
      sender: json['sender'] != null
          ? (json['sender'] is String
              ? null
              : ChatUser.fromJson(json['sender'] as Map<String, dynamic>))
          : null,
      senderId: json['sender'] is String
          ? json['sender'].toString()
          : (json['sender']?['_id']?.toString() ?? ''),
      content: json['content']?.toString() ?? '',
      messageType: json['messageType']?.toString() ?? 'text',
      attachment: json['attachment'] != null
          ? MessageAttachment.fromJson(
              json['attachment'] as Map<String, dynamic>)
          : null,
      readBy: (json['readBy'] as List<dynamic>?)
              ?.map((e) => ReadReceipt.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      deliveredTo: (json['deliveredTo'] as List<dynamic>?)
              ?.map((e) => DeliveryReceipt.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      isEdited: json['isEdited'] ?? false,
      editedAt: json['editedAt'] != null
          ? DateTime.parse(json['editedAt'].toString())
          : null,
      isDeleted: json['isDeleted'] ?? false,
      deletedAt: json['deletedAt'] != null
          ? DateTime.parse(json['deletedAt'].toString())
          : null,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'].toString())
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'].toString())
          : DateTime.now(),
      tempId: json['tempId']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'conversation': conversationId,
      'sender': sender?.toJson() ?? senderId,
      'content': content,
      'messageType': messageType,
      if (attachment != null) 'attachment': attachment!.toJson(),
      'readBy': readBy.map((e) => e.toJson()).toList(),
      'deliveredTo': deliveredTo.map((e) => e.toJson()).toList(),
      'isEdited': isEdited,
      if (editedAt != null) 'editedAt': editedAt!.toIso8601String(),
      'isDeleted': isDeleted,
      if (deletedAt != null) 'deletedAt': deletedAt!.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      if (tempId != null) 'tempId': tempId,
    };
  }

  bool isReadBy(String userId) {
    return readBy.any((receipt) => receipt.userId == userId);
  }

  bool isDeliveredTo(String userId) {
    return deliveredTo.any((receipt) => receipt.userId == userId);
  }

  MessageModel copyWith({
    String? id,
    String? conversationId,
    ChatUser? sender,
    String? senderId,
    String? content,
    String? messageType,
    MessageAttachment? attachment,
    List<ReadReceipt>? readBy,
    List<DeliveryReceipt>? deliveredTo,
    bool? isEdited,
    DateTime? editedAt,
    bool? isDeleted,
    DateTime? deletedAt,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? tempId,
  }) {
    return MessageModel(
      id: id ?? this.id,
      conversationId: conversationId ?? this.conversationId,
      sender: sender ?? this.sender,
      senderId: senderId ?? this.senderId,
      content: content ?? this.content,
      messageType: messageType ?? this.messageType,
      attachment: attachment ?? this.attachment,
      readBy: readBy ?? this.readBy,
      deliveredTo: deliveredTo ?? this.deliveredTo,
      isEdited: isEdited ?? this.isEdited,
      editedAt: editedAt ?? this.editedAt,
      isDeleted: isDeleted ?? this.isDeleted,
      deletedAt: deletedAt ?? this.deletedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      tempId: tempId ?? this.tempId,
    );
  }
}

class MessageAttachment {
  final String? url;
  final String? filename;
  final String? fileType;
  final int? fileSize;

  MessageAttachment({
    this.url,
    this.filename,
    this.fileType,
    this.fileSize,
  });

  factory MessageAttachment.fromJson(Map<String, dynamic> json) {
    return MessageAttachment(
      url: json['url']?.toString(),
      filename: json['filename']?.toString(),
      fileType: json['fileType']?.toString(),
      fileSize: json['fileSize'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (url != null) 'url': url,
      if (filename != null) 'filename': filename,
      if (fileType != null) 'fileType': fileType,
      if (fileSize != null) 'fileSize': fileSize,
    };
  }
}

class ReadReceipt {
  final String userId;
  final DateTime readAt;

  ReadReceipt({required this.userId, required this.readAt});

  factory ReadReceipt.fromJson(Map<String, dynamic> json) {
    return ReadReceipt(
      userId: json['user']?.toString() ?? '',
      readAt: json['readAt'] != null
          ? DateTime.parse(json['readAt'].toString())
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user': userId,
      'readAt': readAt.toIso8601String(),
    };
  }
}

class DeliveryReceipt {
  final String userId;
  final DateTime deliveredAt;

  DeliveryReceipt({required this.userId, required this.deliveredAt});

  factory DeliveryReceipt.fromJson(Map<String, dynamic> json) {
    return DeliveryReceipt(
      userId: json['user']?.toString() ?? '',
      deliveredAt: json['deliveredAt'] != null
          ? DateTime.parse(json['deliveredAt'].toString())
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user': userId,
      'deliveredAt': deliveredAt.toIso8601String(),
    };
  }
}
