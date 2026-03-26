import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_auth_app/features/photo_club/data/schema/firestore_schema.dart';
import 'package:flutter_auth_app/features/photo_club/domain/entities/photo_club_entities.dart';
import 'package:flutter_auth_app/features/photo_club/domain/repositories/photo_club_repository.dart';

class FirestorePhotoClubRepository implements IPhotoClubRepository {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _firebaseAuth;

  FirestorePhotoClubRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? firebaseAuth,
  }) : _firestore = firestore ?? FirebaseFirestore.instance,
       _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance;

  @override
  Future<PhotoGroup> createGroup({
    required String name,
    required String createdByUserId,
  }) async {
    final normalized = SchemaKeys.groupNameKey(name);
    if (normalized.isEmpty) {
      throw ArgumentError('Group name must not be empty.');
    }

    final groupDocRef = _firestore
        .collection(FirestoreCollections.groups)
        .doc(normalized);

    return _firestore.runTransaction<PhotoGroup>((transaction) async {
      final snapshot = await transaction.get(groupDocRef);
      if (snapshot.exists) {
        throw GroupAlreadyExistsException(
          'A group named "$name" already exists.',
        );
      }

      final group = PhotoGroup(
        id: normalized,
        name: name.trim(),
        nameKey: normalized,
        createdByUserId: createdByUserId,
        createdAt: DateTime.now().toUtc(),
      );

      transaction.set(groupDocRef, group.toMap());

      return group;
    });
  }

  @override
  Future<List<PhotoGroup>> getAllGroups() async {
    final querySnapshot = await _firestore
        .collection(FirestoreCollections.groups)
        .orderBy(GroupFields.createdAt)
        .get();

    return querySnapshot.docs.map((doc) {
      return PhotoGroup.fromMap(doc.id, doc.data());
    }).toList();
  }

  @override
  Future<GroupMembership?> getUserMembership(String userId) async {
    final querySnapshot = await _firestore
        .collection(FirestoreCollections.groupMembers)
        .where(GroupMembershipFields.userId, isEqualTo: userId)
        .limit(1)
        .get();

    if (querySnapshot.docs.isEmpty) {
      return null;
    }

    final doc = querySnapshot.docs.first;
    return GroupMembership.fromMap(doc.id, doc.data());
  }

  @override
  Future<void> joinGroup({required String userId, String? groupId}) async {
    // If joining a group, validate it exists
    if (groupId != null) {
      final groupDoc = await _firestore
          .collection(FirestoreCollections.groups)
          .doc(groupId)
          .get();
      if (!groupDoc.exists) {
        throw ArgumentError('Group with ID "$groupId" does not exist.');
      }
    }

    await _firestore.runTransaction((transaction) async {
      // Find existing membership
      final existingMembershipsQuery = await _firestore
          .collection(FirestoreCollections.groupMembers)
          .where(GroupMembershipFields.userId, isEqualTo: userId)
          .get();

      // Delete existing memberships
      for (final doc in existingMembershipsQuery.docs) {
        transaction.delete(doc.reference);
      }

      // If joining a new group, create membership
      if (groupId != null) {
        final membershipId = SchemaKeys.membershipKey(
          groupId: groupId,
          userId: userId,
        );
        final membershipDocRef = _firestore
            .collection(FirestoreCollections.groupMembers)
            .doc(membershipId);

        final membership = GroupMembership(
          id: membershipId,
          groupId: groupId,
          userId: userId,
          joinedAt: DateTime.now().toUtc(),
          membershipKey: membershipId,
        );

        transaction.set(membershipDocRef, membership.toMap());
      }
    });
  }

  /// Helper when caller does not have explicit user ID.
  String getUserIdOrThrow() {
    final user = _firebaseAuth.currentUser;
    if (user == null) {
      throw StateError('No authenticated user found.');
    }
    return user.uid;
  }
}
