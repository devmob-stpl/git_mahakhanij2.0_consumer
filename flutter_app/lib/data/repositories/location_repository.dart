import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/network/api_endpoints.dart';
import '../../core/network/dio_client.dart';
import '../../core/network/network_checker.dart';
import '../../core/network/release_json.dart';
import '../../core/utils/api_error_localizer.dart';
import '../../domain/location_models.dart';

final locationRepositoryProvider = Provider<LocationRepository>((ref) {
  return LocationRepositoryImpl();
});

abstract class LocationRepository {
  Future<List<StateModel>> getStates();
  Future<List<DistrictModel>> getDistricts([int stateId = 1]);
  Future<List<TalukaModel>> getTalukas(int districtId);
  Future<CensusVillageTownApiResponse> getCensusVillageTownDetails({
    required int districtId,
    required int talukaId,
    required bool isTown,
    int userId = 0,
    int plotId = 0,
  });
  Future<List<VillageCityModel>> getVillageCities({
    required int districtId,
    required int talukaId,
    required bool isTown,
    int userId = 0,
    int plotId = 0,
  });
  Future<({String districtName, String talukaName, String villageName})> resolveLocationNames({
    required int? districtId,
    required int? talukaId,
    required int? censusId,
    required bool isTown,
    int userId = 0,
    int plotId = 0,
  });
}

class LocationRepositoryImpl implements LocationRepository {
  final Dio _dio;

  LocationRepositoryImpl({Dio? dio})
      : _dio = dio ??
            DioClient.createDio(
              options: BaseOptions(
                connectTimeout: const Duration(seconds: 15),
                receiveTimeout: const Duration(seconds: 15),
              ),
            );

  List<StateModel>? _cachedStates;
  final Map<int, List<DistrictModel>> _cachedDistricts = {};
  final Map<int, List<TalukaModel>> _cachedTalukas = {};
  final Map<String, CensusVillageTownApiResponse> _cachedCensusResponses = {};

  @override
  Future<List<StateModel>> getStates() async {
    if (_cachedStates != null && _cachedStates!.isNotEmpty) {
      return _cachedStates!;
    }

    if (!await NetworkChecker.checkOrNotify()) {
      return [];
    }

    try {
      final url = ApiEndpoints.getStatesUrl;
      final response = await _dio.get(url);
      final data = asResponseMap(response.data);

      if (data != null && data['responseData'] is List) {
        final list = (data['responseData'] as List)
            .map((item) => StateModel.fromJson(item as Map<String, dynamic>))
            .where((s) => s.state.trim().isNotEmpty)
            .toList();
        
        list.sort((a, b) => a.state.compareTo(b.state));
        _cachedStates = list;
        return _cachedStates!;
      }
    } catch (_) {
    }
    
    return [];
  }

  @override
  Future<List<DistrictModel>> getDistricts([int stateId = 1]) async {
    if (_cachedDistricts.containsKey(stateId) && _cachedDistricts[stateId]!.isNotEmpty) {
      return _cachedDistricts[stateId]!;
    }

    if (!await NetworkChecker.checkOrNotify()) {
      return [];
    }

    try {
      final url = ApiEndpoints.getDistrictsUrl(stateId);
      final response = await _dio.get(url);
      final data = asResponseMap(response.data);

      if (data != null && data['responseData'] is List) {
        final list = (data['responseData'] as List)
            .map((item) => DistrictModel.fromJson(Map<String, dynamic>.from(item as Map)))
            .where((d) => d.district.trim().isNotEmpty)
            .toList();
        
        list.sort((a, b) => a.district.compareTo(b.district));
        _cachedDistricts[stateId] = list;
        return _cachedDistricts[stateId]!;
      }
    } catch (_) {
    }

    return [];
  }

  @override
  Future<List<TalukaModel>> getTalukas(int districtId) async {
    if (_cachedTalukas.containsKey(districtId)) {
      return _cachedTalukas[districtId]!;
    }

    if (!await NetworkChecker.checkOrNotify()) {
      return [];
    }

    try {
      final url = ApiEndpoints.getTalukasUrl(districtId);
      final response = await _dio.get(url);
      final data = asResponseMap(response.data);

      if (data != null && data['responseData'] is List) {
        final list = (data['responseData'] as List)
            .map((item) => TalukaModel.fromJson(Map<String, dynamic>.from(item as Map)))
            .where((t) => t.taluka.trim().isNotEmpty)
            .toList();

        list.sort((a, b) => a.taluka.compareTo(b.taluka));
        _cachedTalukas[districtId] = list;
        return list;
      }
    } catch (_) {
    }

    return [];
  }

  @override
  Future<CensusVillageTownApiResponse> getCensusVillageTownDetails({
    required int districtId,
    required int talukaId,
    required bool isTown,
    int userId = 0,
    int plotId = 0,
  }) async {
    final cacheKey = '$userId-$districtId-$talukaId-${isTown ? 1 : 0}-$plotId';
    if (_cachedCensusResponses.containsKey(cacheKey)) {
      return _cachedCensusResponses[cacheKey]!;
    }

    if (!await NetworkChecker.checkOrNotify()) {
      return CensusVillageTownApiResponse(
        statusCode: 'NoInternet',
        statusMessage: ApiErrorLocalizer.currentLocalizations.noInternetConnection,
      );
    }

    try {
      final url = ApiEndpoints.getCensusDataUrl(
        districtId: districtId,
        talukaId: talukaId,
        isTown: isTown,
        userId: userId,
        plotId: plotId,
      );
      final response = await _dio.get(url);
      final map = asResponseMap(response.data);

      if (map != null) {
        final parsed = CensusVillageTownApiResponse.fromJson(map);
        if (parsed.isSuccess && parsed.responseData != null) {
          final sortedTowns = List<VillageCityModel>.from(parsed.responseData!.townList)
            ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
          final sortedVillages = List<VillageCityModel>.from(parsed.responseData!.villageList)
            ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

          final normalizedResponse = CensusVillageTownApiResponse(
            statusCode: parsed.statusCode,
            statusMessage: ApiErrorLocalizer.localizeCurrent(
              parsed.statusMessage,
              defaultMessage: parsed.statusMessage,
            ),
            responseData: CensusVillageTownResponseData(
              townList: sortedTowns,
              villageList: sortedVillages,
              receiverPlotList: parsed.responseData!.receiverPlotList,
            ),
          );
          _cachedCensusResponses[cacheKey] = normalizedResponse;
          return normalizedResponse;
        }

        return CensusVillageTownApiResponse(
          statusCode: parsed.statusCode,
          statusMessage: ApiErrorLocalizer.localizeCurrent(
            parsed.statusMessage,
            defaultMessage: ApiErrorLocalizer.currentLocalizations.somethingWentWrong,
          ),
        );
      }

      return CensusVillageTownApiResponse(
        statusCode: '500',
        statusMessage: ApiErrorLocalizer.currentLocalizations.invalidResponseFromServer,
      );
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.connectionTimeout) {
        NetworkChecker.showOfflineMessage();
        return CensusVillageTownApiResponse(
          statusCode: 'NoInternet',
          statusMessage: ApiErrorLocalizer.currentLocalizations.noInternetConnection,
        );
      }
      if (e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.sendTimeout) {
        return CensusVillageTownApiResponse(
          statusCode: '408',
          statusMessage: ApiErrorLocalizer.currentLocalizations.connectionTimeout,
        );
      }
      if (e.response?.data != null) {
        try {
          final errData = asResponseMap(e.response!.data);
          if (errData != null) {
            final parsed = CensusVillageTownApiResponse.fromJson(errData);
            return CensusVillageTownApiResponse(
              statusCode: parsed.statusCode,
              statusMessage: ApiErrorLocalizer.localizeCurrent(
                parsed.statusMessage,
                defaultMessage: ApiErrorLocalizer.currentLocalizations.somethingWentWrong,
              ),
            );
          }
        } catch (_) {}
      }
      return CensusVillageTownApiResponse(
        statusCode: e.response?.statusCode?.toString() ?? '500',
        statusMessage: ApiErrorLocalizer.currentLocalizations.serverErrorTryAgain,
      );
    } catch (_) {
      return CensusVillageTownApiResponse(
        statusCode: '500',
        statusMessage: ApiErrorLocalizer.currentLocalizations.somethingWentWrong,
      );
    }
  }

  @override
  Future<List<VillageCityModel>> getVillageCities({
    required int districtId,
    required int talukaId,
    required bool isTown,
    int userId = 0,
    int plotId = 0,
  }) async {
    final response = await getCensusVillageTownDetails(
      districtId: districtId,
      talukaId: talukaId,
      isTown: isTown,
      userId: userId,
      plotId: plotId,
    );
    if (response.isSuccess) {
      return response.itemsForMode(isTown: isTown);
    }
    return [];
  }

  @override
  Future<({String districtName, String talukaName, String villageName})> resolveLocationNames({
    required int? districtId,
    required int? talukaId,
    required int? censusId,
    required bool isTown,
    int userId = 0,
    int plotId = 0,
  }) async {
    String districtName = '';
    String talukaName = '';
    String villageName = '';

    if (districtId != null && districtId > 0) {
      final districts = await getDistricts();
      final match = districts.firstWhere(
        (d) => d.id == districtId,
        orElse: () => DistrictModel(id: districtId, district: 'District #$districtId', stateId: 1),
      );
      districtName = match.district;
    }

    if (districtId != null && districtId > 0 && talukaId != null && talukaId > 0) {
      final talukas = await getTalukas(districtId);
      final match = talukas.firstWhere(
        (t) => t.id == talukaId,
        orElse: () => TalukaModel(id: talukaId, taluka: 'Taluka #$talukaId', districtId: districtId),
      );
      talukaName = match.taluka;
    }

    final resolvedTalukaId = isTown ? (talukaId ?? 0) : (talukaId ?? 0);
    if (districtId != null &&
        districtId > 0 &&
        (isTown || resolvedTalukaId > 0) &&
        censusId != null &&
        censusId > 0) {
      final villages = await getVillageCities(
        districtId: districtId,
        talukaId: resolvedTalukaId,
        isTown: isTown,
        userId: userId,
        plotId: plotId,
      );
      final match = villages.firstWhere(
        (v) => v.id == censusId,
        orElse: () => VillageCityModel(
          id: censusId,
          name: 'Village/Town #$censusId',
          districtId: districtId,
          talukaId: resolvedTalukaId,
          isTown: isTown,
        ),
      );
      villageName = match.name;
    }

    return (
      districtName: districtName,
      talukaName: talukaName,
      villageName: villageName,
    );
  }

}
