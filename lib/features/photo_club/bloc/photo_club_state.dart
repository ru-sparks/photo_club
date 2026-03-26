import 'package:equatable/equatable.dart';
import 'package:flutter_auth_app/features/photo_club/domain/entities/photo_club_entities.dart';

abstract class PhotoClubState extends Equatable {
  @override
  List<Object?> get props => [];
}

class PhotoClubInitial extends PhotoClubState {}

class GroupCreationInProgress extends PhotoClubState {}

class GroupCreationSuccess extends PhotoClubState {
  final PhotoGroup group;

  GroupCreationSuccess(this.group);

  @override
  List<Object?> get props => [group];
}

class GroupCreationFailure extends PhotoClubState {
  final String message;

  GroupCreationFailure(this.message);

  @override
  List<Object?> get props => [message];
}

class GroupsLoading extends PhotoClubState {}

class GroupsLoaded extends PhotoClubState {
  final List<PhotoGroup> groups;

  GroupsLoaded(this.groups);

  @override
  List<Object?> get props => [groups];
}

class GroupsLoadFailure extends PhotoClubState {
  final String message;

  GroupsLoadFailure(this.message);

  @override
  List<Object?> get props => [message];
}

class UserMembershipLoading extends PhotoClubState {}

class UserMembershipLoaded extends PhotoClubState {
  final GroupMembership? membership;

  UserMembershipLoaded(this.membership);

  @override
  List<Object?> get props => [membership];
}

class UserMembershipLoadFailure extends PhotoClubState {
  final String message;

  UserMembershipLoadFailure(this.message);

  @override
  List<Object?> get props => [message];
}

class GroupJoinInProgress extends PhotoClubState {}

class GroupJoinSuccess extends PhotoClubState {
  final String? groupId;

  GroupJoinSuccess(this.groupId);

  @override
  List<Object?> get props => [groupId];
}

class GroupJoinFailure extends PhotoClubState {
  final String message;

  GroupJoinFailure(this.message);

  @override
  List<Object?> get props => [message];
}
