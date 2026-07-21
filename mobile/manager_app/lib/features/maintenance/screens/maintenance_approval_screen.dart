import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme.dart';
import '../../../shared/services/api_service.dart';
import '../../../shared/services/auth_service.dart';
import '../../../shared/widgets/components.dart';

final _maintenanceRequestsProvider = FutureProvider<List<dynamic>>((ref) async {
  final auth = ref.watch(authServiceProvider);
  if (auth.isDemoMode) return _demoMaintenanceRequests;
  final api = ref.watch(apiServiceProvider);
  return api.getMaintenanceRequests();
});

const _demoMaintenanceRequests = [
  {
    'id': '1',
    'title': 'Brake Pad Replacement',
    'vehicle_plate': 'AA-1234',
    'maintenance_type': 'preventive',
    'priority': 'high',
    'description': 'Front brake pads worn below minimum threshold. Immediate replacement needed.',
    'estimated_cost': 12500,
    'odometer_reading': 45230,
    'date': '2026-07-18',
    'status': 'pending',
  },
  {
    'id': '2',
    'title': 'Engine Oil Change',
    'vehicle_plate': 'AA-5678',
    'maintenance_type': 'preventive',
    'priority': 'medium',
    'description': 'Scheduled 10,000 km oil change. Castrol 15W-40 recommended.',
    'estimated_cost': 4500,
    'odometer_reading': 32100,
    'date': '2026-07-18',
    'status': 'pending',
  },
  {
    'id': '3',
    'title': 'Transmission Overhaul',
    'vehicle_plate': 'AA-9012',
    'maintenance_type': 'corrective',
    'priority': 'critical',
    'description': 'Transmission slipping in 3rd and 4th gear. Full rebuild required.',
    'estimated_cost': 85000,
    'odometer_reading': 67800,
    'date': '2026-07-17',
    'status': 'in_progress',
  },
  {
    'id': '4',
    'title': 'Tire Rotation & Balance',
    'vehicle_plate': 'AA-3456',
    'maintenance_type': 'preventive',
    'priority': 'low',
    'description': 'Routine tire rotation every 15,000 km. Check alignment.',
    'estimated_cost': 2000,
    'odometer_reading': 28900,
    'date': '2026-07-17',
    'status': 'completed',
  },
  {
    'id': '5',
    'title': 'AC Compressor Repair',
    'vehicle_plate': 'AA-7890',
    'maintenance_type': 'corrective',
    'priority': 'medium',
    'description': 'AC blowing warm air. Compressor clutch not engaging. Refrigerant check needed.',
    'estimated_cost': 18000,
    'odometer_reading': 51400,
    'date': '2026-07-16',
    'status': 'pending',
  },
];

class MaintenanceApprovalScreen extends ConsumerStatefulWidget {
  const MaintenanceApprovalScreen({super.key});

  @override
  ConsumerState<MaintenanceApprovalScreen> createState() => _MaintenanceApprovalScreenState();
}

class _MaintenanceApprovalScreenState extends ConsumerState<MaintenanceApprovalScreen> {
  String _filterStatus = 'all';

  @override
  Widget build(BuildContext context) {
    final requestsAsync = ref.watch(_maintenanceRequestsProvider);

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
                    icon: Icons.build_rounded,
                    title: 'No ${_filterStatus == "all" ? "" : _filterStatus.replaceAll("_", " ")} requests',
                    subtitle: 'Maintenance requests will appear here when drivers submit them.',
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async => ref.invalidate(_maintenanceRequestsProvider),
                  color: AppTheme.primaryBlue,
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) => _MaintenanceCard(
                      request: filtered[index],
                      onApprove: filtered[index]['status'] == 'pending'
                          ? () => _handleApprove(filtered[index]['id'].toString())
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
                  'Maintenance',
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
                  label: 'In Progress',
                  count: _getCount('in_progress'),
                  selected: _filterStatus == 'in_progress',
                  onTap: () => setState(() => _filterStatus = 'in_progress'),
                  color: AppTheme.primaryBlue,
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'Completed',
                  count: _getCount('completed'),
                  selected: _filterStatus == 'completed',
                  onTap: () => setState(() => _filterStatus = 'completed'),
                  color: AppTheme.accentGreen,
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
    if (status == 'all') return _demoMaintenanceRequests.length;
    return _demoMaintenanceRequests.where((r) => r['status'] == status).length;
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
      await api.approveMaintenance(id, {});
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Maintenance approved'),
          backgroundColor: AppTheme.accentGreen,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.all(16),
        ),
      );
      ref.invalidate(_maintenanceRequestsProvider);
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
}

class _MaintenanceCard extends StatelessWidget {
  final dynamic request;
  final VoidCallback? onApprove;

  const _MaintenanceCard({
    required this.request,
    this.onApprove,
  });

  Color _priorityColor(String priority) {
    switch (priority) {
      case 'critical':
      case 'high':
        return AppTheme.accentRed;
      case 'medium':
        return AppTheme.accentOrange;
      case 'low':
        return AppTheme.primaryBlueLight;
      default:
        return AppTheme.textMuted;
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'pending':
        return AppTheme.accentOrange;
      case 'in_progress':
        return AppTheme.primaryBlue;
      case 'completed':
        return AppTheme.accentGreen;
      default:
        return AppTheme.textMuted;
    }
  }

  IconData _typeIcon(String type) {
    switch (type) {
      case 'preventive':
        return Icons.shield_rounded;
      case 'corrective':
        return Icons.build_circle_rounded;
      default:
        return Icons.settings_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final priority = request['priority'] ?? 'medium';
    final status = request['status'] ?? 'pending';
    final isPending = status == 'pending';
    final pColor = _priorityColor(priority);
    final sColor = _statusColor(status);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isPending
              ? AppTheme.primaryBlue.withOpacity(0.15)
              : priority == 'critical' || priority == 'high'
                  ? pColor.withOpacity(0.15)
                  : AppTheme.borderLight,
          width: isPending || priority == 'critical' ? 1.2 : 1,
        ),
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
                      colors: [AppTheme.primaryBlue.withOpacity(0.15), AppTheme.primaryBlue.withOpacity(0.05)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(_typeIcon(request['maintenance_type'] ?? ''), color: AppTheme.primaryBlue, size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        request['title'] ?? 'Maintenance',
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
                  label: priority,
                  color: pColor,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Text(
              request['description'] ?? '',
              style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary, height: 1.5),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(height: 14),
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
                    icon: _typeIcon(request['maintenance_type'] ?? ''),
                    label: 'Type',
                    value: (request['maintenance_type'] ?? 'N/A')[0].toUpperCase() +
                        (request['maintenance_type'] ?? 'N/A').substring(1),
                    color: AppTheme.primaryBlue,
                  ),
                  Container(width: 1, height: 36, color: AppTheme.borderLight),
                  _MetricTile(
                    icon: Icons.payments_outlined,
                    label: 'Est. Cost',
                    value: '${request['estimated_cost'] ?? 0} ETB',
                    color: AppTheme.accentOrange,
                  ),
                  Container(width: 1, height: 36, color: AppTheme.borderLight),
                  _MetricTile(
                    icon: Icons.speed_rounded,
                    label: 'Odometer',
                    value: '${request['odometer_reading'] ?? 0} km',
                    color: AppTheme.accentGreen,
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
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: sColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    status.replaceAll('_', ' ').toUpperCase(),
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: sColor,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (onApprove != null) ...[
            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
              child: SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton.icon(
                  onPressed: onApprove,
                  icon: const Icon(Icons.check_circle_outline_rounded, size: 20),
                  label: const Text('Approve Maintenance'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.accentGreen,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, letterSpacing: -0.2),
                  ),
                ),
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
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppTheme.textPrimary, letterSpacing: -0.2),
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
