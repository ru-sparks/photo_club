import 'package:flutter/material.dart';
import 'package:flutter_auth_app/features/auth/bloc/auth_cubit.dart';
import 'package:flutter_auth_app/features/auth/bloc/auth_state.dart';
import 'package:flutter_auth_app/features/photo_club/bloc/photo_club_cubit.dart';
import 'package:flutter_auth_app/features/photo_club/bloc/photo_club_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CreateGroupScreen extends StatefulWidget {
  const CreateGroupScreen({super.key});

  @override
  State<CreateGroupScreen> createState() => _CreateGroupScreenState();
}

class _CreateGroupScreenState extends State<CreateGroupScreen> {
  final TextEditingController _nameController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Photography Group')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: BlocConsumer<PhotoClubCubit, PhotoClubState>(
          listener: (context, state) {
            if (state is GroupCreationSuccess) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Group "${state.group.name}" created.')),
              );
              Navigator.of(context).pop();
            } else if (state is GroupCreationFailure) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(state.message)));
            }
          },
          builder: (context, state) {
            final isCreating = state is GroupCreationInProgress;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Group Name',
                    hintText: 'Enter unique photography group name',
                  ),
                ),
                const SizedBox(height: 18),
                ElevatedButton(
                  onPressed: isCreating
                      ? null
                      : () {
                          final groupName = _nameController.text.trim();
                          if (groupName.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Group name cannot be empty'),
                              ),
                            );
                            return;
                          }

                          final authState = context.read<AuthCubit>().state;
                          if (authState is! AuthAuthenticated) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'You must be logged in to create a group.',
                                ),
                              ),
                            );
                            return;
                          }

                          final userId = context
                              .read<AuthCubit>()
                              .currentUser
                              ?.uid;
                          if (userId == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Unable to determine current user.',
                                ),
                              ),
                            );
                            return;
                          }

                          context.read<PhotoClubCubit>().createGroup(
                            name: groupName,
                            createdByUserId: userId,
                          );
                        },
                  child: isCreating
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Create Group'),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
