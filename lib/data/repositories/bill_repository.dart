import 'package:drift/drift.dart';

import '../../core/date/calendar.dart';
import '../../core/session/session_manager.dart';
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
  DriftBillRepository(this._database, this._session);

  final AppDatabase _database;
  final SessionManager _session;

  Bill _toBill(BillRow row) {
    return Bill(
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
    );
  }

  @override
  Stream<List<Bill>> watchAll() {
    return _session.watchForUser(
      (userId) => _database
          .watchAllBillsForUser(userId)
          .map((rows) => rows.map(_toBill).toList(growable: false)),
      const <Bill>[],
    );
  }

  @override
  Future<void> add(Bill bill) async {
    final userId = _session.currentUserId;
    if (userId == null) return;
    await _database.insertBill(
      BillsCompanion.insert(
        userId: Value(userId),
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
  Future<void> update(Bill bill) async {
    final id = bill.id;
    final userId = _session.currentUserId;
    if (id == null || userId == null) return;
    await _database.updateBill(
      id,
      userId,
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
  Future<void> markPaid(int id, DateTime paidDate) async {
    final userId = _session.currentUserId;
    if (userId == null) return;
    await _database.markBillPaid(id, userId, toDateKey(paidDate));
  }

  @override
  Future<void> delete(int id) async {
    final userId = _session.currentUserId;
    if (userId == null) return;
    await _database.deleteBillById(id, userId);
  }
}
