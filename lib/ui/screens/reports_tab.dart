import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/services/statement_calculator.dart';
import '../../domain/utils/date_utils.dart';
import '../../domain/utils/money_format.dart';
import '../../services/backup_service.dart';
import '../../services/pdf_statement_service.dart';
import '../../state/crm_controller.dart';
import '../widgets/crm_widgets.dart';

enum _StatementPreset { allTime, thisMonth, lastMonth, financialYear, custom }

class ReportsTab extends StatefulWidget {
  const ReportsTab({super.key, required this.controller});
  final CrmController controller;

  @override
  State<ReportsTab> createState() => _ReportsTabState();
}

class _ReportsTabState extends State<ReportsTab> {
  _StatementPreset _preset = _StatementPreset.thisMonth;
  DateTimeRange? _customRange;
  bool _busyPdf = false;
  bool _busyCsv = false;
  bool _busyJson = false;
  bool _busyImport = false;
  File? _lastSavedPdf;

  ({String start, String end, String label}) _resolvePeriod() {
    final now = DateTime.now();
    switch (_preset) {
      case _StatementPreset.allTime:
        return (start: '', end: '', label: 'All Time');
      case _StatementPreset.thisMonth:
        final first = DateTime(now.year, now.month, 1);
        final last = DateTime(now.year, now.month + 1, 0);
        return (
          start: AppDateUtils.dateKey(first),
          end: AppDateUtils.dateKey(last),
          label:
              '${AppDateUtils.formatDate(AppDateUtils.dateKey(first))} – ${AppDateUtils.formatDate(AppDateUtils.dateKey(last))}',
        );
      case _StatementPreset.lastMonth:
        final first = DateTime(now.year, now.month - 1, 1);
        final last = DateTime(now.year, now.month, 0);
        return (
          start: AppDateUtils.dateKey(first),
          end: AppDateUtils.dateKey(last),
          label:
              '${AppDateUtils.formatDate(AppDateUtils.dateKey(first))} – ${AppDateUtils.formatDate(AppDateUtils.dateKey(last))}',
        );
      case _StatementPreset.financialYear:
        final fyStartYear = now.month >= 4 ? now.year : now.year - 1;
        final first = DateTime(fyStartYear, 4, 1);
        final last = DateTime(fyStartYear + 1, 3, 31);
        return (
          start: AppDateUtils.dateKey(first),
          end: AppDateUtils.dateKey(last),
          label: 'FY $fyStartYear–${(fyStartYear + 1).toString().substring(2)}',
        );
      case _StatementPreset.custom:
        final range =
            _customRange ??
            DateTimeRange(start: DateTime(now.year, now.month, 1), end: now);
        final s = AppDateUtils.dateKey(range.start);
        final e = AppDateUtils.dateKey(range.end);
        return (
          start: s,
          end: e,
          label:
              '${AppDateUtils.formatDate(s)} – ${AppDateUtils.formatDate(e)}',
        );
    }
  }

  Future<void> _pickCustomRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 1),
      initialDateRange:
          _customRange ??
          DateTimeRange(start: DateTime(now.year, now.month, 1), end: now),
    );
    if (picked != null && mounted) {
      setState(() {
        _customRange = picked;
        _preset = _StatementPreset.custom;
      });
    }
  }

  Future<void> _exportPdf(StatementReport report, String periodLabel) async {
    setState(() => _busyPdf = true);
    try {
      final bytes = await PdfStatementService.buildStatementBytes(
        profile: widget.controller.profile,
        report: report,
        periodLabel: periodLabel,
        generatedAt: DateTime.now(),
      );
      final day = AppDateUtils.dateKey(DateTime.now());
      final saved = await PdfStatementService.sharePdf(
        bytes: bytes,
        fileName: 'statement-$day.pdf',
        subject:
            '${widget.controller.profile.displayName} Statement ($periodLabel)',
      );
      if (saved != null && mounted) {
        setState(() => _lastSavedPdf = saved);
        if (!kIsWeb && Platform.isWindows) {
          showSavedFileSnackBar(context, saved, 'Statement PDF');
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('PDF generation failed: $e')));
      }
    } finally {
      if (mounted) setState(() => _busyPdf = false);
    }
  }

  Future<void> _exportCsv() async {
    setState(() => _busyCsv = true);
    try {
      final snap = widget.controller.snapshot;
      if (snap == null) return;
      final csv = BackupService.buildCsv(
        clients: snap.clients,
        deals: snap.deals,
      );
      final saved = await BackupService.shareTextFile(
        content: csv,
        fileName: 'crm-deals-{date}.csv',
        mimeType: 'text/csv',
      );
      if (saved != null && mounted && !kIsWeb && Platform.isWindows) {
        showSavedFileSnackBar(context, saved, 'CSV Export');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('CSV export failed: $e')));
      }
    } finally {
      if (mounted) setState(() => _busyCsv = false);
    }
  }

  Future<void> _exportJson() async {
    setState(() => _busyJson = true);
    try {
      final raw = widget.controller.exportJsonSnapshotString();
      final saved = await BackupService.shareTextFile(
        content: raw,
        fileName: 'crm-backup-{date}.json',
        mimeType: 'application/json',
      );
      if (saved != null && mounted && !kIsWeb && Platform.isWindows) {
        showSavedFileSnackBar(context, saved, 'JSON Backup');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Backup export failed: $e')));
      }
    } finally {
      if (mounted) setState(() => _busyJson = false);
    }
  }

  Future<void> _importJson() async {
    setState(() => _busyImport = true);
    try {
      final picked = await FilePicker.pickFile(
        dialogTitle: 'Select CRM Backup JSON',
        type: FileType.custom,
        allowedExtensions: const ['json'],
      );
      if (picked == null) return;

      final bytes = await picked.readAsBytes();
      if (bytes.isEmpty) {
        throw const FormatException('Selected backup file is empty.');
      }
      final raw = utf8.decode(bytes);

      final count = await widget.controller.importJsonSnapshot(raw);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Restored $count records cleanly from backup.'),
          ),
        );
      }
    } on FormatException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.message)));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Invalid backup file or format.')),
        );
      }
    } finally {
      if (mounted) setState(() => _busyImport = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final p = context.palette;
    final snap = c.snapshot;
    final period = _resolvePeriod();

    final report = StatementCalculator.compute(
      clients: snap?.clients ?? const [],
      deals: snap?.deals ?? const [],
      payments: snap?.payments ?? const [],
      periodStart: period.start,
      periodEnd: period.end,
    );

    final upiTotal = report.modeTotalsPaise['UPI'] ?? 0;
    final bankTotal = report.modeTotalsPaise['Bank Transfer'] ?? 0;
    final cashTotal = report.modeTotalsPaise['Cash'] ?? 0;

    final isWide = MediaQuery.sizeOf(context).width >= 1000;
    final leftPanel = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'PERIOD LEDGER SUMMARY',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                        color: p.muted,
                      ),
                    ),
                    const Spacer(),
                    Flexible(
                      child: Text(
                        period.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.5,
                          color: p.accent,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: _LedgerMetric(
                        label: 'Opening Balance',
                        amount: MoneyFormat.formatInr(
                          report.openingBalancePaise,
                        ),
                        color: p.text,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _LedgerMetric(
                        label: 'Billed (Period)',
                        amount: MoneyFormat.formatInr(report.billedPaise),
                        color: p.accent,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _LedgerMetric(
                        label: 'Received (Period)',
                        amount: MoneyFormat.formatInr(report.receivedPaise),
                        color: p.success,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _LedgerMetric(
                        label: 'Closing Balance',
                        amount: MoneyFormat.formatInr(
                          report.closingBalancePaise,
                        ),
                        color: report.closingBalancePaise > 0
                            ? p.warn
                            : p.success,
                      ),
                    ),
                  ],
                ),
                if (report.overpaidPaise > 0) ...[
                  const SizedBox(height: 10),
                  Text(
                    'Advance / Excess Credit across deals: ${MoneyFormat.formatInr(report.overpaidPaise)}',
                    style: TextStyle(
                      fontSize: 12,
                      color: p.success,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                const Divider(height: 22),
                Wrap(
                  spacing: 12,
                  runSpacing: 6,
                  children: [
                    _ModeChip(label: 'UPI', paise: upiTotal),
                    _ModeChip(label: 'Bank', paise: bankTotal),
                    _ModeChip(label: 'Cash', paise: cashTotal),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        FilledButton.icon(
          onPressed: _busyPdf ? null : () => _exportPdf(report, period.label),
          icon: _busyPdf
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Icon(Icons.picture_as_pdf_rounded),
          label: Text(
            _busyPdf
                ? 'Preparing Bank-Style PDF...'
                : 'Export Bank-Statement A4 PDF',
          ),
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _busyCsv ? null : _exportCsv,
                icon: const Icon(Icons.table_chart_outlined, size: 18),
                label: Text(_busyCsv ? 'Exporting...' : 'Export CSV'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(46),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _busyJson ? null : _exportJson,
                icon: const Icon(Icons.download_rounded, size: 18),
                label: Text(_busyJson ? 'Saving...' : 'JSON Backup'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(46),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: _busyImport ? null : _importJson,
          icon: const Icon(Icons.restore_rounded, size: 18),
          label: Text(
            _busyImport ? 'Restoring Snapshot...' : 'Restore from JSON Backup',
          ),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(44),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        if (!kIsWeb && Platform.isWindows && _lastSavedPdf != null) ...[
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => PdfStatementService.openFile(_lastSavedPdf!),
                  icon: const Icon(Icons.open_in_new_rounded, size: 17),
                  label: const Text('Open PDF File'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () =>
                      PdfStatementService.openContainingFolder(_lastSavedPdf!),
                  icon: const Icon(Icons.folder_open_rounded, size: 17),
                  label: const Text('Open Folder'),
                ),
              ),
            ],
          ),
        ],
      ],
    );

    final rightPanel = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(
              'STATEMENT ROWS (${report.rows.length})',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.5,
                color: p.muted,
              ),
            ),
            const Spacer(),
            Text(
              '${report.activeCount} active · ${report.completedCount} settled',
              style: TextStyle(fontSize: 12, color: p.muted),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (report.rows.isEmpty)
          const EmptyStateCard(
            icon: Icons.receipt_long_outlined,
            title: 'No transactions in selected period',
            subtitle: 'Switch the period filter or add inquiries and payments.',
          )
        else
          ...report.rows
              .take(isWide ? 100 : 25)
              .map(
                (row) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  row.clientName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14.5,
                                  ),
                                ),
                              ),
                              Text(
                                row.stageLabel,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: p.muted,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${row.workTitle} · Mode: ${row.modesSummary}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 12.5, color: p.muted),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: _MiniMoney(
                                  label: 'Billed',
                                  paise: row.billedPaise,
                                  color: p.text,
                                ),
                              ),
                              Expanded(
                                child: _MiniMoney(
                                  label: 'Received',
                                  paise: row.receivedPaise,
                                  color: p.success,
                                ),
                              ),
                              Expanded(
                                child: _MiniMoney(
                                  label: 'Balance',
                                  paise: row.balancePaise,
                                  color: row.balancePaise > 0
                                      ? p.warn
                                      : p.success,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
      ],
    );

    return ListView(
      padding: EdgeInsets.fromLTRB(isWide ? 24 : 16, 12, isWide ? 24 : 16, 36),
      children: [
        const Text(
          'Reports & Statement',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 2),
        Text(
          'Statement header uses "${c.profile.displayName}"',
          style: TextStyle(fontSize: 13, color: p.muted),
        ),
        const SizedBox(height: 14),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              ChoiceChip(
                label: const Text('This Month'),
                selected: _preset == _StatementPreset.thisMonth,
                onSelected: (_) =>
                    setState(() => _preset = _StatementPreset.thisMonth),
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: const Text('Last Month'),
                selected: _preset == _StatementPreset.lastMonth,
                onSelected: (_) =>
                    setState(() => _preset = _StatementPreset.lastMonth),
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: const Text('Financial Year'),
                selected: _preset == _StatementPreset.financialYear,
                onSelected: (_) =>
                    setState(() => _preset = _StatementPreset.financialYear),
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: const Text('All Time'),
                selected: _preset == _StatementPreset.allTime,
                onSelected: (_) =>
                    setState(() => _preset = _StatementPreset.allTime),
              ),
              const SizedBox(width: 8),
              ActionChip(
                avatar: const Icon(Icons.date_range_rounded, size: 16),
                label: Text(
                  _preset == _StatementPreset.custom ? 'Custom ✓' : 'Custom',
                ),
                onPressed: _pickCustomRange,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (isWide)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 5, child: leftPanel),
              const SizedBox(width: 20),
              Expanded(flex: 6, child: rightPanel),
            ],
          )
        else ...[
          leftPanel,
          const SizedBox(height: 20),
          rightPanel,
        ],
      ],
    );
  }
}

class _LedgerMetric extends StatelessWidget {
  const _LedgerMetric({
    required this.label,
    required this.amount,
    required this.color,
  });

  final String label;
  final String amount;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: p.surfaceSoft,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: p.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 11.5, color: p.muted)),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              amount,
              style: AppTheme.monoStyle(
                size: 16,
                weight: FontWeight.w800,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeChip extends StatelessWidget {
  const _ModeChip({required this.label, required this.paise});
  final String label;
  final int paise;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: p.surfaceSoft,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        '$label: ${MoneyFormat.formatInr(paise)}',
        style: AppTheme.monoStyle(
          size: 12,
          weight: FontWeight.w600,
          color: p.text,
        ),
      ),
    );
  }
}

class _MiniMoney extends StatelessWidget {
  const _MiniMoney({
    required this.label,
    required this.paise,
    required this.color,
  });
  final String label;
  final int paise;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 11, color: p.muted)),
        const SizedBox(height: 2),
        Text(
          MoneyFormat.formatInr(paise),
          style: AppTheme.monoStyle(
            size: 12.5,
            weight: FontWeight.w700,
            color: color,
          ),
        ),
      ],
    );
  }
}
