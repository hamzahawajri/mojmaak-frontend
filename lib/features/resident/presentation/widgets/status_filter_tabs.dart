import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import 'request_status_badge.dart';

const _tabLabels = {
  RequestBucket.inProgress: 'In Progress',
  RequestBucket.completed: 'Completed',
  RequestBucket.cancelled: 'Cancelled',
};

class StatusFilterTabs extends StatelessWidget {
  const StatusFilterTabs({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final RequestBucket selected;
  final ValueChanged<RequestBucket> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: RequestBucket.values.map((bucket) {
        final isSelected = bucket == selected;
        return Padding(
          padding: const EdgeInsets.only(right: 8),
          child: GestureDetector(
            onTap: () => onChanged(bucket),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primary
                    : AppColors.inputBackground,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                _tabLabels[bucket]!,
                style: AppTheme.almarai(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? AppColors.white : AppColors.textSecondary,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
