import 'package:flutter/material.dart';
import 'package:smart_shopping_list/models/budget.dart';
import 'package:smart_shopping_list/models/transaction.dart';
import 'package:smart_shopping_list/services/database_helper.dart';
import 'package:smart_shopping_list/services/notification_service.dart';
import 'package:uuid/uuid.dart';

class BudgetProvider extends ChangeNotifier {
  Budget? _currentBudget;
  List<Transaction> _transactions = [];
  bool _isLoading = false;
  String? _error;
  double _alertThreshold = 80; // Alert at 80% of budget

  Budget? get currentBudget => _currentBudget;
  List<Transaction> get transactions => _transactions;
  bool get isLoading => _isLoading;
  String? get error => _error;
  double get alertThreshold => _alertThreshold;

  double get totalSpent => _currentBudget?.currentSpent ?? 0;
  double get remainingBudget => _currentBudget?.remainingBudget ?? 0;
  double get percentUsed => _currentBudget?.percentUsed ?? 0;
  bool get isOverBudget => _currentBudget?.isOverBudget ?? false;

  Future<void> loadBudget(String userId) async {
    _isLoading = true;
    notifyListeners();

    try {
      _currentBudget = await DatabaseHelper.instance.getCurrentBudget(userId);
      
      // Create new budget if none exists
      if (_currentBudget == null) {
        await createBudget(userId: userId, monthlyLimit: 500);
      }
      
      await loadTransactions(userId);
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load budget: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> createBudget({
    required String userId,
    required double monthlyLimit,
    String currency = 'USD',
  }) async {
    try {
      final now = DateTime.now();
      final periodStart = DateTime(now.year, now.month, 1);
      final periodEnd = DateTime(now.year, now.month + 1, 0);

      final budget = Budget(
        id: const Uuid().v4(),
        userId: userId,
        monthlyLimit: monthlyLimit,
        currentSpent: 0,
        periodStart: periodStart,
        periodEnd: periodEnd,
        currency: currency,
      );

      await DatabaseHelper.instance.insertBudget(budget);
      _currentBudget = budget;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to create budget: $e';
      notifyListeners();
    }
  }

  Future<void> updateBudgetLimit(double newLimit) async {
    if (_currentBudget == null) return;

    try {
      final updated = _currentBudget!.copyWith(monthlyLimit: newLimit);
      await DatabaseHelper.instance.updateBudget(updated);
      _currentBudget = updated;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to update budget: $e';
      notifyListeners();
    }
  }

  Future<void> loadTransactions(String userId, {int? limit}) async {
    try {
      _transactions = await DatabaseHelper.instance.getTransactions(userId, limit: limit ?? 20);
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load transactions: $e';
      notifyListeners();
    }
  }

  Future<void> addTransaction({
    required String userId,
    required double totalAmount,
    String? listId,
    String? storeId,
    String? receiptImage,
    String? notes,
    List<PurchasedItem>? items,
  }) async {
    try {
      final transaction = Transaction(
        id: const Uuid().v4(),
        userId: userId,
        listId: listId,
        storeId: storeId,
        totalAmount: totalAmount,
        date: DateTime.now(),
        receiptImage: receiptImage,
        notes: notes,
        items: items ?? [],
      );

      await DatabaseHelper.instance.insertTransaction(transaction);
      _transactions.insert(0, transaction);

      // Update budget
      if (_currentBudget != null) {
        final updated = _currentBudget!.copyWith(
          currentSpent: _currentBudget!.currentSpent + totalAmount,
        );
        await DatabaseHelper.instance.updateBudget(updated);
        _currentBudget = updated;

        // Check for budget alert
        if (percentUsed >= _alertThreshold && percentUsed < _alertThreshold + 10) {
          NotificationService.instance.showBudgetAlert(percentUsed: percentUsed);
        }
      }

      notifyListeners();
    } catch (e) {
      _error = 'Failed to add transaction: $e';
      notifyListeners();
    }
  }

  Future<Map<String, double>> getSpendingByCategory(String userId) async {
    if (_currentBudget == null) return {};
    
    return await DatabaseHelper.instance.getSpendingByCategory(
      userId,
      _currentBudget!.periodStart,
      _currentBudget!.periodEnd,
    );
  }

  double getThisWeekSpending() {
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    
    return _transactions
        .where((t) => t.date.isAfter(weekStart))
        .fold(0, (sum, t) => sum + t.totalAmount);
  }

  double getAveragePerTrip() {
    if (_transactions.isEmpty) return 0;
    return totalSpent / _transactions.length;
  }

  void setAlertThreshold(double threshold) {
    _alertThreshold = threshold;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
