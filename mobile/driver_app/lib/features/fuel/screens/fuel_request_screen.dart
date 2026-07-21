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

class FuelRequestScreen extends ConsumerStatefulWidget {
  const FuelRequestScreen({super.key});

  @override
  ConsumerState<FuelRequestScreen> createState() => _FuelRequestScreenState();
}

class _FuelRequestScreenState extends ConsumerState<FuelRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _selectedVehicleId;
  final _litersController = TextEditingController();
  final _odometerController = TextEditingController();
  final _notesController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _litersController.dispose();
    _odometerController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submitRequest() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      final api = ref.read(apiServiceProvider);
      await api.requestFuel(
        vehicleId: _selectedVehicleId!,
        liters: double.parse(_litersController.text),
        odometer: double.parse(_odometerController.text),
        notes: _notesController.text.isEmpty ? null : _notesController.text,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
                SizedBox(width: 8),
                Text('Fuel request submitted'),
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
                      'Fuel Request',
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
                    // Fuel icon header
                    Center(
                      child: Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          color: AppTheme.accentOrange.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Icon(
                          Icons.local_gas_station_rounded,
                          color: AppTheme.accentOrange,
                          size: 36,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Center(
                      child: Text(
                        'Request fuel for your vehicle',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),

                    // Vehicle
                    const Text(
                      'Vehicle',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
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

                    // Liters
                    const Text(
                      'Liters',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _litersController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        hintText: 'Enter fuel amount',
                        prefixIcon: Icon(Icons.local_gas_station_rounded, color: AppTheme.textMuted),
                        suffixText: 'L',
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) return 'Please enter liters';
                        if (double.tryParse(value) == null) return 'Please enter a valid number';
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),

                    // Odometer
                    const Text(
                      'Odometer Reading',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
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
                        if (value == null || value.isEmpty) return 'Please enter odometer reading';
                        if (double.tryParse(value) == null) return 'Please enter a valid number';
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),

                    // Notes
                    const Text(
                      'Notes',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _notesController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        hintText: 'Additional notes (optional)',
                        prefixIcon: Padding(
                          padding: EdgeInsets.only(bottom: 48),
                          child: Icon(Icons.notes_rounded, color: AppTheme.textMuted),
                        ),
                      ),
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
