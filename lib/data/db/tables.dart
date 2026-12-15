import 'package:drift/drift.dart';

@DataClassName('UserRow')
class Users extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get name => text()();
  TextColumn get email => text().unique()();
  TextColumn get passwordHash => text()();
  TextColumn get salt => text()();
  DateTimeColumn get createdAt => dateTime()();
}

@DataClassName('ExpenseRow')
class Expenses extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get userId => integer().withDefault(const Constant(0))();

  /// Tanggal kalender lokal dalam format yyyyMMdd.
  IntColumn get tanggal => integer()();
  IntColumn get nominal => integer()();
  TextColumn get kategori => text()();
  TextColumn get catatan => text().nullable()();
  DateTimeColumn get dibuatPada => dateTime()();
}

@DataClassName('FixedCostRow')
class FixedCosts extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get userId => integer().withDefault(const Constant(0))();
  TextColumn get nama => text()();
  TextColumn get jenis => text()();
  IntColumn get nominal => integer()();
}

@DataClassName('BillRow')
class Bills extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get userId => integer().withDefault(const Constant(0))();
  TextColumn get nama => text()();
  IntColumn get nominal => integer()();
  IntColumn get jatuhTempo => integer()();
  BoolColumn get ulangBulanan => boolean().withDefault(const Constant(true))();
  BoolColumn get lunas => boolean().withDefault(const Constant(false))();
  IntColumn get tanggalLunas => integer().nullable()();

  /// Pengingat dikirim H-sekian hari sebelum jatuh tempo.
  IntColumn get pengingatHari => integer().withDefault(const Constant(3))();
}
