import 'dart:io';
import 'package:test/test.dart';
import 'package:cli_task_manager/models/task.dart';
import 'package:cli_task_manager/models/urgent_task.dart';
import 'package:cli_task_manager/interfaces/displayable.dart';
import 'package:cli_task_manager/repositories/json_task_repository.dart';
import 'package:cli_task_manager/exceptions/task_exceptions.dart';

void main() {
  const testFilePath = 'test_tasks.json';
  late JsonTaskRepository<BaseTask> repo;

  setUp(() async {
    repo = JsonTaskRepository<BaseTask>(testFilePath);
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

  test('Test 5: Levée de TaskNotFoundException si tâche non trouvée', () async {
    expect(() => repo.delete('999'), throwsA(isA<TaskNotFoundException>()));
  });

  test('Test 6: Levée de TaskAlreadyExistsException si ID en double', () async {
    final task1 = Task(id: '10', title: 'Tâche A');
    final task2 = Task(id: '10', title: 'Tâche B');
    await repo.add(task1);

    expect(() => repo.add(task2), throwsA(isA<TaskAlreadyExistsException>()));
  });

  test('Test 7: Sérialisation/Désérialisation JSON de Task', () {
    final original = Task(
      id: '100',
      title: 'Test JSON Task',
      priority: Priority.high,
      isCompleted: true,
      deadline: DateTime.parse('2026-12-31T00:00:00.000Z'),
    );

    final json = original.toJson();
    final restored = Task.fromJson(json);

    expect(restored.id, original.id);
    expect(restored.title, original.title);
    expect(restored.priority, original.priority);
    expect(restored.isCompleted, original.isCompleted);
  });

  test('Test 8: Sérialisation/Désérialisation JSON de UrgentTask', () {
    final original = UrgentTask(
      id: '101',
      title: 'Test Urgent JSON',
      deadline: DateTime.parse('2026-12-31T00:00:00.000Z'),
      emergencyReason: 'Serveur indisponible',
    );

    final json = original.toJson();
    final restored = UrgentTask.fromJson(json);

    expect(restored.id, original.id);
    expect(restored.emergencyReason, original.emergencyReason);
    expect(json['type'], 'urgent');
  });

  test('Test 9: Vérification de l\'interface Displayable et du polymorphisme', () {
    final BaseTask standardTask = Task(id: '200', title: 'Tâche simple');
    final BaseTask urgentTask = UrgentTask(
      id: '201',
      title: 'Tâche urgente',
      deadline: DateTime.now(),
      emergencyReason: 'Panne',
    );

    expect(standardTask, isA<Displayable>());
    expect(urgentTask, isA<Displayable>());
    expect(standardTask.formattedDisplay, contains('Tâche simple'));
    expect(urgentTask.formattedDisplay, contains('🔥 URGENT'));
  });

  test('Test 10: getById retourne null si l\'ID n\'existe pas', () async {
    final result = await repo.getById('non_existent_id');
    expect(result, isNull);
  });

  test('Test 11: Détection de fichier JSON corrompu (InvalidTaskDataException)', () async {
    final corruptedFile = File('corrupted_test.json');
    await corruptedFile.writeAsString('{ invalid json format ::: ');

    final badRepo = JsonTaskRepository<BaseTask>('corrupted_test.json');
    expect(() => badRepo.init(), throwsA(isA<InvalidTaskDataException>()));

    try {
      if (await corruptedFile.exists()) {
        await corruptedFile.delete();
      }
    } catch (_) {}
  });

  test('Test 12: Filtrage polymorphe whereType<UrgentTask>', () async {
    await repo.add(Task(id: '1', title: 'Standard 1'));
    await repo.add(UrgentTask(id: '2', title: 'Urgent 1', deadline: DateTime.now(), emergencyReason: 'Accident'));
    await repo.add(Task(id: '3', title: 'Standard 2'));

    final all = await repo.getAll();
    final urgents = all.whereType<UrgentTask>().toList();

    expect(all.length, 3);
    expect(urgents.length, 1);
    expect(urgents.first.emergencyReason, 'Accident');
  });
}