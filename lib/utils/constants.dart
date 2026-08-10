// Database constants
class DatabaseConstants {
  // Database info
  static const String databaseName = 'accounts.db';
  static const int databaseVersion = 1;

  // Table names
  static const String accountsTable = 'accounts';
  static const String transactionsTable = 'transactions';

  // Accounts table columns
  static const String accountId = 'id';
  static const String accountName = 'name';
  static const String accountCreatedAt = 'created_at';

  // Transactions table columns
  static const String transactionId = 'id';
  static const String transactionAccountId = 'account_id';
  static const String transactionDate = 'date';
  static const String transactionAmount = 'amount';
  static const String transactionType = 'type';
  static const String transactionDescription = 'description';
}

// Date formats
class DateFormats {
  static const String dateOnly = 'yyyy-MM-dd';
  static const String dateTime = 'yyyy-MM-dd HH:mm:ss';
  static const String displayDate = 'dd/MM/yyyy';
  static const String displayDateTime = 'dd/MM/yyyy HH:mm';
  static const String arabicDate = 'EEEE، dd MMMM yyyy';
}

// Transaction types
class TransactionTypes {
  static const String due = 'due';
  static const String payment = 'payment';
  static const String expense = 'expense'; // خرج
}
