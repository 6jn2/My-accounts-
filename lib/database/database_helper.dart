import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../utils/constants.dart';

class DatabaseHelper {
  // Singleton pattern
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  // Get database instance
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  // Initialize database
  Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, DatabaseConstants.databaseName);

    return await openDatabase(
      path,
      version: DatabaseConstants.databaseVersion,
      onCreate: _createDB,
      onConfigure: _onConfigure,
    );
  }

  // Enable foreign keys
  Future<void> _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  // Create tables
  Future<void> _createDB(Database db, int version) async {
    // Create accounts table
    await db.execute('''
      CREATE TABLE ${DatabaseConstants.accountsTable} (
        ${DatabaseConstants.accountId} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${DatabaseConstants.accountName} TEXT UNIQUE NOT NULL,
        ${DatabaseConstants.accountCreatedAt} TEXT NOT NULL
      )
    ''');

    // Create transactions table
    await db.execute('''
      CREATE TABLE ${DatabaseConstants.transactionsTable} (
        ${DatabaseConstants.transactionId} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${DatabaseConstants.transactionAccountId} INTEGER NOT NULL,
        ${DatabaseConstants.transactionDate} TEXT NOT NULL,
        ${DatabaseConstants.transactionAmount} REAL NOT NULL,
        ${DatabaseConstants.transactionType} TEXT NOT NULL,
        ${DatabaseConstants.transactionDescription} TEXT,
        FOREIGN KEY (${DatabaseConstants.transactionAccountId}) 
          REFERENCES ${DatabaseConstants.accountsTable} (${DatabaseConstants.accountId}) 
          ON DELETE CASCADE
      )
    ''');

    // Create index on date for faster queries
    await db.execute('''
      CREATE INDEX idx_transaction_date 
      ON ${DatabaseConstants.transactionsTable} (${DatabaseConstants.transactionDate})
    ''');

    // Create index on account_id for faster queries
    await db.execute('''
      CREATE INDEX idx_transaction_account 
      ON ${DatabaseConstants.transactionsTable} (${DatabaseConstants.transactionAccountId})
    ''');
  }

  // Close database
  Future<void> close() async {
    final db = await database;
    await db.close();
    _database = null;
  }

  // Delete database (useful for testing)
  Future<void> deleteDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, DatabaseConstants.databaseName);
    await databaseFactory.deleteDatabase(path);
    _database = null;
  }
}
