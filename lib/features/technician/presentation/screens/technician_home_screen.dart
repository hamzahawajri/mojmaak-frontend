import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_bottom_nav.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../requests/presentation/widgets/reject_request_dialog.dart';
import '../../../resident/presentation/widgets/request_status_badge.dart';
import '../../../resident/presentation/widgets/status_filter_tabs.dart';
import '../providers/technician_request_list_provider.dart';
import '../widgets/technician_request_card.dart';

class TechnicianHomeScreen extends ConsumerStatefulWidget {
  const TechnicianHomeScreen({super.key});

  @override
  ConsumerState<TechnicianHomeScreen> createState() =>
      _TechnicianHomeScreenState();
}

class _TechnicianHomeScreenState extends ConsumerState<TechnicianHomeScreen> {
  RequestBucket _selectedBucket = RequestBucket.inProgress;

  Future<void> _reject(String publicId) async {
    final reason = await showRejectRequestDialog(context);
    if (reason == null || !mounted) return;
    await ref
        .read(technicianRequestListProvider.notifier)
        .rejectRequest(publicId, reason);
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authControllerProvider).user;
    final listState = ref.watch(technicianRequestListProvider);
    final filtered = listState.requests
        .where((request) => bucketForStatus(request.status) == _selectedBucket)
        .toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      bottomNavigationBar: AppBottomNav(
        currentIndex: 0,
        items: [
          AppBottomNavItem(
            icon: Icons.home_outlined,
            activeIcon: Icons.home,
            label: 'Home',
            onTap: () => context.go('/technician/home'),
          ),
          AppBottomNavItem(
            icon: Icons.person_outline,
            activeIcon: Icons.person,
            label: 'Profile',
            onTap: () => context.go('/technician/profile'),
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () =>
              ref.read(technicianRequestListProvider.notifier).refresh(),
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hello, ${user?.fullName.split(' ').first ?? ''}',
                        style: AppTheme.tajawal(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Your assigned maintenance requests',
                        style: AppTheme.almarai(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 20),
                      StatusFilterTabs(
                        selected: _selectedBucket,
                        onChanged: (bucket) =>
                            setState(() => _selectedBucket = bucket),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
              if (listState.isLoading && listState.requests.isEmpty)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  ),
                )
              else if (listState.status == TechnicianRequestListStatus.error)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Text(
                      listState.errorMessage ??
                          'Failed to load your assigned requests.',
                      style: AppTheme.almarai(
                        fontSize: 14,
                        color: AppColors.error,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              else if (filtered.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Text(
                      'No requests here yet.',
                      style: AppTheme.almarai(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                  sliver: SliverList.separated(
                    itemCount: filtered.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final request = filtered[index];
                      final notifier = ref.read(
                        technicianRequestListProvider.notifier,
                      );
                      return TechnicianRequestCard(
                        request: request,
                        isProcessing: listState.processingIds.contains(
                          request.publicId,
                        ),
                        onAccept: () =>
                            notifier.acceptRequest(request.publicId),
                        onReject: () => _reject(request.publicId),
                        onStartWork: () => notifier.updateStatus(
                          request.publicId,
                          'InProgress',
                        ),
                        onComplete: () => notifier.updateStatus(
                          request.publicId,
                          'Completed',
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
