import 'package:drift/drift.dart';

@DataClassName('ExpenseRow')
class Expenses extends Table {
  IntColumn get id => integer().autoIncrement()();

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
  TextColumn get nama => text()();
  TextColumn get jenis => text()();
  IntColumn get nominal => integer()();
}

@DataClassName('BillRow')
class Bills extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nama => text()();
  IntColumn get nominal => integer()();
  IntColumn get jatuhTempo => integer()();
  BoolColumn get ulangBulanan => boolean().withDefault(const Constant(true))();
  BoolColumn get lunas => boolean().withDefault(const Constant(false))();
  IntColumn get tanggalLunas => integer().nullable()();
}
