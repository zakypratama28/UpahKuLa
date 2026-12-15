import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/session/session_manager.dart';
import '../../../data/repositories/local_data_repository.dart';
import '../../../data/repositories/settings_repository.dart';
import '../../../domain/calculators/pay_cycle.dart';
import '../../../domain/models/fixed_cost.dart';
import '../../../domain/models/pay_profile.dart';
import '../../../domain/models/user.dart';

/// ViewModel untuk profil gaji, biaya tetap, dan status sesi.
/// Tidak mengimpor widget agar bisa diuji tanpa Flutter UI.
class ProfileViewModel extends ChangeNotifier {
  ProfileViewModel(this._settings, this._localData, this._now) {
    _sessionSub = SessionManager.instance.changes.listen((_) => reload());
  }

  final SettingsRepository _settings;
  final LocalDataRepository _localData;
  final DateTime Function() _now;
  StreamSubscription<User?>? _sessionSub;

  List<FixedCost> _fixedCosts = const [];
  bool _isClearing = false;
  String? _error;

  bool get onboardingDone => _settings.onboardingDone;
  bool get setupComplete => _settings.setupComplete;
  bool get notificationPermissionAsked => _settings.notificationPermissionAsked;
  PayProfile? get payProfile => _settings.payProfile;
  List<FixedCost> get fixedCosts => List.unmodifiable(_fixedCosts);
  bool get isClearing => _isClearing;
  String? get error => _error;

  PayCycle? get currentCycle {
    final profile = payProfile;
    if (profile == null) return null;
    return PayCycle.forPattern(
      pattern: profile.pattern,
      today: _now(),
      payday: profile.payday,
      secondPayday: profile.secondPayday,
    );
  }

  Future<void> reload() async {
    try {
      _fixedCosts = await _settings.watchFixedCosts().first;
    } on Object {
      _fixedCosts = const [];
    }
    notifyListeners();
  }

  Future<void> completeOnboarding() async {
    await _settings.setOnboardingDone(true);
    notifyListeners();
  }

  Future<bool> clearFinancialData() async {
    _isClearing = true;
    _error = null;
    notifyListeners();
    try {
      await _localData.clearFinancialData();
      _fixedCosts = const [];
      _isClearing = false;
      notifyListeners();
      return true;
    } on Object {
      _error = 'Data belum bisa dihapus. Coba lagi.';
      _isClearing = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> resetDevice() async {
    await _localData.resetDevice();
    _fixedCosts = const [];
    notifyListeners();
  }

  @override
  void dispose() {
    _sessionSub?.cancel();
    super.dispose();
  }
}
