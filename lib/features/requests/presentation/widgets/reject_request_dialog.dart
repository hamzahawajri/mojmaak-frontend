import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

/// Prompts for a rejection reason. Returns the trimmed reason, or null if
/// the dialog was dismissed/cancelled. Shared by any screen that lets a
/// technician reject an assigned request.
Future<String?> showRejectRequestDialog(BuildContext context) {
  final controller = TextEditingController();
  return showDialog<String>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) {
        return AlertDialog(
          title: Text(
            'Reject Request',
            style: AppTheme.tajawal(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          content: TextField(
            controller: controller,
            autofocus: true,
            maxLines: 3,
            onChanged: (_) => setState(() {}),
            style: AppTheme.almarai(fontSize: 14),
            decoration: const InputDecoration(
              hintText: 'Reason for rejecting this request',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Cancel', style: AppTheme.almarai(fontSize: 14)),
            ),
            TextButton(
              onPressed: controller.text.trim().isEmpty
                  ? null
                  : () => Navigator.of(context).pop(controller.text.trim()),
              child: Text(
                'Reject',
                style: AppTheme.almarai(fontSize: 14, color: AppColors.error),
              ),
            ),
          ],
        );
      },
    ),
  );
}
