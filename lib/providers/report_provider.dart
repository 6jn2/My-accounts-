import 'package:flutter/foundation.dart';
import '../database/repository.dart';

class ReportProvider with ChangeNotifier {
  final Repository _repository = Repository();
  bool _isLoading = false;
  String? _error;

  // Daily report
  DateTime _selectedDailyDate = DateTime.now();
  Map<String, double> _dailyReport = {};

  // Monthly report
  int _selectedMonth = DateTime.now().month;
  int _selectedYear = DateTime.now().year;
  Map<String, double> _monthlyReport = {};

  // Profit calculator
  double _profitPercentage = 0;

  // Getters
  bool get isLoading => _isLoading;
  String? get error => _error;
  DateTime get selectedDailyDate => _selectedDailyDate;
  Map<String, double> get dailyReport => _dailyReport;
  int get selectedMonth => _selectedMonth;
  int get selectedYear => _selectedYear;
  Map<String, double> get monthlyReport => _monthlyReport;
  double get profitPercentage => _profitPercentage;

  // Computed properties for profit calculator
  double get netProfit => _monthlyReport['netProfit'] ?? 0;
  double get profitShare => netProfit * (_profitPercentage / 100);
  double get remainingAmount => netProfit - profitShare;

  /// Load daily report
  Future<void> loadDailyReport(DateTime date) async {
    _selectedDailyDate = date;
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _dailyReport = await _repository.getDailyReport(date);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load monthly report
  Future<void> loadMonthlyReport(int month, int year) async {
    _selectedMonth = month;
    _selectedYear = year;
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _monthlyReport = await _repository.getMonthlyReport(month, year);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Set profit percentage for calculator
  void setProfitPercentage(double percentage) {
    _profitPercentage = percentage;
    notifyListeners();
  }

  /// Reload current reports
  Future<void> reloadReports() async {
    await loadDailyReport(_selectedDailyDate);
    await loadMonthlyReport(_selectedMonth, _selectedYear);
  }
}
