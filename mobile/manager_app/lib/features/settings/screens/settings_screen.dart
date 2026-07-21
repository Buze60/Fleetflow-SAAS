import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme.dart';
import '../../../shared/services/auth_service.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _notifications = true;
  bool _gpsTracking = true;
  bool _geofencing = false;
  bool _fuelApproval = true;
  bool _maintenanceApproval = true;
  bool _tripApproval = false;

  @override
  Widget build(BuildContext context) {
    final authService = ref.watch(authServiceProvider);
    final user = authService.currentUser;
    final isDemo = authService.isDemoMode;

    final firstName = user?.firstName ?? 'M';
    final lastName = user?.lastName ?? 'A';
    final initials =
        '${firstName[0].toUpperCase()}${lastName[0].toUpperCase()}';

    return Scaffold(
      backgroundColor: AppTheme.backgroundGrey,
      body: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
              children: [
                _buildUserCard(initials, user, isDemo),
                if (isDemo) ...[
                  const SizedBox(height: 16),
                  _buildDemoBanner(),
                ],
                const SizedBox(height: 28),
                _buildCompanySection(),
                const SizedBox(height: 24),
                _buildSystemSection(),
                const SizedBox(height: 24),
                _buildApprovalSection(),
                const SizedBox(height: 24),
                _buildAccountSection(),
                const SizedBox(height: 24),
                if (isDemo) _buildExitDemoButton(),
                _buildLogoutButton(),
                const SizedBox(height: 24),
                _buildVersionInfo(),
              ],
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
              const Text(
                'Settings',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textPrimary,
                  letterSpacing: -0.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUserCard(String initials, dynamic user, bool isDemo) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppTheme.primaryBlue, AppTheme.primaryBlueDark],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryBlue.withOpacity(0.3),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withOpacity(0.3),
                width: 2,
              ),
            ),
            child: Center(
              child: Text(
                initials,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user?.fullName ?? 'Manager',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  user?.email ?? 'manager@fleetflow.com',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.white.withOpacity(0.7),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    (user?.role ?? 'manager').toUpperCase(),
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.chevron_right_rounded,
            color: Colors.white.withOpacity(0.5),
            size: 24,
          ),
        ],
      ),
    );
  }

  Widget _buildDemoBanner() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.accentOrange.withOpacity(0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.accentOrange.withOpacity(0.2)),
      ),
      child: const Row(
        children: [
          Icon(Icons.info_outline_rounded, size: 18, color: AppTheme.accentOrange),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'You are in demo mode. Data shown is simulated.',
              style: TextStyle(
                fontSize: 13,
                color: AppTheme.accentOrange,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompanySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionLabel(text: 'COMPANY'),
        const SizedBox(height: 8),
        _SettingsGroup(
          children: [
            _SettingsTile(
              icon: Icons.business_rounded,
              title: 'Company Profile',
              color: AppTheme.primaryBlue,
              onTap: () {},
            ),
            _SettingsTile(
              icon: Icons.group_rounded,
              title: 'Team Members',
              subtitle: 'Manage your team access',
              color: AppTheme.primaryBlue,
              onTap: () {},
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSystemSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionLabel(text: 'SYSTEM'),
        const SizedBox(height: 8),
        _SettingsGroup(
          children: [
            _SwitchTile(
              icon: Icons.notifications_rounded,
              title: 'Push Notifications',
              value: _notifications,
              color: AppTheme.accentGreen,
              onChanged: (v) => setState(() => _notifications = v),
            ),
            _SwitchTile(
              icon: Icons.location_on_rounded,
              title: 'GPS Tracking',
              value: _gpsTracking,
              color: AppTheme.accentGreen,
              onChanged: (v) => setState(() => _gpsTracking = v),
            ),
            _SwitchTile(
              icon: Icons.map_rounded,
              title: 'Geofencing',
              value: _geofencing,
              color: AppTheme.accentGreen,
              onChanged: (v) => setState(() => _geofencing = v),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildApprovalSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionLabel(text: 'APPROVAL WORKFLOW'),
        const SizedBox(height: 8),
        _SettingsGroup(
          children: [
            _SwitchTile(
              icon: Icons.local_gas_station_rounded,
              title: 'Fuel Approval Required',
              value: _fuelApproval,
              color: AppTheme.accentOrange,
              onChanged: (v) => setState(() => _fuelApproval = v),
            ),
            _SwitchTile(
              icon: Icons.build_rounded,
              title: 'Maintenance Approval Required',
              value: _maintenanceApproval,
              color: AppTheme.accentOrange,
              onChanged: (v) => setState(() => _maintenanceApproval = v),
            ),
            _SwitchTile(
              icon: Icons.route_rounded,
              title: 'Trip Approval Required',
              value: _tripApproval,
              color: AppTheme.accentOrange,
              onChanged: (v) => setState(() => _tripApproval = v),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAccountSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionLabel(text: 'ACCOUNT'),
        const SizedBox(height: 8),
        _SettingsGroup(
          children: [
            _SettingsTile(
              icon: Icons.person_rounded,
              title: 'Profile',
              color: AppTheme.primaryBlue,
              onTap: () {},
            ),
            _SettingsTile(
              icon: Icons.security_rounded,
              title: 'Security',
              subtitle: 'Password and 2FA settings',
              color: AppTheme.primaryBlue,
              onTap: () {},
            ),
            _SettingsTile(
              icon: Icons.help_rounded,
              title: 'Help & Support',
              color: AppTheme.primaryBlue,
              onTap: () {},
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildExitDemoButton() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: OutlinedButton.icon(
          onPressed: () async {
            final confirm = await showDialog<bool>(
              context: context,
              builder: (context) => AlertDialog(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                title: const Text('Exit Demo Mode'),
                content: const Text(
                    'This will exit demo mode and take you to the login screen.'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('Cancel'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: const Text('Exit',
                        style: TextStyle(color: AppTheme.accentOrange)),
                  ),
                ],
              ),
            );
            if (confirm == true && context.mounted) {
              ref.read(authServiceProvider).logout();
              if (context.mounted) context.go('/login');
            }
          },
          icon: const Icon(Icons.exit_to_app_rounded,
              color: AppTheme.accentOrange, size: 20),
          label: const Text(
            'Exit Demo Mode',
            style: TextStyle(
              color: AppTheme.accentOrange,
              fontWeight: FontWeight.w600,
            ),
          ),
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: AppTheme.accentOrange, width: 1.5),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ),
    );
  }

  Widget _buildLogoutButton() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton.icon(
        onPressed: () async {
          final confirm = await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              title: const Text('Logout'),
              content: const Text('Are you sure you want to logout?'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('Logout',
                      style: TextStyle(color: AppTheme.accentRed)),
                ),
              ],
            ),
          );
          if (confirm == true && context.mounted) {
            await ref.read(authServiceProvider).logout();
            if (context.mounted) context.go('/login');
          }
        },
        icon: const Icon(Icons.logout_rounded, color: AppTheme.accentRed, size: 20),
        label: const Text(
          'Logout',
          style:
              TextStyle(color: AppTheme.accentRed, fontWeight: FontWeight.w600),
        ),
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: AppTheme.accentRed, width: 1.5),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  Widget _buildVersionInfo() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.only(bottom: 20),
        child: Text(
          'FleetFlow v1.0.0',
          style: TextStyle(
            fontSize: 12,
            color: AppTheme.textMuted,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel({required this.text});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        color: AppTheme.textMuted,
        letterSpacing: 1.2,
      ),
    );
  }
}

class _SettingsGroup extends StatelessWidget {
  final List<Widget> children;
  const _SettingsGroup({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Column(
        children: [
          for (int i = 0; i < children.length; i++) ...[
            children[i],
            if (i < children.length - 1)
              const Divider(color: AppTheme.borderLight, height: 1, indent: 56),
          ],
        ],
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Color color;
  final VoidCallback onTap;

  const _SettingsTile({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 20, color: color),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textMuted,
                      ),
                    ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded,
                color: AppTheme.textMuted, size: 22),
          ],
        ),
      ),
    );
  }
}

class _SwitchTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool value;
  final Color color;
  final ValueChanged<bool> onChanged;

  const _SwitchTile({
    required this.icon,
    required this.title,
    required this.value,
    required this.color,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 20, color: color),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: color,
            activeTrackColor: color.withOpacity(0.2),
          ),
        ],
      ),
    );
  }
}
