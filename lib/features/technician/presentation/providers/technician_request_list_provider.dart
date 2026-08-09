import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_exception.dart';
import '../../../resident/data/models/maintenance_request.dart';
import '../../data/repositories/technician_request_repository.dart';

enum TechnicianRequestListStatus { initial, loading, success, error }

class TechnicianRequestListState {
  const TechnicianRequestListState({
    this.status = TechnicianRequestListStatus.initial,
    this.requests = const [],
    this.errorMessage,
    this.processingIds = const {},
  });

  final TechnicianRequestListStatus status;
  final List<MaintenanceRequest> requests;
  final String? errorMessage;

  /// Public IDs of requests with an accept/reject/status-update call
  /// currently in flight, so their card can disable/show a spinner on just
  /// that card instead of blocking the whole list.
  final Set<String> processingIds;

  bool get isLoading => status == TechnicianRequestListStatus.loading;

  TechnicianRequestListState copyWith({
    TechnicianRequestListStatus? status,
    List<MaintenanceRequest>? requests,
    String? errorMessage,
    Set<String>? processingIds,
  }) {
    return TechnicianRequestListState(
      status: status ?? this.status,
      requests: requests ?? this.requests,
      errorMessage: errorMessage,
      processingIds: processingIds ?? this.processingIds,
    );
  }
}

class TechnicianRequestListController
    extends StateNotifier<TechnicianRequestListState> {
  TechnicianRequestListController(this._repository)
    : super(const TechnicianRequestListState()) {
    refresh();
  }

  final TechnicianRequestRepository _repository;

  Future<void> refresh() async {
    state = state.copyWith(status: TechnicianRequestListStatus.loading);
    try {
      final requests = await _repository.listAssigned();
      state = TechnicianRequestListState(
        status: TechnicianRequestListStatus.success,
        requests: requests,
      );
    } on ApiException catch (e) {
      state = state.copyWith(
        status: TechnicianRequestListStatus.error,
        errorMessage: e.message,
      );
    }
  }

  Future<bool> _runAction(
    String publicId,
    Future<void> Function() action,
  ) async {
    state = state.copyWith(processingIds: {...state.processingIds, publicId});
    try {
      await action();
      await refresh();
      return true;
    } on ApiException catch (e) {
      state = state.copyWith(
        errorMessage: e.message,
        processingIds: {...state.processingIds}..remove(publicId),
      );
      return false;
    }
  }

  Future<bool> acceptRequest(String publicId) =>
      _runAction(publicId, () => _repository.acceptRequest(publicId));

  Future<bool> rejectRequest(String publicId, String reason) =>
      _runAction(publicId, () => _repository.rejectRequest(publicId, reason));

  Future<bool> updateStatus(String publicId, String status) =>
      _runAction(publicId, () => _repository.updateStatus(publicId, status));
}

final technicianRequestRepositoryProvider =
    Provider<TechnicianRequestRepository>((ref) {
      return TechnicianRequestRepository();
    });

final technicianRequestListProvider =
    StateNotifierProvider<
      TechnicianRequestListController,
      TechnicianRequestListState
    >((ref) {
      return TechnicianRequestListController(
        ref.watch(technicianRequestRepositoryProvider),
      );
    });
