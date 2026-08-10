import 'package:flutter/foundation.dart';
import '../database/repository.dart';
import '../models/transaction.dart' as model;
import '../utils/constants.dart';

class TransactionProvider with ChangeNotifier {
  final Repository _repository = Repository();
  List<model.Transaction> _transactions = [];
  bool _isLoading = false;
  String? _error;
  DateTime _selectedDate = DateTime.now();

  List<model.Transaction> get transactions => _transactions;
  bool get isLoading => _isLoading;
  String? get error => _error;
  DateTime get selectedDate => _selectedDate;

  // Computed properties for daily summary
  double get totalDue {
    return _transactions
        .where((t) => t.type == TransactionTypes.due)
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  double get totalPayment {
    return _transactions
        .where((t) => t.type == TransactionTypes.payment)
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  double get totalExpense {
    return _transactions
        .where((t) => t.type == TransactionTypes.expense)
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  double get netProfit => totalPayment - totalDue - totalExpense;

  /// Load transactions for the selected date
  Future<void> loadTransactions() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _transactions = await _repository.getTransactionsWithAccountsByDate(_selectedDate);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Set selected date and reload transactions
  Future<void> setSelectedDate(DateTime date) async {
    _selectedDate = date;
    await loadTransactions();
  }

  /// Go to next day
  Future<void> nextDay() async {
    _selectedDate = _selectedDate.add(const Duration(days: 1));
    await loadTransactions();
  }

  /// Go to previous day
  Future<void> previousDay() async {
    _selectedDate = _selectedDate.subtract(const Duration(days: 1));
    await loadTransactions();
  }

  /// Add a new transaction
  Future<bool> addTransaction({
    required int accountId,
    required double amount,
    required String type,
    String? description,
    DateTime? date,
  }) async {
    try {
      final transaction = model.Transaction(
        accountId: accountId,
        date: date ?? _selectedDate,
        amount: amount,
        type: type,
        description: description,
      );
      await _repository.createTransaction(transaction);
      await loadTransactions(); // Reload transactions
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Update a transaction
  Future<bool> updateTransaction(model.Transaction transaction) async {
    try {
      await _repository.updateTransaction(transaction);
      await loadTransactions(); // Reload transactions
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Delete a transaction
  Future<bool> deleteTransaction(int id) async {
    try {
      await _repository.deleteTransaction(id);
      await loadTransactions(); // Reload transactions
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Get transactions for a specific account
  Future<List<model.Transaction>> getTransactionsByAccount(int accountId) async {
    try {
      return await _repository.getTransactionsByAccount(accountId);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return [];
    }
  }
}
