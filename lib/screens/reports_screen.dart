import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/report_provider.dart';
import '../database/repository.dart';
import '../models/transaction.dart';
import '../services/pdf_service.dart';
import '../utils/theme.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _percentageController = TextEditingController(text: '0');
  bool _isPrinting = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<ReportProvider>();
      provider.loadDailyReport(DateTime.now());
      provider.loadMonthlyReport(DateTime.now().month, DateTime.now().year);
    });
  }

  // ──────────────────────────────────────────────────────────────
  // PDF helpers
  // ──────────────────────────────────────────────────────────────

  Future<void> _printDailyPdf(ReportProvider provider) async {
    setState(() => _isPrinting = true);
    try {
      final repo = Repository();
      final transactions =
          await repo.getTransactionsByDate(provider.selectedDailyDate);
      // Build account names map
      final allAccounts = await repo.getAllAccounts();
      final accountNames = {for (final a in allAccounts) a.id!: a.name};
      await PdfService.printDailyReport(
        date: provider.selectedDailyDate,
        report: provider.dailyReport,
        transactions: transactions,
        accountNames: accountNames,
      );
    } finally {
      if (mounted) setState(() => _isPrinting = false);
    }
  }

  Future<void> _printMonthlyPdf(ReportProvider provider) async {
    setState(() => _isPrinting = true);
    try {
      final repo = Repository();
      final startDate =
          DateTime(provider.selectedYear, provider.selectedMonth, 1);
      final endDate = DateTime(
          provider.selectedYear, provider.selectedMonth + 1, 0, 23, 59, 59);
      final transactions =
          await repo.getTransactionsByDateRange(startDate, endDate);
      // Build account names map
      final allAccounts = await repo.getAllAccounts();
      final accountNames = {for (final a in allAccounts) a.id!: a.name};
      await PdfService.printMonthlyReport(
        month: provider.selectedMonth,
        year: provider.selectedYear,
        report: provider.monthlyReport,
        transactions: transactions,
        profitPercentage: provider.profitPercentage,
        accountNames: accountNames,
      );
    } finally {
      if (mounted) setState(() => _isPrinting = false);
    }
  }

  // ──────────────────────────────────────────────────────────────
  // Build
  // ──────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('التقارير'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'التقرير اليومي'),
            Tab(text: ' التقرير الشهري'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildDailyReport(),
          _buildMonthlyReport(),
        ],
      ),
    );
  }

  Widget _buildDailyReport() {
    return Consumer<ReportProvider>(
      builder: (context, provider, child) {
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Date selector
            Card(
              child: ListTile(
                leading: const Icon(Icons.calendar_today),
                title: const Text('اختر التاريخ'),
                subtitle: Text(
                  DateFormat('dd/MM/yyyy').format(provider.selectedDailyDate),
                ),
                trailing: const Icon(Icons.arrow_drop_down),
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: provider.selectedDailyDate,
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                    locale: const Locale('ar', 'SA'),
                  );
                  if (date != null) {
                    provider.loadDailyReport(date);
                  }
                },
              ),
            ),

            const SizedBox(height: 16),

            // Report summary
            if (provider.isLoading)
              const Center(child: CircularProgressIndicator())
            else ...[
              _buildReportCard(
                'ملخص اليوم',
                provider.dailyReport,
              ),
              const SizedBox(height: 16),

              // PDF print button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _isPrinting
                      ? null
                      : () => _printDailyPdf(provider),
                  icon: _isPrinting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.picture_as_pdf_outlined),
                  label: Text(
                      _isPrinting ? 'جاري التجهيز...' : 'طباعة / حفظ PDF'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFEF4444),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _buildMonthlyReport() {
    return Consumer<ReportProvider>(
      builder: (context, provider, child) {
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Month/Year selector
            Card(
              child: ListTile(
                leading: const Icon(Icons.calendar_month),
                title: const Text('اختر الشهر والسنة'),
                subtitle: Text(
                  '${_getMonthName(provider.selectedMonth)} ${provider.selectedYear}',
                ),
                trailing: const Icon(Icons.arrow_drop_down),
                onTap: () {
                  _showMonthYearPicker(provider);
                },
              ),
            ),

            const SizedBox(height: 16),

            // Report summary
            if (provider.isLoading)
              const Center(child: CircularProgressIndicator())
            else ...[
              _buildReportCard(
                'ملخص الشهر',
                provider.monthlyReport,
              ),

              const SizedBox(height: 16),

              // Profit calculator
              _buildProfitCalculator(provider),

              const SizedBox(height: 16),

              // PDF print button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _isPrinting
                      ? null
                      : () => _printMonthlyPdf(provider),
                  icon: _isPrinting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.picture_as_pdf_outlined),
                  label: Text(
                      _isPrinting ? 'جاري التجهيز...' : 'طباعة / حفظ PDF'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFEF4444),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _buildReportCard(String title, Map<String, double> report) {
    final totalDue = report['totalDue'] ?? 0;
    final totalPayment = report['totalPayment'] ?? 0;
    final netProfit = report['netProfit'] ?? 0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const Divider(),
            _buildReportRow(
              'إجمالي الديون',
              totalDue,
              AppTheme.errorColor,
              Icons.arrow_upward,
            ),
            _buildReportRow(
              'إجمالي الدفعات',
              totalPayment,
              AppTheme.accentColor,
              Icons.arrow_downward,
            ),
            const Divider(),
            _buildReportRow(
              'صافي الربح',
              netProfit,
              netProfit >= 0 ? AppTheme.accentColor : AppTheme.errorColor,
              Icons.account_balance_wallet,
              isBold: true,
              isLarge: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReportRow(
    String label,
    double amount,
    Color color,
    IconData icon, {
    bool isBold = false,
    bool isLarge = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: color, size: isLarge ? 24 : 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: isLarge ? 16 : 14,
                fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
          Text(
            NumberFormat('#,##0.##').format(amount.abs()),
            style: TextStyle(
              fontSize: isLarge ? 18 : 16,
              color: color,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfitCalculator(ReportProvider provider) {
    return Card(
      color: AppTheme.secondaryColor.withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.calculate, color: AppTheme.secondaryColor),
                const SizedBox(width: 8),
                Text(
                  'حاسبة نسبة الربح',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.secondaryColor,
                      ),
                ),
              ],
            ),
            const Divider(),

            // Percentage input
            TextField(
              controller: _percentageController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'النسبة المئوية',
                hintText: '0',
                suffixText: '%',
                prefixIcon: Icon(Icons.percent),
              ),
              onChanged: (value) {
                final percentage = double.tryParse(value) ?? 0;
                provider.setProfitPercentage(percentage);
              },
            ),

            const SizedBox(height: 16),

            // Calculations
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  _buildCalculatorRow(
                    'صافي الربح',
                    provider.netProfit,
                    AppTheme.primaryColor,
                  ),
                  const Divider(),
                  _buildCalculatorRow(
                    'قيمة النسبة (${provider.profitPercentage.toStringAsFixed(1)}%)',
                    provider.profitShare,
                    AppTheme.secondaryColor,
                  ),
                  const Divider(),
                  _buildCalculatorRow(
                    'المبلغ المتبقي',
                    provider.remainingAmount,
                    AppTheme.accentColor,
                    isBold: true,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCalculatorRow(
    String label,
    double amount,
    Color color, {
    bool isBold = false,
  }) {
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
            NumberFormat('#,##0.##').format(amount.abs()),
            style: TextStyle(
              fontSize: 16,
              color: color,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  void _showMonthYearPicker(ReportProvider provider) {
    showDialog(
      context: context,
      builder: (context) {
        int selectedMonth = provider.selectedMonth;
        int selectedYear = provider.selectedYear;

        return AlertDialog(
          title: const Text('اختر الشهر والسنة'),
          content: StatefulBuilder(
            builder: (context, setState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Month selector
                  DropdownButtonFormField<int>(
                    value: selectedMonth,
                    decoration: const InputDecoration(
                      labelText: 'الشهر',
                    ),
                    items: List.generate(12, (index) {
                      return DropdownMenuItem(
                        value: index + 1,
                        child: Text(_getMonthName(index + 1)),
                      );
                    }),
                    onChanged: (value) {
                      setState(() {
                        selectedMonth = value!;
                      });
                    },
                  ),
                  const SizedBox(height: 16),

                  // Year selector
                  DropdownButtonFormField<int>(
                    value: selectedYear,
                    decoration: const InputDecoration(
                      labelText: 'السنة',
                    ),
                    items: List.generate(10, (index) {
                      final year = DateTime.now().year - 5 + index;
                      return DropdownMenuItem(
                        value: year,
                        child: Text(year.toString()),
                      );
                    }),
                    onChanged: (value) {
                      setState(() {
                        selectedYear = value!;
                      });
                    },
                  ),
                ],
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () {
                provider.loadMonthlyReport(selectedMonth, selectedYear);
                Navigator.pop(context);
              },
              child: const Text('تطبيق'),
            ),
          ],
        );
      },
    );
  }

  String _getMonthName(int month) {
    const months = [
      'يناير',
      'فبراير',
      'مارس',
      'أبريل',
      'مايو',
      'يونيو',
      'يوليو',
      'أغسطس',
      'سبتمبر',
      'أكتوبر',
      'نوفمبر',
      'ديسمبر',
    ];
    return months[month - 1];
  }

  @override
  void dispose() {
    _tabController.dispose();
    _percentageController.dispose();
    super.dispose();
  }
}

