import 'package:flutter/material.dart';

enum DealStage {
  newInquiry(
    dbValue: 'New Inquiry',
    label: 'New Inquiry',
    shortLabel: 'Inquiry',
  ),
  siteVisitedRfq(
    dbValue: 'Site Visited & RFQ',
    label: 'Site Visited & RFQ',
    shortLabel: 'Site & RFQ',
  ),
  quotationSent(
    dbValue: 'Quotation Sent',
    label: 'Quotation Sent',
    shortLabel: 'Quoted',
  ),
  confirmedWorking(
    dbValue: 'Confirmed / Working',
    label: 'Confirmed / Working',
    shortLabel: 'Working',
  ),
  completed(
    dbValue: 'Completed',
    label: 'Completed',
    shortLabel: 'Completed',
  ),
  lost(
    dbValue: 'Lost',
    label: 'Lost',
    shortLabel: 'Lost',
  );

  const DealStage({
    required this.dbValue,
    required this.label,
    required this.shortLabel,
  });

  final String dbValue;
  final String label;
  final String shortLabel;

  bool get isActive => this != completed && this != lost;
  bool get isClosed => this == completed || this == lost;

  static DealStage fromValue(String? raw) {
    final normalized = (raw ?? '').trim().toLowerCase();
    for (final stage in DealStage.values) {
      if (stage.dbValue.toLowerCase() == normalized ||
          stage.label.toLowerCase() == normalized) {
        return stage;
      }
    }
    if (normalized == 'site visit') return DealStage.siteVisitedRfq;
    if (normalized == 'order ok / working') return DealStage.confirmedWorking;
    return DealStage.newInquiry;
  }

  Color pillTextColor(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    switch (this) {
      case DealStage.newInquiry:
        return dark ? const Color(0xFF93C5FD) : const Color(0xFF1D4ED8);
      case DealStage.siteVisitedRfq:
        return dark ? const Color(0xFFC4B5FD) : const Color(0xFF6D28D9);
      case DealStage.quotationSent:
        return dark ? const Color(0xFFFCD34D) : const Color(0xFFB45309);
      case DealStage.confirmedWorking:
        return dark ? const Color(0xFF5EEAD4) : const Color(0xFF0F766E);
      case DealStage.completed:
        return dark ? const Color(0xFF6EE7B7) : const Color(0xFF047857);
      case DealStage.lost:
        return dark ? const Color(0xFFFDA4AF) : const Color(0xFFBE123C);
    }
  }

  Color pillBackgroundColor(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    switch (this) {
      case DealStage.newInquiry:
        return dark ? const Color(0x382563EB) : const Color(0xFFDBEAFE);
      case DealStage.siteVisitedRfq:
        return dark ? const Color(0x388B5CF6) : const Color(0xFFEDE9FE);
      case DealStage.quotationSent:
        return dark ? const Color(0x38F59E0B) : const Color(0xFFFEF3C7);
      case DealStage.confirmedWorking:
        return dark ? const Color(0x3814B8A6) : const Color(0xFFCCFBF1);
      case DealStage.completed:
        return dark ? const Color(0x3810B981) : const Color(0xFFD1FAE5);
      case DealStage.lost:
        return dark ? const Color(0x38F43F5E) : const Color(0xFFFFE4E6);
    }
  }
}
