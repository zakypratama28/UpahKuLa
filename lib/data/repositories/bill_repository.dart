import 'package:drift/drift.dart';

import '../../core/date/calendar.dart';
import '../../domain/models/bill.dart';
import '../db/app_database.dart';

abstract interface class BillRepository {
  Stream<List<Bill>> watchAll();
  Future<void> add(Bill bill);
  Future<void> update(Bill bill);
  Future<void> markPaid(int id, DateTime paidDate);
  Future<void> delete(int id);
}

class DriftBillRepository implements BillRepository {
  DriftBillRepository(this._database);

  final AppDatabase _database;

  @override
  Stream<List<Bill>> watchAll() {
    return _database.watchAllBills().map(
      (rows) => rows
          .map(
            (row) => Bill(
              id: row.id,
              name: row.nama,
              amount: row.nominal,
              dueDate: fromDateKey(row.jatuhTempo),
              monthlyRecurring: row.ulangBulanan,
              paid: row.lunas,
              paidDate: row.tanggalLunas == null
                  ? null
                  : fromDateKey(row.tanggalLunas!),
              reminderDays: row.pengingatHari,
            ),
          )
          .toList(growable: false),
    );
  }

  @override
  Future<void> add(Bill bill) {
    return _database.insertBill(
      BillsCompanion.insert(
        nama: bill.name,
        nominal: bill.amount,
        jatuhTempo: toDateKey(bill.dueDate),
        ulangBulanan: Value(bill.monthlyRecurring),
        lunas: Value(bill.paid),
        tanggalLunas: Value(
          bill.paidDate == null ? null : toDateKey(bill.paidDate!),
        ),
        pengingatHari: Value(bill.reminderDays),
      ),
    );
  }

  @override
  Future<void> update(Bill bill) {
    final id = bill.id;
    if (id == null) return Future<void>.value();
    return _database.updateBill(
      id,
      BillsCompanion(
        nama: Value(bill.name),
        nominal: Value(bill.amount),
        jatuhTempo: Value(toDateKey(bill.dueDate)),
        ulangBulanan: Value(bill.monthlyRecurring),
        lunas: Value(bill.paid),
        tanggalLunas: Value(
          bill.paidDate == null ? null : toDateKey(bill.paidDate!),
        ),
        pengingatHari: Value(bill.reminderDays),
      ),
    );
  }

  @override
  Future<void> markPaid(int id, DateTime paidDate) {
    return _database.markBillPaid(id, toDateKey(paidDate));
  }

  @override
  Future<void> delete(int id) {
    return _database.deleteBillById(id);
  }
}
