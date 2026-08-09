import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/network/api_exception.dart';
import '../../data/models/maintenance_category.dart';
import '../../data/repositories/request_repository.dart';
import 'request_list_provider.dart';

enum CategoriesStatus { initial, loading, success, error }

enum SubmitStatus { initial, loading, success, error }

class CreateRequestState {
  const CreateRequestState({
    this.categoriesStatus = CategoriesStatus.initial,
    this.categories = const [],
    this.categoriesError,
    this.submitStatus = SubmitStatus.initial,
    this.submitError,
  });

  final CategoriesStatus categoriesStatus;
  final List<MaintenanceCategory> categories;
  final String? categoriesError;
  final SubmitStatus submitStatus;
  final String? submitError;

  bool get isSubmitting => submitStatus == SubmitStatus.loading;

  // categoriesError/submitError are independent of each other, so (unlike
  // AuthState's single errorMessage) each is only reset when its own
  // operation starts/succeeds, not on every copyWith call - otherwise
  // loading categories would wipe a submit error still on screen, or
  // vice versa.
  CreateRequestState copyWith({
    CategoriesStatus? categoriesStatus,
    List<MaintenanceCategory>? categories,
    String? categoriesError,
    SubmitStatus? submitStatus,
    String? submitError,
  }) {
    return CreateRequestState(
      categoriesStatus: categoriesStatus ?? this.categoriesStatus,
      categories: categories ?? this.categories,
      categoriesError: categoriesStatus != null
          ? categoriesError
          : this.categoriesError,
      submitStatus: submitStatus ?? this.submitStatus,
      submitError: submitStatus != null ? submitError : this.submitError,
    );
  }
}

class CreateRequestController extends StateNotifier<CreateRequestState> {
  CreateRequestController(this._repository)
    : super(const CreateRequestState()) {
    loadCategories();
  }

  final RequestRepository _repository;

  Future<void> loadCategories() async {
    state = state.copyWith(categoriesStatus: CategoriesStatus.loading);
    try {
      final categories = await _repository.listCategories();
      state = state.copyWith(
        categoriesStatus: CategoriesStatus.success,
        categories: categories,
      );
    } on ApiException catch (e) {
      state = state.copyWith(
        categoriesStatus: CategoriesStatus.error,
        categoriesError: e.message,
      );
    }
  }

  Future<bool> submit({
    required String categoryPublicId,
    required String title,
    String? description,
    List<XFile>? images,
  }) async {
    state = state.copyWith(submitStatus: SubmitStatus.loading);
    try {
      await _repository.createRequest(
        categoryPublicId: categoryPublicId,
        title: title,
        description: description,
        images: images,
      );
      state = state.copyWith(submitStatus: SubmitStatus.success);
      return true;
    } on ApiException catch (e) {
      state = state.copyWith(
        submitStatus: SubmitStatus.error,
        submitError: e.message,
      );
      return false;
    }
  }
}

/// `autoDispose` so a fresh categories load and clean submit state greet the
/// user each time they open the Add Request screen.
final createRequestProvider =
    StateNotifierProvider.autoDispose<
      CreateRequestController,
      CreateRequestState
    >((ref) {
      return CreateRequestController(ref.watch(requestRepositoryProvider));
    });
