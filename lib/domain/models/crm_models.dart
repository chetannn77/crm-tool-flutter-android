import 'dart:math' as math;
import 'deal_stage.dart';

class WorkspaceProfile {
  const WorkspaceProfile({
    required this.id,
    this.companyName = 'CRM TOOL',
    this.businessPhone = '',
    this.businessAddress = '',
    this.gstin = '',
    this.bankUpiDetails = '',
    required this.updatedAt,
  });

  final String id;
  final String companyName;
  final String businessPhone;
  final String businessAddress;
  final String gstin;
  final String bankUpiDetails;
  final DateTime updatedAt;

  String get displayName =>
      companyName.trim().isEmpty ? 'CRM TOOL' : companyName.trim();

  WorkspaceProfile copyWith({
    String? companyName,
    String? businessPhone,
    String? businessAddress,
    String? gstin,
    String? bankUpiDetails,
    DateTime? updatedAt,
  }) {
    return WorkspaceProfile(
      id: id,
      companyName: companyName ?? this.companyName,
      businessPhone: businessPhone ?? this.businessPhone,
      businessAddress: businessAddress ?? this.businessAddress,
      gstin: gstin ?? this.gstin,
      bankUpiDetails: bankUpiDetails ?? this.bankUpiDetails,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class ReminderSchedule {
  const ReminderSchedule({
    this.enabled = true,
    this.morningTime = '09:00',
    this.afternoonTime = '14:00',
    this.eveningTime = '18:00',
    this.morningEnabled = true,
    this.afternoonEnabled = true,
    this.eveningEnabled = true,
  });

  final bool enabled;
  final String morningTime;
  final String afternoonTime;
  final String eveningTime;
  final bool morningEnabled;
  final bool afternoonEnabled;
  final bool eveningEnabled;

  ReminderSchedule copyWith({
    bool? enabled,
    String? morningTime,
    String? afternoonTime,
    String? eveningTime,
    bool? morningEnabled,
    bool? afternoonEnabled,
    bool? eveningEnabled,
  }) {
    return ReminderSchedule(
      enabled: enabled ?? this.enabled,
      morningTime: morningTime ?? this.morningTime,
      afternoonTime: afternoonTime ?? this.afternoonTime,
      eveningTime: eveningTime ?? this.eveningTime,
      morningEnabled: morningEnabled ?? this.morningEnabled,
      afternoonEnabled: afternoonEnabled ?? this.afternoonEnabled,
      eveningEnabled: eveningEnabled ?? this.eveningEnabled,
    );
  }
}

class AppPreferences {
  const AppPreferences({
    required this.userId,
    required this.workspaceId,
    this.themeMode = 'system',
    this.compactMode = false,
    this.onboardingCompleted = false,
    this.schedule = const ReminderSchedule(),
    required this.updatedAt,
  });

  final String userId;
  final String workspaceId;
  final String themeMode;
  final bool compactMode;
  final bool onboardingCompleted;
  final ReminderSchedule schedule;
  final DateTime updatedAt;

  AppPreferences copyWith({
    String? themeMode,
    bool? compactMode,
    bool? onboardingCompleted,
    ReminderSchedule? schedule,
    DateTime? updatedAt,
  }) {
    return AppPreferences(
      userId: userId,
      workspaceId: workspaceId,
      themeMode: themeMode ?? this.themeMode,
      compactMode: compactMode ?? this.compactMode,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      schedule: schedule ?? this.schedule,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class ClientModel {
  const ClientModel({
    required this.id,
    required this.workspaceId,
    required this.name,
    required this.phone,
    this.locality = '',
    this.companyName = '',
    this.gstin = '',
    this.isDeleted = false,
    this.deletedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String workspaceId;
  final String name;
  final String phone;
  final String locality;
  final String companyName;
  final String gstin;
  final bool isDeleted;
  final DateTime? deletedAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  ClientModel copyWith({
    String? name,
    String? phone,
    String? locality,
    String? companyName,
    String? gstin,
    bool? isDeleted,
    DateTime? deletedAt,
    bool clearDeletedAt = false,
    DateTime? updatedAt,
  }) {
    return ClientModel(
      id: id,
      workspaceId: workspaceId,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      locality: locality ?? this.locality,
      companyName: companyName ?? this.companyName,
      gstin: gstin ?? this.gstin,
      isDeleted: isDeleted ?? this.isDeleted,
      deletedAt: clearDeletedAt ? null : (deletedAt ?? this.deletedAt),
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class DealModel {
  const DealModel({
    required this.id,
    required this.workspaceId,
    required this.clientId,
    required this.workTitle,
    required this.stage,
    this.quotedAmountPaise = 0,
    this.confirmedAmountPaise = 0,
    this.amountLocked = false,
    this.receivedAmountPaise = 0,
    this.externalQuoteRef = '',
    this.notes = '',
    this.lostReason = '',
    this.nextFollowupDate,
    this.reminderTime,
    this.isDeleted = false,
    this.deletedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String workspaceId;
  final String clientId;
  final String workTitle;
  final DealStage stage;
  final int quotedAmountPaise;
  final int confirmedAmountPaise;
  final bool amountLocked;
  final int receivedAmountPaise;
  final String externalQuoteRef;
  final String notes;
  final String lostReason;
  final String? nextFollowupDate;
  final String? reminderTime;
  final bool isDeleted;
  final DateTime? deletedAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  int get effectiveAmountPaise =>
      confirmedAmountPaise > 0 ? confirmedAmountPaise : quotedAmountPaise;

  int get pendingPaise =>
      math.max(0, effectiveAmountPaise - receivedAmountPaise);
  int get overpaidPaise =>
      math.max(0, receivedAmountPaise - effectiveAmountPaise);

  DealModel copyWith({
    String? clientId,
    String? workTitle,
    DealStage? stage,
    int? quotedAmountPaise,
    int? confirmedAmountPaise,
    bool? amountLocked,
    int? receivedAmountPaise,
    String? externalQuoteRef,
    String? notes,
    String? lostReason,
    String? nextFollowupDate,
    bool clearFollowupDate = false,
    String? reminderTime,
    bool clearReminderTime = false,
    bool? isDeleted,
    DateTime? deletedAt,
    bool clearDeletedAt = false,
    DateTime? updatedAt,
  }) {
    return DealModel(
      id: id,
      workspaceId: workspaceId,
      clientId: clientId ?? this.clientId,
      workTitle: workTitle ?? this.workTitle,
      stage: stage ?? this.stage,
      quotedAmountPaise: quotedAmountPaise ?? this.quotedAmountPaise,
      confirmedAmountPaise: confirmedAmountPaise ?? this.confirmedAmountPaise,
      amountLocked: amountLocked ?? this.amountLocked,
      receivedAmountPaise: receivedAmountPaise ?? this.receivedAmountPaise,
      externalQuoteRef: externalQuoteRef ?? this.externalQuoteRef,
      notes: notes ?? this.notes,
      lostReason: lostReason ?? this.lostReason,
      nextFollowupDate: clearFollowupDate
          ? null
          : (nextFollowupDate ?? this.nextFollowupDate),
      reminderTime: clearReminderTime
          ? null
          : (reminderTime ?? this.reminderTime),
      isDeleted: isDeleted ?? this.isDeleted,
      deletedAt: clearDeletedAt ? null : (deletedAt ?? this.deletedAt),
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class DealActivityModel {
  const DealActivityModel({
    required this.id,
    required this.workspaceId,
    required this.dealId,
    required this.activityType,
    required this.note,
    required this.createdAt,
  });

  final String id;
  final String workspaceId;
  final String dealId;
  final String activityType;
  final String note;
  final DateTime createdAt;
}

class DealPaymentModel {
  const DealPaymentModel({
    required this.id,
    required this.workspaceId,
    required this.dealId,
    required this.amountPaise,
    required this.paymentMode,
    required this.paymentDate,
    this.referenceNote = '',
    required this.receiptNumber,
    required this.createdAt,
  });

  final String id;
  final String workspaceId;
  final String dealId;
  final int amountPaise;
  final String paymentMode;
  final String paymentDate;
  final String referenceNote;
  final String receiptNumber;
  final DateTime createdAt;
}
