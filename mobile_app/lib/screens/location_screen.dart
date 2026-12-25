import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../core/routes/app_routes.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/validators.dart';
import '../state/app_state.dart';
import '../widgets/punjab_app_bar.dart';
import '../widgets/step_progress_header.dart';

/// Screen 11 of 22: Confirm issue location with real GPS.
class LocationScreen extends StatefulWidget {
  const LocationScreen({super.key});

  @override
  State<LocationScreen> createState() => _LocationScreenState();
}

class _LocationScreenState extends State<LocationScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _addressController;
  bool _initialized = false;
  String? _currentAddress;
  Position? _position;
  bool _serviceEnabled = false;
  LocationPermission _permissionStatus = LocationPermission.denied;
  bool _isLoading = false;
  String? _statusMessage;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _addressController =
          TextEditingController(text: AppStateScope.of(context).draftAddress);
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _addressController.dispose();
    super.dispose();
  }

  Future<bool> _handleLocationPermission() async {
    _serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!_serviceEnabled) {
      if (mounted) {
        setState(() {
          _statusMessage = 'Location services are disabled. Please enable GPS.';
        });
      }
      return false;
    }

    _permissionStatus = await Geolocator.checkPermission();
    if (_permissionStatus == LocationPermission.denied) {
      _permissionStatus = await Geolocator.requestPermission();
      if (_permissionStatus == LocationPermission.denied) {
        if (mounted) {
          setState(() {
            _statusMessage = 'Location permission denied. Enter address manually.';
          });
        }
        return false;
      }
    }

    if (_permissionStatus == LocationPermission.deniedForever) {
      if (mounted) {
        setState(() {
          _statusMessage =
              'Location permission permanently denied. Enable it in app settings.';
        });
      }
      return false;
    }

    return true;
  }

  Future<void> _getCurrentPosition() async {
    setState(() {
      _isLoading = true;
      _statusMessage = null;
    });
    try {
      final hasPermission = await _handleLocationPermission();
      if (!hasPermission) return;

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      if (!mounted) return;

      final formatted =
          'GPS: ${position.latitude.toStringAsFixed(5)}, ${position.longitude.toStringAsFixed(5)}';
      setState(() {
        _position = position;
        _currentAddress = formatted;
        _addressController.text = formatted;
      });
      AppStateScope.of(context).draftAddress = _addressController.text;
    } catch (e) {
      if (mounted) {
        setState(() {
          _statusMessage = 'Could not fetch GPS location. You can enter it manually.';
        });
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _confirm() {
    if (!_formKey.currentState!.validate()) return;
    AppStateScope.of(context).draftAddress = _addressController.text.trim();
    Navigator.pushNamed(context, AppRoutes.complaintReview);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const PunjabAppBar(title: 'Confirm Location'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const StepProgressHeader(
                  currentStep: 3,
                  totalSteps: 4,
                  title: 'Confirm issue location',
                  subtitle:
                      'Use GPS location or enter the street address manually.',
                ),
                const SizedBox(height: 16),
                Container(
                  height: 140,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE4EFE7),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppTheme.cardBorder),
                  ),
                  child: _isLoading
                      ? const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(),
                            SizedBox(height: 8),
                            Text('Getting GPS location...'),
                          ],
                        )
                      : _position != null
                          ? Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.location_on,
                                    size: 34, color: AppTheme.punjabGreen),
                                const SizedBox(height: 4),
                                Text(
                                  'GPS Locked: ${_position!.latitude.toStringAsFixed(5)}, ${_position!.longitude.toStringAsFixed(5)}',
                                  style: const TextStyle(
                                      fontSize: 12, color: AppTheme.ink),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  _currentAddress ?? '',
                                  style: const TextStyle(
                                      fontSize: 10, color: AppTheme.muted),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            )
                          : Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.location_off,
                                    size: 34, color: Colors.grey),
                                const SizedBox(height: 4),
                                Text(
                                  _statusMessage ?? 'No GPS lock yet',
                                  style: const TextStyle(
                                      fontSize: 12, color: Colors.grey),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _isLoading ? null : _getCurrentPosition,
                  icon: Icon(_isLoading ? Icons.autorenew : Icons.my_location),
                  label: Text(_isLoading
                      ? 'Acquiring GPS...'
                      : 'Use current GPS location'),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _addressController,
                  decoration: const InputDecoration(
                      labelText: 'Street address / landmark'),
                  validator: (v) =>
                      Validators.requiredField(v, fieldName: 'Location address'),
                ),
                const SizedBox(height: 22),
                FilledButton(
                    onPressed: _confirm, child: const Text('Review Complaint')),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
