import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/date_format.dart';
import '../../../requests/presentation/widgets/technician_request_actions.dart';
import '../../../resident/data/models/maintenance_request.dart';
import '../../../resident/presentation/widgets/request_status_badge.dart';

class TechnicianRequestCard extends StatelessWidget {
  const TechnicianRequestCard({
    super.key,
    required this.request,
    required this.isProcessing,
    required this.onAccept,
    required this.onReject,
    required this.onStartWork,
    required this.onComplete,
  });

  final MaintenanceRequest request;
  final bool isProcessing;
  final VoidCallback onAccept;
  final VoidCallback onReject;
  final VoidCallback onStartWork;
  final VoidCallback onComplete;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () =>
          context.push('/requests/${request.publicId}', extra: request),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.inputBackground),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    request.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.tajawal(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                RequestStatusBadge(status: request.status),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  Icons.category_outlined,
                  size: 14,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: 4),
                Text(
                  request.category?.name ?? 'Uncategorized',
                  style: AppTheme.almarai(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(width: 12),
                Icon(
                  Icons.calendar_today_outlined,
                  size: 14,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: 4),
                Text(
                  formatShortDate(request.createdAt),
                  style: AppTheme.almarai(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            if (request.description != null &&
                request.description!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                request.description!,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.almarai(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
            if (technicianRequestHasActions(request.status)) ...[
              const SizedBox(height: 12),
              TechnicianRequestActions(
                status: request.status,
                isProcessing: isProcessing,
                onAccept: onAccept,
                onReject: onReject,
                onStartWork: onStartWork,
                onComplete: onComplete,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
