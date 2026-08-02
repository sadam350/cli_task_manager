/// Interface générique représentant un dépôt d'accès aux données.
abstract interface class Repository<T> {
  Future<void> add(T item);
  Future<List<T>> getAll();
  Future<T?> getById(String id);
  Future<void> update(T item);
  Future<void> delete(String id);
  Future<void> save();
}