import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_auth_app/features/photo_club/data/repositories/firestore_photo_club_repository.dart';
import 'package:flutter_auth_app/features/photo_club/domain/repositories/photo_club_repository.dart';
import 'package:flutter_auth_app/features/photo_club/bloc/photo_club_state.dart';

class PhotoClubCubit extends Cubit<PhotoClubState> {
  final IPhotoClubRepository _repository;

  PhotoClubCubit({IPhotoClubRepository? repository})
    : _repository = repository ?? FirestorePhotoClubRepository(),
      super(PhotoClubInitial());

  Future<void> createGroup({
    required String name,
    required String createdByUserId,
  }) async {
    emit(GroupCreationInProgress());
    try {
      final group = await _repository.createGroup(
        name: name,
        createdByUserId: createdByUserId,
      );
      emit(GroupCreationSuccess(group));
    } on Exception catch (e) {
      emit(GroupCreationFailure(e.toString()));
    } catch (e) {
      emit(GroupCreationFailure('Failed to create group.'));
    }
  }

  Future<void> loadGroups() async {
    emit(GroupsLoading());
    try {
      final groups = await _repository.getAllGroups();
      emit(GroupsLoaded(groups));
    } catch (e) {
      emit(GroupsLoadFailure('Failed to load groups: ${e.toString()}'));
    }
  }

  Future<void> loadUserMembership(String userId) async {
    emit(UserMembershipLoading());
    try {
      final membership = await _repository.getUserMembership(userId);
      emit(UserMembershipLoaded(membership));
    } catch (e) {
      emit(
        UserMembershipLoadFailure('Failed to load membership: ${e.toString()}'),
      );
    }
  }

  Future<void> joinGroup({required String userId, String? groupId}) async {
    emit(GroupJoinInProgress());
    try {
      await _repository.joinGroup(userId: userId, groupId: groupId);
      emit(GroupJoinSuccess(groupId));
    } catch (e) {
      emit(GroupJoinFailure('Failed to join group: ${e.toString()}'));
    }
  }
}
