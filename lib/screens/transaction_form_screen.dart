import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/account_provider.dart';
import '../providers/transaction_provider.dart';
import '../models/transaction.dart' as model;
import '../utils/constants.dart';
import '../utils/theme.dart';
import '../utils/number_to_text.dart';
import 'package:intl/intl.dart';

class TransactionFormScreen extends StatefulWidget {
  final model.Transaction? transaction; // null = add mode, not null = edit mode
  
  const TransactionFormScreen({super.key, this.transaction});

  @override
  State<TransactionFormScreen> createState() => _TransactionFormScreenState();
}

class _TransactionFormScreenState extends State<TransactionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _accountController = TextEditingController();
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();
  
  String _transactionType = TransactionTypes.due;
  int? _selectedAccountId;
  Map<String, double>? _accountBalance;
  bool _isLoadingBalance = false;

  @override
  void initState() {
    super.initState();
    
    // If editing, load transaction data
    if (widget.transaction != null) {
      final transaction = widget.transaction!;
      _transactionType = transaction.type;
      _selectedAccountId = transaction.accountId;
      _amountController.text = transaction.amount == transaction.amount.toInt()
          ? transaction.amount.toInt().toString()
          : transaction.amount.toString();
      _descriptionController.text = transaction.description ?? '';
      
      // Load account name
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        final accountProvider = context.read<AccountProvider>();
        await accountProvider.loadAccounts();
        final account = accountProvider.accounts.firstWhere(
          (acc) => acc.id == transaction.accountId,
          orElse: () => accountProvider.accounts.first,
        );
        setState(() {
          _accountController.text = account.name;
        });
        await _loadAccountBalance(_selectedAccountId!);
      });
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.read<AccountProvider>().loadAccounts();
      });
    }
  }

  Future<void> _loadAccountBalance(int accountId) async {
    setState(() {
      _isLoadingBalance = true;
    });

    final balance =
        await context.read<AccountProvider>().getAccountBalance(accountId);

    setState(() {
      _accountBalance = balance;
      _isLoadingBalance = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final accountProvider = context.watch<AccountProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.transaction == null ? 'إضافة عملية' : 'تعديل عملية'),
        actions: widget.transaction != null
            ? [
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: _deleteTransaction,
                  tooltip: 'حذف العملية',
                ),
              ]
            : null,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Account autocomplete
            Autocomplete<String>(
              optionsBuilder: (TextEditingValue textEditingValue) {
                if (textEditingValue.text.isEmpty) {
                  return accountProvider.accounts
                      .map((account) => account.name);
                }
                return accountProvider.accounts
                    .where((account) => account.name
                        .toLowerCase()
                        .contains(textEditingValue.text.toLowerCase()))
                    .map((account) => account.name);
              },
              onSelected: (String selection) async {
                _accountController.text = selection;
                final account = accountProvider.accounts
                    .firstWhere((account) => account.name == selection);
                _selectedAccountId = account.id;
                if (_selectedAccountId != null) {
                  await _loadAccountBalance(_selectedAccountId!);
                }
              },
              fieldViewBuilder: (context, controller, focusNode, onSubmitted) {
                if (controller.text.isEmpty && _accountController.text.isNotEmpty) {
                  // Apply async loaded account name to Autocomplete's internal controller
                  controller.text = _accountController.text;
                }
                _accountController.text = controller.text;
                
                return TextFormField(
                  controller: controller,
                  focusNode: focusNode,
                  style: const TextStyle(fontFamily: 'Cairo', color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'اسم الحساب',
                    hintText: 'ابحث عن حساب أو أنشئ جديد',
                    prefixIcon: Icon(Icons.person),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'الرجاء إدخال اسم الحساب';
                    }
                    return null;
                  },
                  onChanged: (value) {
                    _accountController.text = value;
                    // Reset selected account if text changed
                    if (_selectedAccountId != null) {
                      final account = accountProvider.accounts.firstWhere(
                        (account) => account.name == value,
                        orElse: () => accountProvider.accounts.first,
                      );
                      if (account.name != value) {
                        setState(() {
                          _selectedAccountId = null;
                          _accountBalance = null;
                        });
                      }
                    }
                  },
                );
              },
            ),

            const SizedBox(height: 16),

            // Account balance summary (if account is selected)
            if (_selectedAccountId != null && _accountBalance != null)
              Card(
                color: AppTheme.accentColor.withOpacity(0.1),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ملخص الحساب',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const Divider(),
                      _buildBalanceRow('إجمالي الديون',
                          _accountBalance!['totalDue']!, AppTheme.errorColor),
                      _buildBalanceRow('إجمالي الدفعات',
                          _accountBalance!['totalPayment']!, AppTheme.accentColor),
                      const Divider(),
                      _buildBalanceRow(
                        'الرصيد المتبقي',
                        _accountBalance!['balance']!,
                        _accountBalance!['balance']! > 0
                            ? AppTheme.errorColor
                            : AppTheme.accentColor,
                        isBold: true,
                      ),
                    ],
                  ),
                ),
              ),

            if (_isLoadingBalance)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(child: CircularProgressIndicator()),
                ),
              ),

            const SizedBox(height: 16),

            // Transaction type
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'نوع العملية',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: RadioListTile<String>(
                            title: const Text('دين'),
                            value: TransactionTypes.due,
                            groupValue: _transactionType,
                            onChanged: (value) {
                              setState(() {
                                _transactionType = value!;
                              });
                            },
                            activeColor: AppTheme.errorColor,
                          ),
                        ),
                        Expanded(
                          child: RadioListTile<String>(
                            title: const Text('دفعة'),
                            value: TransactionTypes.payment,
                            groupValue: _transactionType,
                            onChanged: (value) {
                              setState(() {
                                _transactionType = value!;
                              });
                            },
                            activeColor: AppTheme.accentColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Amount
            TextFormField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'المبلغ',
                hintText: '0.00',
                prefixIcon: Icon(Icons.attach_money),
              ),
              onChanged: (value) {
                setState(() {}); // Rebuild to show amount in words
              },
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'الرجاء إدخال المبلغ';
                }
                final amount = double.tryParse(value);
                if (amount == null || amount <= 0) {
                  return 'الرجاء إدخال مبلغ صحيح';
                }
                return null;
              },
            ),

            // Amount in words
            if (_amountController.text.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8, right: 16, left: 16),
                child: Text(
                  NumberToArabicText.convert(
                    double.tryParse(_amountController.text) ?? 0,
                  ),
                  style: TextStyle(
                    fontSize: 14,
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),

            const SizedBox(height: 16),

            // Description (optional)
            TextFormField(
              controller: _descriptionController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'الوصف (اختياري)',
                hintText: 'أضف ملاحظة عن هذه العملية',
                prefixIcon: Icon(Icons.notes),
              ),
            ),

            const SizedBox(height: 24),

            // Save button
            ElevatedButton(
              onPressed: _saveTransaction,
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 4),
                child: Text('حفظ العملية'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBalanceRow(String label, double amount, Color color,
      {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            NumberFormat('#,##0.##').format(amount),
            style: TextStyle(
              fontSize: 14,
              color: color,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _saveTransaction() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final accountProvider = context.read<AccountProvider>();
    final transactionProvider = context.read<TransactionProvider>();

    // If editing, update the transaction
    if (widget.transaction != null) {
      final updatedTransaction = widget.transaction!.copyWith(
        amount: double.parse(_amountController.text),
        type: _transactionType,
        description: _descriptionController.text.isEmpty
            ? null
            : _descriptionController.text,
      );

      final success = await transactionProvider.updateTransaction(updatedTransaction);

      if (!mounted) return;

      if (success) {
        Navigator.of(context).pop(true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم تحديث العملية بنجاح'),
            backgroundColor: AppTheme.accentColor,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('فشل في تحديث العملية: ${transactionProvider.error}'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
      return;
    }

    // Otherwise, create new transaction
    // Check if account exists or create new one
    int accountId;
    if (_selectedAccountId != null) {
      accountId = _selectedAccountId!;
    } else {
      final inputName = _accountController.text.trim();
      try {
        // Check if user typed an existing account name but didn't tap it
        final existingAccount = accountProvider.accounts.firstWhere(
          (account) => account.name.toLowerCase() == inputName.toLowerCase(),
        );
        accountId = existingAccount.id!;
      } catch (_) {
        // Create new account
        final success = await accountProvider.addAccount(inputName);
        if (!success) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('فشل في إنشاء الحساب'),
              backgroundColor: AppTheme.errorColor,
            ),
          );
          return;
        }
        // Find the newly created account
        await accountProvider.loadAccounts();
        final account = accountProvider.accounts
            .firstWhere((account) => account.name == inputName);
        accountId = account.id!;
      }
    }

    // Create transaction
    final success = await transactionProvider.addTransaction(
      accountId: accountId,
      amount: double.parse(_amountController.text),
      type: _transactionType,
      description: _descriptionController.text.isEmpty
          ? null
          : _descriptionController.text,
    );

    if (!mounted) return;

    if (success) {
      Navigator.of(context).pop(true); // Return true to indicate success
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم حفظ العملية بنجاح'),
          backgroundColor: AppTheme.accentColor,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('فشل في حفظ العملية: ${transactionProvider.error}'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
    }
  }

  Future<void> _deleteTransaction() async {
    if (widget.transaction == null) return;

    // Show confirmation dialog
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: const Text('هل أنت متأكد من حذف هذه العملية؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('حذف'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final transactionProvider = context.read<TransactionProvider>();
    final success = await transactionProvider.deleteTransaction(widget.transaction!.id!);

    if (!mounted) return;

    if (success) {
      Navigator.of(context).pop(true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم حذف العملية بنجاح'),
          backgroundColor: Colors.orange,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('فشل في حذف العملية: ${transactionProvider.error}'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
    }
  }

  @override
  void dispose() {
    _accountController.dispose();
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }
}

