import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class GeocodedPlace {
  final String displayName;
  final double latitude;
  final double longitude;
  final String? pincode;

  const GeocodedPlace({
    required this.displayName,
    required this.latitude,
    required this.longitude,
    this.pincode,
  });
}

/// Service that performs dynamic reverse geocoding and place searching
/// for map coordinates without relying on hardcoded addresses or preset locations.
class GeocodingService {
  GeocodingService._();

  static final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 6),
      receiveTimeout: const Duration(seconds: 6),
      headers: {
        'User-Agent': 'MahakhanijConsumerApp/2.0 (mahakhanij.gov.in)',
        'Accept': 'application/json',
      },
    ),
  );

  static final Map<String, String> _reverseCache = {};
  static final Map<String, List<GeocodedPlace>> _searchCache = {};

  /// Test override hook for unit and widget tests
  @visibleForTesting
  static Future<String> Function(double lat, double lng)? testOverrideReverseGeocode;

  @visibleForTesting
  static Future<List<GeocodedPlace>> Function(String query)? testOverrideSearchPlaces;

  /// Fetches the real-world address corresponding to the given coordinates ([latitude], [longitude]).
  static Future<String> reverseGeocode(double latitude, double longitude) async {
    if (testOverrideReverseGeocode != null) {
      return testOverrideReverseGeocode!(latitude, longitude);
    }

    final cacheKey = '${latitude.toStringAsFixed(4)},${longitude.toStringAsFixed(4)}';
    if (_reverseCache.containsKey(cacheKey)) {
      return _reverseCache[cacheKey]!;
    }

    // 1. Try OpenStreetMap Nominatim Reverse Geocoding
    try {
      final url = 'https://nominatim.openstreetmap.org/reverse?format=jsonv2&lat=$latitude&lon=$longitude';
      final response = await _dio.get(url);
      if (response.statusCode == 200 && response.data != null) {
        final data = response.data is Map ? response.data as Map : null;
        if (data != null) {
          final displayName = data['display_name']?.toString();
          if (displayName != null && displayName.trim().isNotEmpty) {
            final cleaned = _formatDisplayName(displayName, data['address'] as Map?);
            _reverseCache[cacheKey] = cleaned;
            return cleaned;
          }
        }
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[GeocodingService] Nominatim failed: $e. Falling back to secondary service.');
      }
    }

    // 2. Secondary Fallback: BigDataCloud Reverse Geocoding API
    try {
      final url = 'https://api.bigdatacloud.net/data/reverse-geocode-client?latitude=$latitude&longitude=$longitude&localityLanguage=en';
      final response = await _dio.get(url);
      if (response.statusCode == 200 && response.data != null) {
        final data = response.data is Map ? response.data as Map : null;
        if (data != null) {
          final parts = <String>[];
          final locality = data['locality']?.toString();
          final city = data['city']?.toString();
          final subdistrict = data['localityInfo']?['administrative'] is List
              ? _findAdminName(data['localityInfo']['administrative'], 3)
              : null;
          final state = data['principalSubdivision']?.toString();
          final postcode = data['postcode']?.toString();

          if (locality != null && locality.isNotEmpty) parts.add(locality);
          if (subdistrict != null && subdistrict.isNotEmpty && subdistrict != locality) parts.add(subdistrict);
          if (city != null && city.isNotEmpty && city != locality && city != subdistrict) parts.add(city);
          if (state != null && state.isNotEmpty) parts.add(state);
          if (postcode != null && postcode.isNotEmpty) parts.add(postcode);

          if (parts.isNotEmpty) {
            final formatted = parts.join(', ');
            _reverseCache[cacheKey] = formatted;
            return formatted;
          }
        }
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[GeocodingService] Secondary reverse geocode failed: $e');
      }
    }

    // 3. Fallback when network is offline: Coordinate representation
    final fallback = 'Location (${latitude.toStringAsFixed(5)}, ${longitude.toStringAsFixed(5)})';
    _reverseCache[cacheKey] = fallback;
    return fallback;
  }

  /// Searches for real places matching [query] using live forward geocoding.
  static Future<List<GeocodedPlace>> searchPlaces(String query) async {
    final cleanQuery = query.trim();
    if (cleanQuery.isEmpty) return [];

    if (testOverrideSearchPlaces != null) {
      return testOverrideSearchPlaces!(cleanQuery);
    }

    final cacheKey = cleanQuery.toLowerCase();
    if (_searchCache.containsKey(cacheKey)) {
      return _searchCache[cacheKey]!;
    }

    try {
      final encoded = Uri.encodeComponent(cleanQuery);
      final url = 'https://nominatim.openstreetmap.org/search?format=jsonv2&q=$encoded&countrycodes=in&limit=8';
      final response = await _dio.get(url);
      if (response.statusCode == 200 && response.data is List) {
        final list = response.data as List;
        final results = <GeocodedPlace>[];
        for (final item in list) {
          if (item is Map) {
            final lat = double.tryParse(item['lat']?.toString() ?? '');
            final lon = double.tryParse(item['lon']?.toString() ?? '');
            final name = item['display_name']?.toString() ?? '';
            if (lat != null && lon != null && name.isNotEmpty) {
              results.add(GeocodedPlace(
                displayName: name,
                latitude: lat,
                longitude: lon,
              ));
            }
          }
        }
        _searchCache[cacheKey] = results;
        return results;
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[GeocodingService] searchPlaces error: $e');
      }
    }

    return [];
  }

  static String _formatDisplayName(String raw, Map? address) {
    if (address != null) {
      final parts = <String>[];
      final road = address['road'] ?? address['pedestrian'] ?? address['suburb'];
      final neighbourhood = address['neighbourhood'] ?? address['residential'];
      final city = address['city'] ?? address['town'] ?? address['village'] ?? address['municipality'];
      final subdistrict = address['county'] ?? address['subdistrict'];
      final district = address['state_district'] ?? address['district'];
      final state = address['state'];
      final postcode = address['postcode'];

      if (road != null && road.toString().isNotEmpty) parts.add(road.toString());
      if (neighbourhood != null && neighbourhood.toString().isNotEmpty && neighbourhood != road) parts.add(neighbourhood.toString());
      if (city != null && city.toString().isNotEmpty) parts.add(city.toString());
      if (subdistrict != null && subdistrict.toString().isNotEmpty && subdistrict != city) parts.add(subdistrict.toString());
      if (district != null && district.toString().isNotEmpty && district != city && district != subdistrict) parts.add(district.toString());
      if (state != null && state.toString().isNotEmpty) parts.add(state.toString());
      if (postcode != null && postcode.toString().isNotEmpty) parts.add(postcode.toString());

      if (parts.isNotEmpty) {
        return parts.join(', ');
      }
    }

    // Strip country suffix if redundant
    String cleaned = raw;
    if (cleaned.endsWith(', India')) {
      cleaned = cleaned.substring(0, cleaned.length - 7);
    }
    return cleaned;
  }

  static String? _findAdminName(List list, int order) {
    for (final item in list) {
      if (item is Map && item['adminLevel'] == order) {
        return item['name']?.toString();
      }
    }
    return null;
  }
}
