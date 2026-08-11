abstract interface class Repository<T> {
  void add(T item);

  void delete(int id);

  void update(T item);

  T search(int id);

  List<T> getAll();
}
