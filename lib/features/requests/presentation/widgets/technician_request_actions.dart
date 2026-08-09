import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

/// Whether [status] has a technician action associated with it (used to
/// decide whether to reserve space for [TechnicianRequestActions]).
bool technicianRequestHasActions(String status) =>
    status == 'Assigned' || status == 'Accepted' || status == 'InProgress';

/// Accept/Reject/Start Work/Mark Completed buttons for a technician's
/// assigned request, matching whichever action(s) [status] allows. Shared
/// between [TechnicianRequestCard] and the request detail screen so the
/// status -> button mapping lives in one place.
class TechnicianRequestActions extends StatelessWidget {
  const TechnicianRequestActions({
    super.key,
    required this.status,
    required this.isProcessing,
    required this.onAccept,
    required this.onReject,
    required this.onStartWork,
    required this.onComplete,
  });

  final String status;
  final bool isProcessing;
  final VoidCallback onAccept;
  final VoidCallback onReject;
  final VoidCallback onStartWork;
  final VoidCallback onComplete;

  @override
  Widget build(BuildContext context) {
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

    switch (status) {
      case 'Assigned':
        return Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: onReject,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.error,
                  side: const BorderSide(color: AppColors.error),
                ),
                child: const Text('Reject'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: onAccept,
                child: const Text('Accept'),
              ),
            ),
          ],
        );
      case 'Accepted':
        return SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: onStartWork,
            child: const Text('Start Work'),
          ),
        );
      case 'InProgress':
        return SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: onComplete,
            child: const Text('Mark Completed'),
          ),
        );
      default:
        return const SizedBox.shrink();
    }
  }
}
