import 'package:sqflite/sqflite.dart';
import '../database/database_helper.dart';
import '../models/account.dart';
import '../models/transaction.dart' as model;
import '../utils/constants.dart';

class Repository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  // ==================== ACCOUNTS OPERATIONS ====================

  /// Create a new account
  Future<int> createAccount(Account account) async {
    final db = await _dbHelper.database;
    return await db.insert(
      DatabaseConstants.accountsTable,
      account.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  /// Get all accounts
  Future<List<Account>> getAllAccounts() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.accountsTable,
      where: '${DatabaseConstants.accountId} != ?',
      whereArgs: [-1],
      orderBy: '${DatabaseConstants.accountName} ASC',
    );
    return List.generate(maps.length, (i) => Account.fromMap(maps[i]));
  }

  /// Get account by ID
  Future<Account?> getAccountById(int id) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.accountsTable,
      where: '${DatabaseConstants.accountId} = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return Account.fromMap(maps.first);
  }

  /// Search accounts by name
  Future<List<Account>> searchAccounts(String query) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.accountsTable,
      where: '${DatabaseConstants.accountName} LIKE ? AND ${DatabaseConstants.accountId} != ?',
      whereArgs: ['%$query%', -1],
      orderBy: '${DatabaseConstants.accountName} ASC',
    );
    return List.generate(maps.length, (i) => Account.fromMap(maps[i]));
  }

  /// Update account
  Future<int> updateAccount(Account account) async {
    final db = await _dbHelper.database;
    return await db.update(
      DatabaseConstants.accountsTable,
      account.toMap(),
      where: '${DatabaseConstants.accountId} = ?',
      whereArgs: [account.id],
    );
  }

  /// Delete account (will cascade delete all transactions)
  Future<int> deleteAccount(int id) async {
    final db = await _dbHelper.database;
    return await db.delete(
      DatabaseConstants.accountsTable,
      where: '${DatabaseConstants.accountId} = ?',
      whereArgs: [id],
    );
  }

  // ==================== TRANSACTIONS OPERATIONS ====================

  /// Create a new transaction
  Future<int> createTransaction(model.Transaction transaction) async {
    final db = await _dbHelper.database;
    if (transaction.accountId == -1) {
      // Ensure dummy account exists for expenses to satisfy foreign key constraint
      await db.rawInsert(
        'INSERT OR IGNORE INTO ${DatabaseConstants.accountsTable} '
        '(${DatabaseConstants.accountId}, ${DatabaseConstants.accountName}, ${DatabaseConstants.accountCreatedAt}) '
        'VALUES (?, ?, ?)',
        [-1, 'الخرج العام', DateTime.now().toIso8601String()]
      );
    }
    return await db.insert(
      DatabaseConstants.transactionsTable,
      transaction.toMap(),
    );
  }

  /// Get all transactions
  Future<List<model.Transaction>> getAllTransactions() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.transactionsTable,
      orderBy: '${DatabaseConstants.transactionDate} DESC',
    );
    return List.generate(maps.length, (i) => model.Transaction.fromMap(maps[i]));
  }

  /// Get transactions by date
  Future<List<model.Transaction>> getTransactionsByDate(DateTime date) async {
    final db = await _dbHelper.database;
    // Get start and end of day
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = DateTime(date.year, date.month, date.day, 23, 59, 59);

    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.transactionsTable,
      where: '${DatabaseConstants.transactionDate} >= ? AND ${DatabaseConstants.transactionDate} <= ?',
      whereArgs: [startOfDay.toIso8601String(), endOfDay.toIso8601String()],
      orderBy: '${DatabaseConstants.transactionDate} DESC',
    );
    return List.generate(maps.length, (i) => model.Transaction.fromMap(maps[i]));
  }

  /// Get transactions by account
  Future<List<model.Transaction>> getTransactionsByAccount(int accountId) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.transactionsTable,
      where: '${DatabaseConstants.transactionAccountId} = ?',
      whereArgs: [accountId],
      orderBy: '${DatabaseConstants.transactionDate} DESC',
    );
    return List.generate(maps.length, (i) => model.Transaction.fromMap(maps[i]));
  }

  /// Get transactions by date range
  Future<List<model.Transaction>> getTransactionsByDateRange(
    DateTime startDate,
    DateTime endDate,
  ) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.transactionsTable,
      where: '${DatabaseConstants.transactionDate} >= ? AND ${DatabaseConstants.transactionDate} <= ?',
      whereArgs: [startDate.toIso8601String(), endDate.toIso8601String()],
      orderBy: '${DatabaseConstants.transactionDate} DESC',
    );
    return List.generate(maps.length, (i) => model.Transaction.fromMap(maps[i]));
  }

  /// Update transaction
  Future<int> updateTransaction(model.Transaction transaction) async {
    final db = await _dbHelper.database;
    return await db.update(
      DatabaseConstants.transactionsTable,
      transaction.toMap(),
      where: '${DatabaseConstants.transactionId} = ?',
      whereArgs: [transaction.id],
    );
  }

  /// Delete transaction
  Future<int> deleteTransaction(int id) async {
    final db = await _dbHelper.database;
    return await db.delete(
      DatabaseConstants.transactionsTable,
      where: '${DatabaseConstants.transactionId} = ?',
      whereArgs: [id],
    );
  }

  // ==================== REPORTS & CALCULATIONS ====================

  /// Get account balance summary
  Future<Map<String, double>> getAccountBalance(int accountId) async {
    final transactions = await getTransactionsByAccount(accountId);
    
    double totalDue = 0;
    double totalPayment = 0;

    for (var transaction in transactions) {
      if (transaction.type == TransactionTypes.due) {
        totalDue += transaction.amount;
      } else if (transaction.type == TransactionTypes.payment) {
        totalPayment += transaction.amount;
      }
    }

    return {
      'totalDue': totalDue,
      'totalPayment': totalPayment,
      'balance': totalDue - totalPayment,
    };
  }

  /// Get daily report
  Future<Map<String, double>> getDailyReport(DateTime date) async {
    final transactions = await getTransactionsByDate(date);
    
    double totalDue = 0;
    double totalPayment = 0;

    for (var transaction in transactions) {
      if (transaction.type == TransactionTypes.due) {
        totalDue += transaction.amount;
      } else if (transaction.type == TransactionTypes.payment) {
        totalPayment += transaction.amount;
      }
    }

    return {
      'totalDue': totalDue,
      'totalPayment': totalPayment,
      'netProfit': totalPayment - totalDue,
    };
  }

  /// Get monthly report
  Future<Map<String, double>> getMonthlyReport(int month, int year) async {
    final startDate = DateTime(year, month, 1);
    final endDate = DateTime(year, month + 1, 0, 23, 59, 59);
    
    final transactions = await getTransactionsByDateRange(startDate, endDate);
    
    double totalDue = 0;
    double totalPayment = 0;

    for (var transaction in transactions) {
      if (transaction.type == TransactionTypes.due) {
        totalDue += transaction.amount;
      } else if (transaction.type == TransactionTypes.payment) {
        totalPayment += transaction.amount;
      }
    }

    return {
      'totalDue': totalDue,
      'totalPayment': totalPayment,
      'netProfit': totalPayment - totalDue,
    };
  }

  /// Get transaction with account details
  Future<Map<String, dynamic>> getTransactionWithAccount(int transactionId) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.rawQuery('''
      SELECT 
        t.*,
        a.${DatabaseConstants.accountName} as account_name
      FROM ${DatabaseConstants.transactionsTable} t
      INNER JOIN ${DatabaseConstants.accountsTable} a
        ON t.${DatabaseConstants.transactionAccountId} = a.${DatabaseConstants.accountId}
      WHERE t.${DatabaseConstants.transactionId} = ?
    ''', [transactionId]);
    
    if (maps.isEmpty) return {};
    return maps.first;
  }

  /// Get transactions with account details by date (for display in UI)
  Future<List<model.Transaction>> getTransactionsWithAccountsByDate(DateTime date) async {
    // Get transactions by date
    return await getTransactionsByDate(date);
  }
}
