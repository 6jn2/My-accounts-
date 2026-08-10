import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/account_provider.dart';
import '../models/transaction.dart';
import '../database/repository.dart';
import '../services/pdf_service.dart';
import '../utils/theme.dart';
import '../utils/constants.dart';

class AccountStatementScreen extends StatefulWidget {
  final int accountId;
  final String accountName;
  final DateTime? accountCreatedAt;

  const AccountStatementScreen({
    super.key,
    required this.accountId,
    required this.accountName,
    this.accountCreatedAt,
  });

  @override
  State<AccountStatementScreen> createState() => _AccountStatementScreenState();
}

class _AccountStatementScreenState extends State<AccountStatementScreen> {
  List<Transaction> _transactions = [];
  Map<String, double> _balance = {
    'totalDue': 0,
    'totalPayment': 0,
    'balance': 0,
  };
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
    });

    final accountProvider = context.read<AccountProvider>();
    
    // Load transactions from repository
    final Repository repository = Repository();
    final txs = await repository.getTransactionsByAccount(widget.accountId);
    
    // Load balance
    final balance = await accountProvider.getAccountBalance(widget.accountId);

    setState(() {
      _transactions = txs;
      _balance = balance;
      _isLoading = false;
    });
  }

  Future<void> _printPdf() async {
    await PdfService.printAccountStatement(
      accountName: widget.accountName,
      transactions: _transactions,
      balance: _balance,
      createdAt: widget.accountCreatedAt ?? DateTime.now(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.accountName),
        actions: [
          IconButton(
            onPressed: _isLoading ? null : _printPdf,
            icon: const Icon(Icons.picture_as_pdf_outlined),
            tooltip: 'طباعة PDF',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Balance summary
                Card(
                  margin: const EdgeInsets.all(16),
                  color: AppTheme.primaryColor.withOpacity(0.1),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'ملخص الحساب',
                          style:
                              Theme.of(context).textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                        ),
                        const Divider(),
                        _buildBalanceRow(
                          'إجمالي الديون',
                          _balance['totalDue']!,
                          AppTheme.errorColor,
                        ),
                        _buildBalanceRow(
                          'إجمالي الدفعات',
                          _balance['totalPayment']!,
                          AppTheme.accentColor,
                        ),
                        const Divider(),
                        _buildBalanceRow(
                          'الرصيد المتبقي',
                          _balance['balance']!,
                          _balance['balance']! > 0
                              ? AppTheme.errorColor
                              : AppTheme.accentColor,
                          isBold: true,
                          isLarge: true,
                        ),
                      ],
                    ),
                  ),
                ),

                // Transactions list
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Text(
                        'العمليات (${_transactions.length})',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),

                Expanded(
                  child: _transactions.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.receipt_long_outlined,
                                size: 80,
                                color: Colors.grey.shade400,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'لا توجد عمليات لهذا الحساب',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: _transactions.length,
                          itemBuilder: (context, index) {
                            final transaction = _transactions[index];
                            return _buildTransactionCard(transaction);
                          },
                        ),
                ),
              ],
            ),
    );
  }

  Widget _buildBalanceRow(
    String label,
    double amount,
    Color color, {
    bool isBold = false,
    bool isLarge = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: isLarge ? 16 : 14,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            NumberFormat('#,##0.##').format(amount.abs()),
            style: TextStyle(
              fontSize: isLarge ? 18 : 14,
              color: color,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionCard(Transaction transaction) {
    final isDue = transaction.type == TransactionTypes.due;
    final color = isDue ? AppTheme.errorColor : AppTheme.accentColor;
    final icon = isDue ? Icons.add_circle : Icons.remove_circle;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.1),
          child: Icon(icon, color: color),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                isDue ? 'دين' : 'دفعة',
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Text(
              NumberFormat('#,##0.##').format(transaction.amount),
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(DateFormat('dd/MM/yyyy').format(transaction.date)),
            if (transaction.description != null &&
                transaction.description!.isNotEmpty)
              Text(transaction.description!),
          ],
        ),
      ),
    );
  }
}

