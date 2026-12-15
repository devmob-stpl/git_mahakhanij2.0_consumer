class DistrictModel {
  final int id;
  final String district;
  final String? mDistrict;
  final int? stateId;
  final int? distCode;

  const DistrictModel({
    required this.id,
    required this.district,
    this.mDistrict,
    this.stateId,
    this.distCode,
  });

  factory DistrictModel.fromJson(Map<String, dynamic> json) {
    return DistrictModel(
      id: json['id'] is int ? json['id'] as int : int.tryParse(json['id']?.toString() ?? '') ?? 0,
      district: json['district']?.toString() ?? '',
      mDistrict: json['m_District']?.toString(),
      stateId: json['stateId'] is int ? json['stateId'] as int : int.tryParse(json['stateId']?.toString() ?? ''),
      distCode: json['distCode'] is int ? json['distCode'] as int : int.tryParse(json['distCode']?.toString() ?? ''),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'district': district,
    'm_District': mDistrict,
    'stateId': stateId,
    'distCode': distCode,
  };
}

class TalukaModel {
  final int id;
  final String taluka;
  final int districtId;
  final String? mTaluka;

  const TalukaModel({
    required this.id,
    required this.taluka,
    required this.districtId,
    this.mTaluka,
  });

  factory TalukaModel.fromJson(Map<String, dynamic> json) {
    return TalukaModel(
      id: json['id'] is int ? json['id'] as int : int.tryParse(json['id']?.toString() ?? '') ?? 0,
      taluka: json['taluka']?.toString() ?? '',
      districtId: json['districtID'] is int
          ? json['districtID'] as int
          : (json['districtId'] is int ? json['districtId'] as int : int.tryParse(json['districtID']?.toString() ?? json['districtId']?.toString() ?? '') ?? 0),
      mTaluka: json['m_Taluka']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'taluka': taluka,
    'districtID': districtId,
    'm_Taluka': mTaluka,
  };
}

class VillageCityModel {
  final int id;
  final String name;
  final int districtId;
  final int talukaId;
  final bool isTown;
  final String? tvCode;
  final String? updatedDate;

  const VillageCityModel({
    required this.id,
    required this.name,
    required this.districtId,
    required this.talukaId,
    required this.isTown,
    this.tvCode,
    this.updatedDate,
  });

  factory VillageCityModel.fromJson(
    Map<String, dynamic> json, {
    bool? isTownOverride,
  }) {
    return VillageCityModel(
      id: (json['id'] ?? json['Id']) is int
          ? (json['id'] ?? json['Id']) as int
          : int.tryParse((json['id'] ?? json['Id'])?.toString() ?? '') ?? 0,
      name: (json['name'] ?? json['Name'])?.toString() ?? '',
      districtId: (json['districtId'] ?? json['DistrictId']) is int
          ? (json['districtId'] ?? json['DistrictId']) as int
          : int.tryParse(
                  (json['districtId'] ?? json['DistrictId'])?.toString() ??
                      '',
                ) ??
              0,
      talukaId: (json['talukaId'] ?? json['TalukaId']) is int
          ? (json['talukaId'] ?? json['TalukaId']) as int
          : int.tryParse(
                  (json['talukaId'] ?? json['TalukaId'])?.toString() ?? '',
                ) ??
              0,
      isTown: isTownOverride ??
          ((json['isTown'] ?? json['IsTown']) == true ||
              (json['isTown'] ?? json['IsTown'])?.toString().toLowerCase() ==
                  'true' ||
              (json['isTown'] ?? json['IsTown']) == 1),
      tvCode: json['tvCode']?.toString(),
      updatedDate: json['updatedDate']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'districtId': districtId,
        'talukaId': talukaId,
        'isTown': isTown,
        if (tvCode != null) 'tvCode': tvCode,
        if (updatedDate != null) 'updatedDate': updatedDate,
      };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is VillageCityModel &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          isTown == other.isTown;

  @override
  int get hashCode => Object.hash(id, isTown);
}

class CensusVillageTownResponseData {
  final List<VillageCityModel> townList;
  final List<VillageCityModel> villageList;
  final List<Map<String, dynamic>> receiverPlotList;

  const CensusVillageTownResponseData({
    this.townList = const [],
    this.villageList = const [],
    this.receiverPlotList = const [],
  });

  factory CensusVillageTownResponseData.fromJson(Map<String, dynamic> json) {
    List<VillageCityModel> parseItems(dynamic raw, bool isTown) {
      if (raw is! List) return const [];
      return raw
          .whereType<Map>()
          .map(
            (item) => VillageCityModel.fromJson(
              Map<String, dynamic>.from(item),
              isTownOverride: isTown,
            ),
          )
          .where((v) => v.id > 0 && v.name.trim().isNotEmpty)
          .toList();
    }

    final rawPlots = json['receiverPlotList'];
    final plots = rawPlots is List
        ? rawPlots
            .whereType<Map>()
            .map((item) => Map<String, dynamic>.from(item))
            .toList()
        : const <Map<String, dynamic>>[];

    return CensusVillageTownResponseData(
      townList: parseItems(json['townList'], true),
      villageList: parseItems(json['villageList'], false),
      receiverPlotList: plots,
    );
  }
}

class CensusVillageTownApiResponse {
  final String statusCode;
  final String statusMessage;
  final CensusVillageTownResponseData? responseData;

  const CensusVillageTownApiResponse({
    required this.statusCode,
    required this.statusMessage,
    this.responseData,
  });

  bool get isSuccess => statusCode == '200' || statusCode == '200.0';

  List<VillageCityModel> itemsForMode({required bool isTown}) {
    final data = responseData;
    if (data == null) return const [];
    return isTown ? data.townList : data.villageList;
  }

  factory CensusVillageTownApiResponse.fromJson(Map<String, dynamic> json) {
    final rawData = json['responseData'];
    CensusVillageTownResponseData? parsedData;
    if (rawData is Map) {
      parsedData = CensusVillageTownResponseData.fromJson(
        Map<String, dynamic>.from(rawData),
      );
    }

    return CensusVillageTownApiResponse(
      statusCode: json['statusCode']?.toString() ?? '500',
      statusMessage: json['statusMessage']?.toString() ?? '',
      responseData: parsedData,
    );
  }
}

class StateModel {
  final int id;
  final String state;
  final int stateCode;

  const StateModel({
    required this.id,
    required this.state,
    required this.stateCode,
  });

  factory StateModel.fromJson(Map<String, dynamic> json) {
    return StateModel(
      id: json['id'] is int ? json['id'] as int : int.tryParse(json['id']?.toString() ?? '') ?? 0,
      state: json['state']?.toString() ?? '',
      stateCode: json['stateCode'] is int ? json['stateCode'] as int : int.tryParse(json['stateCode']?.toString() ?? '') ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'state': state,
    'stateCode': stateCode,
  };
}
