import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme.dart';
import '../../../shared/services/api_service.dart';
import '../../../shared/widgets/components.dart';

final tripDetailProvider = FutureProvider.family.autoDispose<dynamic, String>((ref, tripId) async {
  final api = ref.watch(apiServiceProvider);
  return api.getTrip(tripId);
});

class TripDetailScreen extends ConsumerWidget {
  final String tripId;

  const TripDetailScreen({super.key, required this.tripId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tripAsync = ref.watch(tripDetailProvider(tripId));

    return Scaffold(
      backgroundColor: AppTheme.backgroundGrey,
      body: tripAsync.when(
        data: (trip) {
          if (trip == null) {
            return const EmptyState(
              icon: Icons.error_outline_rounded,
              title: 'Trip not found',
              subtitle: 'This trip may have been removed',
            );
          }
          return CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              // Header
              SliverToBoxAdapter(
                child: Container(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        _getStatusColor(trip.status),
                        _getStatusColor(trip.status).withOpacity(0.8),
                      ],
                    ),
                  ),
                  child: SafeArea(
                    bottom: false,
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            GestureDetector(
                              onTap: () => Navigator.pop(context),
                              child: Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(
                                  Icons.arrow_back_ios_new_rounded,
                                  size: 18,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            Text(
                              trip.tripNumber ?? '',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Colors.white.withOpacity(0.8),
                                fontFamily: 'monospace',
                              ),
                            ),
                            GestureDetector(
                              onTap: () => context.push('/tracking'),
                              child: Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(
                                  Icons.map_rounded,
                                  size: 18,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        Icon(
                          _getStatusIcon(trip.status),
                          size: 48,
                          color: Colors.white,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          trip.status.toString().replaceAll('_', ' ').toUpperCase(),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Route
                      const SectionHeader(title: 'Route'),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppTheme.borderLight),
                        ),
                        child: Row(
                          children: [
                            Column(
                              children: [
                                Container(
                                  width: 12,
                                  height: 12,
                                  decoration: const BoxDecoration(
                                    color: AppTheme.accentGreen,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                Container(
                                  width: 2,
                                  height: 32,
                                  color: AppTheme.borderLight,
                                ),
                                Container(
                                  width: 12,
                                  height: 12,
                                  decoration: const BoxDecoration(
                                    color: AppTheme.accentRed,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'FROM',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                          color: AppTheme.textMuted,
                                          letterSpacing: 1,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        trip.origin,
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600,
                                          color: AppTheme.textPrimary,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 20),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'TO',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                          color: AppTheme.textMuted,
                                          letterSpacing: 1,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        trip.destination,
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600,
                                          color: AppTheme.textPrimary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Stats
                      const SectionHeader(title: 'Trip Estimates'),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _DetailStatCard(
                              icon: Icons.straighten_rounded,
                              label: 'Distance',
                              value: '${trip.estimatedDistanceKm ?? 0} km',
                              color: AppTheme.primaryBlue,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _DetailStatCard(
                              icon: Icons.local_gas_station_rounded,
                              label: 'Fuel',
                              value: '${trip.estimatedFuelLiters ?? 0} L',
                              color: AppTheme.accentOrange,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _DetailStatCard(
                              icon: Icons.attach_money_rounded,
                              label: 'Cost',
                              value: '${trip.estimatedCost ?? 0} ETB',
                              color: AppTheme.accentGreen,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Actuals (if trip is in progress or completed)
                      if (trip.status == 'in_progress' || trip.status == 'completed') ...[
                        const SectionHeader(title: 'Actual'),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppTheme.borderLight),
                          ),
                          child: Column(
                            children: [
                              InfoRow(
                                icon: Icons.straighten_rounded,
                                label: 'Actual Distance',
                                value: '${trip.actualDistanceKm ?? '—'} km',
                              ),
                              const Divider(color: AppTheme.borderLight),
                              InfoRow(
                                icon: Icons.local_gas_station_rounded,
                                label: 'Actual Fuel',
                                value: '${trip.actualFuelLiters ?? '—'} L',
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],

                      // Schedule
                      const SectionHeader(title: 'Schedule'),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppTheme.borderLight),
                        ),
                        child: Column(
                          children: [
                            InfoRow(
                              icon: Icons.play_circle_rounded,
                              label: 'Scheduled Start',
                              value: trip.scheduledStart?.toString().split('.').first ?? '—',
                            ),
                            const Divider(color: AppTheme.borderLight),
                            InfoRow(
                              icon: Icons.stop_circle_rounded,
                              label: 'Scheduled End',
                              value: trip.scheduledEnd?.toString().split('.').first ?? '—',
                            ),
                            if (trip.actualStart != null) ...[
                              const Divider(color: AppTheme.borderLight),
                              InfoRow(
                                icon: Icons.check_circle_outline_rounded,
                                label: 'Actual Start',
                                value: trip.actualStart?.toString().split('.').first ?? '—',
                                valueColor: AppTheme.accentGreen,
                              ),
                            ],
                            if (trip.actualEnd != null) ...[
                              const Divider(color: AppTheme.borderLight),
                              InfoRow(
                                icon: Icons.check_circle_rounded,
                                label: 'Actual End',
                                value: trip.actualEnd?.toString().split('.').first ?? '—',
                                valueColor: AppTheme.accentGreen,
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Action buttons
                      if (trip.status == 'approved')
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton.icon(
                            onPressed: () async {
                              final api = ref.read(apiServiceProvider);
                              await api.startTrip(tripId, 0);
                              ref.invalidate(tripDetailProvider(tripId));
                            },
                            icon: const Icon(Icons.play_arrow_rounded, size: 22),
                            label: const Text('Start Trip'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.accentGreen,
                            ),
                          ),
                        ),

                      if (trip.status == 'in_progress')
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton.icon(
                            onPressed: () async {
                              final api = ref.read(apiServiceProvider);
                              await api.endTrip(tripId, odometer: 0, distance: 0, fuel: 0);
                              ref.invalidate(tripDetailProvider(tripId));
                            },
                            icon: const Icon(Icons.stop_rounded, size: 22),
                            label: const Text('End Trip'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.accentRed,
                            ),
                          ),
                        ),

                      if (trip.status == 'pending')
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppTheme.accentOrange.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppTheme.accentOrange.withOpacity(0.2)),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.hourglass_empty_rounded, color: AppTheme.accentOrange, size: 22),
                              SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'Waiting for approval from your manager',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: AppTheme.accentOrange,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => EmptyState(
          icon: Icons.error_outline_rounded,
          title: 'Error loading trip',
          subtitle: '$e',
          actionText: 'Retry',
          onAction: () => ref.invalidate(tripDetailProvider(tripId)),
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending': return AppTheme.accentOrange;
      case 'approved': return AppTheme.primaryBlue;
      case 'in_progress': return AppTheme.accentGreen;
      case 'completed': return AppTheme.textSecondary;
      case 'cancelled': return AppTheme.accentRed;
      default: return AppTheme.textMuted;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'pending': return Icons.hourglass_empty_rounded;
      case 'approved': return Icons.check_circle_rounded;
      case 'in_progress': return Icons.play_circle_rounded;
      case 'completed': return Icons.done_all_rounded;
      case 'cancelled': return Icons.cancel_rounded;
      default: return Icons.help_outline_rounded;
    }
  }
}

class _DetailStatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _DetailStatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Column(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: AppTheme.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}
