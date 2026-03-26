// lib/features/photo_club/domain/entities/photo_club_entities.dart
//
// Domain entities that mirror Firestore document shapes for Photo Club.
// These entities define the schema contract used across layers.
//
// Note: This is still "schema definition" work:
// - data containers
// - serialization shape
// - no repository or UI behavior

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_auth_app/features/photo_club/data/schema/firestore_schema.dart';

class PhotoGroup {
  final String id;
  final String name;
  final String nameKey;
  final String createdByUserId;
  final DateTime createdAt;

  const PhotoGroup({
    required this.id,
    required this.name,
    required this.nameKey,
    required this.createdByUserId,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      GroupFields.name: name,
      GroupFields.nameKey: nameKey,
      GroupFields.createdByUserId: createdByUserId,
      GroupFields.createdAt: createdAt,
    };
  }

  factory PhotoGroup.fromMap(String id, Map<String, dynamic> map) {
    return PhotoGroup(
      id: id,
      name: map[GroupFields.name] as String,
      nameKey: map[GroupFields.nameKey] as String,
      createdByUserId: map[GroupFields.createdByUserId] as String,
      createdAt: (map[GroupFields.createdAt] as Timestamp).toDate(),
    );
  }
}

class GroupMembership {
  final String id;
  final String groupId;
  final String userId;
  final DateTime joinedAt;
  final String membershipKey;

  const GroupMembership({
    required this.id,
    required this.groupId,
    required this.userId,
    required this.joinedAt,
    required this.membershipKey,
  });

  Map<String, dynamic> toMap() {
    return {
      GroupMembershipFields.groupId: groupId,
      GroupMembershipFields.userId: userId,
      GroupMembershipFields.joinedAt: joinedAt,
      GroupMembershipFields.membershipKey: membershipKey,
    };
  }

  factory GroupMembership.fromMap(String id, Map<String, dynamic> map) {
    return GroupMembership(
      id: id,
      groupId: map[GroupMembershipFields.groupId] as String,
      userId: map[GroupMembershipFields.userId] as String,
      joinedAt: (map[GroupMembershipFields.joinedAt] as Timestamp).toDate(),
      membershipKey: map[GroupMembershipFields.membershipKey] as String,
    );
  }
}

class GroupPhoto {
  final String id;
  final String groupId;
  final String authorUserId;
  final String storagePath;
  final String? downloadUrl;
  final String? caption;
  final double? latitude;
  final double? longitude;
  final DateTime createdAt;

  const GroupPhoto({
    required this.id,
    required this.groupId,
    required this.authorUserId,
    required this.storagePath,
    this.downloadUrl,
    this.caption,
    this.latitude,
    this.longitude,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      PhotoFields.groupId: groupId,
      PhotoFields.authorUserId: authorUserId,
      PhotoFields.storagePath: storagePath,
      PhotoFields.downloadUrl: downloadUrl,
      PhotoFields.caption: caption,
      PhotoFields.latitude: latitude,
      PhotoFields.longitude: longitude,
      PhotoFields.createdAt: createdAt,
    };
  }
}

class PhotoComment {
  final String id;
  final String photoId;
  final String groupId;
  final String authorUserId;
  final String text;
  final DateTime createdAt;

  const PhotoComment({
    required this.id,
    required this.photoId,
    required this.groupId,
    required this.authorUserId,
    required this.text,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      CommentFields.photoId: photoId,
      CommentFields.groupId: groupId,
      CommentFields.authorUserId: authorUserId,
      CommentFields.text: text,
      CommentFields.createdAt: createdAt,
    };
  }
}

enum PhotoClubNotificationType { photoPosted, commentPosted }

class MemberNotification {
  final String id;
  final String recipientUserId;
  final String actorUserId;
  final PhotoClubNotificationType type;
  final String groupId;
  final String? photoId;
  final String? commentId;
  final DateTime createdAt;
  final bool isRead;

  const MemberNotification({
    required this.id,
    required this.recipientUserId,
    required this.actorUserId,
    required this.type,
    required this.groupId,
    this.photoId,
    this.commentId,
    required this.createdAt,
    required this.isRead,
  });

  /// Firestore-friendly value used in document `type`.
  String get typeValue {
    switch (type) {
      case PhotoClubNotificationType.photoPosted:
        return 'photo_posted';
      case PhotoClubNotificationType.commentPosted:
        return 'comment_posted';
    }
  }

  Map<String, dynamic> toMap() {
    return {
      NotificationFields.recipientUserId: recipientUserId,
      NotificationFields.actorUserId: actorUserId,
      NotificationFields.type: typeValue,
      NotificationFields.groupId: groupId,
      NotificationFields.photoId: photoId,
      NotificationFields.commentId: commentId,
      NotificationFields.createdAt: createdAt,
      NotificationFields.isRead: isRead,
    };
  }
}
