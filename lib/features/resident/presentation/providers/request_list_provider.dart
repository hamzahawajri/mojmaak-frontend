import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_exception.dart';
import '../../data/models/maintenance_request.dart';
import '../../data/repositories/request_repository.dart';

enum RequestListStatus { initial, loading, success, error }

class RequestListState {
  const RequestListState({
    this.status = RequestListStatus.initial,
    this.requests = const [],
    this.errorMessage,
    this.processingIds = const {},
  });

  final RequestListStatus status;
  final List<MaintenanceRequest> requests;
  final String? errorMessage;

  /// Public IDs of requests with a cancel call currently in flight, so the
  /// request detail screen can show a per-request spinner.
  final Set<String> processingIds;

  bool get isLoading => status == RequestListStatus.loading;

  RequestListState copyWith({
    RequestListStatus? status,
    List<MaintenanceRequest>? requests,
    String? errorMessage,
    Set<String>? processingIds,
  }) {
    return RequestListState(
      status: status ?? this.status,
      requests: requests ?? this.requests,
      errorMessage: errorMessage,
      processingIds: processingIds ?? this.processingIds,
    );
  }
}

class RequestListController extends StateNotifier<RequestListState> {
  RequestListController(this._repository) : super(const RequestListState()) {
    refresh();
  }

  final RequestRepository _repository;

  Future<void> refresh() async {
    state = state.copyWith(status: RequestListStatus.loading);
    try {
      final requests = await _repository.listMyRequests();
      state = RequestListState(
        status: RequestListStatus.success,
        requests: requests,
      );
    } on ApiException catch (e) {
      state = state.copyWith(
        status: RequestListStatus.error,
        errorMessage: e.message,
      );
    }
  }

  Future<bool> cancelRequest(String publicId) async {
    state = state.copyWith(processingIds: {...state.processingIds, publicId});
    try {
      await _repository.cancelRequest(publicId);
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
}

final requestRepositoryProvider = Provider<RequestRepository>((ref) {
  return RequestRepository();
});

final requestListProvider =
    StateNotifierProvider<RequestListController, RequestListState>((ref) {
      return RequestListController(ref.watch(requestRepositoryProvider));
    });
