import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/expense.dart';
import '../models/category.dart';
import '../services/database_service.dart';

class ExpenseProvider with ChangeNotifier {
  List<Expense> _expenses = [];
  List<Category> _categories = [];
  double _budget = 0.0; // Monthly budget

  ExpenseProvider() {
    loadData();
  }

  Future<void> loadData() async {
    _expenses = await DatabaseService.instance.getExpenses();
    _categories = await DatabaseService.instance.getCategories();
    final prefs = await SharedPreferences.getInstance();
    _budget = prefs.getDouble('budget') ?? 0.0;
    notifyListeners();
  }

  Future<void> addExpense(Expense expense) async {
    final newId = await DatabaseService.instance.insertExpense(expense);
    _expenses.add(expense.copyWith(id: newId));
    notifyListeners();
  }

  Future<void> updateExpense(Expense expense) async {
    await DatabaseService.instance.updateExpense(expense);
    final index = _expenses.indexWhere((e) => e.id == expense.id);
    if (index != -1) {
      _expenses[index] = expense;
      notifyListeners();
    }
  }

  Future<void> deleteExpense(int id) async {
    await DatabaseService.instance.deleteExpense(id);
    _expenses.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  Future<void> addCategory(Category category) async {
    final newId = await DatabaseService.instance.insertCategory(category);
    _categories.add(category.copyWith(id: newId));
    notifyListeners();
  }

  Future<void> setBudget(double budget) async {
    _budget = budget;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('budget', budget);
    notifyListeners();
  }

  double get totalExpenses => _expenses.fold(0.0, (sum, e) => sum + e.amount);

  List<Expense> get expenses => _expenses;
  List<Category> get categories => _categories;
  double get budget => _budget;
}

// Extension to handle copying Expense with a new ID
extension on Expense {
  Expense copyWith({
    int? id,
    double? amount,
    String? description,
    DateTime? date,
    int? categoryId,
  }) {
    return Expense(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      description: description ?? this.description,
      date: date ?? this.date,
      categoryId: categoryId ?? this.categoryId,
    );
  }
}

// Extension to handle copying Category with a new ID
extension on Category {
  Category copyWith({int? id, String? name}) {
    return Category(id: id ?? this.id, name: name ?? this.name);
  }
}
