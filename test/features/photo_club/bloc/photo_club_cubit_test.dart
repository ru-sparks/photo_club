import 'package:flutter_auth_app/features/photo_club/bloc/photo_club_cubit.dart';
import 'package:flutter_auth_app/features/photo_club/bloc/photo_club_state.dart';
import 'package:flutter_auth_app/features/photo_club/domain/entities/photo_club_entities.dart';
import 'package:flutter_auth_app/features/photo_club/domain/repositories/photo_club_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockPhotoClubRepository extends Mock implements IPhotoClubRepository {}

void main() {
  late MockPhotoClubRepository repository;
  late PhotoClubCubit cubit;

  setUp(() {
    repository = MockPhotoClubRepository();
    cubit = PhotoClubCubit(repository: repository);
  });

  tearDown(() async {
    await cubit.close();
  });

  test('initial state is PhotoClubInitial', () {
    expect(cubit.state, isA<PhotoClubInitial>());
  });

  test('createGroup success emits progress and success', () async {
    final group = PhotoGroup(
      id: 'sunset-squad',
      name: 'Sunset Squad',
      nameKey: 'sunset squad',
      createdByUserId: 'uid123',
      createdAt: DateTime.now(),
    );

    when(
      () => repository.createGroup(
        name: any(named: 'name'),
        createdByUserId: any(named: 'createdByUserId'),
      ),
    ).thenAnswer((_) async => group);

    final expectedStates = [
      isA<GroupCreationInProgress>(),
      isA<GroupCreationSuccess>(),
    ];

    expectLater(cubit.stream, emitsInOrder(expectedStates));

    await cubit.createGroup(name: 'Sunset Squad', createdByUserId: 'uid123');

    expect(cubit.state, isA<GroupCreationSuccess>());
    expect((cubit.state as GroupCreationSuccess).group.name, 'Sunset Squad');
  });

  test('createGroup duplicate name emits failure', () async {
    when(
      () => repository.createGroup(
        name: any(named: 'name'),
        createdByUserId: any(named: 'createdByUserId'),
      ),
    ).thenThrow(GroupAlreadyExistsException('Already exists'));

    final expectedStates = [
      isA<GroupCreationInProgress>(),
      isA<GroupCreationFailure>(),
    ];

    expectLater(cubit.stream, emitsInOrder(expectedStates));

    await cubit.createGroup(name: 'Sunset Squad', createdByUserId: 'uid123');

    expect(cubit.state, isA<GroupCreationFailure>());
    expect(
      (cubit.state as GroupCreationFailure).message,
      contains('Already exists'),
    );
  });
}
