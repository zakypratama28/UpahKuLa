import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/providers.dart';
import '../../auth/viewmodel/auth_viewmodel.dart';

class ProfileState {
  const ProfileState({this.isClearing = false, this.error});

  final bool isClearing;
  final String? error;

  ProfileState copyWith({bool? isClearing, String? error}) {
    return ProfileState(
      isClearing: isClearing ?? this.isClearing,
      error: error,
    );
  }
}

final profileViewModelProvider =
    NotifierProvider<ProfileViewModel, ProfileState>(ProfileViewModel.new);

class ProfileViewModel extends Notifier<ProfileState> {
  @override
  ProfileState build() => const ProfileState();

  Future<bool> clearFinancialData() async {
    state = const ProfileState(isClearing: true);
    try {
      await ref.read(localDataRepositoryProvider).clearFinancialData();
      ref.invalidate(payProfileProvider);
      ref.invalidate(currentCycleProvider);
      ref.invalidate(fixedCostsProvider);
      ref.invalidate(cycleExpensesProvider);
      ref.invalidate(allExpensesProvider);
      ref.invalidate(billsProvider);
      state = const ProfileState();
      return true;
    } on Object {
      state = const ProfileState(error: 'Data belum bisa dihapus. Coba lagi.');
      return false;
    }
  }

  Future<void> logout() async {
    await ref.read(authControllerProvider).logout();
  }
}
