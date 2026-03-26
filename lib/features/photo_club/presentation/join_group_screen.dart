import 'package:flutter/material.dart';
import 'package:flutter_auth_app/features/auth/bloc/auth_cubit.dart';
import 'package:flutter_auth_app/features/auth/bloc/auth_state.dart';
import 'package:flutter_auth_app/features/photo_club/bloc/photo_club_cubit.dart';
import 'package:flutter_auth_app/features/photo_club/bloc/photo_club_state.dart';
import 'package:flutter_auth_app/features/photo_club/domain/entities/photo_club_entities.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class JoinGroupScreen extends StatefulWidget {
  const JoinGroupScreen({super.key});

  @override
  State<JoinGroupScreen> createState() => _JoinGroupScreenState();
}

class _JoinGroupScreenState extends State<JoinGroupScreen> {
  String? _selectedGroupId;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    context.read<PhotoClubCubit>().loadGroups();

    final authState = context.read<AuthCubit>().state;
    if (authState is AuthAuthenticated) {
      final userId = authState.userId;
      context.read<PhotoClubCubit>().loadUserMembership(userId);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Join Photography Group')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: BlocConsumer<PhotoClubCubit, PhotoClubState>(
          listener: (context, state) {
            if (state is GroupJoinSuccess) {
              final message = state.groupId == null
                  ? 'Left all groups successfully.'
                  : 'Joined group successfully.';
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(message)));
              // Reload membership to update UI
              final authState = context.read<AuthCubit>().state;
              if (authState is AuthAuthenticated) {
                context.read<PhotoClubCubit>().loadUserMembership(
                  authState.userId,
                );
              }
            } else if (state is GroupJoinFailure) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(state.message)));
            }
          },
          builder: (context, state) {
            final authState = context.watch<AuthCubit>().state;
            if (authState is! AuthAuthenticated) {
              return const Center(
                child: Text('You must be logged in to join a group.'),
              );
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Select a photography group to join:',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 16),
                _buildGroupDropdown(state),
                const SizedBox(height: 24),
                _buildJoinButton(state),
                const SizedBox(height: 16),
                const Text(
                  'Note: Joining a new group will automatically leave your current group.',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                  textAlign: TextAlign.center,
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildGroupDropdown(PhotoClubState state) {
    if (state is GroupsLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state is GroupsLoadFailure) {
      return Center(
        child: Column(
          children: [
            Text('Failed to load groups: ${state.message}'),
            const SizedBox(height: 8),
            ElevatedButton(onPressed: _loadData, child: const Text('Retry')),
          ],
        ),
      );
    }

    final groups = state is GroupsLoaded ? state.groups : <PhotoGroup>[];
    final membership = state is UserMembershipLoaded ? state.membership : null;

    // Set initial selection based on current membership
    if (_selectedGroupId == null && membership != null) {
      _selectedGroupId = membership.groupId;
    }

    final dropdownItems = [
      const DropdownMenuItem<String?>(
        value: null,
        child: Text('No group (leave all groups)'),
      ),
      ...groups.map(
        (group) =>
            DropdownMenuItem<String?>(value: group.id, child: Text(group.name)),
      ),
    ];

    return DropdownButtonFormField<String?>(
      value: _selectedGroupId,
      items: dropdownItems,
      onChanged: (value) {
        setState(() {
          _selectedGroupId = value;
        });
      },
      decoration: const InputDecoration(
        labelText: 'Photography Group',
        border: OutlineInputBorder(),
      ),
      hint: const Text('Select a group'),
    );
  }

  Widget _buildJoinButton(PhotoClubState state) {
    final isJoining = state is GroupJoinInProgress;
    final authState = context.watch<AuthCubit>().state;
    final userId = authState is AuthAuthenticated ? authState.userId : null;

    if (userId == null) return const SizedBox.shrink();

    final membership = state is UserMembershipLoaded ? state.membership : null;
    final currentGroupId = membership?.groupId;
    final isSameGroup = _selectedGroupId == currentGroupId;

    return ElevatedButton(
      onPressed: isJoining || isSameGroup
          ? null
          : () {
              context.read<PhotoClubCubit>().joinGroup(
                userId: userId,
                groupId: _selectedGroupId,
              );
            },
      child: isJoining
          ? const SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Text(isSameGroup ? 'Already in this group' : 'Join Group'),
    );
  }
}
