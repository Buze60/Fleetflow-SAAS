import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme.dart';
import '../../../shared/services/api_service.dart';
import '../../../shared/widgets/components.dart';

final assignedVehiclesProvider = FutureProvider.autoDispose((ref) async {
  final api = ref.watch(apiServiceProvider);
  try {
    return await api.getAssignedVehicles();
  } catch (e) {
    return <dynamic>[];
  }
});

class InspectionScreen extends ConsumerStatefulWidget {
  const InspectionScreen({super.key});

  @override
  ConsumerState<InspectionScreen> createState() => _InspectionScreenState();
}

class _InspectionScreenState extends ConsumerState<InspectionScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _selectedVehicleId;
  String _inspectionType = 'pre_trip';
  final _odometerController = TextEditingController();
  final _notesController = TextEditingController();
  bool _isLoading = false;

  final List<Map<String, dynamic>> _checklist = [
    {'item': 'Tires', 'icon': Icons.rounded_corner_rounded, 'status': 'pass', 'notes': ''},
    {'item': 'Lights', 'icon': Icons.lightbulb_rounded, 'status': 'pass', 'notes': ''},
    {'item': 'Brakes', 'icon': Icons.stop_circle_rounded, 'status': 'pass', 'notes': ''},
    {'item': 'Mirrors', 'icon': Icons.center_focus_strong_rounded, 'status': 'pass', 'notes': ''},
    {'item': 'Windshield', 'icon': Icons.window_rounded, 'status': 'pass', 'notes': ''},
    {'item': 'Engine Oil', 'icon': Icons.oil_barrel_rounded, 'status': 'pass', 'notes': ''},
    {'item': 'Coolant', 'icon': Icons.thermostat_rounded, 'status': 'pass', 'notes': ''},
    {'item': 'Seatbelts', 'icon': Icons.lock_rounded, 'status': 'pass', 'notes': ''},
    {'item': 'Horn', 'icon': Icons.volume_up_rounded, 'status': 'pass', 'notes': ''},
    {'item': 'Cleanliness', 'icon': Icons.cleaning_services_rounded, 'status': 'pass', 'notes': ''},
  ];

  int get _passCount => _checklist.where((c) => c['status'] == 'pass').length;
  int get _failCount => _checklist.where((c) => c['status'] == 'fail').length;
  double get _progress => _passCount / _checklist.length;

  @override
  void dispose() {
    _odometerController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submitInspection() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      final api = ref.read(apiServiceProvider);
      await api.submitInspection(
        vehicleId: _selectedVehicleId!,
        type: _inspectionType,
        result: _failCount > 0 ? 'fail' : 'pass',
        checklist: _checklist.map((c) => {
          'item': c['item'],
          'status': c['status'],
          'notes': c['notes'],
        }).toList(),
        odometer: double.tryParse(_odometerController.text),
        notes: _notesController.text.isEmpty ? null : _notesController.text,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
                SizedBox(width: 8),
                Text('Inspection submitted successfully'),
              ],
            ),
            backgroundColor: AppTheme.accentGreen,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error_rounded, color: Colors.white, size: 20),
                const SizedBox(width: 8),
                Text('Error: $e'),
              ],
            ),
            backgroundColor: AppTheme.accentRed,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vehiclesAsync = ref.watch(assignedVehiclesProvider);

    return Scaffold(
      backgroundColor: AppTheme.backgroundGrey,
      body: Column(
        children: [
          Container(
            color: Colors.white,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: 36,
                        height: 36,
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
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'Vehicle Inspection',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.textPrimary,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: _failCount > 0
                            ? AppTheme.accentRed.withOpacity(0.1)
                            : AppTheme.accentGreen.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '$_passCount/$_passCount',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: _failCount > 0 ? AppTheme.accentRed : AppTheme.accentGreen,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Progress bar
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppTheme.borderLight),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Inspection Progress',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.textPrimary,
                                ),
                              ),
                              Text(
                                '${(_progress * 100).toInt()}%',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: _failCount > 0 ? AppTheme.accentRed : AppTheme.accentGreen,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: LinearProgressIndicator(
                              value: _progress,
                              minHeight: 8,
                              backgroundColor: AppTheme.backgroundGrey,
                              valueColor: AlwaysStoppedAnimation(
                                _failCount > 0 ? AppTheme.accentOrange : AppTheme.accentGreen,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              _CountBadge(label: 'Pass', count: _passCount, color: AppTheme.accentGreen),
                              const SizedBox(width: 12),
                              _CountBadge(label: 'Fail', count: _failCount, color: AppTheme.accentRed),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Vehicle + Type
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const _FieldLabel(text: 'Vehicle'),
                              const SizedBox(height: 8),
                              vehiclesAsync.when(
                                data: (vehicles) {
                                  if (vehicles.isEmpty) {
                                    return const Text('No vehicles assigned');
                                  }
                                  return DropdownButtonFormField<String>(
                                    value: _selectedVehicleId,
                                    decoration: const InputDecoration(
                                      hintText: 'Select',
                                      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                                    ),
                                    items: vehicles.map((v) {
                                      return DropdownMenuItem<String>(
                                        value: v.id,
                                        child: Text(v.plateNumber, style: const TextStyle(fontSize: 13)),
                                      );
                                    }).toList(),
                                    onChanged: (value) => setState(() => _selectedVehicleId = value),
                                    validator: (value) => value == null ? 'Required' : null,
                                  );
                                },
                                loading: () => const Center(child: CircularProgressIndicator()),
                                error: (e, _) => Text('Error: $e'),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const _FieldLabel(text: 'Type'),
                              const SizedBox(height: 8),
                              DropdownButtonFormField<String>(
                                value: _inspectionType,
                                decoration: const InputDecoration(
                                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                                ),
                                items: const [
                                  DropdownMenuItem(value: 'pre_trip', child: Text('Pre-Trip')),
                                  DropdownMenuItem(value: 'post_trip', child: Text('Post-Trip')),
                                  DropdownMenuItem(value: 'periodic', child: Text('Periodic')),
                                ],
                                onChanged: (value) => setState(() => _inspectionType = value!),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Odometer
                    const _FieldLabel(text: 'Odometer'),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _odometerController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        hintText: 'Current odometer reading',
                        prefixIcon: Icon(Icons.speed_rounded, color: AppTheme.textMuted),
                        suffixText: 'km',
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Checklist
                    const SectionHeader(title: 'Checklist'),
                    const SizedBox(height: 12),
                    ...List.generate(_checklist.length, (index) {
                      final item = _checklist[index];
                      final status = item['status'] as String;
                      final color = status == 'pass'
                          ? AppTheme.accentGreen
                          : status == 'fail'
                              ? AppTheme.accentRed
                              : AppTheme.textMuted;

                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: status == 'fail'
                                ? AppTheme.accentRed.withOpacity(0.3)
                                : AppTheme.borderLight,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: color.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(item['icon'] as IconData, color: color, size: 20),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                item['item'],
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.textPrimary,
                                ),
                              ),
                            ),
                            _CheckButton(
                              label: 'Pass',
                              isSelected: status == 'pass',
                              color: AppTheme.accentGreen,
                              onTap: () => setState(() => _checklist[index]['status'] = 'pass'),
                            ),
                            const SizedBox(width: 6),
                            _CheckButton(
                              label: 'Fail',
                              isSelected: status == 'fail',
                              color: AppTheme.accentRed,
                              onTap: () => setState(() => _checklist[index]['status'] = 'fail'),
                            ),
                          ],
                        ),
                      );
                    }),
                    const SizedBox(height: 20),

                    // Notes
                    const _FieldLabel(text: 'Notes'),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _notesController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        hintText: 'Additional notes (optional)',
                        alignLabelWithHint: true,
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Submit
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _submitInspection,
                        child: _isLoading
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                              )
                            : const Text('Submit Inspection'),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel({required this.text});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: AppTheme.textPrimary,
      ),
    );
  }
}

class _CountBadge extends StatelessWidget {
  final String label;
  final int count;
  final Color color;

  const _CountBadge({required this.label, required this.count, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          '$count $label',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }
}

class _CheckButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final Color color;
  final VoidCallback onTap;

  const _CheckButton({
    required this.label,
    required this.isSelected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? color : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? color : AppTheme.borderLight,
            width: 1.5,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: isSelected ? Colors.white : AppTheme.textMuted,
          ),
        ),
      ),
    );
  }
}
