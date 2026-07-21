import 'dart:async';
import 'package:flutter/material.dart';
import '../../../core/theme.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  static const _reports = [
    {
      'icon': Icons.local_gas_station_rounded,
      'title': 'Fuel Consumption',
      'description': 'Monthly fuel usage analysis across your fleet',
      'color': AppTheme.accentOrange,
      'lastGenerated': 'Jul 15, 2026',
    },
    {
      'icon': Icons.person_rounded,
      'title': 'Driver Performance',
      'description': 'Driver ratings, safety scores and behavior metrics',
      'color': AppTheme.primaryBlue,
      'lastGenerated': 'Jul 12, 2026',
    },
    {
      'icon': Icons.build_rounded,
      'title': 'Maintenance Costs',
      'description': 'Service expenses, parts and labor cost breakdown',
      'color': AppTheme.accentRed,
      'lastGenerated': 'Jul 10, 2026',
    },
    {
      'icon': Icons.directions_car_rounded,
      'title': 'Vehicle Utilization',
      'description': 'Vehicle usage hours, idle time and efficiency stats',
      'color': AppTheme.accentGreen,
      'lastGenerated': 'Jul 8, 2026',
    },
    {
      'icon': Icons.assessment_rounded,
      'title': 'Monthly Summary',
      'description': 'Comprehensive overview of fleet operations and costs',
      'color': const Color(0xFF7C3AED),
      'lastGenerated': 'Jul 1, 2026',
    },
    {
      'icon': Icons.calculate_rounded,
      'title': 'Cost Per Kilometer',
      'description': 'Operating cost analysis per vehicle and route',
      'color': const Color(0xFF0891B2),
      'lastGenerated': 'Jun 28, 2026',
    },
    {
      'icon': Icons.shield_rounded,
      'title': 'Safety Report',
      'description': 'Incidents, violations and safety compliance data',
      'color': const Color(0xFF64748B),
      'lastGenerated': 'Jun 25, 2026',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundGrey,
      body: Column(
        children: [
          Container(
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
                        'Reports',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.textPrimary,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryBlue,
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.primaryBlue.withOpacity(0.25),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.add_rounded, size: 18, color: Colors.white),
                          SizedBox(width: 4),
                          Text(
                            'Generate',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              itemCount: _reports.length,
              itemBuilder: (context, index) {
                final report = _reports[index];
                return _ReportCard(
                  icon: report['icon'] as IconData,
                  title: report['title'] as String,
                  description: report['description'] as String,
                  color: report['color'] as Color,
                  lastGenerated: report['lastGenerated'] as String,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ReportCard extends StatefulWidget {
  final IconData icon;
  final String title;
  final String description;
  final Color color;
  final String lastGenerated;

  const _ReportCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.color,
    required this.lastGenerated,
  });

  @override
  State<_ReportCard> createState() => _ReportCardState();
}

class _ReportCardState extends State<_ReportCard>
    with SingleTickerProviderStateMixin {
  bool _isGenerating = false;
  bool _showSuccess = false;
  late AnimationController _animController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _scaleAnimation = CurvedAnimation(
      parent: _animController,
      curve: Curves.elasticOut,
    );
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Future<void> _generate() async {
    if (_isGenerating) return;
    setState(() {
      _isGenerating = true;
      _showSuccess = false;
    });
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    setState(() {
      _isGenerating = false;
      _showSuccess = true;
    });
    _animController.forward(from: 0);
    await Future.delayed(const Duration(seconds: 2));
    if (mounted) setState(() => _showSuccess = false);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _generate,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.borderLight),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: widget.color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(widget.icon, color: widget.color, size: 24),
            ),
            const SizedBox(width: 16),
            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.description,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppTheme.textSecondary,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Icon(
                        Icons.access_time_rounded,
                        size: 13,
                        color: AppTheme.textMuted,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Last: ${widget.lastGenerated}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.textMuted,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Generate button / status
            const SizedBox(width: 8),
            _buildAction(),
          ],
        ),
      ),
    );
  }

  Widget _buildAction() {
    if (_showSuccess) {
      return ScaleTransition(
        scale: _scaleAnimation,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppTheme.accentGreen.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.check_rounded,
            color: AppTheme.accentGreen,
            size: 22,
          ),
        ),
      );
    }

    if (_isGenerating) {
      return SizedBox(
        width: 40,
        height: 40,
        child: CircularProgressIndicator(
          strokeWidth: 2.5,
          valueColor: AlwaysStoppedAnimation<Color>(
            widget.color.withOpacity(0.6),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: widget.color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.file_download_rounded, size: 16, color: widget.color),
          const SizedBox(width: 4),
          Text(
            'Generate',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: widget.color,
            ),
          ),
        ],
      ),
    );
  }
}
