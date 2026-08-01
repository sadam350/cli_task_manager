import 'dart:io';
import 'package:cli_task_manager/models/task.dart';
import 'package:cli_task_manager/models/urgent_task.dart';
import 'package:cli_task_manager/repositories/json_task_repository.dart';
import 'package:cli_task_manager/utils/ansi_colors.dart';
import 'package:cli_task_manager/exceptions/task_exceptions.dart';

final repo = JsonTaskRepository();

void main() async {
  await repo.init();
  print('${Ansi.bold}${Ansi.cyan}=== Bienvenue dans ProTaskManager CLI ===${Ansi.reset}\n');

  bool running = true;
  while (running) {
    _printMenu();
    stdout.write('${Ansi.yellow}Choisissez une option (1-6): ${Ansi.reset}');
    final choice = stdin.readLineSync()?.trim();

    try {
      switch (choice) {
        case '1':
          await _addTaskPrompt();
          break;
        case '2':
          await _listTasksPrompt();
          break;
        case '3':
          await _toggleTaskPrompt();
          break;
        case '4':
          await _deleteTaskPrompt();
          break;
        case '5':
          await _showDashboardPrompt();
          break;
        case '6':
          running = false;
          print('\n${Ansi.green}Merci d\'avoir utilisé ProTaskManager CLI. À bientôt !${Ansi.reset}');
          break;
        default:
          print('${Ansi.red}Option invalide.${Ansi.reset}\n');
      }
    } on TaskException catch (e) {
      print('${Ansi.red}$e${Ansi.reset}\n');
    } catch (e) {
      print('${Ansi.red}Une erreur inattendue est survenue: $e${Ansi.reset}\n');
    }
  }
}

void _printMenu() {
  print('${Ansi.bold}--- MENU PRINCIPAL ---${Ansi.reset}');
  print('1. ➕ Ajouter une tâche');
  print('2. 📋 Lister les tâches');
  print('3. ✅ Marquer/Démarquer comme terminée');
  print('4. 🗑️ Supprimer une tâche');
  print('5. 📊 Afficher le Tableau de bord');
  print('6. 🚪 Quitter');
}

Future<void> _addTaskPrompt() async {
  stdout.write('Titre de la tâche: ');
  final title = stdin.readLineSync()?.trim() ?? '';
  if (title.isEmpty) throw InvalidTaskDataException('Le titre ne peut pas être vide.');

  stdout.write('Est-ce une tâche TRÈS urgente ? (o/N): ');
  final isUrgent = stdin.readLineSync()?.trim().toLowerCase() == 'o';

  final id = DateTime.now().millisecondsSinceEpoch.toString().substring(7);

  if (isUrgent) {
    stdout.write('Raison de l\'urgence: ');
    final reason = stdin.readLineSync()?.trim() ?? 'Urgent';
    final task = UrgentTask(
      id: id,
      title: title,
      deadline: DateTime.now().add(const Duration(days: 1)),
      emergencyReason: reason,
    );
    await repo.add(task);
  } else {
    stdout.write('Priorité (1: Basse, 2: Moyenne, 3: Haute) [2]: ');
    final pChoice = stdin.readLineSync()?.trim();
    var priority = Priority.medium;
    if (pChoice == '1') priority = Priority.low;
    if (pChoice == '3') priority = Priority.high;

    final task = Task(id: id, title: title, priority: priority);
    await repo.add(task);
  }

  print('${Ansi.green}✨ Tâche créée avec succès !${Ansi.reset}\n');
}

Future<void> _listTasksPrompt() async {
  final tasks = await repo.getAll();
  if (tasks.isEmpty) {
    print('${Ansi.gray}Aucune tâche enregistrée.${Ansi.reset}\n');
    return;
  }

  print('\nTrier par: 1. Priorité | 2. Date de création');
  stdout.write('Choix [1]: ');
  final sortChoice = stdin.readLineSync()?.trim();

  List<Task> sortedTasks = List.from(tasks);
  if (sortChoice == '2') {
    sortedTasks.sort((a, b) => b.createdAt.compareTo(a.createdAt));
  } else {
    sortedTasks.sort((a, b) => b.priority.index.compareTo(a.priority.index));
  }

  print('\n${Ansi.bold}=== LISTE DES TÂCHES ===${Ansi.reset}');
  for (var task in sortedTasks) {
    print(task.formattedDisplay);
  }
  print('');
}

Future<void> _toggleTaskPrompt() async {
  stdout.write('ID de la tâche à modifier: ');
  final id = stdin.readLineSync()?.trim() ?? '';
  final task = await repo.getById(id);
  if (task == null) throw TaskNotFoundException(id);

  task.isCompleted = !task.isCompleted;
  await repo.update(task);
  print('${Ansi.green}Statut mis à jour avec succès !${Ansi.reset}\n');
}

Future<void> _deleteTaskPrompt() async {
  stdout.write('ID de la tâche à supprimer: ');
  final id = stdin.readLineSync()?.trim() ?? '';
  await repo.delete(id);
  print('${Ansi.green}Tâche supprimée avec succès !${Ansi.reset}\n');
}

Future<void> _showDashboardPrompt() async {
  final tasks = await repo.getAll();
  final total = tasks.length;
  if (total == 0) {
    print('${Ansi.gray}Aucune donnée disponible.${Ansi.reset}\n');
    return;
  }

  final completed = tasks.where((t) => t.isCompleted).length;
  final urgent = tasks.whereType<UrgentTask>().length;
  final percent = ((completed / total) * 100).toStringAsFixed(1);

  print('\n${Ansi.bold}${Ansi.cyan}=== TABLEAU DE BORD ===${Ansi.reset}');
  print('📊 Total des tâches : $total');
  print('✅ Tâches terminées  : $completed ($percent%)');
  print('🚨 Tâches urgentes  : $urgent');
  print('-----------------------------\n');
}