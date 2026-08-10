import 'package:arabic_reshaper/arabic_reshaper.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/transaction.dart';

const _cPrimary  = PdfColor.fromInt(0xFF4F46E5);
const _cPrimDark = PdfColor.fromInt(0xFF3730A3);
const _cAccent   = PdfColor.fromInt(0xFF10B981);
const _cRed      = PdfColor.fromInt(0xFFEF4444);
const _cBg       = PdfColor.fromInt(0xFFF8FAFC);
const _cBorder   = PdfColor.fromInt(0xFFE2E8F0);
const _cText     = PdfColor.fromInt(0xFF1E293B);
const _cMuted    = PdfColor.fromInt(0xFF64748B);

class PdfService {
  static String _ar(String s) => ArabicReshaper.instance.reshape(s);
  static String _fmt(double v) => NumberFormat('#,##0.##', 'en_US').format(v.abs());

  static Future<({pw.Font font, pw.Font bold})> _loadFonts() async {
    final regularData = await rootBundle.load('assets/fonts/Amiri-Regular.ttf');
    final boldData    = await rootBundle.load('assets/fonts/Amiri-Bold.ttf');
    return (
      font: pw.Font.ttf(regularData),
      bold: pw.Font.ttf(boldData),
    );
  }

  static String _monthName(int m) {
    const n = [
      '\u064a\u0646\u0627\u064a\u0631','\u0641\u0628\u0631\u0627\u064a\u0631','\u0645\u0627\u0631\u0633',
      '\u0623\u0628\u0631\u064a\u0644','\u0645\u0627\u064a\u0648','\u064a\u0648\u0646\u064a\u0648',
      '\u064a\u0648\u0644\u064a\u0648','\u0623\u063a\u0633\u0637\u0633','\u0633\u0628\u062a\u0645\u0628\u0631',
      '\u0623\u0643\u062a\u0648\u0628\u0631','\u0646\u0648\u0641\u0645\u0628\u0631','\u062f\u064a\u0633\u0645\u0628\u0631',
    ];
    return n[m - 1];
  }

  static String _transType(String type) {
    if (type == TransactionType.due)     return '\u062f\u064a\u0646';
    if (type == TransactionType.payment) return '\u062f\u0641\u0639\u0629';
    if (type == TransactionType.expense) return '\u062e\u0631\u062c';
    return type;
  }

  // ── pageTheme ──────────────────────────────────────────────────────────────
  static pw.PageTheme _pageTheme(pw.Font font, pw.Font bold) => pw.PageTheme(
    pageFormat: PdfPageFormat.a4,
    margin: const pw.EdgeInsets.symmetric(horizontal: 28, vertical: 24),
    textDirection: pw.TextDirection.rtl,
    theme: pw.ThemeData.withFont(base: font, bold: bold),
    buildBackground: (ctx) => pw.FullPage(
      ignoreMargins: true,
      child: pw.Container(color: _cBg),
    ),
  );

  // ── Header ─────────────────────────────────────────────────────────────────
  static pw.Widget _header({
    required pw.Font bold,
    required pw.Font font,
    required String title,
    required List<String> lines,
  }) {
    return pw.Container(
      width: double.infinity,
      decoration: const pw.BoxDecoration(
        color: _cPrimary,
        borderRadius: pw.BorderRadius.all(pw.Radius.circular(8)),
      ),
      padding: const pw.EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.end,
        children: [
          pw.Text(_ar(title),
              textDirection: pw.TextDirection.rtl,
              style: pw.TextStyle(font: bold, fontSize: 20, color: PdfColors.white)),
          pw.SizedBox(height: 5),
          pw.Divider(color: const PdfColor.fromInt(0xFFAFB8FF), thickness: 0.8),
          pw.SizedBox(height: 4),
          ...lines.map((l) => pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 2),
                child: pw.Text(l,
                    textDirection: pw.TextDirection.rtl,
                    style: pw.TextStyle(
                        font: font,
                        fontSize: 10,
                        color: const PdfColor.fromInt(0xFFD1D5DB))),
              )),
        ],
      ),
    );
  }

  // ── Section title ──────────────────────────────────────────────────────────
  static pw.Widget _sectionTitle(pw.Font bold, String text) {
    return pw.Container(
      width: double.infinity,
      color: const PdfColor.fromInt(0xFFEEF2FF),
      padding: const pw.EdgeInsets.symmetric(vertical: 6, horizontal: 10),
      child: pw.Row(
        children: [
          pw.Container(width: 3, height: 16, color: _cPrimary),
          pw.SizedBox(width: 6),
          pw.Expanded(
            child: pw.Text(_ar(text),
                textDirection: pw.TextDirection.rtl,
                style: pw.TextStyle(font: bold, fontSize: 12, color: _cPrimary)),
          ),
        ],
      ),
    );
  }

  // ── Summary card ───────────────────────────────────────────────────────────
  static pw.Widget _summaryCard({
    required pw.Font font,
    required pw.Font bold,
    required String title,
    required List<_Row> rows,
  }) {
    return pw.Container(
      width: double.infinity,
      decoration: pw.BoxDecoration(
        color: PdfColors.white,
        border: pw.Border.all(color: _cBorder, width: 0.8),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          // card title bar
          pw.Container(
            decoration: const pw.BoxDecoration(
              color: PdfColor.fromInt(0xFFF1F5F9),
              borderRadius: pw.BorderRadius.only(
                topLeft: pw.Radius.circular(7),
                topRight: pw.Radius.circular(7),
              ),
            ),
            padding: const pw.EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: pw.Text(_ar(title),
                textDirection: pw.TextDirection.rtl,
                style: pw.TextStyle(font: bold, fontSize: 12, color: _cText)),
          ),
          pw.Divider(color: _cBorder, thickness: 0.5),
          pw.Padding(
            padding: const pw.EdgeInsets.all(14),
            child: pw.Column(
              children: rows.asMap().entries.map((e) {
                final isLast = e.key == rows.length - 1;
                return pw.Column(children: [
                  if (isLast) pw.Divider(color: _cBorder, thickness: 0.5),
                  if (isLast) pw.SizedBox(height: 4),
                  _summaryRow(font: font, bold: bold, row: e.value),
                  if (!isLast) pw.SizedBox(height: 4),
                ]);
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _summaryRow({required pw.Font font, required pw.Font bold, required _Row row}) {
    final color = PdfColor.fromInt(row.colorHex);
    final f = row.isBold ? bold : font;
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 3),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          // Label is first -> shown on the Right in RTL layout
          pw.Text(_ar(row.label),
              textDirection: pw.TextDirection.rtl,
              style: pw.TextStyle(
                  font: f,
                  fontSize: row.isLarge ? 12 : 10,
                  color: row.isBold ? _cText : _cMuted)),
          // Amount is second -> shown on the Left in RTL layout
          pw.Text(_fmt(row.amount),
              textDirection: pw.TextDirection.ltr,
              style: pw.TextStyle(font: f, fontSize: row.isLarge ? 14 : 11, color: color)),
        ],
      ),
    );
  }

  // ── Transactions table ─────────────────────────────────────────────────────
  static pw.Widget _table(
      pw.Font font, pw.Font bold, List<Transaction> txs, Map<int, String> names) {
    final showAcc = names.isNotEmpty;

    pw.Widget cell(String text,
        {pw.TextStyle? style,
        pw.Alignment align = pw.Alignment.centerRight,
        pw.TextDirection dir = pw.TextDirection.rtl}) {
      return pw.Padding(
        padding: const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 5),
        child: pw.Align(
            alignment: align,
            child: pw.Text(text, textDirection: dir, style: style, maxLines: 2)),
      );
    }

    final hStyle = pw.TextStyle(font: bold, fontSize: 9, color: PdfColors.white);

    // In RTL, index 0 is on the Right
    final headers = [
      _ar('\u0627\u0644\u062a\u0627\u0631\u064a\u062e'), // Date
      _ar('\u0627\u0644\u0646\u0648\u0639'), // Type
      _ar('\u0627\u0644\u0645\u0628\u0644\u063a'), // Amount
      _ar('\u0627\u0644\u0645\u0644\u0627\u062d\u0638\u0629'), // Note
      if (showAcc) _ar('\u0627\u0644\u062d\u0633\u0627\u0628'), // Account
    ].map((h) => cell(h, style: hStyle, align: pw.Alignment.center)).toList();

    final colWidths = <int, pw.TableColumnWidth>{};
    int c = 0;
    colWidths[c++] = const pw.FlexColumnWidth(1.3); // Date
    colWidths[c++] = const pw.FlexColumnWidth(0.9); // Type
    colWidths[c++] = const pw.FlexColumnWidth(1.4); // Amount
    colWidths[c++] = const pw.FlexColumnWidth(2.2); // Note
    if (showAcc) colWidths[c++] = const pw.FlexColumnWidth(2.0); // Account

    final dataRows = txs.asMap().entries.map((e) {
      final i = e.key;
      final t = e.value;
      final isDue = t.type == TransactionType.due;
      final isExp = t.type == TransactionType.expense;
      final clr = (isDue || isExp) ? _cRed : _cAccent;
      final bg = i.isEven ? PdfColors.white : const PdfColor.fromInt(0xFFF8FAFC);

      final cells = [
        cell(DateFormat('dd/MM/yyyy').format(t.date),
            style: pw.TextStyle(font: font, fontSize: 8.5, color: _cMuted),
            align: pw.Alignment.center,
            dir: pw.TextDirection.ltr),
        cell(_ar(_transType(t.type)),
            style: pw.TextStyle(font: font, fontSize: 9, color: clr),
            align: pw.Alignment.center),
        cell(_fmt(t.amount),
            style: pw.TextStyle(font: bold, fontSize: 9, color: clr),
            align: pw.Alignment.center,
            dir: pw.TextDirection.ltr),
        cell(t.description != null && t.description!.isNotEmpty ? _ar(t.description!) : '-',
            style: pw.TextStyle(font: font, fontSize: 8.5, color: _cMuted)),
        if (showAcc)
          cell(names[t.accountId]?.isNotEmpty == true ? _ar(names[t.accountId]!) : '-',
              style: pw.TextStyle(font: bold, fontSize: 8.5, color: _cText)),
      ];

      return pw.TableRow(decoration: pw.BoxDecoration(color: bg), children: cells);
    }).toList();

    return pw.Table(
      columnWidths: colWidths,
      border: pw.TableBorder.all(color: _cBorder, width: 0.4),
      children: [
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: _cPrimary),
          children: headers,
        ),
        ...dataRows,
      ],
    );
  }

  // ── Footer ─────────────────────────────────────────────────────────────────
  static pw.Widget _footer(pw.Font font, pw.Context ctx) {
    return pw.Container(
      padding: const pw.EdgeInsets.only(top: 6),
      decoration: const pw.BoxDecoration(
          border: pw.Border(top: pw.BorderSide(color: _cBorder, width: 0.5))),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text('\u0635\u0641\u062d\u0629 ${ctx.pageNumber} \u0645\u0646 ${ctx.pagesCount}',
              style: pw.TextStyle(font: font, fontSize: 8, color: _cMuted)),
          pw.Text(_ar('\u0646\u0638\u0627\u0645 \u0627\u0644\u062d\u0633\u0627\u0628\u0627\u062a'),
              textDirection: pw.TextDirection.rtl,
              style: pw.TextStyle(font: font, fontSize: 8, color: _cMuted)),
        ],
      ),
    );
  }

  // ── Account Statement ──────────────────────────────────────────────────────
  static Future<void> printAccountStatement({
    required String accountName,
    required List<Transaction> transactions,
    required Map<String, double> balance,
    required DateTime createdAt,
  }) async {
    final (:font, :bold) = await _loadFonts();
    final now = DateTime.now();
    final at = '${DateFormat('dd/MM/yyyy').format(now)}  ${DateFormat('HH:mm:ss').format(now)}';

    final pdf = pw.Document();
    pdf.addPage(pw.MultiPage(
      pageTheme: _pageTheme(font, bold),
      build: (ctx) => [
        _header(bold: bold, font: font, title: '\u0643\u0634\u0641 \u062d\u0633\u0627\u0628', lines: [
          '${_ar('\u0627\u0644\u062d\u0633\u0627\u0628:')} $accountName   |   ${_ar('\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0625\u0646\u0634\u0627\u0621:')} ${DateFormat('dd/MM/yyyy').format(createdAt)}',
          '${_ar('\u0637\u064f\u0628\u0639 \u0641\u064a:')} $at',
        ]),
        pw.SizedBox(height: 14),
        _summaryCard(
          font: font, bold: bold, title: '\u0645\u0644\u062e\u0635 \u0627\u0644\u062d\u0633\u0627\u0628',
          rows: [
            _Row('\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u062f\u064a\u0648\u0646',  balance['totalDue'] ?? 0,   0xFFEF4444),
            _Row('\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u062f\u0641\u0639\u0627\u062a', balance['totalPayment'] ?? 0, 0xFF10B981),
            _Row('\u0627\u0644\u0631\u0635\u064a\u062f \u0627\u0644\u0645\u062a\u0628\u0642\u064a', balance['balance'] ?? 0,
                (balance['balance'] ?? 0) > 0 ? 0xFFEF4444 : 0xFF10B981, bold: true, large: true),
          ],
        ),
        pw.SizedBox(height: 18),
        _sectionTitle(bold, '\u0627\u0644\u0639\u0645\u0644\u064a\u0627\u062a'),
        pw.SizedBox(height: 8),
        if (transactions.isEmpty)
          pw.Center(child: pw.Text(_ar('\u0644\u0627 \u062a\u0648\u062c\u062f \u0639\u0645\u0644\u064a\u0627\u062a'),
              textDirection: pw.TextDirection.rtl, style: pw.TextStyle(font: font, color: _cMuted)))
        else
          _table(font, bold, transactions, {}),
      ],
      footer: (ctx) => _footer(font, ctx),
    ));
    await Printing.layoutPdf(name: 'Account_Statement_${DateTime.now().millisecondsSinceEpoch}.pdf', onLayout: (_) => pdf.save());
  }

  // ── Daily Report ───────────────────────────────────────────────────────────
  static Future<void> printDailyReport({
    required DateTime date,
    required Map<String, double> report,
    required List<Transaction> transactions,
    Map<int, String> accountNames = const {},
  }) async {
    final (:font, :bold) = await _loadFonts();
    final now = DateTime.now();
    final at = '${DateFormat('dd/MM/yyyy').format(now)}  ${DateFormat('HH:mm:ss').format(now)}';
    final net = report['netProfit'] ?? 0;

    final pdf = pw.Document();
    pdf.addPage(pw.MultiPage(
      pageTheme: _pageTheme(font, bold),
      build: (ctx) => [
        _header(bold: bold, font: font, title: '\u0627\u0644\u062a\u0642\u0631\u064a\u0631 \u0627\u0644\u064a\u0648\u0645\u064a', lines: [
          '${_ar('\u0627\u0644\u062a\u0627\u0631\u064a\u062e:')} ${DateFormat('dd/MM/yyyy').format(date)}',
          '${_ar('\u0637\u064f\u0628\u0639 \u0641\u064a:')} $at',
        ]),
        pw.SizedBox(height: 14),
        _summaryCard(
          font: font, bold: bold, title: '\u0645\u0644\u062e\u0635 \u0627\u0644\u064a\u0648\u0645',
          rows: [
            _Row('\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u062f\u064a\u0648\u0646',  report['totalDue'] ?? 0,     0xFFEF4444),
            _Row('\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u062f\u0641\u0639\u0627\u062a', report['totalPayment'] ?? 0, 0xFF10B981),
            _Row('\u0635\u0627\u0641\u064a \u0627\u0644\u0631\u0628\u062d', net, net >= 0 ? 0xFF10B981 : 0xFFEF4444, bold: true, large: true),
          ],
        ),
        pw.SizedBox(height: 18),
        _sectionTitle(bold, '\u0639\u0645\u0644\u064a\u0627\u062a \u0627\u0644\u064a\u0648\u0645'),
        pw.SizedBox(height: 8),
        if (transactions.isEmpty)
          pw.Center(child: pw.Text(_ar('\u0644\u0627 \u062a\u0648\u062c\u062f \u0639\u0645\u0644\u064a\u0627\u062a \u0644\u0647\u0630\u0627 \u0627\u0644\u064a\u0648\u0645'),
              textDirection: pw.TextDirection.rtl, style: pw.TextStyle(font: font, color: _cMuted)))
        else
          _table(font, bold, transactions, accountNames),
      ],
      footer: (ctx) => _footer(font, ctx),
    ));
    await Printing.layoutPdf(name: 'Account_Statement_${DateTime.now().millisecondsSinceEpoch}.pdf', onLayout: (_) => pdf.save());
  }

  // ── Monthly Report ─────────────────────────────────────────────────────────
  static Future<void> printMonthlyReport({
    required int month,
    required int year,
    required Map<String, double> report,
    required List<Transaction> transactions,
    double profitPercentage = 0,
    Map<int, String> accountNames = const {},
  }) async {
    final (:font, :bold) = await _loadFonts();
    final now = DateTime.now();
    final at = '${DateFormat('dd/MM/yyyy').format(now)}  ${DateFormat('HH:mm:ss').format(now)}';
    final net   = report['netProfit'] ?? 0;
    final share = net * (profitPercentage / 100);
    final rem   = net - share;

    final pdf = pw.Document();
    pdf.addPage(pw.MultiPage(
      pageTheme: _pageTheme(font, bold),
      build: (ctx) => [
        _header(bold: bold, font: font, title: '\u0627\u0644\u062a\u0642\u0631\u064a\u0631 \u0627\u0644\u0634\u0647\u0631\u064a', lines: [
          '${_ar(_monthName(month))} $year',
          '${_ar('\u0637\u064f\u0628\u0639 \u0641\u064a:')} $at',
        ]),
        pw.SizedBox(height: 14),
        _summaryCard(
          font: font, bold: bold, title: '\u0645\u0644\u062e\u0635 \u0627\u0644\u0634\u0647\u0631',
          rows: [
            _Row('\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u062f\u064a\u0648\u0646',  report['totalDue'] ?? 0,     0xFFEF4444),
            _Row('\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u062f\u0641\u0639\u0627\u062a', report['totalPayment'] ?? 0, 0xFF10B981),
            _Row('\u0635\u0627\u0641\u064a \u0627\u0644\u0631\u0628\u062d', net, net >= 0 ? 0xFF10B981 : 0xFFEF4444, bold: true, large: true),
          ],
        ),
        if (profitPercentage > 0) ...[
          pw.SizedBox(height: 12),
          _summaryCard(
            font: font, bold: bold,
            title: '\u062a\u0648\u0632\u064a\u0639 \u0627\u0644\u0631\u0628\u062d (${profitPercentage.toStringAsFixed(1)}%)',
            rows: [
              _Row('\u0635\u0627\u0641\u064a \u0627\u0644\u0631\u0628\u062d',    net,   0xFF6366F1),
              _Row('\u0642\u064a\u0645\u0629 \u0627\u0644\u0646\u0633\u0628\u0629',   share, 0xFF8B5CF6),
              _Row('\u0627\u0644\u0645\u0628\u0644\u063a \u0627\u0644\u0645\u062a\u0628\u0642\u064a', rem,   0xFF10B981, bold: true, large: true),
            ],
          ),
        ],
        pw.SizedBox(height: 18),
        _sectionTitle(bold, '\u0639\u0645\u0644\u064a\u0627\u062a \u0627\u0644\u0634\u0647\u0631'),
        pw.SizedBox(height: 8),
        if (transactions.isEmpty)
          pw.Center(child: pw.Text(_ar('\u0644\u0627 \u062a\u0648\u062c\u062f \u0639\u0645\u0644\u064a\u0627\u062a \u0644\u0647\u0630\u0627 \u0627\u0644\u0634\u0647\u0631'),
              textDirection: pw.TextDirection.rtl, style: pw.TextStyle(font: font, color: _cMuted)))
        else
          _table(font, bold, transactions, accountNames),
      ],
      footer: (ctx) => _footer(font, ctx),
    ));
    await Printing.layoutPdf(name: 'Account_Statement_${DateTime.now().millisecondsSinceEpoch}.pdf', onLayout: (_) => pdf.save());
  }
}

class _Row {
  final String label;
  final double amount;
  final int colorHex;
  final bool isBold;
  final bool isLarge;
  const _Row(this.label, this.amount, this.colorHex, {bool bold = false, bool large = false})
      : isBold = bold,
        isLarge = large;
}
