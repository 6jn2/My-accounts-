import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/transaction_provider.dart';
import '../models/transaction.dart' as model;
import '../utils/constants.dart';
import '../utils/theme.dart';
import '../utils/number_to_text.dart';
import 'package:intl/intl.dart';

class ExpenseFormScreen extends StatefulWidget {
  final model.Transaction? transaction; // null = add mode, not null = edit mode
  
  const ExpenseFormScreen({super.key, this.transaction});

  @override
  State<ExpenseFormScreen> createState() => _ExpenseFormScreenState();
}

class _ExpenseFormScreenState extends State<ExpenseFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  final _amountController = TextEditingController();
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    
    // If editing, load transaction data
    if (widget.transaction != null) {
      final transaction = widget.transaction!;
      _descriptionController.text = transaction.description ?? '';
      _amountController.text = transaction.amount == transaction.amount.toInt()
          ? transaction.amount.toInt().toString()
          : transaction.amount.toString();
      _selectedDate = transaction.date;
    }
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      locale: const Locale('ar', 'SA'),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final arabicDateFormatter = DateFormat('EEEE، dd MMMM yyyy', 'ar');

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.transaction == null ? 'إضافة خرج' : 'تعديل خرج'),
        backgroundColor: Colors.orange,
        actions: widget.transaction != null
            ? [
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.white),
                  onPressed: _deleteExpense,
                  tooltip: 'حذف الخرج',
                ),
              ]
            : null,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Info card
            Card(
              color: Colors.orange.withOpacity(0.1),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: Colors.orange,
                      size: 24,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'الخرج هي مصاريف عامة غير مرتبطة بحساب معين',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Date selector
            Card(
              child: ListTile(
                leading: const Icon(Icons.calendar_today, color: Colors.orange),
                title: const Text('التاريخ'),
                subtitle: Text(arabicDateFormatter.format(_selectedDate)),
                trailing: const Icon(Icons.edit),
                onTap: () => _selectDate(context),
              ),
            ),

            const SizedBox(height: 16),

            // Description field
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'وصف الخرج',
                hintText: 'مثال: بنزين، كهرباء، صيانة، رواتب...',
                prefixIcon: Icon(Icons.description, color: Colors.orange),
                helperText: 'اكتب سبب الخرج',
              ),
              maxLines: 2,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'الرجاء إدخال وصف الخرج';
                }
                return null;
              },
            ),

            const SizedBox(height: 16),

            // Amount field
            TextFormField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'المبلغ',
                hintText: '0.00',
                prefixIcon: Icon(Icons.attach_money, color: Colors.orange),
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
            if (_amountController.text.isNotEmpty && double.tryParse(_amountController.text) != null)
              Padding(
                padding: const EdgeInsets.only(top: 8, right: 16, left: 16),
                child: Text(
                  NumberToArabicText.convert(
                    double.tryParse(_amountController.text) ?? 0,
                  ),
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.orange,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),

            const SizedBox(height: 24),

            // Summary preview
            if (_amountController.text.isNotEmpty)
              Card(
                color: Colors.orange.withOpacity(0.1),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ملخص الخرج',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const Divider(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('المبلغ:'),
                          Text(
                            NumberFormat('#,##0.##')
                                .format(double.tryParse(_amountController.text) ?? 0),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.orange,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

            const SizedBox(height: 24),

            // Save button
            ElevatedButton.icon(
              onPressed: _saveExpense,
              icon: const Icon(Icons.save),
              label: const Text('حفظ الخرج'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveExpense() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final transactionProvider = context.read<TransactionProvider>();

    // If editing, update the expense
    if (widget.transaction != null) {
      final updatedTransaction = widget.transaction!.copyWith(
        amount: double.parse(_amountController.text),
        description: _descriptionController.text,
        date: _selectedDate,
      );

      final success = await transactionProvider.updateTransaction(updatedTransaction);

      if (!mounted) return;

      if (success) {
        Navigator.of(context).pop(true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم تحديث الخرج بنجاح'),
            backgroundColor: Colors.orange,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('فشل في تحديث الخرج: ${transactionProvider.error}'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
      return;
    }

    // Otherwise, create new expense
    // Save expense with accountId = -1 to indicate it's a general expense
    final success = await transactionProvider.addTransaction(
      accountId: -1, // Special ID for expenses
      amount: double.parse(_amountController.text),
      type: TransactionTypes.expense,
      description: _descriptionController.text,
      date: _selectedDate,
    );

    if (!mounted) return;

    if (success) {
      Navigator.of(context).pop(true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم حفظ الخرج بنجاح'),
          backgroundColor: Colors.orange,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('فشل في حفظ الخرج: ${transactionProvider.error}'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
    }
  }

  Future<void> _deleteExpense() async {
    if (widget.transaction == null) return;

    // Show confirmation dialog
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: const Text('هل أنت متأكد من حذف هذا الخرج؟'),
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
          content: Text('تم حذف الخرج بنجاح'),
          backgroundColor: Colors.orange,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('فشل في حذف الخرج: ${transactionProvider.error}'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
    }
  }
}

