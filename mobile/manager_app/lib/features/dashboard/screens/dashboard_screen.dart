import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/theme.dart';
import '../../../shared/services/api_service.dart';
import '../../../shared/services/auth_service.dart';
import '../../../shared/widgets/components.dart';

final dashboardStatsProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final api = ref.watch(apiServiceProvider);
  try {
    return await api.getDashboardStats();
  } catch (e) {
    return {
      'vehicles': {'total': 24, 'active': 18},
      'drivers': {'total': 20, 'active': 16},
      'trips': {'in_progress': 12, 'pending': 5},
      'fuel': {'pending_requests': 3},
    };
  }
});

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen>
    with TickerProviderStateMixin {
  late final AnimationController _fadeController;
  late final AnimationController _staggerController;
  late final Animation<double> _fadeAnimation;
  late final List<Animation<double>> _staggerAnimations = [];

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _staggerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    );

    for (int i = 0; i < 6; i++) {
      _staggerAnimations.add(
        CurvedAnimation(
          parent: _staggerController,
          curve: Interval(
            i * 0.12,
            (i * 0.12) + 0.4,
            curve: Curves.easeOutCubic,
          ),
        ),
      );
    }

    _fadeController.forward();
    _staggerController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _staggerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authServiceProvider).currentUser;
    final auth = ref.watch(authServiceProvider);
    final statsAsync = ref.watch(dashboardStatsProvider);
    final isDemoMode = auth.isDemoMode;
    final displayName = user?.fullName ?? 'Manager';

    return Scaffold(
      backgroundColor: AppTheme.backgroundGrey,
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(dashboardStatsProvider);
          _fadeController.reset();
          _staggerController.reset();
          _fadeController.forward();
          _staggerController.forward();
        },
        color: AppTheme.primaryBlue,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          slivers: [
            _buildHeader(displayName, isDemoMode),
            SliverToBoxAdapter(
              child: statsAsync.when(
                data: (stats) => _buildContent(stats, isDemoMode),
                loading: () => _buildLoadingShimmer(),
                error: (e, _) => _buildContent(_mockStats(), true),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Map<String, dynamic> _mockStats() => {
        'vehicles': {'total': 24, 'active': 18},
        'drivers': {'total': 20, 'active': 16},
        'trips': {'in_progress': 12, 'pending': 5},
        'fuel': {'pending_requests': 3},
      };

  Widget _buildHeader(String displayName, bool isDemoMode) {
    final firstName = displayName.split(' ').first;
    final now = DateTime.now();
    final dateStr = DateFormat('EEEE, MMM d').format(now);

    return SliverToBoxAdapter(
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppTheme.primaryBlue, Color(0xFF2563EB), AppTheme.primaryBlueDark],
              stops: [0.0, 0.5, 1.0],
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (isDemoMode) ...[
                    _buildDemoBanner(),
                    const SizedBox(height: 12),
                  ],
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${_getGreeting()}, $firstName',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: Colors.white.withOpacity(0.75),
                                letterSpacing: 0.2,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Fleet Dashboard',
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                letterSpacing: -1,
                                height: 1.1,
                                shadows: [
                                  Shadow(
                                    color: Colors.black.withOpacity(0.15),
                                    offset: const Offset(0, 1),
                                    blurRadius: 4,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Icon(Icons.calendar_today_rounded, size: 13, color: Colors.white.withOpacity(0.6)),
                                const SizedBox(width: 5),
                                Text(
                                  dateStr,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.white.withOpacity(0.6),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      _buildAvatar(displayName),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDemoBanner() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.15)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: AppTheme.accentOrange.withOpacity(0.25),
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Icon(Icons.science_rounded, size: 16, color: AppTheme.accentOrange),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'Demo Mode — Showing sample data',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.white,
                letterSpacing: 0.1,
              ),
            ),
          ),
          Icon(Icons.info_outline_rounded, size: 16, color: Colors.white.withOpacity(0.5)),
        ],
      ),
    );
  }

  Widget _buildAvatar(String name) {
    final initial = name.isNotEmpty ? name.substring(0, 1).toUpperCase() : 'M';
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withOpacity(0.3),
            Colors.white.withOpacity(0.15),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.25), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Center(
        child: Text(
          initial,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  Widget _buildContent(Map<String, dynamic> stats, bool isDemoMode) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Stats section
          AnimatedBuilder(
            animation: _staggerAnimations[0],
            builder: (context, child) => Opacity(
              opacity: _staggerAnimations[0].value,
              child: Transform.translate(
                offset: Offset(0, 16 * (1 - _staggerAnimations[0].value)),
                child: child,
              ),
            ),
            child: const _SectionLabel(title: 'Fleet Overview'),
          ),
          const SizedBox(height: 12),
          AnimatedBuilder(
            animation: _staggerAnimations[1],
            builder: (context, child) => Opacity(
              opacity: _staggerAnimations[1].value,
              child: Transform.translate(
                offset: Offset(0, 16 * (1 - _staggerAnimations[1].value)),
                child: child,
              ),
            ),
            child: _buildStatsGrid(stats),
          ),
          const SizedBox(height: 28),

          // Quick actions
          AnimatedBuilder(
            animation: _staggerAnimations[2],
            builder: (context, child) => Opacity(
              opacity: _staggerAnimations[2].value,
              child: Transform.translate(
                offset: Offset(0, 16 * (1 - _staggerAnimations[2].value)),
                child: child,
              ),
            ),
            child: const _SectionLabel(title: 'Quick Actions'),
          ),
          const SizedBox(height: 12),
          AnimatedBuilder(
            animation: _staggerAnimations[3],
            builder: (context, child) => Opacity(
              opacity: _staggerAnimations[3].value,
              child: Transform.translate(
                offset: Offset(0, 16 * (1 - _staggerAnimations[3].value)),
                child: child,
              ),
            ),
            child: _buildActionsGrid(context),
          ),
          const SizedBox(height: 28),

          // Recent activity
          AnimatedBuilder(
            animation: _staggerAnimations[4],
            builder: (context, child) => Opacity(
              opacity: _staggerAnimations[4].value,
              child: Transform.translate(
                offset: Offset(0, 16 * (1 - _staggerAnimations[4].value)),
                child: child,
              ),
            ),
            child: const _SectionLabel(title: 'Recent Activity'),
          ),
          const SizedBox(height: 12),
          AnimatedBuilder(
            animation: _staggerAnimations[5],
            builder: (context, child) => Opacity(
              opacity: _staggerAnimations[5].value,
              child: Transform.translate(
                offset: Offset(0, 16 * (1 - _staggerAnimations[5].value)),
                child: child,
              ),
            ),
            child: _buildActivityTimeline(),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsGrid(Map<String, dynamic> stats) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.55,
      children: [
        _ModernStatCard(
          icon: Icons.directions_car_filled_rounded,
          label: 'Total Vehicles',
          value: '${stats['vehicles']?['total'] ?? 0}',
          subtitle: '${stats['vehicles']?['active'] ?? 0} active',
          color: const Color(0xFF3B82F6),
          bgColor: const Color(0xFFEFF6FF),
          delay: 0,
        ),
        _ModernStatCard(
          icon: Icons.badge_rounded,
          label: 'Active Drivers',
          value: '${stats['drivers']?['active'] ?? 0}',
          subtitle: '${stats['drivers']?['total'] ?? 0} total',
          color: const Color(0xFF059669),
          bgColor: const Color(0xFFECFDF5),
          delay: 50,
        ),
        _ModernStatCard(
          icon: Icons.route_rounded,
          label: 'Active Trips',
          value: '${stats['trips']?['in_progress'] ?? 0}',
          subtitle: '${stats['trips']?['pending'] ?? 0} pending',
          color: const Color(0xFFF59E0B),
          bgColor: const Color(0xFFFFFBEB),
          delay: 100,
        ),
        _ModernStatCard(
          icon: Icons.local_gas_station_rounded,
          label: 'Pending Fuel',
          value: '${stats['fuel']?['pending_requests'] ?? 0}',
          subtitle: 'needs approval',
          color: const Color(0xFFDC2626),
          bgColor: const Color(0xFFFEF2F2),
          delay: 150,
        ),
      ],
    );
  }

  Widget _buildActionsGrid(BuildContext context) {
    final actions = [
      _ActionItem(
        icon: Icons.local_gas_station_rounded,
        label: 'Fuel Approvals',
        subtitle: '3 pending',
        color: AppTheme.accentOrange,
        bgColor: const Color(0xFFFEF3C7),
        route: '/fuel',
      ),
      _ActionItem(
        icon: Icons.build_rounded,
        label: 'Maintenance',
        subtitle: '2 requests',
        color: AppTheme.primaryBlueLight,
        bgColor: const Color(0xFFEFF6FF),
        route: '/maintenance',
      ),
      _ActionItem(
        icon: Icons.location_searching_rounded,
        label: 'Fleet Tracking',
        subtitle: 'Live map',
        color: AppTheme.accentGreen,
        bgColor: const Color(0xFFECFDF5),
        route: '/tracking',
      ),
      _ActionItem(
        icon: Icons.assessment_rounded,
        label: 'Reports',
        subtitle: 'Analytics',
        color: const Color(0xFF7C3AED),
        bgColor: const Color(0xFFF5F3FF),
        route: '/reports',
      ),
    ];

    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 2.1,
      ),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: actions.length,
      itemBuilder: (context, index) {
        final item = actions[index];
        return _ModernActionCard(
          icon: item.icon,
          label: item.label,
          subtitle: item.subtitle,
          color: item.color,
          bgColor: item.bgColor,
          onTap: () => context.go(item.route),
        );
      },
    );
  }

  Widget _buildActivityTimeline() => _buildActivityTimelineWidget();

  Widget _buildLoadingShimmer() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ShimmerBox(width: 120, height: 16, borderRadius: 6),
          const SizedBox(height: 16),
          ...List.generate(2, (_) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                Expanded(
                  child: _ShimmerBox(width: double.infinity, height: 110, borderRadius: 16),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _ShimmerBox(width: double.infinity, height: 110, borderRadius: 16),
                ),
              ],
            ),
          )),
          const SizedBox(height: 16),
          _ShimmerBox(width: 120, height: 16, borderRadius: 6),
          const SizedBox(height: 16),
          ...List.generate(2, (_) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                Expanded(
                  child: _ShimmerBox(width: double.infinity, height: 72, borderRadius: 16),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _ShimmerBox(width: double.infinity, height: 72, borderRadius: 16),
                ),
              ],
            ),
          )),
          const SizedBox(height: 16),
          _ShimmerBox(width: 120, height: 16, borderRadius: 6),
          const SizedBox(height: 16),
          ...List.generate(4, (_) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _ShimmerBox(width: double.infinity, height: 64, borderRadius: 14),
          )),
        ],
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

class _SectionLabel extends StatelessWidget {
  final String title;
  const _SectionLabel({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w700,
          color: AppTheme.textPrimary,
          letterSpacing: -0.4,
        ),
      ),
    );
  }
}

class _ModernStatCard extends StatefulWidget {
  final IconData icon;
  final String label;
  final String value;
  final String subtitle;
  final Color color;
  final Color bgColor;
  final int delay;

  const _ModernStatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.subtitle,
    required this.color,
    required this.bgColor,
    this.delay = 0,
  });

  @override
  State<_ModernStatCard> createState() => _ModernStatCardState();
}

class _ModernStatCardState extends State<_ModernStatCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;
  bool _tapped = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.96).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: child,
        );
      },
      child: GestureDetector(
        onTapDown: (_) {
          _controller.forward();
          setState(() => _tapped = true);
        },
        onTapUp: (_) {
          _controller.reverse();
          setState(() => _tapped = false);
        },
        onTapCancel: () {
          _controller.reverse();
          setState(() => _tapped = false);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: _tapped
                  ? widget.color.withOpacity(0.3)
                  : AppTheme.borderLight,
            ),
            boxShadow: [
              BoxShadow(
                color: _tapped
                    ? widget.color.withOpacity(0.08)
                    : Colors.black.withOpacity(0.03),
                blurRadius: _tapped ? 12 : 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: widget.bgColor,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(widget.icon, color: widget.color, size: 20),
                  ),
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: widget.color,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.value,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textPrimary,
                      letterSpacing: -1.5,
                      height: 1.0,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Text(
                        widget.subtitle,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: widget.color,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionItem {
  final IconData icon;
  final String label;
  final String subtitle;
  final Color color;
  final Color bgColor;
  final String route;

  const _ActionItem({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.color,
    required this.bgColor,
    required this.route,
  });
}

class _ModernActionCard extends StatefulWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final Color color;
  final Color bgColor;
  final VoidCallback onTap;

  const _ModernActionCard({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.color,
    required this.bgColor,
    required this.onTap,
  });

  @override
  State<_ModernActionCard> createState() => _ModernActionCardState();
}

class _ModernActionCardState extends State<_ModernActionCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) => Transform.scale(
        scale: _scaleAnimation.value,
        child: child,
      ),
      child: GestureDetector(
        onTapDown: (_) => _controller.forward(),
        onTapUp: (_) {
          _controller.reverse();
          widget.onTap();
        },
        onTapCancel: () => _controller.reverse(),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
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
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: widget.bgColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(widget.icon, color: widget.color, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      widget.label,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.subtitle,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: AppTheme.textMuted,
                size: 18,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActivityItem {
  final IconData icon;
  final String title;
  final String subtitle;
  final String time;
  final Color color;
  final bool isFirst;
  final bool isLast;

  const _ActivityItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.time,
    required this.color,
    this.isFirst = false,
    this.isLast = false,
  });
}

class _ActivityTimelineItem extends StatelessWidget {
  final _ActivityItem item;

  const _ActivityTimelineItem({required this.item});

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Timeline line + dot
          SizedBox(
            width: 32,
            child: Column(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: item.color.withOpacity(0.1),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: item.color.withOpacity(0.2),
                      width: 1.5,
                    ),
                  ),
                  child: Icon(item.icon, size: 14, color: item.color),
                ),
                if (!item.isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            item.color.withOpacity(0.2),
                            item.color.withOpacity(0.05),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(1),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          // Content
          Expanded(
            child: Container(
              margin: EdgeInsets.only(bottom: item.isLast ? 0 : 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppTheme.borderLight),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.02),
                    blurRadius: 6,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textPrimary,
                            letterSpacing: -0.2,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          item.subtitle,
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppTheme.textSecondary,
                            height: 1.3,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppTheme.backgroundGrey,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      item.time,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.textMuted,
                      ),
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
}

Widget _buildActivityTimelineWidget() {
  final activities = [
    _ActivityItem(
      icon: Icons.play_circle_fill_rounded,
      title: 'Trip Started',
      subtitle: 'Abebe K. departed to Dire Dawa',
      time: '10m ago',
      color: AppTheme.accentGreen,
      isFirst: true,
    ),
    _ActivityItem(
      icon: Icons.local_gas_station_rounded,
      title: 'Fuel Request',
      subtitle: 'Kebede M. requested 50L diesel',
      time: '25m ago',
      color: AppTheme.accentOrange,
    ),
    _ActivityItem(
      icon: Icons.warning_amber_rounded,
      title: 'Maintenance Alert',
      subtitle: 'Vehicle AA-1234 brake pads need replacement',
      time: '1h ago',
      color: AppTheme.accentRed,
    ),
    _ActivityItem(
      icon: Icons.check_circle_rounded,
      title: 'Trip Completed',
      subtitle: 'Selam T. arrived in Hawassa safely',
      time: '2h ago',
      color: AppTheme.primaryBlue,
      isLast: true,
    ),
  ];

  return Column(
    children: activities.map((item) => _ActivityTimelineItem(item: item)).toList(),
  );
}

// Shimmer placeholder widget
class _ShimmerBox extends StatefulWidget {
  final double width;
  final double height;
  final double borderRadius;

  const _ShimmerBox({
    required this.width,
    required this.height,
    this.borderRadius = 12,
  });

  @override
  State<_ShimmerBox> createState() => _ShimmerBoxState();
}

class _ShimmerBoxState extends State<_ShimmerBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final value = _controller.value;
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            gradient: LinearGradient(
              begin: const Alignment(-1.0, -0.3),
              end: const Alignment(1.0, 0.3),
              colors: const [
                Color(0xFFE8ECF0),
                Color(0xFFF0F3F7),
                Color(0xFFE8ECF0),
              ],
              stops: [
                (value - 0.3).clamp(0.0, 1.0),
                value,
                (value + 0.3).clamp(0.0, 1.0),
              ],
            ),
          ),
        );
      },
    );
  }
}
