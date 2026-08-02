class TaskException implements Exception {
  final String message;
  TaskException(this.message);

  @override
  String toString() => 'TaskError: $message';
}

class TaskNotFoundException extends TaskException {
  TaskNotFoundException(String id) : super('Aucune tâche trouvée avec l\'ID : $id');
}

class TaskAlreadyExistsException extends TaskException {
  TaskAlreadyExistsException(String id) : super('Une tâche existe déjà avec l\'ID : $id');
}

class InvalidTaskDataException extends TaskException {
  InvalidTaskDataException(String reason) : super('Données invalides : $reason');
}

class TaskFileAccessException extends TaskException {
  TaskFileAccessException(String reason) : super('Erreur d\'accès au fichier : $reason');
}