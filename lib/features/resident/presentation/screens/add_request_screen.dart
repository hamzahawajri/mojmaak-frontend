import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/labeled_text_field.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../data/models/maintenance_category.dart';
import '../providers/create_request_provider.dart';
import '../providers/request_list_provider.dart';

const _maxImages = 5;

class AddRequestScreen extends ConsumerStatefulWidget {
  const AddRequestScreen({super.key});

  @override
  ConsumerState<AddRequestScreen> createState() => _AddRequestScreenState();
}

class _AddRequestScreenState extends ConsumerState<AddRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  MaintenanceCategory? _selectedCategory;
  final List<XFile> _images = [];

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    if (_images.length >= _maxImages) return;
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (picked != null) {
      setState(() => _images.add(picked));
    }
  }

  void _removeImage(int index) {
    setState(() => _images.removeAt(index));
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final success = await ref
        .read(createRequestProvider.notifier)
        .submit(
          categoryPublicId: _selectedCategory!.publicId,
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim().isEmpty
              ? null
              : _descriptionController.text.trim(),
          images: _images,
        );

    if (success && mounted) {
      ref.read(requestListProvider.notifier).refresh();
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(
            'Request Submitted',
            style: AppTheme.tajawal(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          content: Text(
            'Your maintenance request has been submitted successfully.',
            style: AppTheme.almarai(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'OK',
                style: AppTheme.almarai(fontSize: 14, color: AppColors.primary),
              ),
            ),
          ],
        ),
      );
      if (mounted) context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(createRequestProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        foregroundColor: AppColors.textPrimary,
        title: Text(
          'New Maintenance Request',
          style: AppTheme.tajawal(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 24),
                        _buildCategoryField(state),
                        const SizedBox(height: 16),
                        LabeledTextField(
                          label: 'Title',
                          controller: _titleController,
                          hintText: 'e.g. Leaking kitchen faucet',
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Title is required';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        LabeledTextField(
                          label: 'Description',
                          controller: _descriptionController,
                          hintText:
                              'Describe the issue in more detail (optional)',
                          maxLines: 4,
                          minLines: 4,
                        ),
                        const SizedBox(height: 16),
                        _buildImagePicker(),
                        if (state.submitStatus == SubmitStatus.error &&
                            state.submitError != null) ...[
                          const SizedBox(height: 8),
                          Text(
                            state.submitError!,
                            style: AppTheme.almarai(
                              fontSize: 12,
                              color: AppColors.error,
                            ),
                          ),
                        ],
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
                PrimaryButton(
                  label: 'Submit Request',
                  isLoading: state.isSubmitting,
                  onPressed: _submit,
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryField(CreateRequestState state) {
    final label = Text(
      'Category',
      style: AppTheme.tajawal(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: AppColors.gray700,
      ),
    );

    if (state.categoriesStatus == CategoriesStatus.loading) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          label,
          const SizedBox(height: 8),
          const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          ),
        ],
      );
    }

    if (state.categoriesStatus == CategoriesStatus.error) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          label,
          const SizedBox(height: 8),
          Text(
            state.categoriesError ?? 'Failed to load categories.',
            style: AppTheme.almarai(fontSize: 12, color: AppColors.error),
          ),
          TextButton(
            onPressed: () =>
                ref.read(createRequestProvider.notifier).loadCategories(),
            child: Text(
              'Retry',
              style: AppTheme.almarai(fontSize: 14, color: AppColors.primary),
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        label,
        const SizedBox(height: 8),
        DropdownButtonFormField<MaintenanceCategory>(
          initialValue: _selectedCategory,
          items: state.categories
              .map(
                (category) => DropdownMenuItem(
                  value: category,
                  child: Text(
                    category.name,
                    style: AppTheme.almarai(fontSize: 14),
                  ),
                ),
              )
              .toList(),
          onChanged: (category) => setState(() => _selectedCategory = category),
          validator: (value) =>
              value == null ? 'Please select a category' : null,
          decoration: InputDecoration(
            hintText: 'Select a category',
            hintStyle: AppTheme.almarai(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildImagePicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Photos (Optional)',
          style: AppTheme.tajawal(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppColors.gray700,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (var i = 0; i < _images.length; i++) _buildThumbnail(i),
            if (_images.length < _maxImages) _buildAddTile(),
          ],
        ),
      ],
    );
  }

  Widget _buildThumbnail(int index) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.file(
            File(_images[index].path),
            width: 80,
            height: 80,
            fit: BoxFit.cover,
          ),
        ),
        Positioned(
          top: -6,
          right: -6,
          child: GestureDetector(
            onTap: () => _removeImage(index),
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: const BoxDecoration(
                color: AppColors.error,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.close, size: 14, color: AppColors.white),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAddTile() {
    return GestureDetector(
      onTap: _pickImage,
      child: Container(
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          color: AppColors.inputBackground,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          Icons.add_photo_alternate_outlined,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}
