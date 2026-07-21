import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme.dart';
import '../../../shared/services/api_service.dart';
import '../../../shared/services/auth_service.dart';
import '../../../shared/models/trip.dart';
import '../../../shared/widgets/components.dart';

final _tripsProvider = FutureProvider<List<Trip>>((ref) async {
  final api = ref.watch(apiServiceProvider);
  final auth = ref.watch(authServiceProvider);
  if (auth.isDemoMode) return _demoTrips;
  return api.getTrips();
});

final List<Trip> _demoTrips = [
  Trip(
    id: '1', tripNumber: 'TRP-2024-001', title: 'Addis to Dire Dawa Express',
    vehicleId: 'v1', vehiclePlate: 'AA-1234', driverId: 'd1', driverName: 'Abebe Kebede',
    origin: 'Addis Ababa', destination: 'Dire Dawa',
    scheduledStart: DateTime.now().add(const Duration(hours: 2)),
    estimatedDistanceKm: 515, status: 'pending', createdAt: DateTime.now(),
  ),
  Trip(
    id: '2', tripNumber: 'TRP-2024-002', title: 'Hawassa Weekly Shipment',
    vehicleId: 'v2', vehiclePlate: 'AA-5678', driverId: 'd2', driverName: 'Fatuma Ahmed',
    origin: 'Addis Ababa', destination: 'Hawassa',
    scheduledStart: DateTime.now().subtract(const Duration(hours: 1)),
    actualStart: DateTime.now().subtract(const Duration(hours: 1)),
    estimatedDistanceKm: 275, status: 'in_progress', createdAt: DateTime.now().subtract(const Duration(days: 1)),
  ),
  Trip(
    id: '3', tripNumber: 'TRP-2024-003', title: 'Bahir Dar Cargo Run',
    vehicleId: 'v3', vehiclePlate: 'AA-9012', driverId: 'd3', driverName: 'Dawit Tadesse',
    origin: 'Addis Ababa', destination: 'Bahir Dar',
    scheduledStart: DateTime.now().add(const Duration(days: 1)),
    estimatedDistanceKm: 565, status: 'approved', createdAt: DateTime.now().subtract(const Duration(days: 2)),
  ),
  Trip(
    id: '4', tripNumber: 'TRP-2024-004', title: 'Jimma Supply Delivery',
    vehicleId: 'v1', vehiclePlate: 'AA-1234', driverId: 'd4', driverName: 'Hana Girma',
    origin: 'Addis Ababa', destination: 'Jimma',
    scheduledStart: DateTime.now().subtract(const Duration(days: 2)),
    actualStart: DateTime.now().subtract(const Duration(days: 2)),
    estimatedDistanceKm: 352, status: 'completed', createdAt: DateTime.now().subtract(const Duration(days: 5)),
  ),
  Trip(
    id: '5', tripNumber: 'TRP-2024-005', title: 'Mekelle Emergency Transport',
    vehicleId: 'v4', vehiclePlate: 'AA-3456', driverId: 'd5', driverName: 'Solomon Bekele',
    origin: 'Addis Ababa', destination: 'Mekelle',
    scheduledStart: DateTime.now().add(const Duration(hours: 6)),
    estimatedDistanceKm: 783, status: 'pending', createdAt: DateTime.now(),
  ),
  Trip(
    id: '6', tripNumber: 'TRP-2024-006', title: 'Adama Quick Haul',
    vehicleId: 'v2', vehiclePlate: 'AA-5678', driverId: 'd2', driverName: 'Fatuma Ahmed',
    origin: 'Addis Ababa', destination: 'Adama',
    scheduledStart: DateTime.now().subtract(const Duration(hours: 3)),
    actualStart: DateTime.now().subtract(const Duration(hours: 3)),
    estimatedDistanceKm: 99, status: 'in_progress', createdAt: DateTime.now().subtract(const Duration(hours: 4)),
  ),
  Trip(
    id: '7', tripNumber: 'TRP-2024-007', title: 'Hawassa to Bahir Dar Route',
    vehicleId: 'v5', vehiclePlate: 'AA-7890', driverId: 'd6', driverName: 'Miriam Tesfaye',
    origin: 'Hawassa', destination: 'Bahir Dar',
    scheduledStart: DateTime.now().subtract(const Duration(days: 3)),
    actualStart: DateTime.now().subtract(const Duration(days: 3)),
    estimatedDistanceKm: 480, status: 'completed', createdAt: DateTime.now().subtract(const Duration(days: 7)),
  ),
  Trip(
    id: '8', tripNumber: 'TRP-2024-008', title: 'Dire Dawa Return Trip',
    vehicleId: 'v3', vehiclePlate: 'AA-9012', driverId: 'd3', driverName: 'Dawit Tadesse',
    origin: 'Dire Dawa', destination: 'Addis Ababa',
    scheduledStart: DateTime.now().subtract(const Duration(days: 1)),
    actualStart: DateTime.now().subtract(const Duration(days: 1)),
    estimatedDistanceKm: 515, status: 'completed', createdAt: DateTime.now().subtract(const Duration(days: 4)),
  ),
];

class TripListScreen extends ConsumerStatefulWidget {
  const TripListScreen({super.key});

  @override
  ConsumerState<TripListScreen> createState() => _TripListScreenState();
}

class _TripListScreenState extends ConsumerState<TripListScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tripsAsync = ref.watch(_tripsProvider);

    return Scaffold(
      backgroundColor: AppTheme.backgroundGrey,
      body: Column(
        children: [
          _buildHeader(),
          _buildTabBar(),
          Expanded(
            child: tripsAsync.when(
              data: (trips) => RefreshIndicator(
                color: AppTheme.primaryBlue,
                onRefresh: () async => ref.invalidate(_tripsProvider),
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _TripList(trips: trips, filter: null),
                    _TripList(trips: trips, filter: 'pending', secondaryFilters: const ['pending', 'approved']),
                    _TripList(trips: trips, filter: 'in_progress'),
                    _TripList(trips: trips, filter: 'completed'),
                  ],
                ),
              ),
              loading: () => const _LoadingSkeleton(),
              error: (e, _) => EmptyState(
                icon: Icons.error_outline_rounded,
                title: 'Something went wrong',
                subtitle: 'Failed to load trips. Pull down to retry.',
                actionText: 'Retry',
                onAction: () => ref.invalidate(_tripsProvider),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      color: Colors.white,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
          child: Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Trips',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.textPrimary,
                        letterSpacing: -0.5,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Manage and track all routes',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppTheme.textMuted,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: AppTheme.primaryBlue,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primaryBlue.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {},
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      child: Row(
                        children: [
                          Icon(Icons.add_rounded, color: Colors.white, size: 18),
                          SizedBox(width: 6),
                          Text(
                            'New Trip',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      color: Colors.white,
      child: Column(
        children: [
          TabBar(
            controller: _tabController,
            labelColor: AppTheme.primaryBlue,
            unselectedLabelColor: AppTheme.textMuted,
            labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
            unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13),
            indicatorColor: AppTheme.primaryBlue,
            indicatorWeight: 3,
            indicatorSize: TabBarIndicatorSize.label,
            dividerColor: AppTheme.borderLight,
            dividerHeight: 1,
            tabs: const [
              Tab(text: 'All'),
              Tab(text: 'Pending'),
              Tab(text: 'Active'),
              Tab(text: 'Completed'),
            ],
          ),
        ],
      ),
    );
  }
}

class _TripList extends StatefulWidget {
  final List<Trip> trips;
  final String? filter;
  final List<String>? secondaryFilters;

  const _TripList({required this.trips, this.filter, this.secondaryFilters});

  @override
  State<_TripList> createState() => _TripListState();
}

class _TripListState extends State<_TripList> {
  @override
  Widget build(BuildContext context) {
    final filtered = widget.filter == null
        ? widget.trips
        : widget.trips.where((t) {
            if (widget.secondaryFilters != null) {
              return widget.secondaryFilters!.contains(t.status);
            }
            return t.status == widget.filter;
          }).toList();

    if (filtered.isEmpty) {
      return _EmptyFilterState(filter: widget.filter);
    }

    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      itemCount: filtered.length,
      itemBuilder: (context, index) {
        return _FadeInItem(
          index: index,
          child: TripCard(trip: filtered[index]),
        );
      },
    );
  }
}

class TripCard extends StatelessWidget {
  final Trip trip;
  const TripCard({super.key, required this.trip});

  @override
  Widget build(BuildContext context) {
    final (statusColor, statusIcon, statusLabel) = _statusInfo(trip.status);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderLight),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {},
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTopRow(statusColor, statusIcon, statusLabel),
                const SizedBox(height: 14),
                _buildRoute(),
                const SizedBox(height: 14),
                _buildInfoBar(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopRow(Color statusColor, IconData statusIcon, String statusLabel) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: statusColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(statusIcon, size: 14, color: statusColor),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: statusColor.withOpacity(0.08),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            statusLabel,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: statusColor,
              letterSpacing: 0.3,
            ),
          ),
        ),
        const Spacer(),
        Text(
          trip.tripNumber,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: AppTheme.textMuted,
            fontFamily: 'monospace',
          ),
        ),
      ],
    );
  }

  Widget _buildRoute() {
    return Row(
      children: [
        Column(
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: AppTheme.accentGreen,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.accentGreen.withOpacity(0.3),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
            ),
            _DashedLine(height: 28),
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: AppTheme.accentRed,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.accentRed.withOpacity(0.3),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                trip.origin,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
              SizedBox(height: 28 - 14),
              Text(
                trip.destination,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInfoBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.backgroundGrey,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          _InfoChip(
            icon: Icons.person_outline_rounded,
            label: trip.driverName ?? 'N/A',
          ),
          const SizedBox(width: 8),
          Container(width: 1, height: 16, color: AppTheme.borderLight),
          const SizedBox(width: 8),
          _InfoChip(
            icon: Icons.directions_car_outlined,
            label: trip.vehiclePlate ?? 'N/A',
          ),
          const SizedBox(width: 8),
          Container(width: 1, height: 16, color: AppTheme.borderLight),
          const SizedBox(width: 8),
          _InfoChip(
            icon: Icons.straighten_rounded,
            label: '${trip.estimatedDistanceKm.toInt()} km',
          ),
          const Spacer(),
          _TimeChip(date: trip.scheduledStart),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: AppTheme.textMuted),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppTheme.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _TimeChip extends StatelessWidget {
  final DateTime date;
  const _TimeChip({required this.date});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final diff = date.difference(now);
    String label;
    if (diff.isNegative) {
      final abs = diff.abs();
      if (abs.inMinutes < 60) label = '${abs.inMinutes}m ago';
      else if (abs.inHours < 24) label = '${abs.inHours}h ago';
      else label = '${abs.inDays}d ago';
    } else {
      if (diff.inMinutes < 60) label = 'in ${diff.inMinutes}m';
      else if (diff.inHours < 24) label = 'in ${diff.inHours}h';
      else label = 'in ${diff.inDays}d';
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: AppTheme.textSecondary,
        ),
      ),
    );
  }
}

class _DashedLine extends StatelessWidget {
  final double height;
  const _DashedLine({this.height = 24});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 2,
      height: height,
      child: CustomPaint(painter: _DashedLinePainter()),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppTheme.borderLight
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    const dashHeight = 4.0;
    const gapHeight = 3.0;
    double y = 0;
    while (y < size.height) {
      canvas.drawLine(
        Offset(size.width / 2, y),
        Offset(size.width / 2, math.min(y + dashHeight, size.height)),
        paint,
      );
      y += dashHeight + gapHeight;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _FadeInItem extends StatefulWidget {
  final int index;
  final Widget child;
  const _FadeInItem({required this.index, required this.child});

  @override
  State<_FadeInItem> createState() => _FadeInItemState();
}

class _FadeInItemState extends State<_FadeInItem>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    Future.delayed(Duration(milliseconds: 60 * widget.index), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(position: _slideAnimation, child: widget.child),
    );
  }
}

class _LoadingSkeleton extends StatelessWidget {
  const _LoadingSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      itemCount: 4,
      itemBuilder: (_, __) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.borderLight),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _shimmerBox(28, 28, 8),
                const SizedBox(width: 8),
                _shimmerBox(64, 20, 6),
                const Spacer(),
                _shimmerBox(80, 14, 4),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  children: [
                    _shimmerBox(12, 12, 6),
                    _shimmerBox(2, 28, 1),
                    _shimmerBox(12, 12, 6),
                  ],
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _shimmerBox(120, 14, 4),
                      const SizedBox(height: 28 - 14),
                      _shimmerBox(100, 14, 4),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            _shimmerBox(double.infinity, 36, 10),
          ],
        ),
      ),
    );
  }

  Widget _shimmerBox(double w, double h, double r) {
    return Container(
      width: w,
      height: h,
      decoration: BoxDecoration(
        color: AppTheme.backgroundGrey,
        borderRadius: BorderRadius.circular(r),
      ),
    );
  }
}

class _EmptyFilterState extends StatelessWidget {
  final String? filter;
  const _EmptyFilterState({this.filter});

  @override
  Widget build(BuildContext context) {
    final label = switch (filter) {
      'pending' => 'pending or approved',
      'in_progress' => 'active',
      'completed' => 'completed',
      _ => '',
    };
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: AppTheme.primaryBlue.withOpacity(0.06),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(
                Icons.route_rounded,
                size: 36,
                color: AppTheme.primaryBlue.withOpacity(0.35),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'No $label trips',
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              filter == null
                  ? 'Trips will appear here once they are created.'
                  : 'No trips match this filter right now.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                color: AppTheme.textSecondary,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

(Color, IconData, String) _statusInfo(String status) {
  return switch (status) {
    'pending' => (AppTheme.accentOrange, Icons.schedule_rounded, 'Pending'),
    'approved' => (AppTheme.primaryBlue, Icons.check_circle_outline_rounded, 'Approved'),
    'in_progress' => (AppTheme.accentGreen, Icons.play_circle_filled_rounded, 'In Progress'),
    'completed' => (AppTheme.textSecondary, Icons.done_all_rounded, 'Completed'),
    'cancelled' => (AppTheme.accentRed, Icons.cancel_rounded, 'Cancelled'),
    _ => (AppTheme.textMuted, Icons.help_outline_rounded, status),
  };
}
