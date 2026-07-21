import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme.dart';
import '../../../shared/services/auth_service.dart';
import '../../../shared/services/api_service.dart';
import '../../../shared/widgets/components.dart';

final assignedVehiclesProvider = FutureProvider.autoDispose((ref) async {
  final api = ref.watch(apiServiceProvider);
  try {
    return await api.getAssignedVehicles();
  } catch (e) {
    return <dynamic>[];
  }
});

final currentTripsProvider = FutureProvider.autoDispose((ref) async {
  final api = ref.watch(apiServiceProvider);
  try {
    return await api.getMyTrips(status: 'in_progress');
  } catch (e) {
    return <dynamic>[];
  }
});

final pendingTripsProvider = FutureProvider.autoDispose((ref) async {
  final api = ref.watch(apiServiceProvider);
  try {
    return await api.getMyTrips(status: 'pending');
  } catch (e) {
    return <dynamic>[];
  }
});

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authServiceProvider).currentUser;
    final vehiclesAsync = ref.watch(assignedVehiclesProvider);
    final currentTripsAsync = ref.watch(currentTripsProvider);
    final pendingTripsAsync = ref.watch(pendingTripsProvider);

    return Scaffold(
      backgroundColor: AppTheme.backgroundGrey,
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(assignedVehiclesProvider);
          ref.invalidate(currentTripsProvider);
          ref.invalidate(pendingTripsProvider);
        },
        color: AppTheme.primaryBlue,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // Header
            SliverToBoxAdapter(
              child: Container(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppTheme.primaryBlue, AppTheme.primaryBlueDark],
                  ),
                ),
                child: SafeArea(
                  bottom: false,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _getGreeting(),
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white.withOpacity(0.8),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                user?.fullName ?? 'Driver',
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                  letterSpacing: -0.5,
                                ),
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              _HeaderButton(
                                icon: Icons.notifications_rounded,
                                onTap: () => context.push('/notifications'),
                              ),
                              const SizedBox(width: 8),
                              _HeaderButton(
                                icon: Icons.logout_rounded,
                                onTap: () async {
                                  await ref.read(authServiceProvider).logout();
                                  if (context.mounted) context.go('/login');
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            
            // Content
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Quick Actions
                    const SectionHeader(title: 'Quick Actions'),
                    const SizedBox(height: 12),
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 3,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.95,
                      children: [
                        QuickActionButton(
                          icon: Icons.play_circle_rounded,
                          label: 'Start Trip',
                          color: AppTheme.accentGreen,
                          onTap: () => context.push('/trips'),
                        ),
                        QuickActionButton(
                          icon: Icons.local_gas_station_rounded,
                          label: 'Fuel',
                          color: AppTheme.accentOrange,
                          onTap: () => context.push('/fuel'),
                        ),
                        QuickActionButton(
                          icon: Icons.build_rounded,
                          label: 'Service',
                          color: AppTheme.primaryBlue,
                          onTap: () => context.push('/maintenance'),
                        ),
                        QuickActionButton(
                          icon: Icons.checklist_rounded,
                          label: 'Inspect',
                          color: const Color(0xFF7C3AED),
                          onTap: () => context.push('/inspection'),
                        ),
                        QuickActionButton(
                          icon: Icons.map_rounded,
                          label: 'Track',
                          color: AppTheme.accentRed,
                          onTap: () => context.push('/tracking'),
                        ),
                        QuickActionButton(
                          icon: Icons.person_rounded,
                          label: 'Profile',
                          color: AppTheme.textSecondary,
                          onTap: () => context.push('/profile'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 28),
                    
                    // Assigned Vehicle
                    const SectionHeader(title: 'My Vehicle'),
                    const SizedBox(height: 12),
                    vehiclesAsync.when(
                      data: (vehicles) {
                        if (vehicles.isEmpty) {
                          return const EmptyState(
                            icon: Icons.directions_car_rounded,
                            title: 'No Vehicle Assigned',
                            subtitle: 'Contact your manager to assign a vehicle',
                          );
                        }
                        final v = vehicles.first;
                        return Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppTheme.borderLight),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 56,
                                height: 56,
                                decoration: BoxDecoration(
                                  color: AppTheme.primaryBlue.withOpacity(0.08),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: const Icon(
                                  Icons.directions_car_rounded,
                                  color: AppTheme.primaryBlue,
                                  size: 28,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${v.make} ${v.model}',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                        color: AppTheme.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      v.plateNumber,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: AppTheme.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              StatusBadge(
                                label: v.status,
                                color: v.status == 'active' ? AppTheme.accentGreen : AppTheme.accentOrange,
                              ),
                            ],
                          ),
                        );
                      },
                      loading: () => const Center(child: CircularProgressIndicator()),
                      error: (e, _) => const EmptyState(
                        icon: Icons.error_outline,
                        title: 'Error',
                        subtitle: 'Could not load vehicle data',
                      ),
                    ),
                    const SizedBox(height: 28),
                    
                    // Active Trip
                    const SectionHeader(
                      title: 'Active Trip',
                      actionText: 'View All',
                      onAction: null,
                    ),
                    const SizedBox(height: 12),
                    currentTripsAsync.when(
                      data: (trips) {
                        if (trips.isEmpty) {
                          return Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppTheme.borderLight),
                            ),
                            child: const Center(
                              child: Text(
                                'No active trip',
                                style: TextStyle(color: AppTheme.textMuted),
                              ),
                            ),
                          );
                        }
                        final trip = trips.first;
                        return GestureDetector(
                          onTap: () => context.push('/trips/${trip.id}'),
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppTheme.borderLight),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: AppTheme.accentGreen.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(
                                    Icons.route_rounded,
                                    color: AppTheme.accentGreen,
                                    size: 24,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        trip.destination ?? 'Unknown',
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600,
                                          color: AppTheme.textPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${trip.origin} → ${trip.destination}',
                                        style: const TextStyle(
                                          fontSize: 13,
                                          color: AppTheme.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(
                                  Icons.chevron_right_rounded,
                                  color: AppTheme.textMuted,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                      loading: () => const Center(child: CircularProgressIndicator()),
                      error: (e, _) => const SizedBox(),
                    ),
                    const SizedBox(height: 28),
                    
                    // Pending Approvals
                    const SectionHeader(title: 'Pending Approvals'),
                    const SizedBox(height: 12),
                    pendingTripsAsync.when(
                      data: (trips) {
                        if (trips.isEmpty) {
                          return Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppTheme.borderLight),
                            ),
                            child: const Center(
                              child: Text(
                                'No pending trips',
                                style: TextStyle(color: AppTheme.textMuted),
                              ),
                            ),
                          );
                        }
                        return Column(
                          children: trips.take(3).map((trip) => Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppTheme.borderLight),
                            ),
                            child: Row(
                              children: [
                                const StatusBadge(label: 'Pending', color: AppTheme.accentOrange),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        trip.destination ?? 'Trip',
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Text(
                                        trip.scheduledStart.toString().split('.')[0],
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppTheme.textMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          )).toList(),
                        );
                      },
                      loading: () => const Center(child: CircularProgressIndicator()),
                      error: (e, _) => const SizedBox(),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }
}

class _HeaderButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _HeaderButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.15),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: Colors.white, size: 22),
      ),
    );
  }
}
