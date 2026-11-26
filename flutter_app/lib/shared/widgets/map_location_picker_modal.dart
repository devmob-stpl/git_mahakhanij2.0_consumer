import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/geocoding_service.dart';
import '../../core/services/location_service.dart';
import '../../l10n/app_localizations.dart';

class LocationPickerResult {
  final double latitude;
  final double longitude;
  final String address;

  const LocationPickerResult({
    required this.latitude,
    required this.longitude,
    required this.address,
  });
}

class MapLocationPickerModal extends StatefulWidget {
  final double initialLat;
  final double initialLng;
  final String? initialAddress;
  final String? district;
  final String? taluka;
  final String? village;

  const MapLocationPickerModal({
    super.key,
    this.initialLat = 18.520430,
    this.initialLng = 73.856740,
    this.initialAddress,
    this.district,
    this.taluka,
    this.village,
  });

  static Future<LocationPickerResult?> show(
    BuildContext context, {
    double initialLat = 18.520430,
    double initialLng = 73.856740,
    String? initialAddress,
    String? district,
    String? taluka,
    String? village,
  }) {
    return showModalBottomSheet<LocationPickerResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => MapLocationPickerModal(
        initialLat: initialLat != 0.0 ? initialLat : 18.520430,
        initialLng: initialLng != 0.0 ? initialLng : 73.856740,
        initialAddress: initialAddress,
        district: district,
        taluka: taluka,
        village: village,
      ),
    );
  }

  @override
  State<MapLocationPickerModal> createState() => _MapLocationPickerModalState();
}

class _MapLocationPickerModalState extends State<MapLocationPickerModal> {
  late double _currentLat;
  late double _currentLng;
  late TextEditingController _addressController;
  late TextEditingController _searchController;
  final FocusNode _searchFocusNode = FocusNode();

  GoogleMapController? _mapController;
  int _selectedMapType = 0; // 0: Default Map, 1: Satellite, 2: Terrain
  List<GeocodedPlace> _searchResults = [];
  bool _showSearchResults = false;
  bool _isSearching = false;
  bool _isResolvingAddress = false;

  Timer? _searchDebounceTimer;
  int _reverseGeocodeId = 0;

  @override
  void initState() {
    super.initState();
    _currentLat = (widget.initialLat != 0.0) ? widget.initialLat : 18.520430;
    _currentLng = (widget.initialLng != 0.0) ? widget.initialLng : 73.856740;

    _searchController = TextEditingController();

    if (widget.initialAddress != null && widget.initialAddress!.trim().isNotEmpty) {
      _addressController = TextEditingController(text: widget.initialAddress!.trim());
    } else {
      _addressController = TextEditingController(text: 'Fetching address...');
      _fetchAddressForCoordinates(_currentLat, _currentLng);
    }
  }

  @override
  void dispose() {
    _searchDebounceTimer?.cancel();
    _mapController?.dispose();
    _addressController.dispose();
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  Future<void> _fetchAddressForCoordinates(double lat, double lng) async {
    final requestId = ++_reverseGeocodeId;
    setState(() => _isResolvingAddress = true);

    final address = await GeocodingService.reverseGeocode(lat, lng);

    if (mounted && requestId == _reverseGeocodeId) {
      setState(() {
        _isResolvingAddress = false;
        _addressController.text = address;
      });
    }
  }

  void _updateLocation(double lat, double lng) {
    setState(() {
      _currentLat = lat;
      _currentLng = lng;
      _showSearchResults = false;
    });
    _mapController?.animateCamera(
      CameraUpdate.newLatLng(LatLng(lat, lng)),
    );
    _fetchAddressForCoordinates(lat, lng);
  }

  Future<void> _useCurrentLocation() async {
    final loc = await LocationService.getCurrentLocation();
    final lat = loc.isSuccess ? loc.latitude : 18.520430;
    final lng = loc.isSuccess ? loc.longitude : 73.856740;
    _updateLocation(lat, lng);
    _mapController?.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(target: LatLng(lat, lng), zoom: 16.0),
      ),
    );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.msgGpsCaptured)),
      );
    }
  }

  void _onSearchQueryChanged(String query) {
    _searchDebounceTimer?.cancel();
    final q = query.trim();
    if (q.isEmpty) {
      setState(() {
        _searchResults = [];
        _showSearchResults = false;
        _isSearching = false;
      });
      return;
    }

    setState(() => _isSearching = true);
    _searchDebounceTimer = Timer(const Duration(milliseconds: 350), () async {
      final results = await GeocodingService.searchPlaces(q);
      if (mounted) {
        setState(() {
          _searchResults = results;
          _showSearchResults = true;
          _isSearching = false;
        });
      }
    });
  }

  void _selectSearchResult(GeocodedPlace place) {
    setState(() {
      _currentLat = place.latitude;
      _currentLng = place.longitude;
      _searchController.text = place.displayName;
      _addressController.text = place.displayName;
      _showSearchResults = false;
      _isResolvingAddress = false;
    });

    _searchFocusNode.unfocus();
    _mapController?.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(target: LatLng(place.latitude, place.longitude), zoom: 15.5),
      ),
    );
  }

  void _clearSearch() {
    setState(() {
      _searchController.clear();
      _searchResults = [];
      _showSearchResults = false;
      _isSearching = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      height: MediaQuery.of(context).size.height * 0.88,
      margin: EdgeInsets.only(bottom: keyboardHeight),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Drag Handle
          const SizedBox(height: 10),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: const Color(0xFFE2E8F0),
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.primary50,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.map_outlined, color: AppColors.primary700, size: 20),
                    ),
                    const SizedBox(width: 10),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Google Maps Location Picker',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.ink),
                        ),
                        Text(
                          'Tap on map, search place, or drag pin',
                          style: TextStyle(fontSize: 11, color: AppColors.inkSecondary),
                        ),
                      ],
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: AppColors.inkSecondary),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.line),

          // Interactive Google Map Canvas Area
          Expanded(
            child: Stack(
              children: [
                GoogleMap(
                  initialCameraPosition: CameraPosition(
                    target: LatLng(_currentLat, _currentLng),
                    zoom: 15.0,
                  ),
                  mapType: _selectedMapType == 1
                      ? MapType.satellite
                      : (_selectedMapType == 2 ? MapType.terrain : MapType.normal),
                  gestureRecognizers: <Factory<OneSequenceGestureRecognizer>>{
                    Factory<OneSequenceGestureRecognizer>(
                      () => EagerGestureRecognizer(),
                    ),
                  },
                  onMapCreated: (controller) => _mapController = controller,
                  onTap: (latLng) => _updateLocation(latLng.latitude, latLng.longitude),
                  markers: {
                    Marker(
                      markerId: const MarkerId('modal_picker_marker'),
                      position: LatLng(_currentLat, _currentLng),
                      draggable: true,
                      onDragEnd: (pos) => _updateLocation(pos.latitude, pos.longitude),
                      infoWindow: InfoWindow(
                        title: 'Selected Site Location',
                        snippet: _addressController.text,
                      ),
                    ),
                  },
                  myLocationEnabled: false,
                  myLocationButtonEnabled: false,
                  zoomControlsEnabled: false,
                ),

                // Top Floating Coordinates Badge
                Positioned(
                  top: _showSearchResults ? 270 : 66,
                  left: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.ink.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4)],
                    ),
                    child: Text(
                      '${_currentLat.toStringAsFixed(5)}, ${_currentLng.toStringAsFixed(5)}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ),
                ),

                // Map Overlay: Search Location Input & Live Suggestions
                Positioned(
                  top: 10,
                  left: 12,
                  right: 12,
                  child: Column(
                    children: [
                      // Search Input Box
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 2))],
                        ),
                        child: TextField(
                          controller: _searchController,
                          focusNode: _searchFocusNode,
                          onChanged: _onSearchQueryChanged,
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.ink),
                          decoration: InputDecoration(
                            hintText: 'Search city, landmark, project site...',
                            hintStyle: const TextStyle(fontSize: 12, color: AppColors.inkSecondary),
                            prefixIcon: _isSearching
                                ? const Padding(
                                    padding: EdgeInsets.all(12),
                                    child: SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary700),
                                    ),
                                  )
                                : const Icon(Icons.search, color: AppColors.primary700, size: 20),
                            suffixIcon: _searchController.text.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(Icons.close, size: 18, color: AppColors.inkSecondary),
                                    onPressed: _clearSearch,
                                  )
                                : null,
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          ),
                        ),
                      ),

                      // Live Search Suggestions Dropdown Overlay
                      if (_showSearchResults && _searchResults.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Container(
                          constraints: const BoxConstraints(maxHeight: 220),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.line),
                            boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 4))],
                          ),
                          child: ListView.separated(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            shrinkWrap: true,
                            itemCount: _searchResults.length,
                            separatorBuilder: (ctx, i) => const Divider(height: 1, color: Color(0xFFF1F5F9)),
                            itemBuilder: (ctx, index) {
                              final item = _searchResults[index];
                              return ListTile(
                                dense: true,
                                visualDensity: VisualDensity.compact,
                                leading: Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: AppColors.primary50,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(Icons.location_on, color: AppColors.primary700, size: 18),
                                ),
                                title: Text(
                                  item.displayName,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.ink),
                                ),
                                subtitle: Text(
                                  'Coordinates: ${item.latitude.toStringAsFixed(4)}, ${item.longitude.toStringAsFixed(4)}',
                                  style: const TextStyle(fontSize: 10, color: AppColors.inkSecondary),
                                ),
                                onTap: () => _selectSearchResult(item),
                              );
                            },
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                // Map Layer Controls (Satellite vs Map vs Terrain)
                Positioned(
                  top: _showSearchResults ? 270 : 66,
                  right: 12,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6)],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildMapTypePill(0, 'Map'),
                        const SizedBox(width: 4),
                        _buildMapTypePill(1, 'Satellite'),
                        const SizedBox(width: 4),
                        _buildMapTypePill(2, 'Terrain'),
                      ],
                    ),
                  ),
                ),

                // My GPS Button
                Positioned(
                  right: 12,
                  bottom: 12,
                  child: FloatingActionButton.small(
                    heroTag: 'modal_gps_btn',
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.primary700,
                    onPressed: _useCurrentLocation,
                    child: const Icon(Icons.my_location),
                  ),
                ),
              ],
            ),
          ),

          // Live Reverse Geocoded Address Preview & Confirmation
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: AppColors.line)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text(
                      'Selected Address / Landmark',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.inkSecondary),
                    ),
                    if (_isResolvingAddress) ...[
                      const SizedBox(width: 8),
                      const SizedBox(
                        width: 12,
                        height: 12,
                        child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary700),
                      ),
                      const SizedBox(width: 4),
                      const Text(
                        'Fetching address...',
                        style: TextStyle(fontSize: 11, color: AppColors.primary700, fontStyle: FontStyle.italic),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _addressController,
                  readOnly: true,
                  maxLines: 2,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.ink),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: const Color(0xFFF8FAFC),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.line)),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.line)),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.primary700)),
                  ),
                ),
                const SizedBox(height: 14),

                // Confirm Button
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary700,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: const Icon(Icons.check_circle_outline, size: 20),
                    label: const Text('Confirm Location & Address', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                    onPressed: () {
                      final result = LocationPickerResult(
                        latitude: _currentLat,
                        longitude: _currentLng,
                        address: _addressController.text.trim(),
                      );
                      Navigator.of(context).pop(result);
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMapTypePill(int index, String label) {
    final isSelected = _selectedMapType == index;
    return InkWell(
      onTap: () => setState(() => _selectedMapType = index),
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary700 : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: isSelected ? Colors.white : AppColors.inkSecondary,
          ),
        ),
      ),
    );
  }
}
