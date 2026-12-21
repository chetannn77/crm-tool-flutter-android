import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

class Workspaces extends Table {
  TextColumn get id => text()();
  TextColumn get companyName =>
      text().withDefault(const Constant('CRM TOOL'))();
  TextColumn get businessPhone => text().withDefault(const Constant(''))();
  TextColumn get businessAddress => text().withDefault(const Constant(''))();
  TextColumn get gstin => text().withDefault(const Constant(''))();
  TextColumn get bankUpiDetails => text().withDefault(const Constant(''))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class Clients extends Table {
  TextColumn get id => text()();
  TextColumn get workspaceId => text()();
  TextColumn get name => text()();
  TextColumn get phone => text()();
  TextColumn get locality => text().withDefault(const Constant(''))();
  TextColumn get companyName => text().withDefault(const Constant(''))();
  TextColumn get gstin => text().withDefault(const Constant(''))();
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class Deals extends Table {
  TextColumn get id => text()();
  TextColumn get workspaceId => text()();
  TextColumn get clientId => text()();
  TextColumn get workTitle => text()();
  TextColumn get stage => text().withDefault(const Constant('New Inquiry'))();
  IntColumn get quotedAmountPaise => integer().withDefault(const Constant(0))();
  IntColumn get confirmedAmountPaise =>
      integer().withDefault(const Constant(0))();
  BoolColumn get amountLocked => boolean().withDefault(const Constant(false))();
  IntColumn get receivedAmountPaise =>
      integer().withDefault(const Constant(0))();
  TextColumn get externalQuoteRef => text().withDefault(const Constant(''))();
  TextColumn get notes => text().withDefault(const Constant(''))();
  TextColumn get lostReason => text().withDefault(const Constant(''))();
  TextColumn get nextFollowupDate => text().nullable()();
  TextColumn get reminderTime => text().nullable()();
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class DealActivities extends Table {
  TextColumn get id => text()();
  TextColumn get workspaceId => text()();
  TextColumn get dealId => text()();
  TextColumn get activityType => text()();
  TextColumn get note => text()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class DealPayments extends Table {
  TextColumn get id => text()();
  TextColumn get workspaceId => text()();
  TextColumn get dealId => text()();
  IntColumn get amountPaise => integer()();
  TextColumn get paymentMode => text()();
  TextColumn get paymentDate => text()();
  TextColumn get referenceNote => text().withDefault(const Constant(''))();
  TextColumn get receiptNumber => text()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class UserPreferences extends Table {
  TextColumn get userId => text()();
  TextColumn get workspaceId => text()();
  TextColumn get themeMode => text().withDefault(const Constant('system'))();
  BoolColumn get compactMode => boolean().withDefault(const Constant(false))();
  BoolColumn get remindersEnabled =>
      boolean().withDefault(const Constant(true))();
  TextColumn get morningTime => text().withDefault(const Constant('09:00'))();
  TextColumn get afternoonTime => text().withDefault(const Constant('14:00'))();
  TextColumn get eveningTime => text().withDefault(const Constant('18:00'))();
  BoolColumn get morningEnabled =>
      boolean().withDefault(const Constant(true))();
  BoolColumn get afternoonEnabled =>
      boolean().withDefault(const Constant(true))();
  BoolColumn get eveningEnabled =>
      boolean().withDefault(const Constant(true))();
  BoolColumn get onboardingCompleted =>
      boolean().withDefault(const Constant(false))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {userId};
}

class SyncOutbox extends Table {
  TextColumn get id => text()();
  TextColumn get workspaceId => text()();
  TextColumn get operationType => text()();
  TextColumn get entityTable => text()();
  TextColumn get entityId => text()();
  TextColumn get payloadJson => text()();
  DateTimeColumn get createdAt => dateTime()();
  IntColumn get retryCount => integer().withDefault(const Constant(0))();
  TextColumn get lastError => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(
  tables: [
    Workspaces,
    Clients,
    Deals,
    DealActivities,
    DealPayments,
    UserPreferences,
    SyncOutbox,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  factory AppDatabase.forTesting() {
    return AppDatabase(NativeDatabase.memory());
  }

  static Future<AppDatabase> open() async {
    // Keep Android's existing v1.0.0 SQLite path intact for seamless in-place upgrades.
    // On Windows, store in per-user %APPDATA% app-support directory so upgrades/uninstalls preserve data.
    final dir = Platform.isWindows
        ? await getApplicationSupportDirectory()
        : await getApplicationDocumentsDirectory();
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    final file = File(p.join(dir.path, 'crm_tool_offline.sqlite'));
    return AppDatabase(NativeDatabase.createInBackground(file));
  }

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
    },
    onUpgrade: (m, from, to) async {
      // Additive-only migrations go here so existing client data survives upgrades intact.
    },
  );

  Future<void> clearAllData() async {
    await transaction(() async {
      await delete(syncOutbox).go();
      await delete(dealPayments).go();
      await delete(dealActivities).go();
      await delete(deals).go();
      await delete(clients).go();
      await delete(userPreferences).go();
      await delete(workspaces).go();
    });
  }
}
