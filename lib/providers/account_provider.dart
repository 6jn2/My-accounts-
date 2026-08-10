import 'package:flutter/foundation.dart';
import '../database/repository.dart';
import '../models/account.dart';

class AccountProvider with ChangeNotifier {
  final Repository _repository = Repository();
  List<Account> _accounts = [];
  bool _isLoading = false;
  String? _error;

  List<Account> get accounts => _accounts;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Load all accounts from database
  Future<void> loadAccounts() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _accounts = await _repository.getAllAccounts();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Add a new account
  Future<bool> addAccount(String name) async {
    try {
      final account = Account(
        name: name,
        createdAt: DateTime.now(),
      );
      await _repository.createAccount(account);
      await loadAccounts(); // Reload accounts
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Delete an account
  Future<bool> deleteAccount(int id) async {
    try {
      await _repository.deleteAccount(id);
      await loadAccounts(); // Reload accounts
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Search accounts by name
  Future<List<Account>> searchAccounts(String query) async {
    try {
      return await _repository.searchAccounts(query);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return [];
    }
  }

  /// Get account by ID
  Future<Account?> getAccountById(int id) async {
    try {
      return await _repository.getAccountById(id);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  /// Get account balance
  Future<Map<String, double>> getAccountBalance(int accountId) async {
    try {
      return await _repository.getAccountBalance(accountId);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return {
        'totalDue': 0,
        'totalPayment': 0,
        'balance': 0,
      };
    }
  }
}
