import 'dart:math';
import 'package:flutter/material.dart';
import '../../../core/theme.dart';

class FleetTrackingScreen extends StatefulWidget {
  const FleetTrackingScreen({super.key});

  @override
  State<FleetTrackingScreen> createState() => _FleetTrackingScreenState();
}

class _FleetTrackingScreenState extends State<FleetTrackingScreen>
    with SingleTickerProviderStateMixin {
  String _selectedFilter = 'all';
  int _selectedVehicleIndex = -1;
  late AnimationController _pulseController;

  final _vehicles = [
    {
      'plate': 'AA-1001',
      'driver': 'Abebe Kebede',
      'speed': 45,
      'status': 'moving',
      'lat': 9.0240,
      'lng': 38.7468,
      'destination': 'Bole Airport',
      'lastUpdate': '2 min ago',
    },
    {
      'plate': 'AA-1002',
      'driver': 'Kebede Mehari',
      'speed': 0,
      'status': 'idle',
      'lat': 9.0300,
      'lng': 38.7500,
      'destination': 'Piazza',
      'lastUpdate': '5 min ago',
    },
    {
      'plate': 'AA-1003',
      'driver': 'Selam Tesfaye',
      'speed': 62,
      'status': 'moving',
      'lat': 9.0200,
      'lng': 38.7400,
      'destination': 'Merkato',
      'lastUpdate': '1 min ago',
    },
    {
      'plate': 'AA-1004',
      'driver': 'Dawit Assefa',
      'speed': 0,
      'status': 'idle',
      'lat': 9.0280,
      'lng': 38.7520,
      'destination': 'Kazanchis',
      'lastUpdate': '12 min ago',
    },
    {
      'plate': 'AA-1005',
      'driver': 'Meron Belay',
      'speed': 38,
      'status': 'moving',
      'lat': 9.0180,
      'lng': 38.7380,
      'destination': 'Meskel Square',
      'lastUpdate': '3 min ago',
    },
  ];

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> get _filteredVehicles {
    if (_selectedFilter == 'all') return _vehicles;
    return _vehicles.where((v) => v['status'] == _selectedFilter).toList();
  }

  int get _movingCount => _vehicles.where((v) => v['status'] == 'moving').length;
  int get _idleCount => _vehicles.where((v) => v['status'] == 'idle').length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundGrey,
      body: Column(
        children: [
          _buildHeader(),
          Expanded(child: _buildBody()),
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
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          child: Row(
            children: [
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: AppTheme.backgroundGrey,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    size: 18,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              const Expanded(
                child: Text(
                  'Fleet Tracking',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textPrimary,
                    letterSpacing: -0.5,
                  ),
                ),
              ),
              _StatusPill(
                label: '$_movingCount moving',
                color: AppTheme.accentGreen,
                icon: Icons.play_circle_fill_rounded,
              ),
              const SizedBox(width: 8),
              _StatusPill(
                label: '$_idleCount idle',
                color: AppTheme.accentOrange,
                icon: Icons.pause_circle_filled_rounded,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    return Column(
      children: [
        _buildMapPlaceholder(),
        const SizedBox(height: 12),
        _buildFilterBar(),
        const SizedBox(height: 8),
        Expanded(child: _buildVehicleList()),
      ],
    );
  }

  Widget _buildMapPlaceholder() {
    return Container(
      height: 200,
      margin: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFFE8EDF5),
            const Color(0xFFD5DCE8),
            const Color(0xFFC8D0DE),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Stack(
        children: [
          // Grid lines for map feel
          ...List.generate(8, (i) => Positioned(
            left: 0,
            right: 0,
            top: (i * 25.0),
            child: Container(
              height: 0.5,
              color: AppTheme.primaryBlue.withOpacity(0.06),
            ),
          )),
          ...List.generate(10, (i) => Positioned(
            top: 0,
            bottom: 0,
            left: (i * 40.0),
            child: Container(
              width: 0.5,
              color: AppTheme.primaryBlue.withOpacity(0.06),
            ),
          )),
          // Vehicle dots on map
          ..._filteredVehicles.asMap().entries.map((entry) {
            final v = entry.value;
            final double lat = (v['lat'] is double) ? v['lat'] as double : (v['lat'] as num).toDouble();
            final double lng = (v['lng'] is double) ? v['lng'] as double : (v['lng'] as num).toDouble();
            final double top = 30 + ((lat - 9.015) * 2000);
            final double left = 20 + ((lng - 38.735) * 2000);
            final isMoving = v['status'] == 'moving';
            return Positioned(
              top: top.clamp(10.0, 180.0),
              left: left.clamp(10.0, 320.0),
              child: AnimatedBuilder(
                animation: _pulseController,
                builder: (context, child) {
                  return Container(
                    width: isMoving ? 14 + (_pulseController.value * 6) : 12,
                    height: isMoving ? 14 + (_pulseController.value * 6) : 12,
                    decoration: BoxDecoration(
                      color: isMoving
                          ? AppTheme.accentGreen.withOpacity(
                              0.3 + (_pulseController.value * 0.3))
                          : AppTheme.accentOrange.withOpacity(0.5),
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Container(
                      width: isMoving ? 8 : 6,
                      height: isMoving ? 8 : 6,
                      decoration: BoxDecoration(
                        color: isMoving ? AppTheme.accentGreen : AppTheme.accentOrange,
                        shape: BoxShape.circle,
                        boxShadow: isMoving
                            ? [
                                BoxShadow(
                                  color: AppTheme.accentGreen.withOpacity(0.4),
                                  blurRadius: 6,
                                  spreadRadius: 2,
                                ),
                              ]
                            : null,
                      ),
                    ),
                  );
                },
              ),
            );
          }),
          // Center icon
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.map_rounded,
                  size: 40,
                  color: AppTheme.primaryBlue.withOpacity(0.2),
                ),
                const SizedBox(height: 8),
                Text(
                  'Map View',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primaryBlue.withOpacity(0.3),
                  ),
                ),
                Text(
                  'Addis Ababa, Ethiopia',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppTheme.textMuted.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ),
          // Compass icon
          Positioned(
            top: 12,
            right: 12,
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.9),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 8,
                  ),
                ],
              ),
              child: Icon(
                Icons.explore_rounded,
                size: 20,
                color: AppTheme.primaryBlue.withOpacity(0.4),
              ),
            ),
          ),
          // Vehicle count badge
          Positioned(
            top: 12,
            left: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.92),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 8,
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: AppTheme.accentGreen,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${_filteredVehicles.length} vehicles',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterBar() {
    return SizedBox(
      height: 38,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: [
          _FilterPill(
            label: 'All',
            count: _vehicles.length,
            selected: _selectedFilter == 'all',
            onTap: () => setState(() => _selectedFilter = 'all'),
          ),
          const SizedBox(width: 8),
          _FilterPill(
            label: 'Moving',
            count: _movingCount,
            selected: _selectedFilter == 'moving',
            color: AppTheme.accentGreen,
            onTap: () => setState(() => _selectedFilter = 'moving'),
          ),
          const SizedBox(width: 8),
          _FilterPill(
            label: 'Idle',
            count: _idleCount,
            selected: _selectedFilter == 'idle',
            color: AppTheme.accentOrange,
            onTap: () => setState(() => _selectedFilter = 'idle'),
          ),
        ],
      ),
    );
  }

  Widget _buildVehicleList() {
    final filtered = _filteredVehicles;
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      itemCount: filtered.length,
      itemBuilder: (context, index) {
        final v = filtered[index];
        final isSelected = _selectedVehicleIndex == index;
        final isMoving = v['status'] == 'moving';
        final color = isMoving ? AppTheme.accentGreen : AppTheme.accentOrange;

        return GestureDetector(
          onTap: () => setState(() =>
              _selectedVehicleIndex = isSelected ? -1 : index),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isSelected ? color.withOpacity(0.4) : AppTheme.borderLight,
                width: isSelected ? 1.5 : 1,
              ),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: color.withOpacity(0.08),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : null,
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    // Vehicle icon
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.directions_car_rounded,
                        color: color,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 14),
                    // Info
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                v['plate'] as String,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.textPrimary,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: color,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: color.withOpacity(0.4),
                                      blurRadius: 4,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            v['driver'] as String,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Speed & status
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '${v['speed']} km/h',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: isMoving
                                ? AppTheme.accentGreen
                                : AppTheme.textMuted,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            (v['status'] as String).toUpperCase(),
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: color,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                // Expanded details
                if (isSelected) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.backgroundGrey,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        _DetailChip(
                          icon: Icons.location_on_rounded,
                          label: v['destination'] as String,
                        ),
                        const SizedBox(width: 8),
                        _DetailChip(
                          icon: Icons.access_time_rounded,
                          label: v['lastUpdate'] as String,
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _StatusPill extends StatelessWidget {
  final String label;
  final Color color;
  final IconData icon;

  const _StatusPill({
    required this.label,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  final String label;
  final int count;
  final bool selected;
  final Color? color;
  final VoidCallback onTap;

  const _FilterPill({
    required this.label,
    required this.count,
    required this.selected,
    this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final pillColor = color ?? AppTheme.primaryBlue;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? pillColor : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? pillColor : AppTheme.borderLight,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: pillColor.withOpacity(0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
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
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              decoration: BoxDecoration(
                color: selected
                    ? Colors.white.withOpacity(0.25)
                    : pillColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: selected ? Colors.white : pillColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _DetailChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: AppTheme.textSecondary),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: AppTheme.textSecondary,
          ),
        ),
      ],
    );
  }
}
