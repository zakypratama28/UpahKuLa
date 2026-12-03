import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/providers.dart';
import '../../auth/viewmodel/auth_viewmodel.dart';

class ProfileActionsState {
  const ProfileActionsState({this.isClearing = false, this.error});

  final bool isClearing;
  final String? error;

  ProfileActionsState copyWith({bool? isClearing, String? error}) {
    return ProfileActionsState(
      isClearing: isClearing ?? this.isClearing,
      error: error,
    );
  }
}

final profileActionsProvider =
    NotifierProvider<ProfileActionsViewModel, ProfileActionsState>(
      ProfileActionsViewModel.new,
    );

class ProfileActionsViewModel extends Notifier<ProfileActionsState> {
  @override
  ProfileActionsState build() => const ProfileActionsState();

  Future<bool> clearFinancialData() async {
    state = const ProfileActionsState(isClearing: true);
    try {
      await ref.read(localDataRepositoryProvider).clearFinancialData();
      ref.invalidate(payProfileProvider);
      ref.invalidate(currentCycleProvider);
      ref.invalidate(fixedCostsProvider);
      ref.invalidate(cycleExpensesProvider);
      ref.invalidate(allExpensesProvider);
      ref.invalidate(billsProvider);
      state = const ProfileActionsState();
      return true;
    } on Object {
      state = const ProfileActionsState(
        error: 'Data belum bisa dihapus. Coba lagi.',
      );
      return false;
    }
  }

  Future<void> logout() async {
    await ref.read(authControllerProvider).logout();
  }
}
