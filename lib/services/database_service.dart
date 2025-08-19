import 'package:sqflite/sqflite.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart';
import '../models/expense.dart';
import '../models/category.dart';
import 'dart:io';

class DatabaseService {
  static Database? _db;
  static final DatabaseService instance = DatabaseService._constructor();

  final String _expensesTable = 'expenses';
  final String _categoriesTable = 'categories';

  DatabaseService._constructor();

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await getDatabase();
    return _db!;
  }

  Future<Database> getDatabase() async {
    Directory directory = await getApplicationDocumentsDirectory();
    String path = join(directory.path, 'expense_tracker.db');
    return await openDatabase(path, version: 1, onCreate: _onCreate);
  }

  Future _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $_categoriesTable (
        id INTEGER PRIMARY KEY,
        name TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE $_expensesTable (
        id INTEGER PRIMARY KEY,
        amount REAL NOT NULL,
        description TEXT NOT NULL,
        date TEXT NOT NULL,
        categoryId INTEGER,
        FOREIGN KEY (categoryId) REFERENCES $_categoriesTable (id)
      )
    ''');
    // Seed default categories
    await db.insert(_categoriesTable, {'name': 'Food'});
    await db.insert(_categoriesTable, {'name': 'Transport'});
  }

  // CRUD for Expenses
  Future<int> insertExpense(Expense expense) async {
    final db = await database;
    return await db.insert(_expensesTable, expense.toMap());
  }

  Future<List<Expense>> getExpenses() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(_expensesTable);
    return List.generate(maps.length, (i) => Expense.fromMap(maps[i]));
  }

  Future<int> updateExpense(Expense expense) async {
    final db = await database;
    return await db.update(
      _expensesTable,
      expense.toMap(),
      where: 'id = ?',
      whereArgs: [expense.id],
    );
  }

  Future<int> deleteExpense(int id) async {
    final db = await database;
    return await db.delete(_expensesTable, where: 'id = ?', whereArgs: [id]);
  }

  // CRUD for Categories (similar, add insert/get/update/delete)
  Future<int> insertCategory(Category category) async {
    final db = await database;
    return await db.insert(_categoriesTable, category.toMap());
  }

  Future<List<Category>> getCategories() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(_categoriesTable);
    return List.generate(maps.length, (i) => Category.fromMap(maps[i]));
  }

  // Add update/delete for categories similarly
}
