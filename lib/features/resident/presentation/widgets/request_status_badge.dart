import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

/// The 3 UI tabs the backend's 7 request statuses are bucketed into.
enum RequestBucket { inProgress, completed, cancelled }

RequestBucket bucketForStatus(String status) {
  switch (status) {
    case 'Completed':
      return RequestBucket.completed;
    case 'Cancelled':
    case 'Rejected':
      return RequestBucket.cancelled;
    default:
      // Pending, Assigned, Accepted, InProgress
      return RequestBucket.inProgress;
  }
}

Color _colorForStatus(String status) {
  switch (bucketForStatus(status)) {
    case RequestBucket.completed:
      return AppColors.success;
    case RequestBucket.cancelled:
      return AppColors.error;
    case RequestBucket.inProgress:
      return AppColors.primary;
  }
}

class RequestStatusBadge extends StatelessWidget {
  const RequestStatusBadge({super.key, required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final color = _colorForStatus(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        status,
        style: AppTheme.almarai(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}
