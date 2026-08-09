import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_config.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/date_format.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../resident/data/models/maintenance_request.dart';
import '../../../resident/presentation/providers/request_list_provider.dart';
import '../../../resident/presentation/widgets/request_status_badge.dart';
import '../../../technician/presentation/providers/technician_request_list_provider.dart';
import '../widgets/reject_request_dialog.dart';
import '../widgets/technician_request_actions.dart';

const _residentCancellableStatuses = {
  'Pending',
  'Assigned',
  'Accepted',
  'InProgress',
};

/// Read-only detail view for a single [MaintenanceRequest], shared by both
/// the Resident and Technician personas. The content (description, media,
/// rejection reason, etc.) is identical for both; only the action buttons
/// at the bottom differ, based on the signed-in user's role and the
/// request's current status.
class RequestDetailScreen extends ConsumerWidget {
  const RequestDetailScreen({super.key, required this.request});

  final MaintenanceRequest request;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roles = ref.watch(authControllerProvider).user?.roles ?? const [];
    final isResident = roles.contains('Resident');
    final isTechnician = roles.contains('MaintenanceWorker');
    final showRejectionReason =
        request.status == 'Rejected' &&
        request.rejectionReason != null &&
        request.rejectionReason!.isNotEmpty;
    final media = request.media ?? const [];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        foregroundColor: AppColors.textPrimary,
        title: Text(
          'Request Details',
          style: AppTheme.tajawal(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      request.title,
                      style: AppTheme.tajawal(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  RequestStatusBadge(status: request.status),
                ],
              ),
              const SizedBox(height: 12),
              _MetaRow(
                icon: Icons.category_outlined,
                label: request.category?.name ?? 'Uncategorized',
              ),
              const SizedBox(height: 8),
              _MetaRow(
                icon: Icons.calendar_today_outlined,
                label: formatShortDate(request.createdAt),
              ),
              if (request.technician != null) ...[
                const SizedBox(height: 8),
                _MetaRow(
                  icon: Icons.engineering_outlined,
                  label: request.technician!.fullName,
                ),
              ],
              const SizedBox(height: 20),
              Text(
                'Description',
                style: AppTheme.tajawal(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.gray700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                (request.description == null || request.description!.isEmpty)
                    ? 'No description provided.'
                    : request.description!,
                style: AppTheme.almarai(
                  fontSize: 14,
                  color: AppColors.textPrimary,
                ),
              ),
              if (showRejectionReason) ...[
                const SizedBox(height: 20),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.error.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: AppColors.error.withValues(alpha: 0.24),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Rejection Reason',
                        style: AppTheme.tajawal(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.error,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        request.rejectionReason!,
                        style: AppTheme.almarai(
                          fontSize: 13,
                          color: AppColors.error,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (media.isNotEmpty) ...[
                const SizedBox(height: 20),
                Text(
                  'Photos',
                  style: AppTheme.tajawal(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.gray700,
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 90,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: media.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(width: 12),
                    itemBuilder: (context, index) => _PhotoThumbnail(
                      url: '$apiHostUrl${media[index].filePath}',
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 28),
              if (isResident)
                _ResidentActions(request: request)
              else if (isTechnician)
                _TechnicianActions(request: request),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.textSecondary),
        const SizedBox(width: 6),
        Text(
          label,
          style: AppTheme.almarai(fontSize: 13, color: AppColors.textSecondary),
        ),
      ],
    );
  }
}

class _PhotoThumbnail extends StatelessWidget {
  const _PhotoThumbnail({required this.url});

  final String url;

  void _openFullScreen(BuildContext context) {
    showDialog<void>(
      context: context,
      barrierColor: Colors.black,
      builder: (context) => GestureDetector(
        onTap: () => Navigator.of(context).pop(),
        child: Dialog.fullscreen(
          backgroundColor: Colors.black,
          child: Center(
            child: Image.network(
              url,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) => const Icon(
                Icons.broken_image_outlined,
                color: Colors.white54,
                size: 48,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _openFullScreen(context),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.network(
          url,
          width: 90,
          height: 90,
          fit: BoxFit.cover,
          loadingBuilder: (context, child, progress) {
            if (progress == null) return child;
            return Container(
              width: 90,
              height: 90,
              color: AppColors.inputBackground,
              child: const Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            );
          },
          errorBuilder: (context, error, stackTrace) => Container(
            width: 90,
            height: 90,
            color: AppColors.inputBackground,
            child: const Icon(
              Icons.broken_image_outlined,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _ResidentActions extends ConsumerWidget {
  const _ResidentActions({required this.request});

  final MaintenanceRequest request;

  Future<bool?> _confirmCancel(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Cancel Request',
          style: AppTheme.tajawal(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        content: Text(
          'Are you sure you want to cancel this request?',
          style: AppTheme.almarai(fontSize: 14, color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text('No', style: AppTheme.almarai(fontSize: 14)),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(
              'Yes, Cancel',
              style: AppTheme.almarai(fontSize: 14, color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!_residentCancellableStatuses.contains(request.status)) {
      return const SizedBox.shrink();
    }

    final isProcessing = ref
        .watch(requestListProvider)
        .processingIds
        .contains(request.publicId);

    if (isProcessing) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 4),
          child: SizedBox(
            height: 20,
            width: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: AppColors.primary,
            ),
          ),
        ),
      );
    }

    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: () async {
          final confirmed = await _confirmCancel(context);
          if (confirmed != true || !context.mounted) return;
          final success = await ref
              .read(requestListProvider.notifier)
              .cancelRequest(request.publicId);
          if (success && context.mounted) Navigator.of(context).pop();
        },
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.error,
          side: const BorderSide(color: AppColors.error),
        ),
        child: const Text('Cancel Request'),
      ),
    );
  }
}

class _TechnicianActions extends ConsumerWidget {
  const _TechnicianActions({required this.request});

  final MaintenanceRequest request;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!technicianRequestHasActions(request.status)) {
      return const SizedBox.shrink();
    }

    final notifier = ref.read(technicianRequestListProvider.notifier);
    final isProcessing = ref
        .watch(technicianRequestListProvider)
        .processingIds
        .contains(request.publicId);

    Future<void> runAndPop(Future<bool> Function() action) async {
      final success = await action();
      if (success && context.mounted) Navigator.of(context).pop();
    }

    Future<void> reject() async {
      final reason = await showRejectRequestDialog(context);
      if (reason == null || !context.mounted) return;
      await runAndPop(() => notifier.rejectRequest(request.publicId, reason));
    }

    return TechnicianRequestActions(
      status: request.status,
      isProcessing: isProcessing,
      onAccept: () => runAndPop(() => notifier.acceptRequest(request.publicId)),
      onReject: reject,
      onStartWork: () =>
          runAndPop(() => notifier.updateStatus(request.publicId, 'InProgress')),
      onComplete: () =>
          runAndPop(() => notifier.updateStatus(request.publicId, 'Completed')),
    );
  }
}
