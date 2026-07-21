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

class MaintenanceRequestScreen extends ConsumerStatefulWidget {
  const MaintenanceRequestScreen({super.key});

  @override
  ConsumerState<MaintenanceRequestScreen> createState() => _MaintenanceRequestScreenState();
}

class _MaintenanceRequestScreenState extends ConsumerState<MaintenanceRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _selectedVehicleId;
  String _maintenanceType = 'corrective';
  String _priority = 'medium';
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _odometerController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _odometerController.dispose();
    super.dispose();
  }

  Future<void> _submitRequest() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      final api = ref.read(apiServiceProvider);
      await api.requestMaintenance(
        vehicleId: _selectedVehicleId!,
        type: _maintenanceType,
        priority: _priority,
        title: _titleController.text,
        description: _descriptionController.text,
        odometer: double.parse(_odometerController.text),
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
                SizedBox(width: 8),
                Text('Maintenance request submitted'),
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
                    const Text(
                      'Maintenance Request',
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
                    // Icon header
                    Center(
                      child: Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          color: AppTheme.primaryBlue.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Icon(
                          Icons.build_rounded,
                          color: AppTheme.primaryBlue,
                          size: 36,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Center(
                      child: Text(
                        'Report a maintenance issue',
                        style: TextStyle(fontSize: 14, color: AppTheme.textSecondary),
                      ),
                    ),
                    const SizedBox(height: 28),

                    // Vehicle
                    const _FieldLabel(text: 'Vehicle'),
                    const SizedBox(height: 8),
                    vehiclesAsync.when(
                      data: (vehicles) {
                        if (vehicles.isEmpty) {
                          return const EmptyState(
                            icon: Icons.directions_car_rounded,
                            title: 'No vehicles assigned',
                            subtitle: 'Contact your manager',
                          );
                        }
                        return DropdownButtonFormField<String>(
                          value: _selectedVehicleId,
                          decoration: const InputDecoration(
                            hintText: 'Select vehicle',
                            prefixIcon: Icon(Icons.directions_car_rounded, color: AppTheme.textMuted),
                          ),
                          items: vehicles.map((v) {
                            return DropdownMenuItem<String>(
                              value: v.id,
                              child: Text('${v.plateNumber} — ${v.make} ${v.model}'),
                            );
                          }).toList(),
                          onChanged: (value) => setState(() => _selectedVehicleId = value),
                          validator: (value) => value == null ? 'Please select a vehicle' : null,
                        );
                      },
                      loading: () => const Center(child: CircularProgressIndicator()),
                      error: (e, _) => Text('Error: $e'),
                    ),
                    const SizedBox(height: 20),

                    // Type + Priority
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const _FieldLabel(text: 'Type'),
                              const SizedBox(height: 8),
                              DropdownButtonFormField<String>(
                                value: _maintenanceType,
                                decoration: const InputDecoration(
                                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                                ),
                                items: const [
                                  DropdownMenuItem(value: 'preventive', child: Text('Preventive')),
                                  DropdownMenuItem(value: 'corrective', child: Text('Corrective')),
                                  DropdownMenuItem(value: 'emergency', child: Text('Emergency')),
                                ],
                                onChanged: (value) => setState(() => _maintenanceType = value!),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const _FieldLabel(text: 'Priority'),
                              const SizedBox(height: 8),
                              DropdownButtonFormField<String>(
                                value: _priority,
                                decoration: const InputDecoration(
                                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                                ),
                                items: const [
                                  DropdownMenuItem(value: 'low', child: Text('Low')),
                                  DropdownMenuItem(value: 'medium', child: Text('Medium')),
                                  DropdownMenuItem(value: 'high', child: Text('High')),
                                  DropdownMenuItem(value: 'critical', child: Text('Critical')),
                                ],
                                onChanged: (value) => setState(() => _priority = value!),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Title
                    const _FieldLabel(text: 'Title'),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _titleController,
                      decoration: const InputDecoration(
                        hintText: 'Brief description of the issue',
                        prefixIcon: Icon(Icons.title_rounded, color: AppTheme.textMuted),
                      ),
                      validator: (value) => value?.isEmpty ?? true ? 'Please enter a title' : null,
                    ),
                    const SizedBox(height: 20),

                    // Description
                    const _FieldLabel(text: 'Description'),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _descriptionController,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        hintText: 'Describe the issue in detail...',
                        alignLabelWithHint: true,
                      ),
                      validator: (value) => value?.isEmpty ?? true ? 'Please enter a description' : null,
                    ),
                    const SizedBox(height: 20),

                    // Odometer
                    const _FieldLabel(text: 'Odometer Reading'),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _odometerController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        hintText: 'Current odometer reading',
                        prefixIcon: Icon(Icons.speed_rounded, color: AppTheme.textMuted),
                        suffixText: 'km',
                      ),
                      validator: (value) {
                        if (value?.isEmpty ?? true) return 'Please enter odometer reading';
                        if (double.tryParse(value!) == null) return 'Please enter a valid number';
                        return null;
                      },
                    ),
                    const SizedBox(height: 32),

                    // Submit
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _submitRequest,
                        child: _isLoading
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2.5,
                                ),
                              )
                            : const Text('Submit Request'),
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
