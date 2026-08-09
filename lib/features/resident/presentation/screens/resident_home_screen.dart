import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_bottom_nav.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../providers/request_list_provider.dart';
import '../widgets/new_request_cta.dart';
import '../widgets/request_card.dart';
import '../widgets/request_status_badge.dart';
import '../widgets/status_filter_tabs.dart';

class ResidentHomeScreen extends ConsumerStatefulWidget {
  const ResidentHomeScreen({super.key});

  @override
  ConsumerState<ResidentHomeScreen> createState() => _ResidentHomeScreenState();
}

class _ResidentHomeScreenState extends ConsumerState<ResidentHomeScreen> {
  RequestBucket _selectedBucket = RequestBucket.inProgress;

  Future<void> _openAddRequest() async {
    await context.push('/resident/add-request');
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authControllerProvider).user;
    final listState = ref.watch(requestListProvider);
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
            onTap: () => context.go('/resident/home'),
          ),
          AppBottomNavItem(
            icon: Icons.person_outline,
            activeIcon: Icons.person,
            label: 'Profile',
            onTap: () => context.go('/resident/profile'),
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.read(requestListProvider.notifier).refresh(),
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
                        "Here's what's happening with your requests",
                        style: AppTheme.almarai(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 20),
                      NewRequestCta(onTap: _openAddRequest),
                      const SizedBox(height: 28),
                      Text(
                        'Recent Requests',
                        style: AppTheme.tajawal(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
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
              else if (listState.status == RequestListStatus.error)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Text(
                      listState.errorMessage ?? 'Failed to load your requests.',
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
                    itemBuilder: (context, index) =>
                        RequestCard(request: filtered[index]),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
