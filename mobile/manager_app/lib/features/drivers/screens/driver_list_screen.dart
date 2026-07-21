import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme.dart';
import '../../../shared/services/api_service.dart';
import '../../../shared/services/auth_service.dart';

final _demoDrivers = [
  {
    'first_name': 'Abebe',
    'last_name': 'Kebede',
    'phone_number': '+251911234567',
    'license_number': 'ET-LIC-001',
    'status': 'active',
    'rating': 4.8,
    'total_trips': 234,
    'assigned_vehicle': 'AA-1234',
  },
  {
    'first_name': 'Dawit',
    'last_name': 'Tesfaye',
    'phone_number': '+251922345678',
    'license_number': 'ET-LIC-002',
    'status': 'on_trip',
    'rating': 4.6,
    'total_trips': 187,
    'assigned_vehicle': 'AA-5678',
  },
  {
    'first_name': 'Fatima',
    'last_name': 'Hassan',
    'phone_number': '+251933456789',
    'license_number': 'ET-LIC-003',
    'status': 'active',
    'rating': 4.9,
    'total_trips': 312,
    'assigned_vehicle': 'AA-9012',
  },
  {
    'first_name': 'Getachew',
    'last_name': 'Mulugeta',
    'phone_number': '+251944567890',
    'license_number': 'ET-LIC-004',
    'status': 'on_leave',
    'rating': 4.3,
    'total_trips': 98,
    'assigned_vehicle': 'AA-3456',
  },
  {
    'first_name': 'Hana',
    'last_name': 'Beyene',
    'phone_number': '+251955678901',
    'license_number': 'ET-LIC-005',
    'status': 'on_trip',
    'rating': 4.7,
    'total_trips': 156,
    'assigned_vehicle': 'AA-7890',
  },
  {
    'first_name': 'Jemal',
    'last_name': 'Abdullahi',
    'phone_number': '+251966789012',
    'license_number': 'ET-LIC-006',
    'status': 'active',
    'rating': 4.5,
    'total_trips': 203,
    'assigned_vehicle': 'AA-2345',
  },
];

final driversProvider = FutureProvider<List<dynamic>>((ref) async {
  final api = ref.watch(apiServiceProvider);
  try {
    return await api.getDrivers();
  } catch (_) {
    final auth = ref.watch(authServiceProvider);
    if (auth.isDemoMode) return _demoDrivers;
    rethrow;
  }
});

class DriverListScreen extends ConsumerStatefulWidget {
  const DriverListScreen({super.key});

  @override
  ConsumerState<DriverListScreen> createState() => _DriverListScreenState();
}

class _DriverListScreenState extends ConsumerState<DriverListScreen>
    with SingleTickerProviderStateMixin {
  String _filterStatus = 'all';
  String _searchQuery = '';
  late final AnimationController _fadeController;
  late final Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    );
    _fadeController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final driversAsync = ref.watch(driversProvider);

    return Scaffold(
      backgroundColor: AppTheme.backgroundGrey,
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: Column(
          children: [
            _buildHeader(driversAsync),
            _buildSearchBar(),
            const SizedBox(height: 4),
            _buildFilterChips(),
            const SizedBox(height: 8),
            Expanded(
              child: driversAsync.when(
                data: (drivers) => _buildDriverList(drivers),
                loading: () => _buildLoadingState(),
                error: (e, _) => _buildErrorState(e),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(AsyncValue<List<dynamic>> driversAsync) {
    final count = driversAsync.maybeWhen(
      data: (d) => d.length,
      orElse: () => 0,
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 52, 24, 20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppTheme.primaryBlue, AppTheme.primaryBlueDark],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.people_alt_rounded,
                  color: Colors.white,
                  size: 22,
                ),
              ),
              const SizedBox(width: 14),
              const Expanded(
                child: Text(
                  'Drivers',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: -0.5,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '$count total',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Manage your fleet drivers',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: TextField(
          onChanged: (v) => setState(() => _searchQuery = v),
          decoration: InputDecoration(
            hintText: 'Search by name...',
            hintStyle: TextStyle(
              color: AppTheme.textMuted.withOpacity(0.7),
              fontSize: 14,
            ),
            prefixIcon: const Icon(
              Icons.search_rounded,
              color: AppTheme.textMuted,
              size: 22,
            ),
            suffixIcon: _searchQuery.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.close_rounded, size: 20),
                    color: AppTheme.textMuted,
                    onPressed: () {
                      setState(() => _searchQuery = '');
                    },
                  )
                : null,
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChips() {
    const filters = [
      ('all', 'All'),
      ('active', 'Active'),
      ('on_trip', 'On Trip'),
      ('on_leave', 'On Leave'),
    ];

    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
        itemCount: filters.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final (value, label) = filters[index];
          final selected = _filterStatus == value;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            child: Material(
              color: selected ? AppTheme.primaryBlue : Colors.white,
              borderRadius: BorderRadius.circular(22),
              elevation: selected ? 2 : 0,
              shadowColor: AppTheme.primaryBlue.withOpacity(0.3),
              child: InkWell(
                borderRadius: BorderRadius.circular(22),
                onTap: () => setState(() => _filterStatus = value),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: Center(
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: selected ? Colors.white : AppTheme.textSecondary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDriverList(List<dynamic> drivers) {
    var filtered = drivers;
    if (_filterStatus != 'all') {
      filtered = drivers.where((d) => d['status'] == _filterStatus).toList();
    }
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      filtered = filtered.where((d) {
        final name =
            '${d['first_name'] ?? ''} ${d['last_name'] ?? ''}'.toLowerCase();
        return name.contains(q);
      }).toList();
    }

    if (filtered.isEmpty) return _buildEmptyState();

    return RefreshIndicator(
      onRefresh: () async => ref.invalidate(driversProvider),
      color: AppTheme.primaryBlue,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        itemCount: filtered.length,
        itemBuilder: (context, index) {
          return TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: 1.0),
            duration: Duration(milliseconds: 400 + index * 80),
            curve: Curves.easeOut,
            builder: (_, value, child) {
              return Opacity(
                opacity: value,
                child: Transform.translate(
                  offset: Offset(0, 20 * (1 - value)),
                  child: child,
                ),
              );
            },
            child: _DriverCard(driver: filtered[index]),
          );
        },
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 40,
            height: 40,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              color: AppTheme.primaryBlue,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Loading drivers...',
            style: TextStyle(
              fontSize: 14,
              color: AppTheme.textMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppTheme.primaryBlue.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.person_search_rounded,
                size: 36,
                color: AppTheme.primaryBlue,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'No drivers found',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Try adjusting your search or filters',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: AppTheme.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(Object error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppTheme.accentRed.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.wifi_off_rounded,
                size: 36,
                color: AppTheme.accentRed,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Something went wrong',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              error.toString(),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                color: AppTheme.textMuted,
              ),
            ),
            const SizedBox(height: 20),
            Material(
              color: AppTheme.primaryBlue,
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => ref.invalidate(driversProvider),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  child: Text(
                    'Try Again',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DriverCard extends StatelessWidget {
  final dynamic driver;
  const _DriverCard({required this.driver});

  static const _avatarGradients = [
    [Color(0xFF1E40AF), Color(0xFF3B82F6)],
    [Color(0xFF059669), Color(0xFF34D399)],
    [Color(0xFFF59E0B), Color(0xFFFBBF24)],
    [Color(0xFF7C3AED), Color(0xFFA78BFA)],
    [Color(0xFFDC2626), Color(0xFFF87171)],
    [Color(0xFF0891B2), Color(0xFF22D3EE)],
  ];

  Color _statusColor(String status) {
    switch (status) {
      case 'active':
        return AppTheme.accentGreen;
      case 'on_trip':
        return AppTheme.accentOrange;
      case 'on_leave':
        return AppTheme.textMuted;
      default:
        return AppTheme.textMuted;
    }
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'active':
        return 'Active';
      case 'on_trip':
        return 'On Trip';
      case 'on_leave':
        return 'On Leave';
      default:
        return status;
    }
  }

  @override
  Widget build(BuildContext context) {
    final firstName = driver['first_name'] ?? '';
    final lastName = driver['last_name'] ?? '';
    final fullName = '$firstName $lastName'.trim();
    final status = (driver['status'] ?? 'active') as String;
    final rating = (driver['rating'] ?? 0).toDouble();
    final totalTrips = driver['total_trips'] ?? 0;
    final phone = driver['phone_number'] ?? 'N/A';
    final license = driver['license_number'] ?? 'N/A';
    final vehicle = driver['assigned_vehicle'] ?? 'Unassigned';

    final initials = fullName.isNotEmpty
        ? fullName.split(' ').map((w) => w[0]).take(2).join().toUpperCase()
        : 'D';

    final gradientIndex = fullName.hashCode.abs() % _avatarGradients.length;
    final statusColor = _statusColor(status);
    final fullStars = rating.floor();
    final hasHalf = (rating - fullStars) >= 0.5;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: _avatarGradients[gradientIndex],
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Center(
                    child: Text(
                      initials,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              fullName.isNotEmpty ? fullName : 'Unknown',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.textPrimary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: statusColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    color: statusColor,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  _statusLabel(status),
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: statusColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.phone_rounded,
                            size: 13,
                            color: AppTheme.textMuted,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            phone,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Container(height: 1, color: AppTheme.borderLight.withOpacity(0.6)),
            const SizedBox(height: 12),
            Row(
              children: [
                _infoChip(
                  icon: Icons.badge_rounded,
                  label: license,
                  isMonospace: true,
                ),
                const SizedBox(width: 8),
                _ratingStars(fullStars, hasHalf, rating),
                const Spacer(),
                _infoChip(
                  icon: Icons.route_rounded,
                  label: '$totalTrips trips',
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(
                  Icons.directions_car_rounded,
                  size: 16,
                  color: AppTheme.primaryBlueLight,
                ),
                const SizedBox(width: 6),
                Text(
                  vehicle,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primaryBlue,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoChip({
    required IconData icon,
    required String label,
    bool isMonospace = false,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: AppTheme.textMuted),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: AppTheme.textSecondary,
            fontFamily: isMonospace ? 'monospace' : null,
          ),
        ),
      ],
    );
  }

  Widget _ratingStars(int full, bool hasHalf, double rating) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < full; i++)
          const Icon(Icons.star_rounded, size: 16, color: AppTheme.accentOrange),
        if (hasHalf)
          const Icon(Icons.star_half_rounded, size: 16, color: AppTheme.accentOrange),
        const SizedBox(width: 4),
        Text(
          rating.toStringAsFixed(1),
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppTheme.accentOrange,
          ),
        ),
      ],
    );
  }
}
