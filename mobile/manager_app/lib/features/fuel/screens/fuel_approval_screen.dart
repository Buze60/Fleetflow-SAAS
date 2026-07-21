import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme.dart';
import '../../../shared/services/api_service.dart';
import '../../../shared/services/auth_service.dart';
import '../../../shared/widgets/components.dart';

final _fuelRequestsProvider = FutureProvider<List<dynamic>>((ref) async {
  final auth = ref.watch(authServiceProvider);
  if (auth.isDemoMode) return _demoFuelRequests;
  final api = ref.watch(apiServiceProvider);
  return api.getFuelRequests();
});

const _demoFuelRequests = [
  {
    'id': '1',
    'driver_name': 'Abebe Kebede',
    'vehicle_plate': 'AA-1234',
    'requested_liters': 65,
    'fuel_station': 'Total Arat Kilo',
    'odometer_reading': 45230,
    'date': '2026-07-18',
    'estimated_cost': 8450,
    'status': 'pending',
  },
  {
    'id': '2',
    'driver_name': 'Tadesse Mulugeta',
    'vehicle_plate': 'AA-5678',
    'requested_liters': 80,
    'fuel_station': 'Amaro Gas Bole',
    'odometer_reading': 32100,
    'date': '2026-07-18',
    'estimated_cost': 10400,
    'status': 'pending',
  },
  {
    'id': '3',
    'driver_name': 'Fatima Ahmed',
    'vehicle_plate': 'AA-9012',
    'requested_liters': 50,
    'fuel_station': 'NOC Piassa',
    'odometer_reading': 67800,
    'date': '2026-07-17',
    'estimated_cost': 6500,
    'status': 'approved',
  },
  {
    'id': '4',
    'driver_name': 'Dawit Hailu',
    'vehicle_plate': 'AA-3456',
    'requested_liters': 45,
    'fuel_station': 'Total Meskel Square',
    'odometer_reading': 28900,
    'date': '2026-07-17',
    'estimated_cost': 5850,
    'status': 'rejected',
  },
  {
    'id': '5',
    'driver_name': 'Hana Tesfaye',
    'vehicle_plate': 'AA-7890',
    'requested_liters': 70,
    'fuel_station': 'Amaro Gas Mexico',
    'odometer_reading': 51400,
    'date': '2026-07-16',
    'estimated_cost': 9100,
    'status': 'pending',
  },
];

class FuelApprovalScreen extends ConsumerStatefulWidget {
  const FuelApprovalScreen({super.key});

  @override
  ConsumerState<FuelApprovalScreen> createState() => _FuelApprovalScreenState();
}

class _FuelApprovalScreenState extends ConsumerState<FuelApprovalScreen> {
  String _filterStatus = 'all';

  @override
  Widget build(BuildContext context) {
    final requestsAsync = ref.watch(_fuelRequestsProvider);

    return Scaffold(
      backgroundColor: AppTheme.backgroundGrey,
      body: Column(
        children: [
          _buildHeader(),
          _buildFilterBar(),
          const SizedBox(height: 4),
          Expanded(
            child: requestsAsync.when(
              data: (requests) {
                final filtered = _filterStatus == 'all'
                    ? requests
                    : requests.where((r) => r['status'] == _filterStatus).toList();

                if (filtered.isEmpty) {
                  return EmptyState(
                    icon: Icons.local_gas_station_rounded,
                    title: 'No ${_filterStatus == "all" ? "" : _filterStatus} requests',
                    subtitle: 'Fuel requests will appear here when drivers submit them.',
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async => ref.invalidate(_fuelRequestsProvider),
                  color: AppTheme.primaryBlue,
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) => _FuelRequestCard(
                      request: filtered[index],
                      onApprove: filtered[index]['status'] == 'pending'
                          ? () => _handleApprove(filtered[index]['id'].toString())
                          : null,
                      onReject: filtered[index]['status'] == 'pending'
                          ? () => _handleReject(filtered[index]['id'].toString())
                          : null,
                    ),
                  ),
                );
              },
              loading: () => const Center(
                child: CircularProgressIndicator(color: AppTheme.primaryBlue, strokeWidth: 2.5),
              ),
              error: (e, _) => EmptyState(
                icon: Icons.error_outline_rounded,
                title: 'Something went wrong',
                subtitle: '$e',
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
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppTheme.backgroundGrey,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.arrow_back_ios_new_rounded, size: 18, color: AppTheme.textSecondary),
                ),
              ),
              const SizedBox(width: 14),
              const Expanded(
                child: Text(
                  'Fuel Approvals',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textPrimary,
                    letterSpacing: -0.5,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppTheme.accentOrange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: AppTheme.accentOrange,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      'DEMO',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.accentOrange,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterBar() {
    return Container(
      color: Colors.white,
      child: Column(
        children: [
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                _FilterChip(
                  label: 'All',
                  count: _getCount('all'),
                  selected: _filterStatus == 'all',
                  onTap: () => setState(() => _filterStatus = 'all'),
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'Pending',
                  count: _getCount('pending'),
                  selected: _filterStatus == 'pending',
                  onTap: () => setState(() => _filterStatus = 'pending'),
                  color: AppTheme.accentOrange,
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'Approved',
                  count: _getCount('approved'),
                  selected: _filterStatus == 'approved',
                  onTap: () => setState(() => _filterStatus = 'approved'),
                  color: AppTheme.accentGreen,
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'Rejected',
                  count: _getCount('rejected'),
                  selected: _filterStatus == 'rejected',
                  onTap: () => setState(() => _filterStatus = 'rejected'),
                  color: AppTheme.accentRed,
                ),
              ],
            ),
          ),
          Container(height: 1, color: AppTheme.borderLight),
        ],
      ),
    );
  }

  int _getCount(String status) {
    if (status == 'all') return _demoFuelRequests.length;
    return _demoFuelRequests.where((r) => r['status'] == status).length;
  }

  Future<void> _handleApprove(String id) async {
    final auth = ref.read(authServiceProvider);
    if (auth.isDemoMode) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Demo mode — approval simulated'),
          backgroundColor: AppTheme.accentGreen,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.all(16),
        ),
      );
      return;
    }
    final api = ref.read(apiServiceProvider);
    try {
      await api.approveFuelRequest(id, {});
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Fuel request approved'),
          backgroundColor: AppTheme.accentGreen,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.all(16),
        ),
      );
      ref.invalidate(_fuelRequestsProvider);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to approve: $e'),
          backgroundColor: AppTheme.accentRed,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.all(16),
        ),
      );
    }
  }

  Future<void> _handleReject(String id) async {
    final auth = ref.read(authServiceProvider);
    if (auth.isDemoMode) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Demo mode — rejection simulated'),
          backgroundColor: AppTheme.accentRed,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.all(16),
        ),
      );
      return;
    }
    final api = ref.read(apiServiceProvider);
    try {
      await api.rejectFuelRequest(id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Fuel request rejected'),
          backgroundColor: AppTheme.accentRed,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.all(16),
        ),
      );
      ref.invalidate(_fuelRequestsProvider);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to reject: $e'),
          backgroundColor: AppTheme.accentRed,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.all(16),
        ),
      );
    }
  }
}

class _FuelRequestCard extends StatelessWidget {
  final dynamic request;
  final VoidCallback? onApprove;
  final VoidCallback? onReject;

  const _FuelRequestCard({
    required this.request,
    this.onApprove,
    this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    final status = request['status'] ?? 'pending';
    final isPending = status == 'pending';

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: isPending ? AppTheme.primaryBlue.withOpacity(0.15) : AppTheme.borderLight, width: isPending ? 1.2 : 1),
        boxShadow: isPending
            ? [BoxShadow(color: AppTheme.primaryBlue.withOpacity(0.06), blurRadius: 12, offset: const Offset(0, 4))]
            : [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 0),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppTheme.accentOrange.withOpacity(0.15), AppTheme.accentOrange.withOpacity(0.05)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(Icons.local_gas_station_rounded, color: AppTheme.accentOrange, size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${request['driver_name'] ?? 'Driver'}',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.textPrimary, letterSpacing: -0.3),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Icon(Icons.directions_car_rounded, size: 13, color: AppTheme.textMuted),
                          const SizedBox(width: 4),
                          Text(
                            request['vehicle_plate'] ?? 'N/A',
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppTheme.textSecondary),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                StatusBadge(
                  label: status,
                  color: status == 'pending'
                      ? AppTheme.accentOrange
                      : status == 'approved'
                          ? AppTheme.accentGreen
                          : AppTheme.accentRed,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppTheme.backgroundGrey,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  _MetricTile(
                    icon: Icons.water_drop_outlined,
                    label: 'Liters',
                    value: '${request['requested_liters']}L',
                    color: AppTheme.primaryBlue,
                  ),
                  Container(width: 1, height: 36, color: AppTheme.borderLight),
                  _MetricTile(
                    icon: Icons.storefront_outlined,
                    label: 'Station',
                    value: request['fuel_station'] ?? 'N/A',
                    color: AppTheme.accentGreen,
                  ),
                  Container(width: 1, height: 36, color: AppTheme.borderLight),
                  _MetricTile(
                    icon: Icons.payments_outlined,
                    label: 'Est. Cost',
                    value: '${request['estimated_cost']} ETB',
                    color: AppTheme.accentOrange,
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 10, 18, 0),
            child: Row(
              children: [
                Icon(Icons.calendar_today_rounded, size: 13, color: AppTheme.textMuted),
                const SizedBox(width: 6),
                Text(
                  request['date'] ?? '',
                  style: const TextStyle(fontSize: 12, color: AppTheme.textMuted, fontWeight: FontWeight.w500),
                ),
                const Spacer(),
                Icon(Icons.speed_rounded, size: 13, color: AppTheme.textMuted),
                const SizedBox(width: 4),
                Text(
                  '${request['odometer_reading'] ?? 0} km',
                  style: const TextStyle(fontSize: 12, color: AppTheme.textMuted, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
          if (onApprove != null) ...[
            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
              child: Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 46,
                      child: ElevatedButton.icon(
                        onPressed: onApprove,
                        icon: const Icon(Icons.check_rounded, size: 18),
                        label: const Text('Approve'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.accentGreen,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, letterSpacing: -0.2),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: SizedBox(
                      height: 46,
                      child: OutlinedButton.icon(
                        onPressed: onReject,
                        icon: const Icon(Icons.close_rounded, size: 18),
                        label: const Text('Reject'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.accentRed,
                          side: const BorderSide(color: AppTheme.accentRed, width: 1.5),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, letterSpacing: -0.2),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _MetricTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppTheme.textPrimary, letterSpacing: -0.2),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 1),
          Text(
            label,
            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: AppTheme.textMuted, letterSpacing: 0.3),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;
  final Color? color;

  const _FilterChip({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final chipColor = color ?? AppTheme.primaryBlue;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? chipColor : Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: selected ? chipColor : AppTheme.borderLight,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: selected ? Colors.white : AppTheme.textSecondary,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: selected
                    ? Colors.white.withOpacity(0.25)
                    : (color ?? AppTheme.primaryBlue).withOpacity(0.08),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: selected ? Colors.white : chipColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
