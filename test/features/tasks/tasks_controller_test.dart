import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pomodoro/core/database/database_providers.dart';
import 'package:pomodoro/features/review/domain/review_item.dart';
import 'package:pomodoro/features/tasks/application/tasks_controller.dart';
import 'package:pomodoro/features/tasks/domain/task_item.dart';

import '../../support/fake_repositories.dart';

void main() {
  late FakeTaskRepository repository;
  late FakeReviewRepository reviews;
  late ProviderContainer container;

  setUp(() {
    repository = FakeTaskRepository();
    reviews = FakeReviewRepository();
    container = ProviderContainer(
      overrides: <Override>[
        taskRepositoryProvider.overrideWithValue(repository),
        reviewRepositoryProvider.overrideWithValue(reviews),
      ],
    );
  });

  tearDown(() => container.dispose());

  TasksController controller() => container.read(tasksProvider.notifier);

  test('build loads the stored tasks', () async {
    await repository.create('Existing');

    final List<TaskItem> rows = await container.read(tasksProvider.future);

    expect(rows.map((TaskItem t) => t.title), <String>['Existing']);
  });

  test('add trims the title and persists it', () async {
    await controller().add('  Write the spec  ');

    final List<TaskItem> rows = container.read(tasksProvider).value!;

    expect(rows, hasLength(1));
    expect(rows.single.title, 'Write the spec');
    expect(repository.rows, hasLength(1));
  });

  test('a blank title is ignored', () async {
    await controller().add('   ');

    expect(container.read(tasksProvider).value, isEmpty);
    expect(repository.rows, isEmpty);
  });

  test('toggle flips the completed flag in memory and on disk', () async {
    await controller().add('Ship it');
    final TaskItem task = container.read(tasksProvider).value!.single;

    await controller().toggle(task);

    expect(container.read(tasksProvider).value!.single.completed, isTrue);
    expect(repository.rows.single.completed, isTrue);
  });

  test('completing a task enrolls it in reviews exactly once', () async {
    await controller().add('Revise the chapter');
    final TaskItem task = container.read(tasksProvider).value!.single;

    await controller().toggle(task);
    expect(reviews.rows, hasLength(1));
    final ReviewItem enrolled = reviews.rows.values.single;

    // Un-completing and completing again must not reset the schedule.
    await controller().toggle(container.read(tasksProvider).value!.single);
    await controller().toggle(container.read(tasksProvider).value!.single);

    expect(reviews.rows, hasLength(1));
    expect(reviews.rows.values.single.nextDueAt, enrolled.nextDueAt);
  });

  test('rename updates the title', () async {
    await controller().add('Old');
    final TaskItem task = container.read(tasksProvider).value!.single;

    await controller().rename(task, 'New');

    expect(container.read(tasksProvider).value!.single.title, 'New');
    expect(repository.rows.single.title, 'New');
  });

  test('remove deletes the row', () async {
    await controller().add('Disposable');
    final TaskItem task = container.read(tasksProvider).value!.single;

    await controller().remove(task);

    expect(container.read(tasksProvider).value, isEmpty);
    expect(repository.rows, isEmpty);
  });
}
