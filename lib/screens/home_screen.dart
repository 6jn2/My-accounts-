import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/transaction_provider.dart';
import '../providers/account_provider.dart';
import '../utils/theme.dart';
import '../utils/constants.dart';
import 'transaction_form_screen.dart';
import 'expense_form_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _animController.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TransactionProvider>().loadTransactions();
      context.read<AccountProvider>().loadAccounts();
    });
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tp = context.watch<TransactionProvider>();
    final size = MediaQuery.of(context).size;
    final padding = MediaQuery.of(context).padding;
    final arabicDate = DateFormat('EEEE، dd MMMM yyyy', 'ar').format(tp.selectedDate);

    return Scaffold(
      backgroundColor: AppTheme.bg100,
      body: FadeTransition(
        opacity: _fadeAnim,
        child: CustomScrollView(
          slivers: [
            // ── Header ──────────────────────────────────────────
            SliverToBoxAdapter(
              child: _buildHeader(context, tp, arabicDate, size, padding),
            ),

            // ── Summary Cards ────────────────────────────────────
            SliverToBoxAdapter(
              child: _buildSummarySection(context, tp, size),
            ),

            // ── Section Title ────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'العمليات',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    if (tp.transactions.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppTheme.primary.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${tp.transactions.length} عملية',
                          style: const TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 12,
                            color: AppTheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),

            // ── Transactions List ────────────────────────────────
            tp.isLoading
                ? const SliverFillRemaining(
                    child: Center(child: CircularProgressIndicator(color: AppTheme.primary)),
                  )
                : tp.transactions.isEmpty
                    ? SliverFillRemaining(child: _buildEmpty())
                    : SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, i) => Padding(
                            padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                            child: _buildTransactionCard(context, tp.transactions[i], tp),
                          ),
                          childCount: tp.transactions.length,
                        ),
                      ),

            // Bottom padding for FAB
            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
      ),
      floatingActionButton: _buildFABs(context, tp),
    );
  }

  // ── Header ─────────────────────────────────────────────────────
  Widget _buildHeader(BuildContext context, TransactionProvider tp,
      String arabicDate, Size size, EdgeInsets padding) {
    return Container(
      padding: EdgeInsets.fromLTRB(20, padding.top + 16, 20, 24),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1E1E35), Color(0xFF0F0F1A)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'العمليات اليومية',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    arabicDate,
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 13,
                      color: Colors.white.withOpacity(0.55),
                    ),
                  ),
                ],
              ),
              IconButton(
                onPressed: () => tp.loadTransactions(),
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.bg400,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white.withOpacity(0.08)),
                  ),
                  child: const Icon(Icons.refresh_rounded, color: Colors.white, size: 20),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // Date Selector
          _buildDateSelector(context, tp),
        ],
      ),
    );
  }

  Widget _buildDateSelector(BuildContext context, TransactionProvider tp) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.bg400,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Row(
        children: [
          _dateBtn(
            icon: Icons.chevron_right_rounded,
            onTap: () => tp.previousDay(),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: tp.selectedDate,
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2100),
                  locale: const Locale('ar', 'SA'),
                  builder: (ctx, child) => Theme(
                    data: Theme.of(ctx).copyWith(
                      colorScheme: const ColorScheme.dark(primary: AppTheme.primary),
                    ),
                    child: child!,
                  ),
                );
                if (date != null) tp.setSelectedDate(date);
              },
              child: Column(
                children: [
                  Text(
                    DateFormat('dd MMMM yyyy', 'ar').format(tp.selectedDate),
                    style: const TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 2),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.calendar_today_rounded, size: 11, color: AppTheme.primary),
                      const SizedBox(width: 4),
                      Text(
                        'اضغط لتغيير التاريخ',
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 10,
                          color: Colors.white.withOpacity(0.4),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          _dateBtn(
            icon: Icons.chevron_left_rounded,
            onTap: () => tp.nextDay(),
          ),
        ],
      ),
    );
  }

  Widget _dateBtn({required IconData icon, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        child: Icon(icon, color: Colors.white70, size: 22),
      ),
    );
  }

  // ── Summary Section ────────────────────────────────────────────
  Widget _buildSummarySection(BuildContext context, TransactionProvider tp, Size size) {
    final cardW = (size.width - 52) / 3;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      child: Column(
        children: [
          // Expenses full width
          _summaryCard(
            title: 'الخرج',
            amount: tp.totalExpense,
            gradient: AppTheme.amberGradient,
            icon: Icons.shopping_bag_rounded,
            isFullWidth: true,
          ),
          const SizedBox(height: 12),
          // Dues, Payments, Net — 3 cols
          Row(
            children: [
              Expanded(
                child: _summaryCard(
                  title: 'الديون',
                  amount: tp.totalDue,
                  gradient: AppTheme.redGradient,
                  icon: Icons.trending_up_rounded,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _summaryCard(
                  title: 'الدفعات',
                  amount: tp.totalPayment,
                  gradient: AppTheme.greenGradient,
                  icon: Icons.trending_down_rounded,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _summaryCard(
                  title: 'الصافي',
                  amount: tp.netProfit,
                  gradient: tp.netProfit >= 0 ? AppTheme.greenGradient : AppTheme.redGradient,
                  icon: Icons.account_balance_wallet_rounded,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryCard({
    required String title,
    required double amount,
    required LinearGradient gradient,
    required IconData icon,
    bool isFullWidth = false,
  }) {
    final color = gradient.colors.first;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 16,
        vertical: isFullWidth ? 16 : 14,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withOpacity(0.18), color.withOpacity(0.05)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withOpacity(0.3), width: 1),
      ),
      child: isFullWidth
          ? Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    gradient: gradient,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: Colors.white, size: 22),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 13,
                            color: Colors.white.withOpacity(0.6),
                          )),
                      Text(
                        NumberFormat('#,##0.##').format(amount.abs()),
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: color,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            )
          : Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    gradient: gradient,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: Colors.white, size: 18),
                ),
                const SizedBox(height: 8),
                Text(title,
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 11,
                      color: Colors.white.withOpacity(0.55),
                    )),
                const SizedBox(height: 4),
                FittedBox(
                  child: Text(
                    NumberFormat('#,##0.##').format(amount.abs()),
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  // ── Transaction Card ────────────────────────────────────────────
  Widget _buildTransactionCard(BuildContext ctx, dynamic tx, TransactionProvider tp) {
    final isDue = tx.type == TransactionTypes.due;
    final isExpense = tx.type == TransactionTypes.expense;

    final Color color;
    final IconData icon;
    final String label;
    final LinearGradient gradient;

    if (isDue) {
      color = AppTheme.error;
      icon = Icons.arrow_upward_rounded;
      label = 'دين';
      gradient = AppTheme.redGradient;
    } else if (isExpense) {
      color = AppTheme.warning;
      icon = Icons.shopping_cart_rounded;
      label = 'خرج';
      gradient = AppTheme.amberGradient;
    } else {
      color = AppTheme.accent;
      icon = Icons.arrow_downward_rounded;
      label = 'دفعة';
      gradient = AppTheme.greenGradient;
    }

    return GestureDetector(
      onTap: () async {
        final result = await Navigator.push(
          ctx,
          MaterialPageRoute(
            builder: (_) => isExpense
                ? ExpenseFormScreen(transaction: tx)
                : TransactionFormScreen(transaction: tx),
          ),
        );
        if (result == true) tp.loadTransactions();
      },
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.bg300,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white.withOpacity(0.06), width: 1),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: gradient,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    isExpense
                        ? Text(
                            tx.description ?? 'خرج',
                            style: const TextStyle(
                              fontFamily: 'Cairo',
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              fontSize: 14,
                            ),
                          )
                        : FutureBuilder<String>(
                            future: _getAccountName(tx.accountId),
                            builder: (_, s) => Text(
                              s.data ?? '...',
                              style: const TextStyle(
                                fontFamily: 'Cairo',
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                fontSize: 14,
                              ),
                            ),
                          ),
                    const SizedBox(height: 3),
                    if (tx.description != null && tx.description!.isNotEmpty && !isExpense)
                      Text(
                        tx.description!,
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 12,
                          color: Colors.white.withOpacity(0.45),
                        ),
                      )
                    else
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          label,
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 11,
                            color: color,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    NumberFormat('#,##0.##').format(tx.amount),
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Icon(Icons.chevron_left_rounded, color: Colors.white24, size: 18),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: AppTheme.bg300,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withOpacity(0.06)),
            ),
            child: Icon(Icons.receipt_long_outlined, size: 52, color: Colors.white.withOpacity(0.25)),
          ),
          const SizedBox(height: 20),
          Text(
            'لا توجد عمليات في هذا اليوم',
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 16,
              color: Colors.white.withOpacity(0.4),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'اضغط + لإضافة عملية جديدة',
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 13,
              color: Colors.white.withOpacity(0.25),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFABs(BuildContext context, TransactionProvider tp) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        FloatingActionButton.extended(
          onPressed: () async {
            final r = await Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ExpenseFormScreen()),
            );
            if (r == true) tp.loadTransactions();
          },
          heroTag: 'expense_btn',
          backgroundColor: AppTheme.warning,
          foregroundColor: Colors.white,
          elevation: 6,
          icon: const Icon(Icons.shopping_bag_rounded),
          label: const Text('خرج', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold)),
        ),
        const SizedBox(height: 12),
        FloatingActionButton.extended(
          onPressed: () async {
            final r = await Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const TransactionFormScreen()),
            );
            if (r == true) tp.loadTransactions();
          },
          heroTag: 'transaction_btn',
          backgroundColor: AppTheme.primary,
          foregroundColor: Colors.white,
          elevation: 6,
          icon: const Icon(Icons.add_rounded),
          label: const Text('عملية', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }

  Future<String> _getAccountName(int accountId) async {
    final ap = context.read<AccountProvider>();
    if (ap.accounts.isEmpty) await ap.loadAccounts();
    final acc = ap.accounts.firstWhere(
      (a) => a.id == accountId,
      orElse: () => ap.accounts.first,
    );
    return acc.name;
  }
}

