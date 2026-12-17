import 'package:sqflite/sqflite.dart';

abstract class ProviderInterface<T> {
  Future<void> init(Database db);
  Future<void> create(Database db);
  Future<int> insert(T item);
  Future<int> update(T item);
  Future<int> delete(String key);
  Future<void> deleteData();
  Future<List<T>> getAll();
}
