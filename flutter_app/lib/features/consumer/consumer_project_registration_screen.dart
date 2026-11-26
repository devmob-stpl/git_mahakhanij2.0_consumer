import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/geocoding_service.dart';
import '../../core/services/location_service.dart';
import '../../domain/common.dart';
import '../../domain/project.dart';
import '../../providers/consumer_projects_provider.dart';
import '../../shared/widgets/app_scaffold.dart';
import '../../shared/widgets/app_button.dart';
import '../../providers/session_provider.dart';
import '../../shared/widgets/app_text_field.dart';
import '../../shared/widgets/location_dropdown_section.dart';
import '../../providers/operating_context_provider.dart';
import '../../data/repositories/consumer_project_repository.dart';
import '../../shared/widgets/map_location_picker_modal.dart';
import '../../core/utils/api_error_localizer.dart';
import 'package:mahakhanij_consumer/l10n/app_localizations.dart';

class ConsumerProjectRegistrationScreen extends ConsumerStatefulWidget {
  final Project? existingProject;

  const ConsumerProjectRegistrationScreen({
    super.key,
    this.existingProject,
  });

  @override
  ConsumerState<ConsumerProjectRegistrationScreen> createState() =>
      _ConsumerProjectRegistrationScreenState();
}

class _ConsumerProjectRegistrationScreenState
    extends ConsumerState<ConsumerProjectRegistrationScreen> {
  final _nameController = TextEditingController();
  final _line1Controller = TextEditingController();
  final _pincodeController = TextEditingController(text: '');

  String _district = 'Pune';
  String _taluka = 'Haveli';
  String _category = 'RURAL'; // 'RURAL' | 'URBAN'
  String _villageOrCity = 'Baner';

  int? _districtId;
  int? _talukaId;
  int? _censusId;

  double? _latitude;
  double? _longitude;

  bool _isLoading = false;
  bool _isResolvingAddress = false;
  int _addressRequestId = 0;

  GoogleMapController? _mapController;
  MapType _mapType = MapType.normal;
  static const LatLng _defaultLocation = LatLng(18.520430, 73.856740);

  static const Map<String, LatLng> _districtCoordinates = {
    'pune': LatLng(18.5204, 73.8567),
    'mumbai': LatLng(19.0760, 72.8777),
    'mumbai suburban': LatLng(19.0760, 72.8777),
    'thane': LatLng(19.2183, 72.9781),
    'nagpur': LatLng(21.1458, 79.0882),
    'nashik': LatLng(19.9975, 73.7898),
    'chhatrapati sambhajinagar': LatLng(19.8762, 75.3433),
    'aurangabad': LatLng(19.8762, 75.3433),
    'solapur': LatLng(17.6599, 75.9064),
    'kolhapur': LatLng(16.7050, 74.2433),
    'amravati': LatLng(20.9374, 77.7796),
    'nanded': LatLng(19.1383, 77.3210),
    'jalgaon': LatLng(21.0077, 75.5626),
    'satara': LatLng(17.6805, 74.0183),
    'sangli': LatLng(16.8524, 74.5815),
    'raigad': LatLng(18.5158, 73.1812),
    'ratnagiri': LatLng(16.9902, 73.3120),
    'sindhudurg': LatLng(16.1186, 73.7298),
    'ahmednagar': LatLng(19.0952, 74.7496),
    'ahilyanagar': LatLng(19.0952, 74.7496),
    'latur': LatLng(18.4088, 76.5604),
    'dhule': LatLng(20.9042, 74.7749),
    'akola': LatLng(20.7002, 77.0082),
    'chandrapur': LatLng(19.9615, 79.2961),
    'parbhani': LatLng(19.2644, 76.7767),
    'beed': LatLng(18.9891, 75.7601),
    'jalna': LatLng(19.8347, 75.8816),
    'yavatmal': LatLng(20.3888, 78.1204),
    'osmanabad': LatLng(18.1861, 76.0419),
    'dharashiv': LatLng(18.1861, 76.0419),
    'nandurbar': LatLng(21.3697, 74.2404),
    'wardha': LatLng(20.7453, 78.6022),
    'bhandara': LatLng(21.1714, 79.6545),
    'gondia': LatLng(21.4554, 80.1965),
    'gadchiroli': LatLng(20.1809, 80.0031),
    'washim': LatLng(20.1110, 77.1350),
    'hingoli': LatLng(19.7198, 77.1475),
    'buldhana': LatLng(20.5312, 76.1843),
    'palghar': LatLng(19.6967, 72.7699),
  };

  @override
  void initState() {
    super.initState();
    if (widget.existingProject != null) {
      _nameController.text = widget.existingProject!.name;
      _line1Controller.text = widget.existingProject!.location.line1;
      _pincodeController.text = widget.existingProject!.location.pincode;
      if (widget.existingProject!.geo != null &&
          widget.existingProject!.geo!.latitude != 0.0 &&
          widget.existingProject!.geo!.longitude != 0.0) {
        _latitude = widget.existingProject!.geo!.latitude;
        _longitude = widget.existingProject!.geo!.longitude;
      } else {
        _latitude = _defaultLocation.latitude;
        _longitude = _defaultLocation.longitude;
      }
    } else {
      _latitude = _defaultLocation.latitude;
      _longitude = _defaultLocation.longitude;
    }

    if (_line1Controller.text.trim().isEmpty && _latitude != null && _longitude != null) {
      _fetchAddressForPin(_latitude!, _longitude!);
    }
  }

  Future<void> _fetchAddressForPin(double lat, double lng) async {
    final reqId = ++_addressRequestId;
    setState(() {
      _isResolvingAddress = true;
    });
    final address = await GeocodingService.reverseGeocode(lat, lng);
    if (mounted && reqId == _addressRequestId) {
      setState(() {
        _isResolvingAddress = false;
        _line1Controller.text = address;
      });
      final pinMatch = RegExp(r'\b(4\d{5})\b').firstMatch(address);
      if (pinMatch != null && _pincodeController.text.trim().isEmpty) {
        _pincodeController.text = pinMatch.group(1)!;
      }
    }
  }

  void _onLocationSelected(double lat, double lng, {bool updateAddressField = true}) {
    setState(() {
      _latitude = lat;
      _longitude = lng;
    });
    if (updateAddressField) {
      _fetchAddressForPin(lat, lng);
    }
    _mapController?.animateCamera(
      CameraUpdate.newLatLng(LatLng(lat, lng)),
    );
  }

  Future<void> _useCurrentLocation() async {
    final loc = await LocationService.getCurrentLocation();
    if (loc.isSuccess && mounted) {
      _onLocationSelected(loc.latitude, loc.longitude, updateAddressField: true);
      _mapController?.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(target: LatLng(loc.latitude, loc.longitude), zoom: 16.0),
        ),
      );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Current GPS coordinates captured & address populated.'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _openFullscreenMapPicker() async {
    final result = await MapLocationPickerModal.show(
      context,
      initialLat: _latitude ?? _defaultLocation.latitude,
      initialLng: _longitude ?? _defaultLocation.longitude,
      initialAddress: _line1Controller.text.trim(),
      district: _district,
      taluka: _taluka,
      village: _villageOrCity,
    );

    if (result != null && mounted) {
      setState(() {
        _latitude = result.latitude;
        _longitude = result.longitude;
        _line1Controller.text = result.address;
      });
      final pinMatch = RegExp(r'\b(4\d{5})\b').firstMatch(result.address);
      if (pinMatch != null && _pincodeController.text.trim().isEmpty) {
        _pincodeController.text = pinMatch.group(1)!;
      }
      _mapController?.animateCamera(
        CameraUpdate.newLatLng(LatLng(result.latitude, result.longitude)),
      );
    }
  }

  void _handleSubmit() async {
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.errEnterSiteName)),
      );
      return;
    }
    if (_line1Controller.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.errEnterDeliveryAddress)),
      );
      return;
    }

    setState(() => _isLoading = true);
    final orgRepo = ref.read(organizationRepositoryProvider);
    final consumerProjectRepo = ref.read(consumerProjectRepositoryProvider);
    final opNotifier = ref.read(operatingContextProvider.notifier);

    final curUser = ref.read(sessionProvider).currentUser;
    final userId = curUser?.id != null ? (int.tryParse(curUser!.id) ?? 0) : 0;


    final Map<String, dynamic> payload = {
      'id': 0,
      'departmentId': 0,
      'projectCode': '',
      'projectName': _nameController.text.trim(),
      'projectAddress': _line1Controller.text.trim(),
      'contractorName': '',
      'contractorMobileNo': '',
      'latitude': _latitude ?? 0.0,
      'longitude': _longitude ?? 0.0,
      'createdBy': userId,
      'projectLocation': _line1Controller.text.trim(),
      'estimatedQuantityInTon': 0,
      'projectType': 0,
      'isDepartmentProject': false,
      'flag': 'i',
      'districtId': _districtId ?? 0,
      'talukaId': _talukaId ?? 0,
      'censusId': _censusId ?? 0,
      'office_DeptId': 0,
      'categoryId': 0,
      'consumerId': curUser?.consumerId ?? 0,
      'gutNo': '',
      // Note: workOrderNo is only included for Organization consumers, omitted for Individual consumers
      'insertDocuments': <Map<String, dynamic>>[],
    };

    try {
      final response = await consumerProjectRepo.saveUpdateProject(payload);

      if (!mounted) return;

      final l10n = AppLocalizations.of(context);
      if (response.isSuccess) {
        final newProj = Project(
          id: 'cons-site-${DateTime.now().millisecondsSinceEpoch}',
          organizationId: curUser?.id ?? 'user-con-001',
          name: _nameController.text.trim(),
          code: "",
          description: 'Private Consumer Delivery Site',
          status: 'ACTIVE',
          startDate: DateTime.now().toIso8601String().split('T')[0],
          location: Address(
            line1: _line1Controller.text.trim(),
            village: _villageOrCity,
            taluka: _taluka,
            district: _district,
            pincode: _pincodeController.text.trim(),
          ),
          geo: (_latitude != null && _longitude != null)
              ? GeoPoint(latitude: _latitude!, longitude: _longitude!)
              : null,
        );

        await orgRepo.createProject(newProj);
        if (!mounted) return;
        opNotifier.selectProject(newProj);
        ref.read(consumerProjectsProvider.notifier).refresh();

        setState(() => _isLoading = false);
        final defaultSuccess = l10n?.deliverySiteRegisteredSuccess ?? 'Private delivery site registered!';
        final successMsg = response.statusMessage.isNotEmpty
            ? ApiErrorLocalizer.localize(context, response.statusMessage, defaultMessage: defaultSuccess)
            : defaultSuccess;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(successMsg),
            backgroundColor: const Color(0xFF2563EB),
          ),
        );
        context.pop();
      } else {
        setState(() => _isLoading = false);
        final defaultFail = l10n?.deliverySiteRegisterFailed ?? 'Failed to register site.';
        final errorMsg = response.statusMessage.isNotEmpty
            ? ApiErrorLocalizer.localize(context, response.statusMessage, defaultMessage: defaultFail)
            : defaultFail;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMsg),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      final l10n = AppLocalizations.of(context);
      final defaultFail = l10n?.deliverySiteRegisterFailed ?? 'Failed to register site.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            ApiErrorLocalizer.localize(context, e.toString(), defaultMessage: defaultFail),
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  void dispose() {
    _mapController?.dispose();
    _nameController.dispose();
    _line1Controller.dispose();
    _pincodeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentLat = _latitude ?? _defaultLocation.latitude;
    final currentLng = _longitude ?? _defaultLocation.longitude;

    return AppScaffold(
      title: 'Register project',
      showBackButton: true,
      bottomActionButton: AppButton(
        label: 'Save and activate project',
        isLoading: _isLoading,
        onPressed: _handleSubmit,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 12),
            AppTextField(
              label: 'Project Name',
              controller: _nameController,
              hint: 'e.g. Deshmukh Residence Villa',
              isRequired: true,
            ),
            const SizedBox(height: 16),
            const Text(
              'Location & Delivery Destination',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.ink),
            ),

            const SizedBox(height: 14),
            LocationDropdownSection(
              initialCategory: _category,
              initialDistrict: _district,
              initialTaluka: _taluka,
              initialVillageCity: _villageOrCity,
              showCategorySelector: true,
              onChanged: (data) {
                setState(() {
                  _district = data.districtName;
                  _taluka = data.talukaName;
                  _category = data.category ?? 'URBAN';
                  _villageOrCity = data.villageCityName;
                  _districtId = data.district?.id;
                  _talukaId = data.taluka?.id;
                  _censusId = data.villageCity?.id;
                });

                final districtKey = data.districtName.trim().toLowerCase();
                final targetCoords = _districtCoordinates[districtKey];
                if (targetCoords != null && _mapController != null) {
                  _onLocationSelected(targetCoords.latitude, targetCoords.longitude, updateAddressField: true);
                  _mapController!.animateCamera(
                    CameraUpdate.newCameraPosition(
                      CameraPosition(target: targetCoords, zoom: 12.0),
                    ),
                  );
                }
              },
            ),
            const SizedBox(height: 16),

            // Interactive Map Header with Actions
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.place, size: 18, color: AppColors.primary700),
                    SizedBox(width: 6),
                    Text(
                      'Pin Delivery Location on Map *',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.ink),
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextButton.icon(
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        visualDensity: VisualDensity.compact,
                      ),
                      icon: const Icon(Icons.my_location, size: 15, color: AppColors.primary700),
                      label: const Text(
                        'Locate Me',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primary700),
                      ),
                      onPressed: _useCurrentLocation,
                    ),
                    IconButton(
                      icon: const Icon(Icons.fullscreen, size: 20, color: AppColors.primary700),
                      tooltip: 'Fullscreen Map Picker',
                      onPressed: _openFullscreenMapPicker,
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Embedded Interactive Google Map
            Container(
              height: 230,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFDDE3EE), width: 1.5),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x0A000000),
                    blurRadius: 6,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(13),
                child: Stack(
                  children: [
                    GoogleMap(
                      initialCameraPosition: CameraPosition(
                        target: LatLng(currentLat, currentLng),
                        zoom: 14.5,
                      ),
                      mapType: _mapType,
                      gestureRecognizers: <Factory<OneSequenceGestureRecognizer>>{
                        Factory<OneSequenceGestureRecognizer>(
                          () => EagerGestureRecognizer(),
                        ),
                      },
                      onMapCreated: (controller) => _mapController = controller,
                      onTap: (latLng) => _onLocationSelected(latLng.latitude, latLng.longitude, updateAddressField: true),
                      markers: {
                        Marker(
                          markerId: const MarkerId('project_location_marker'),
                          position: LatLng(currentLat, currentLng),
                          draggable: true,
                          onDragEnd: (pos) => _onLocationSelected(pos.latitude, pos.longitude, updateAddressField: true),
                          infoWindow: InfoWindow(
                            title: _nameController.text.trim().isNotEmpty
                                ? _nameController.text.trim()
                                : 'Selected Project Site',
                            snippet: _line1Controller.text.trim().isNotEmpty
                                ? _line1Controller.text.trim()
                                : 'Coordinates: ${currentLat.toStringAsFixed(4)}, ${currentLng.toStringAsFixed(4)}',
                          ),
                        ),
                      },
                      myLocationEnabled: false,
                      myLocationButtonEnabled: false,
                      zoomControlsEnabled: false,
                    ),

                    // Top-Left Floating Coordinates Badge
                    Positioned(
                      top: 10,
                      left: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.ink.withValues(alpha: 0.85),
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: const [
                            BoxShadow(color: Colors.black26, blurRadius: 4),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.pin_drop, size: 12, color: Color(0xFF60A5FA)),
                            const SizedBox(width: 4),
                            Text(
                              '${currentLat.toStringAsFixed(5)}, ${currentLng.toStringAsFixed(5)}',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                fontFamily: 'monospace',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Top-Right Map / Satellite Layer Switch
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: const [
                            BoxShadow(color: Colors.black26, blurRadius: 4),
                          ],
                        ),
                        child: IconButton(
                          icon: Icon(
                            _mapType == MapType.normal ? Icons.satellite_alt : Icons.map,
                            size: 18,
                            color: AppColors.primary700,
                          ),
                          tooltip: _mapType == MapType.normal
                              ? 'Switch to Satellite view'
                              : 'Switch to Standard map',
                          visualDensity: VisualDensity.compact,
                          onPressed: () {
                            setState(() {
                              _mapType = _mapType == MapType.normal
                                  ? MapType.satellite
                                  : MapType.normal;
                            });
                          },
                        ),
                      ),
                    ),

                    // Bottom Floating Interaction Hint
                    Positioned(
                      bottom: 8,
                      left: 12,
                      right: 12,
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.92),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                            boxShadow: const [
                              BoxShadow(color: Colors.black12, blurRadius: 4),
                            ],
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.touch_app_outlined, size: 14, color: AppColors.primary700),
                              SizedBox(width: 4),
                              Text(
                                'Tap on map or drag pin to select delivery site',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.ink,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Site Address Field (Read-only, dynamically fetched from map pin coordinates)
            AppTextField(
              label: 'Site address / Landmark',
              controller: _line1Controller,
              readOnly: true,
              hint: 'Select pin on map to fetch address',
              isRequired: true,
              prefixIcon: _isResolvingAddress
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: Padding(
                        padding: EdgeInsets.all(12),
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  : const Icon(Icons.location_on_outlined, color: AppColors.primary700, size: 20),
              helperText: _isResolvingAddress
                  ? 'Resolving address from coordinates...'
                  : 'Auto-fetched for map pin coordinates (read-only).',
              suffixIcon: IconButton(
                icon: const Icon(Icons.fullscreen, color: AppColors.primary700, size: 22),
                tooltip: 'Open Fullscreen Map Picker',
                onPressed: _openFullscreenMapPicker,
              ),
            ),
            const SizedBox(height: 12),
            AppTextField(
              label: 'PIN Code',
              controller: _pincodeController,
              keyboardType: TextInputType.number,
              isRequired: true,
            ),
          ],
        ),
      ),
    );
  }
}
