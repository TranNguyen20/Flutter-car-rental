// app_notification.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'enums.dart';

class AppNotification {
  static const collection = 'notifications';

  final String id;
  final String title;                 // Title
  final String? shortTitle;           // ShortTitle
  final String? content;              // Content
  final DateTime time;                // Time
  final String? image;                // Image (URL)
  final bool isRead;                  // IsRead
  final NotificationType type;        // Type
  final bool isSlide;                 // IsSlide
  final List<String> audience;        // Audience(Json: danh sách userId)

  AppNotification({
    required this.id,
    required this.title,
    this.shortTitle,
    this.content,
    required this.time,
    this.image,
    required this.isRead,
    required this.type,
    required this.isSlide,
    required this.audience,
  });

  AppNotification copyWith({
    String? id,
    String? title,
    String? shortTitle,
    String? content,
    DateTime? time,
    String? image,
    bool? isRead,
    NotificationType? type,
    bool? isSlide,
    List<String>? audience,
  }) {
    return AppNotification(
      id: id ?? this.id,
      title: title ?? this.title,
      shortTitle: shortTitle ?? this.shortTitle,
      content: content ?? this.content,
      time: time ?? this.time,
      image: image ?? this.image,
      isRead: isRead ?? this.isRead,
      type: type ?? this.type,
      isSlide: isSlide ?? this.isSlide,
      audience: audience ?? this.audience,
    );
  }

  factory AppNotification.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return AppNotification(
      id: doc.id,
      title: d['title'] ?? '',
      shortTitle: d['shortTitle'],
      content: d['content'],      time: _toDate(d['time']),
      image: d['image'] ?? d['imageUrl'],
      isRead: (d['isRead'] ?? false) == true,
      type: enumFromString(NotificationType.values, d['type']) ?? NotificationType.system,
      isSlide: (d['isSlide'] ?? false) == true,
      audience: (d['audience'] as List?)?.map((e) => '$e').toList() ?? const [],
    );
  }

  Map<String, dynamic> toMap() => {
    'title': title,
    if (shortTitle != null) 'shortTitle': shortTitle,
    if (content != null) 'content': content,
    'time': Timestamp.fromDate(time),
    if (image != null) 'image': image,
    'isRead': isRead,
    'type': type.nameLower,
    'isSlide': isSlide,
    if (audience.isNotEmpty) 'audience': audience,
  };
}

DateTime _toDate(dynamic v) =>
    v is Timestamp ? v.toDate() : (v is DateTime ? v : DateTime.fromMillisecondsSinceEpoch(0));
