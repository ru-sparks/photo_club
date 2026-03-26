import 'package:flutter_auth_app/features/photo_club/domain/entities/photo_club_entities.dart';

/// Throws when a group with the same canonical name already exists.
class GroupAlreadyExistsException implements Exception {
  final String message;
  GroupAlreadyExistsException([this.message = 'Group name already exists.']);

  @override
  String toString() => 'GroupAlreadyExistsException: $message';
}

/// Domain contract for Photo Club group orchestration.
abstract class IPhotoClubRepository {
  /// Creates a new group with a unique name.
  ///
  /// Throws [GroupAlreadyExistsException] when the group name is taken.
  Future<PhotoGroup> createGroup({
    required String name,
    required String createdByUserId,
  });

  /// Gets all available groups.
  Future<List<PhotoGroup>> getAllGroups();

  /// Gets the current group membership for a user, if any.
  Future<GroupMembership?> getUserMembership(String userId);

  /// Joins a group for the user.
  /// If the user is already in a group, they will leave it first.
  /// Pass null for groupId to leave all groups.
  Future<void> joinGroup({required String userId, String? groupId});
}
