// lib/features/photo_club/data/schema/firestore_schema.dart
//
// Firestore schema definition for the Photo Club feature.
// This file is intentionally "schema only":
// - collection names
// - field names
// - helper key builders used to enforce uniqueness constraints
//
// No query/repository/business logic should live here.

/// Top-level Firestore collection names used by Photo Club.
abstract final class FirestoreCollections {
  static const String groups = 'groups';
  static const String groupMembers = 'group_members';
  static const String photos = 'photos';
  static const String comments = 'comments';
  static const String notifications = 'notifications';
}

/// Placeholder until create/join group flows exist.
/// Camera uploads attach `photos` documents to this group id (create a matching
/// `groups/{id}` doc in Firestore or relax rules for dev).
abstract final class PhotoClubDevDefaults {
  static const String placeholderGroupId = 'photo_club_dev';
}

/// Field names for `groups/{groupId}` documents.
abstract final class GroupFields {
  static const String name = 'name';
  static const String nameKey = 'nameKey';
  static const String createdByUserId = 'createdByUserId';
  static const String createdAt = 'createdAt';
}

/// Field names for `group_members/{membershipId}` documents.
abstract final class GroupMembershipFields {
  static const String groupId = 'groupId';
  static const String userId = 'userId';
  static const String joinedAt = 'joinedAt';
  static const String membershipKey = 'membershipKey';
}

/// Field names for `photos/{photoId}` documents.
abstract final class PhotoFields {
  static const String groupId = 'groupId';
  static const String authorUserId = 'authorUserId';
  static const String storagePath = 'storagePath';
  static const String downloadUrl = 'downloadUrl';
  static const String caption = 'caption';
  static const String latitude = 'latitude';
  static const String longitude = 'longitude';
  static const String createdAt = 'createdAt';
}

/// Field names for `comments/{commentId}` documents.
abstract final class CommentFields {
  static const String photoId = 'photoId';
  static const String groupId = 'groupId';
  static const String authorUserId = 'authorUserId';
  static const String text = 'text';
  static const String createdAt = 'createdAt';
}

/// Field names for `notifications/{notificationId}` documents.
abstract final class NotificationFields {
  static const String recipientUserId = 'recipientUserId';
  static const String actorUserId = 'actorUserId';
  static const String type = 'type';
  static const String groupId = 'groupId';
  static const String photoId = 'photoId';
  static const String commentId = 'commentId';
  static const String createdAt = 'createdAt';
  static const String isRead = 'isRead';
}

/// Utility helpers for deterministic schema keys.
abstract final class SchemaKeys {
  /// Normalized value used for unique group-name checks.
  /// Example: "  Sunset Squad  " -> "sunset squad".
  static String groupNameKey(String rawGroupName) {
    return rawGroupName.trim().toLowerCase();
  }

  /// Unique many-to-many membership key.
  /// A single user can only join a specific group once.
  static String membershipKey({
    required String groupId,
    required String userId,
  }) {
    return '${groupId}_$userId';
  }
}
