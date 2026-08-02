# 🚀 ProTaskManager CLI (Pure Dart)

[![Dart CI/CD Pipeline](https://github.com/user/cli_task_manager/actions/workflows/dart.yml/badge.svg)](https://github.com/user/cli_task_manager/actions/workflows/dart.yml)
![Dart Version](https://img.shields.io/badge/Dart-3.0%2B-0175C2?logo=dart)

Un gestionnaire de tâches interactif, robuste et moderne en ligne de commande développé en **Dart 3 pure**.

---

## 🎯 Architecture et Concepts Orientés Objet (POO)

Ce projet illustre l'application stricte des principes avancés de programmation orientée objet en Dart :

### 1. Interfaces Explicites (`abstract interface class`)
- **`Displayable`** (`lib/interfaces/displayable.dart`) : Définit le contrat obligatoire pour tout objet affichable et sérialisable (`formattedDisplay` et `toJson()`).
- **`Repository<T>`** (`lib/repositories/repository_interface.dart`) : Déclarée avec `abstract interface class Repository<T>`, elle impose le contrat CRUD générique.

### 2. Classes Abstraites et Héritage
- **`BaseTask`** (`lib/models/task.dart`) : Classe abstraite implémentant `Displayable`. Elle sert de fondation commune à toutes les tâches (`id`, `title`, `priority`, `isCompleted`, `createdAt`).
- **`Task`** : Hérite de `BaseTask` et représente une tâche standard avec une échéance optionnelle.
- **`UrgentTask`** (`lib/models/urgent_task.dart`) : Hérite de `Task` et ajoute une raison d'urgence obligatoire (`emergencyReason`).

### 3. Génériques Avancés
- **`JsonTaskRepository<T extends BaseTask>`** (`lib/repositories/json_task_repository.dart`) : Dépôt générique qui manipule et persiste de manière type-safe n'importe quel sous-type de `BaseTask`.

### 4. Polymorphisme
- Le flux principal CLI (`bin/cli_task_manager.dart`) manipule une liste typée `List<BaseTask>`.
- L'affichage de la liste fait appel à `task.formattedDisplay` de manière totalement polymorphe selon qu'il s'agit d'une `Task` ou d'une `UrgentTask`.

### 5. Gestion Complète des Exceptions
- Hiérarchie d'exceptions personnalisées héritant de `TaskException` (`lib/exceptions/task_exceptions.dart`) :
  - `TaskNotFoundException` : Levée lors d'une recherche ou modification sur un ID inexistant.
  - `TaskAlreadyExistsException` : Levée en cas de conflit d'ID.
  - `InvalidTaskDataException` : Levée lors d'une saisie invalide ou d'un JSON corrompu.
  - `TaskFileAccessException` : Levée en cas de problème d'I/O sur le fichier JSON.

---

## 📁 Structure du Projet

```text
cli_task_manager/
├── .github/
│   └── workflows/
│       └── dart.yml          # Pipeline CI/CD GitHub Actions
├── bin/
│   └── cli_task_manager.dart # Point d'entrée et interface CLI interactive
├── lib/
│   ├── exceptions/
│   │   └── task_exceptions.dart
│   ├── interfaces/
│   │   └── displayable.dart  # Interface explicite
│   ├── models/
│   │   ├── task.dart         # BaseTask et Task
│   │   └── urgent_task.dart  # UrgentTask (héritage)
│   ├── repositories/
│   │   ├── repository_interface.dart # Interface générique Repository<T>
│   │   └── json_task_repository.dart # Implémentation générique JSON
│   └── utils/
│       └── ansi_colors.dart  # Formattage et couleurs ANSI
├── test/
│   └── cli_task_manager_test.dart # 12 tests unitaires complets
├── analysis_options.yaml      # Règles de linter Dart recommandées
├── pubspec.yaml
└── README.md
```

---

## 🛠️ Installation et Exécution

### 1. Prérequis
Assurez-vous d'avoir le SDK Dart 3.0+ installé (`dart --version`).

### 2. Récupérer les dépendances
```bash
dart pub get
```

### 3. Lancer l'application CLI
```bash
dart run bin/cli_task_manager.dart
```

---

## 🧪 Exécution des Tests Unitaires

Le projet inclut une suite de **12 tests unitaires** couvrant l'ensemble du dépôt, du polymorphisme, de la sérialisation et de la gestion des erreurs.

Pour exécuter la suite de tests :
```bash
dart test
```

---

## 🔄 Pipeline CI/CD

Un workflow GitHub Actions automatisé (`.github/workflows/dart.yml`) valide à chaque `push` et `pull_request` :
1. L'installation des dépendances (`dart pub get`)
2. La conformité du formatage du code (`dart format`)
3. L'analyse statique du linter (`dart analyze`)
4. L'exécution complète des tests unitaires (`dart test`)