import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../domain/models/crm_models.dart';
import '../domain/services/statement_calculator.dart';
import '../domain/utils/date_utils.dart';
import '../domain/utils/money_format.dart';

class PdfStatementService {
  PdfStatementService._();

  static const _ink = PdfColor.fromInt(0xFF0F172A);
  static const _accent = PdfColor.fromInt(0xFF1D4ED8);
  static const _muted = PdfColor.fromInt(0xFF475569);
  static const _line = PdfColor.fromInt(0xFFCBD5E1);
  static const _zebra = PdfColor.fromInt(0xFFF8FAFC);
  static const _boxFill = PdfColor.fromInt(0xFFEFF6FF);
  static const _totalFill = PdfColor.fromInt(0xFFE2E8F0);

  static String _pdfCurrency(int paise) {
    final sign = paise < 0 ? '-' : '';
    return '${sign}INR ${MoneyFormat.formatLedger(paise.abs())}';
  }

  static String _safe(String text) {
    return text
        .replaceAll('₹', 'INR ')
        .replaceAll('—', '-')
        .replaceAll('–', '-')
        .replaceAll('·', '|')
        .replaceAll(RegExp(r'[^\x20-\x7E]'), '');
  }

  static Future<Uint8List> buildStatementBytes({
    required WorkspaceProfile profile,
    required StatementReport report,
    required String periodLabel,
    required DateTime generatedAt,
  }) async {
    final doc = pw.Document();
    final company = _safe(profile.displayName);
    final dateLabel = AppDateUtils.formatDate(
      AppDateUtils.dateKey(generatedAt),
    );

    final contactLines = <String>[
      if (profile.businessPhone.trim().isNotEmpty)
        'Phone: ${profile.businessPhone.trim()}',
      if (profile.gstin.trim().isNotEmpty) 'GSTIN: ${profile.gstin.trim()}',
      if (profile.businessAddress.trim().isNotEmpty)
        profile.businessAddress.trim(),
    ];

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.fromLTRB(32, 34, 32, 42),
        footer: (context) => pw.Column(
          children: [
            pw.Divider(color: _line, thickness: 0.6),
            pw.SizedBox(height: 5),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  '$company | Statement Generated $dateLabel',
                  style: const pw.TextStyle(color: _muted, fontSize: 8.5),
                ),
                pw.Text(
                  'Page ${context.pageNumber} of ${context.pagesCount}',
                  style: const pw.TextStyle(color: _muted, fontSize: 8.5),
                ),
              ],
            ),
          ],
        ),
        build: (context) => [
          pw.Container(height: 3, color: _accent),
          pw.SizedBox(height: 12),
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      company,
                      style: pw.TextStyle(
                        fontSize: 18,
                        fontWeight: pw.FontWeight.bold,
                        color: _ink,
                      ),
                    ),
                    ...contactLines.map(
                      (lineText) => pw.Padding(
                        padding: const pw.EdgeInsets.only(top: 2),
                        child: pw.Text(
                          _safe(lineText),
                          style: const pw.TextStyle(
                            color: _muted,
                            fontSize: 8.5,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(width: 16),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text(
                    'ACCOUNT STATEMENT',
                    style: pw.TextStyle(
                      fontSize: 10,
                      fontWeight: pw.FontWeight.bold,
                      color: _accent,
                      letterSpacing: 0.8,
                    ),
                  ),
                  pw.SizedBox(height: 4),
                  pw.Text(
                    _safe(periodLabel),
                    style: const pw.TextStyle(fontSize: 8.5, color: _ink),
                  ),
                  pw.SizedBox(height: 2),
                  pw.Text(
                    'Generated $dateLabel',
                    style: const pw.TextStyle(fontSize: 8, color: _muted),
                  ),
                ],
              ),
            ],
          ),
          pw.SizedBox(height: 16),
          pw.Row(
            children: [
              pw.Expanded(
                child: _summaryBox(
                  'OPENING BALANCE',
                  _pdfCurrency(report.openingBalancePaise),
                ),
              ),
              pw.SizedBox(width: 7),
              pw.Expanded(
                child: _summaryBox(
                  'BILLED / CONFIRMED',
                  _pdfCurrency(report.billedPaise),
                ),
              ),
              pw.SizedBox(width: 7),
              pw.Expanded(
                child: _summaryBox(
                  'RECEIVED',
                  _pdfCurrency(report.receivedPaise),
                ),
              ),
              pw.SizedBox(width: 7),
              pw.Expanded(
                child: _summaryBox(
                  'CLOSING BALANCE',
                  _pdfCurrency(report.closingBalancePaise),
                  emphasis: true,
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 8),
          pw.Text(
            'Active deals: ${report.activeCount} | Completed deals: ${report.completedCount}'
            '${report.overpaidPaise > 0 ? ' | Overpayments: ${_pdfCurrency(report.overpaidPaise)}' : ''}',
            style: const pw.TextStyle(fontSize: 8, color: _muted),
          ),
          pw.SizedBox(height: 14),
          pw.Text(
            'Client & Deal Ledger',
            style: pw.TextStyle(
              fontSize: 12,
              fontWeight: pw.FontWeight.bold,
              color: _ink,
            ),
          ),
          pw.SizedBox(height: 7),
          _ledgerTable(report),
          if (profile.bankUpiDetails.trim().isNotEmpty) ...[
            pw.SizedBox(height: 14),
            pw.Text(
              'Bank / UPI Remittance Details',
              style: pw.TextStyle(
                fontSize: 9.5,
                fontWeight: pw.FontWeight.bold,
                color: _ink,
              ),
            ),
            pw.SizedBox(height: 3),
            pw.Text(
              _safe(profile.bankUpiDetails.trim()),
              style: const pw.TextStyle(fontSize: 8.5, color: _muted),
            ),
          ],
        ],
      ),
    );

    return doc.save();
  }

  static pw.Widget _summaryBox(
    String label,
    String value, {
    bool emphasis = false,
  }) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(8),
      decoration: pw.BoxDecoration(
        color: emphasis ? _totalFill : _boxFill,
        border: pw.Border.all(color: _line, width: 0.6),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            label,
            style: pw.TextStyle(
              fontSize: 7,
              fontWeight: pw.FontWeight.bold,
              color: _accent,
            ),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            value,
            style: pw.TextStyle(
              fontSize: 10.5,
              fontWeight: pw.FontWeight.bold,
              color: _ink,
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _ledgerTable(StatementReport report) {
    final headers = [
      'Client & Work',
      'Stage',
      'Mode',
      'Billed (INR)',
      'Received (INR)',
      'Balance (INR)',
    ];

    final rows = <pw.TableRow>[
      pw.TableRow(
        decoration: const pw.BoxDecoration(color: _ink),
        children: [
          for (var i = 0; i < headers.length; i++)
            pw.Padding(
              padding: const pw.EdgeInsets.symmetric(
                horizontal: 6,
                vertical: 7,
              ),
              child: pw.Text(
                headers[i],
                textAlign: i >= 3 ? pw.TextAlign.right : pw.TextAlign.left,
                style: pw.TextStyle(
                  color: PdfColors.white,
                  fontSize: 8,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
    ];

    if (report.rows.isEmpty) {
      rows.add(
        pw.TableRow(
          children: [
            pw.Padding(
              padding: const pw.EdgeInsets.all(10),
              child: pw.Text(
                'No records in this statement period.',
                style: const pw.TextStyle(color: _muted, fontSize: 8.5),
              ),
            ),
            for (var i = 0; i < 5; i++) pw.SizedBox(),
          ],
        ),
      );
    } else {
      for (var i = 0; i < report.rows.length; i++) {
        final r = report.rows[i];
        final bg = i.isOdd ? _zebra : null;
        rows.add(
          pw.TableRow(
            decoration: pw.BoxDecoration(
              color: bg,
              border: const pw.Border(
                bottom: pw.BorderSide(color: _line, width: 0.4),
              ),
            ),
            children: [
              pw.Padding(
                padding: const pw.EdgeInsets.symmetric(
                  horizontal: 6,
                  vertical: 6,
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      _safe(r.clientName),
                      style: pw.TextStyle(
                        fontSize: 8.5,
                        fontWeight: pw.FontWeight.bold,
                        color: _ink,
                      ),
                    ),
                    pw.SizedBox(height: 1),
                    pw.Text(
                      _safe(r.workTitle),
                      style: const pw.TextStyle(fontSize: 7.5, color: _muted),
                    ),
                  ],
                ),
              ),
              _cell(_safe(r.stageLabel)),
              _cell(_safe(r.modesSummary), color: _muted),
              _cell(MoneyFormat.formatLedger(r.billedPaise), right: true),
              _cell(MoneyFormat.formatLedger(r.receivedPaise), right: true),
              _cell(
                MoneyFormat.formatLedger(r.balancePaise),
                right: true,
                bold: true,
              ),
            ],
          ),
        );
      }

      rows.add(
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: _totalFill),
          children: [
            _cell('STATEMENT TOTALS', bold: true),
            _cell(''),
            _cell(''),
            _cell(
              MoneyFormat.formatLedger(report.billedPaise),
              right: true,
              bold: true,
            ),
            _cell(
              MoneyFormat.formatLedger(report.receivedPaise),
              right: true,
              bold: true,
            ),
            _cell(
              MoneyFormat.formatLedger(report.closingBalancePaise),
              right: true,
              bold: true,
            ),
          ],
        ),
      );
    }

    return pw.Table(
      columnWidths: const {
        0: pw.FlexColumnWidth(2.4),
        1: pw.FlexColumnWidth(1.3),
        2: pw.FlexColumnWidth(0.95),
        3: pw.FlexColumnWidth(1.05),
        4: pw.FlexColumnWidth(1.05),
        5: pw.FlexColumnWidth(1.05),
      },
      children: rows,
    );
  }

  static pw.Widget _cell(
    String text, {
    bool right = false,
    bool bold = false,
    PdfColor color = _ink,
  }) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      child: pw.Text(
        text,
        textAlign: right ? pw.TextAlign.right : pw.TextAlign.left,
        style: pw.TextStyle(
          fontSize: 8.2,
          color: color,
          fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
        ),
      ),
    );
  }

  static Future<Uint8List> buildReceiptBytes({
    required WorkspaceProfile profile,
    required DealPaymentModel payment,
    required DealModel deal,
    required ClientModel? client,
  }) async {
    final doc = pw.Document();
    final company = _safe(profile.displayName);
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(36),
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              company,
              style: pw.TextStyle(
                fontSize: 22,
                fontWeight: pw.FontWeight.bold,
                color: _ink,
              ),
            ),
            if (profile.businessPhone.trim().isNotEmpty)
              pw.Text(
                _safe(profile.businessPhone.trim()),
                style: const pw.TextStyle(color: _muted, fontSize: 10),
              ),
            if (profile.businessAddress.trim().isNotEmpty)
              pw.Text(
                _safe(profile.businessAddress.trim()),
                style: const pw.TextStyle(color: _muted, fontSize: 10),
              ),
            if (profile.gstin.trim().isNotEmpty)
              pw.Text(
                'GSTIN: ${_safe(profile.gstin.trim())}',
                style: const pw.TextStyle(color: _muted, fontSize: 10),
              ),
            pw.SizedBox(height: 18),
            pw.Text(
              'Payment Receipt',
              style: pw.TextStyle(
                fontSize: 16,
                fontWeight: pw.FontWeight.bold,
                color: _accent,
              ),
            ),
            pw.Divider(color: _line),
            pw.SizedBox(height: 8),
            _receiptRow('Receipt Number', _safe(payment.receiptNumber)),
            _receiptRow(
              'Payment Date',
              AppDateUtils.formatDate(payment.paymentDate),
            ),
            _receiptRow('Received From', _safe(client?.name ?? 'Client')),
            _receiptRow('Work / Deal', _safe(deal.workTitle)),
            _receiptRow('Payment Mode', _safe(payment.paymentMode)),
            if (payment.referenceNote.trim().isNotEmpty)
              _receiptRow(
                'Reference Note',
                _safe(payment.referenceNote.trim()),
              ),
            pw.SizedBox(height: 10),
            pw.Container(
              padding: const pw.EdgeInsets.all(12),
              decoration: pw.BoxDecoration(
                color: _boxFill,
                border: pw.Border.all(color: _line),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'Amount Received',
                    style: pw.TextStyle(
                      fontWeight: pw.FontWeight.bold,
                      color: _ink,
                    ),
                  ),
                  pw.Text(
                    _pdfCurrency(payment.amountPaise),
                    style: pw.TextStyle(
                      fontSize: 14,
                      fontWeight: pw.FontWeight.bold,
                      color: _ink,
                    ),
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 18),
            pw.Text(
              'Thank you for your payment.',
              style: const pw.TextStyle(color: _muted, fontSize: 10),
            ),
          ],
        ),
      ),
    );
    return doc.save();
  }

  static pw.Widget _receiptRow(String k, String v) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(k, style: const pw.TextStyle(color: _muted, fontSize: 10)),
          pw.Text(
            v,
            style: pw.TextStyle(
              color: _ink,
              fontSize: 10,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  /// On Android shares via native sheet; on Windows opens native Save As dialog
  /// and returns the saved [File] so UI can show Open File / Open Folder actions.
  static Future<File?> sharePdf({
    required Uint8List bytes,
    required String fileName,
    required String subject,
  }) async {
    if (!kIsWeb && Platform.isWindows) {
      final savedUri = await FilePicker.saveFile(
        dialogTitle: 'Save PDF Statement',
        fileName: fileName,
        bytes: bytes,
        mimeType: 'application/pdf',
      );
      if (savedUri == null) return null;
      final savedPath = savedUri.toFilePath(windows: true);
      final file = File(savedPath);
      if (!await file.exists()) {
        await file.writeAsBytes(bytes, flush: true);
      }
      return file;
    }

    final dir = await getTemporaryDirectory();
    final file = File(p.join(dir.path, fileName));
    await file.writeAsBytes(bytes, flush: true);
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'application/pdf')],
        subject: subject,
      ),
    );
    return file;
  }

  static Future<void> openFile(File file) async {
    if (!kIsWeb && Platform.isWindows) {
      await launchUrl(Uri.file(file.path));
    }
  }

  static Future<void> openContainingFolder(File file) async {
    if (!kIsWeb && Platform.isWindows) {
      await Process.run('explorer.exe', ['/select,', file.path]);
    }
  }
}
