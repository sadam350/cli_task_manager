import 'dart:io';
import 'package:test/test.dart';
import 'package:cli_task_manager/models/task.dart';
import 'package:cli_task_manager/models/urgent_task.dart';
import 'package:cli_task_manager/repositories/json_task_repository.dart';
import 'package:cli_task_manager/exceptions/task_exceptions.dart';

void main() {
  const testFilePath = 'test_tasks.json';
  late JsonTaskRepository repo;

  setUp(() async {
    repo = JsonTaskRepository(testFilePath);
    await repo.init();
  });

  tearDown(() async {
    final file = File(testFilePath);
    if (await file.exists()) {
      await file.delete();
    }
  });

  test('Test 1: Ajouter une tâche normale', () async {
    final task = Task(id: '1', title: 'Acheter du pain', priority: Priority.high);
    await repo.add(task);

    final tasks = await repo.getAll();
    expect(tasks.length, 1);
    expect(tasks.first.title, 'Acheter du pain');
  });

  test('Test 2: Héritage et polymorphisme avec UrgentTask', () async {
    final urgentTask = UrgentTask(
      id: '2',
      title: 'Fixer un bug critique',
      deadline: DateTime.now(),
      emergencyReason: 'Production down',
    );
    await repo.add(urgentTask);

    final retrieved = await repo.getById('2');
    expect(retrieved, isA<UrgentTask>());
    expect((retrieved as UrgentTask).emergencyReason, 'Production down');
  });

  test('Test 3: Marquer une tâche comme terminée', () async {
    final task = Task(id: '3', title: 'Faire les devoirs');
    await repo.add(task);

    task.isCompleted = true;
    await repo.update(task);

    final updated = await repo.getById('3');
    expect(updated?.isCompleted, isTrue);
  });

  test('Test 4: Suppression d\'une tâche', () async {
    final task = Task(id: '4', title: 'Nettoyer le bureau');
    await repo.add(task);
    await repo.delete('4');

    final tasks = await repo.getAll();
    expect(tasks.isEmpty, isTrue);
  });

  test('Test 5: Gestion des exceptions si tâche non trouvée', () async {
    expect(() => repo.delete('999'), throwsA(isA<TaskNotFoundException>()));
  });
}