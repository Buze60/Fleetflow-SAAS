import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme.dart';
import '../../../shared/services/api_service.dart';
import '../../../shared/services/auth_service.dart';
import '../../../shared/models/vehicle.dart';
import '../../../shared/widgets/components.dart';

final _demoVehicles = [
  Vehicle(id: 'd1', plateNumber: 'ABC-1234', make: 'Toyota', model: 'Hilux', year: 2024, color: 'White', category: 'pickup', fuelType: 'diesel', status: 'active', capacity: 5, odometer: 12450, assignedDriverId: 'driver_1', lastUpdated: DateTime.now()),
  Vehicle(id: 'd2', plateNumber: 'DEF-5678', make: 'Nissan', model: 'Patrol', year: 2023, color: 'Black', category: 'suv', fuelType: 'petrol', status: 'active', capacity: 7, odometer: 34200, assignedDriverId: 'driver_2', lastUpdated: DateTime.now()),
  Vehicle(id: 'd3', plateNumber: 'GHI-9012', make: 'Toyota', model: 'Land Cruiser', year: 2024, color: 'Silver', category: 'suv', fuelType: 'diesel', status: 'active', capacity: 7, odometer: 8900, assignedDriverId: 'driver_3', lastUpdated: DateTime.now()),
  Vehicle(id: 'd4', plateNumber: 'JKL-3456', make: 'Ford', model: 'Ranger', year: 2022, color: 'Blue', category: 'pickup', fuelType: 'diesel', status: 'maintenance', capacity: 5, odometer: 67800, lastUpdated: DateTime.now().subtract(const Duration(days: 2))),
  Vehicle(id: 'd5', plateNumber: 'MNO-7890', make: 'Hyundai', model: 'Tucson', year: 2023, color: 'Gray', category: 'suv', fuelType: 'petrol', status: 'maintenance', capacity: 5, odometer: 45300, lastUpdated: DateTime.now().subtract(const Duration(days: 5))),
  Vehicle(id: 'd6', plateNumber: 'PQR-2345', make: 'Mitsubishi', model: 'L200', year: 2021, color: 'Red', category: 'pickup', fuelType: 'diesel', status: 'inactive', capacity: 5, odometer: 89400, lastUpdated: DateTime.now().subtract(const Duration(days: 14))),
  Vehicle(id: 'd7', plateNumber: 'STU-6789', make: 'Nissan', model: 'X-Trail', year: 2024, color: 'White', category: 'suv', fuelType: 'petrol', status: 'active', capacity: 7, odometer: 5600, assignedDriverId: 'driver_4', lastUpdated: DateTime.now()),
  Vehicle(id: 'd8', plateNumber: 'VWX-0123', make: 'Chevrolet', model: 'Colorado', year: 2022, color: 'Green', category: 'pickup', fuelType: 'diesel', status: 'inactive', capacity: 5, odometer: 72100, lastUpdated: DateTime.now().subtract(const Duration(days: 30))),
];

final vehiclesProvider = FutureProvider<List<Vehicle>>((ref) async {
  final api = ref.watch(apiServiceProvider);
  final auth = ref.watch(authServiceProvider);
  try {
    return await api.getVehicles();
  } catch (e) {
    if (auth.isDemoMode) return _demoVehicles;
    rethrow;
  }
});

class VehicleListScreen extends ConsumerStatefulWidget {
  const VehicleListScreen({super.key});

  @override
  ConsumerState<VehicleListScreen> createState() => _VehicleListScreenState();
}

class _VehicleListScreenState extends ConsumerState<VehicleListScreen> {
  String _filterStatus = 'all';
  String _searchQuery = '';
  final _searchController = TextEditingController();
  final _searchFocus = FocusNode();

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vehiclesAsync = ref.watch(vehiclesProvider);

    return Scaffold(
      backgroundColor: AppTheme.backgroundGrey,
      body: Column(
        children: [
          _buildHeader(vehiclesAsync),
          _buildSearchBar(),
          const SizedBox(height: 4),
          _buildFilterChips(),
          const SizedBox(height: 12),
          Expanded(
            child: vehiclesAsync.when(
              data: (vehicles) => _buildVehicleList(vehicles),
              loading: () => _buildLoadingSkeleton(),
              error: (e, _) => _buildErrorState(e),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(AsyncValue<List<Vehicle>> vehiclesAsync) {
    final count = vehiclesAsync.valueOrNull?.length;
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: AppTheme.borderLight, width: 1)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppTheme.primaryBlue, AppTheme.primaryBlueLight],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.directions_car_rounded, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Vehicles',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.textPrimary,
                        letterSpacing: -0.7,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Manage your fleet',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (count != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryBlue.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '$count',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primaryBlue,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: TextField(
        controller: _searchController,
        focusNode: _searchFocus,
        style: const TextStyle(color: AppTheme.textPrimary, fontSize: 15),
        decoration: InputDecoration(
          hintText: 'Search by plate, make or model...',
          hintStyle: const TextStyle(color: AppTheme.textMuted, fontSize: 15),
          prefixIcon: const Icon(Icons.search_rounded, color: AppTheme.textMuted, size: 22),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.close_rounded, color: AppTheme.textMuted, size: 20),
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _searchQuery = '');
                  },
                )
              : null,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppTheme.borderLight),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppTheme.borderLight),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppTheme.primaryBlueLight, width: 2),
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
        ),
        onChanged: (v) => setState(() => _searchQuery = v),
      ),
    );
  }

  Widget _buildFilterChips() {
    final filters = [
      ('All', 'all', null),
      ('Active', 'active', AppTheme.accentGreen),
      ('Maintenance', 'maintenance', AppTheme.accentOrange),
      ('Inactive', 'inactive', AppTheme.textMuted),
    ];

    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: filters.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final (label, value, dotColor) = filters[index];
          final selected = _filterStatus == value;
          return GestureDetector(
            onTap: () {
              setState(() => _filterStatus = value);
              _searchFocus.unfocus();
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              padding: const EdgeInsets.symmetric(horizontal: 18),
              decoration: BoxDecoration(
                color: selected ? AppTheme.primaryBlue : Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: selected ? AppTheme.primaryBlue : AppTheme.borderLight,
                  width: selected ? 1.5 : 1,
                ),
                boxShadow: selected
                    ? [
                        BoxShadow(
                          color: AppTheme.primaryBlue.withOpacity(0.25),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : [],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (dotColor != null) ...[
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: selected ? Colors.white : dotColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: selected ? Colors.white : AppTheme.textSecondary,
                      letterSpacing: 0.2,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildVehicleList(List<Vehicle> vehicles) {
    var filtered = vehicles;
    if (_filterStatus != 'all') {
      filtered = vehicles.where((v) => v.status == _filterStatus).toList();
    }
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      filtered = filtered.where((v) =>
        v.plateNumber.toLowerCase().contains(q) ||
        v.make.toLowerCase().contains(q) ||
        v.model.toLowerCase().contains(q)
      ).toList();
    }

    if (filtered.isEmpty) {
      return _buildEmptyState();
    }

    return RefreshIndicator(
      onRefresh: () async => ref.invalidate(vehiclesProvider),
      color: AppTheme.primaryBlue,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        itemCount: filtered.length,
        itemBuilder: (context, index) => _FadeInVehicleCard(
          vehicle: filtered[index],
          index: index,
        ),
      ),
    );
  }

  Widget _buildLoadingSkeleton() {
    return ListView.builder(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      itemCount: 5,
      itemBuilder: (context, index) => _SkeletonCard(index: index),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppTheme.primaryBlue.withOpacity(0.06),
                    AppTheme.primaryBlueLight.withOpacity(0.06),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.directions_car_rounded,
                size: 48,
                color: AppTheme.primaryBlue.withOpacity(0.3),
              ),
            ),
            const SizedBox(height: 28),
            const Text(
              'No vehicles found',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Try adjusting your search or filters\nto find what you\'re looking for',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                color: AppTheme.textSecondary,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(Object e) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: AppTheme.accentRed.withOpacity(0.06),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.error_outline_rounded,
                size: 48,
                color: AppTheme.accentRed,
              ),
            ),
            const SizedBox(height: 28),
            const Text(
              'Something went wrong',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              '$e',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                color: AppTheme.textSecondary,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 28),
            ElevatedButton.icon(
              onPressed: () => ref.invalidate(vehiclesProvider),
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }
}

class _FadeInVehicleCard extends StatefulWidget {
  final Vehicle vehicle;
  final int index;

  const _FadeInVehicleCard({required this.vehicle, required this.index});

  @override
  State<_FadeInVehicleCard> createState() => _FadeInVehicleCardState();
}

class _FadeInVehicleCardState extends State<_FadeInVehicleCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
    _opacity = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.15),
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
    final v = widget.vehicle;
    final (statusColor, statusLabel, borderColor) = switch (v.status) {
      'active'       => (AppTheme.accentGreen, 'Active',   AppTheme.accentGreen),
      'maintenance'  => (AppTheme.accentOrange, 'Maintenance', AppTheme.accentOrange),
      _              => (AppTheme.textMuted,    'Inactive',    AppTheme.textMuted),
    };

    final driverDisplay = v.assignedDriverId != null
        ? v.assignedDriverId!.replaceAll('_', ' ').replaceAll(RegExp(r'(?<!\w)\d+$'), '').trim()
        : null;

    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(
        position: _slide,
        child: Container(
          margin: const EdgeInsets.only(bottom: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.borderLight),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: IntrinsicHeight(
            child: Row(
              children: [
                Container(
                  width: 5,
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(16),
                      bottomLeft: Radius.circular(16),
                    ),
                    gradient: LinearGradient(
                      colors: [statusColor, statusColor.withOpacity(0.5)],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 18, 16),
                    child: Row(
                      children: [
                        Container(
                          width: 54,
                          height: 54,
                          decoration: BoxDecoration(
                            color: statusColor.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            _vehicleIcon(v.category),
                            color: statusColor,
                            size: 26,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      '${v.make} ${v.model}',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                        color: AppTheme.textPrimary,
                                        letterSpacing: -0.3,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: statusColor.withOpacity(0.08),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      statusLabel.toUpperCase(),
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                        color: statusColor,
                                        letterSpacing: 0.8,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                v.plateNumber,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.primaryBlueLight,
                                  fontFamily: 'monospace',
                                  letterSpacing: 1.2,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  _InfoChip(icon: Icons.calendar_today_rounded, label: '${v.year}'),
                                  const SizedBox(width: 8),
                                  _InfoChip(icon: Icons.local_gas_station_rounded, label: v.fuelType[0].toUpperCase() + v.fuelType.substring(1)),
                                  if (v.color != null) ...[
                                    const SizedBox(width: 8),
                                    _InfoChip(icon: Icons.palette_rounded, label: v.color!),
                                  ],
                                ],
                              ),
                              if (driverDisplay != null) ...[
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Icon(Icons.person_outline_rounded, size: 14, color: AppTheme.textMuted),
                                    const SizedBox(width: 6),
                                    Text(
                                      driverDisplay,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: AppTheme.textSecondary,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  IconData _vehicleIcon(String? category) {
    switch (category) {
      case 'suv':
        return Icons.directions_car_rounded;
      case 'pickup':
        return Icons.local_shipping_rounded;
      default:
        return Icons.directions_car_rounded;
    }
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.backgroundGrey,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: AppTheme.textMuted),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _SkeletonCard extends StatefulWidget {
  final int index;
  const _SkeletonCard({required this.index});

  @override
  State<_SkeletonCard> createState() => _SkeletonCardState();
}

class _SkeletonCardState extends State<_SkeletonCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shimmerController;

  @override
  void initState() {
    super.initState();
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      height: 110,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: AnimatedBuilder(
        animation: _shimmerController,
        builder: (context, child) {
          return CustomPaint(
            painter: _ShimmerPainter(progress: _shimmerController.value),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  _skeletonBox(54, 54, 14),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _skeletonBox(160, 16, 8),
                        const SizedBox(height: 10),
                        _skeletonBox(90, 14, 6),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            _skeletonBox(50, 12, 4),
                            const SizedBox(width: 8),
                            _skeletonBox(60, 12, 4),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _skeletonBox(double width, double height, double radius) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppTheme.backgroundGrey,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

class _ShimmerPainter extends CustomPainter {
  final double progress;
  _ShimmerPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          AppTheme.backgroundGrey,
          Colors.white.withOpacity(0.6),
          AppTheme.backgroundGrey,
        ],
        stops: [progress - 0.3, progress, progress + 0.3].map((s) => s.clamp(0.0, 1.0)).toList(),
      ).createShader(Rect.fromLTWH(-size.width, 0, size.width * 3, size.height));

    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);
  }

  @override
  bool shouldRepaint(_ShimmerPainter old) => old.progress != progress;
}
