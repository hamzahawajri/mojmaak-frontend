import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_exception.dart';
import '../../data/repositories/auth_repository.dart';
import 'auth_provider.dart';

enum ChangePasswordStatus { initial, loading, success, error }

class ChangePasswordState {
  const ChangePasswordState({
    this.status = ChangePasswordStatus.initial,
    this.errorMessage,
  });

  final ChangePasswordStatus status;
  final String? errorMessage;

  bool get isLoading => status == ChangePasswordStatus.loading;
}

class ChangePasswordController extends StateNotifier<ChangePasswordState> {
  ChangePasswordController(this._repository)
    : super(const ChangePasswordState());

  final AuthRepository _repository;

  Future<bool> submit({
    required String currentPassword,
    required String newPassword,
  }) async {
    state = const ChangePasswordState(status: ChangePasswordStatus.loading);
    try {
      await _repository.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      state = const ChangePasswordState(status: ChangePasswordStatus.success);
      return true;
    } on ApiException catch (e) {
      state = ChangePasswordState(
        status: ChangePasswordStatus.error,
        errorMessage: e.message,
      );
      return false;
    }
  }
}

/// `autoDispose` so the form and any leftover error clear each time the
/// screen is reopened.
final changePasswordProvider =
    StateNotifierProvider.autoDispose<
      ChangePasswordController,
      ChangePasswordState
    >((ref) {
      return ChangePasswordController(ref.watch(authRepositoryProvider));
    });
