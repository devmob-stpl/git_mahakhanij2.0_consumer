class ConsumerProjectDocument {
  final int id;
  final String entity;
  final int refId;
  final int docTypeId;
  final String docType;
  final String docNo;
  final String docPath;
  final String filename;
  final int createdBy;
  final String createdDate;
  final bool isDeleted;
  final int modifiedBy;
  final String modifiedDate;
  final String documentDate;
  final String remark;

  const ConsumerProjectDocument({
    required this.id,
    required this.entity,
    required this.refId,
    required this.docTypeId,
    required this.docType,
    required this.docNo,
    required this.docPath,
    required this.filename,
    required this.createdBy,
    required this.createdDate,
    required this.isDeleted,
    required this.modifiedBy,
    required this.modifiedDate,
    required this.documentDate,
    required this.remark,
  });

  factory ConsumerProjectDocument.fromJson(Map<String, dynamic> json) {
    return ConsumerProjectDocument(
      id: json['id'] is int ? json['id'] as int : int.tryParse(json['id']?.toString() ?? '') ?? 0,
      entity: json['entity']?.toString() ?? '',
      refId: json['refId'] is int ? json['refId'] as int : int.tryParse(json['refId']?.toString() ?? '') ?? 0,
      docTypeId: json['docTypeId'] is int ? json['docTypeId'] as int : int.tryParse(json['docTypeId']?.toString() ?? '') ?? 0,
      docType: json['docType']?.toString() ?? '',
      docNo: json['docNo']?.toString() ?? '',
      docPath: json['docPath']?.toString() ?? '',
      filename: json['filename']?.toString() ?? '',
      createdBy: json['createdBy'] is int ? json['createdBy'] as int : int.tryParse(json['createdBy']?.toString() ?? '') ?? 0,
      createdDate: json['createdDate']?.toString() ?? '',
      isDeleted: json['isDeleted'] == true || json['isDeleted']?.toString().toLowerCase() == 'true',
      modifiedBy: json['modifiedBy'] is int ? json['modifiedBy'] as int : int.tryParse(json['modifiedBy']?.toString() ?? '') ?? 0,
      modifiedDate: json['modifiedDate']?.toString() ?? '',
      documentDate: json['documentDate']?.toString() ?? '',
      remark: json['remark']?.toString() ?? '',
    );
  }
}

class ConsumerProjectItem {
  final int rowNumber;
  final int id;
  final int departmentId;
  final String? departmentName;
  final int organizationId;
  final String? organizationName;
  final String projectCode;
  final String name;
  final String projectAddress;
  final String contractorName;
  final String contractorMobileNo;
  final double latitude;
  final double longitude;
  final String projectLocation;
  final double estimatedQuantityInTon;
  final int projectTypeId;
  final String? projectType;
  final bool isDepartmentProject;
  final String? departmentProject;
  final int stateId;
  final String? state;
  final int divisionId;
  final String? division;
  final int districtId;
  final String? district;
  final int talukaId;
  final String? taluka;
  final int censusId;
  final String? village;
  final int officeId;
  final String? officeName;
  final int categoryId;
  final String? projectCategory;
  final int consumerId;
  final String? consumerName;
  final String aadharCardNo;
  final int isEditable;
  final String? gutNo;
  final String? workOrderNo;
  final int createdBy;
  final String? flag;
  final int isCompleted;
  final int status;
  final String? remark;
  final double approvedQuantity;
  final List<ConsumerProjectDocument> getDocument;

  const ConsumerProjectItem({
    this.rowNumber = 0,
    required this.id,
    this.departmentId = 0,
    this.departmentName,
    this.organizationId = 0,
    this.organizationName,
    this.projectCode = '',
    required this.name,
    this.projectAddress = '',
    this.contractorName = '',
    this.contractorMobileNo = '',
    this.latitude = 0.0,
    this.longitude = 0.0,
    this.projectLocation = '',
    this.estimatedQuantityInTon = 0.0,
    this.projectTypeId = 0,
    this.projectType,
    this.isDepartmentProject = false,
    this.departmentProject,
    this.stateId = 0,
    this.state,
    this.divisionId = 0,
    this.division,
    this.districtId = 0,
    this.district,
    this.talukaId = 0,
    this.taluka,
    this.censusId = 0,
    this.village,
    this.officeId = 0,
    this.officeName,
    this.categoryId = 0,
    this.projectCategory,
    this.consumerId = 0,
    this.consumerName,
    this.aadharCardNo = '',
    this.isEditable = 0,
    this.gutNo,
    this.workOrderNo,
    this.createdBy = 0,
    this.flag,
    this.isCompleted = 0,
    this.status = 0,
    this.remark,
    this.approvedQuantity = 0.0,
    this.getDocument = const [],
  });

  String get projectName => name;

  factory ConsumerProjectItem.fromJson(Map<String, dynamic> json) {
    List<ConsumerProjectDocument> docs = [];
    final rawDocs = json['insertDocuments'] ?? json['getDocument'];
    if (rawDocs != null && rawDocs is List) {
      docs = rawDocs
          .whereType<Map<String, dynamic>>()
          .map((d) => ConsumerProjectDocument.fromJson(d))
          .toList();
    }

    // Determine projectTypeId and projectType string
    int pTypeId = 0;
    String? pType;
    if (json['projectTypeId'] is int) {
      pTypeId = json['projectTypeId'] as int;
    } else if (json['projectTypeId'] != null) {
      pTypeId = int.tryParse(json['projectTypeId'].toString()) ?? 0;
    } else if (json['projectType'] is int) {
      pTypeId = json['projectType'] as int;
    } else if (json['projectType'] != null && int.tryParse(json['projectType'].toString()) != null) {
      pTypeId = int.tryParse(json['projectType'].toString()) ?? 0;
    }

    if (json['projectType'] is String && int.tryParse(json['projectType'].toString()) == null) {
      pType = json['projectType'] as String;
    } else if (json['projectTypeName'] != null) {
      pType = json['projectTypeName']?.toString();
    } else if (pTypeId == 1) {
      pType = 'Government';
    } else if (pTypeId == 0 && (json.containsKey('projectType') || json.containsKey('projectTypeId'))) {
      pType = 'Private';
    }

    return ConsumerProjectItem(
      rowNumber: json['rowNumber'] is int
          ? json['rowNumber'] as int
          : int.tryParse(json['rowNumber']?.toString() ?? '') ?? 0,
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id']?.toString() ?? '') ?? 0,
      departmentId: json['departmentId'] is int
          ? json['departmentId'] as int
          : int.tryParse(json['departmentId']?.toString() ?? '') ?? 0,
      departmentName: json['departmentName']?.toString(),
      organizationId: json['organizationId'] is int
          ? json['organizationId'] as int
          : int.tryParse(json['organizationId']?.toString() ?? '') ?? 0,
      organizationName: json['organizationName']?.toString(),
      projectCode: json['projectCode']?.toString() ?? '',
      name: json['projectName']?.toString() ?? json['name']?.toString() ?? '',
      projectAddress: json['projectAddress']?.toString() ?? '',
      contractorName: json['contractorName']?.toString() ?? '',
      contractorMobileNo: json['contractorMobileNo']?.toString() ?? '',
      latitude: json['latitude'] is num
          ? (json['latitude'] as num).toDouble()
          : double.tryParse(json['latitude']?.toString() ?? '') ?? 0.0,
      longitude: json['longitude'] is num
          ? (json['longitude'] as num).toDouble()
          : double.tryParse(json['longitude']?.toString() ?? '') ?? 0.0,
      projectLocation: json['projectLocation']?.toString() ?? '',
      estimatedQuantityInTon: json['estimatedQuantityInTon'] is num
          ? (json['estimatedQuantityInTon'] as num).toDouble()
          : double.tryParse(json['estimatedQuantityInTon']?.toString() ?? '') ?? 0.0,
      projectTypeId: pTypeId,
      projectType: pType,
      isDepartmentProject: json['isDepartmentProject'] == true ||
          json['isDepartmentProject']?.toString().toLowerCase() == 'true',
      departmentProject: json['departmentProject']?.toString(),
      stateId: json['stateId'] is int
          ? json['stateId'] as int
          : int.tryParse(json['stateId']?.toString() ?? '') ?? 0,
      state: json['state']?.toString(),
      divisionId: json['divisionId'] is int
          ? json['divisionId'] as int
          : int.tryParse(json['divisionId']?.toString() ?? '') ?? 0,
      division: json['division']?.toString(),
      districtId: json['districtId'] is int
          ? json['districtId'] as int
          : int.tryParse(json['districtId']?.toString() ?? '') ?? 0,
      district: json['district']?.toString(),
      talukaId: json['talukaId'] is int
          ? json['talukaId'] as int
          : int.tryParse(json['talukaId']?.toString() ?? '') ?? 0,
      taluka: json['taluka']?.toString(),
      censusId: json['censusId'] is int
          ? json['censusId'] as int
          : int.tryParse(json['censusId']?.toString() ?? '') ?? 0,
      village: json['village']?.toString(),
      officeId: json['officeId'] is int
          ? json['officeId'] as int
          : json['office_DeptId'] is int
              ? json['office_DeptId'] as int
              : int.tryParse(json['officeId']?.toString() ?? json['office_DeptId']?.toString() ?? '') ?? 0,
      officeName: json['officeName']?.toString(),
      categoryId: json['categoryId'] is int
          ? json['categoryId'] as int
          : int.tryParse(json['categoryId']?.toString() ?? '') ?? 0,
      projectCategory: json['projectCategory']?.toString(),
      consumerId: json['consumerId'] is int
          ? json['consumerId'] as int
          : int.tryParse(json['consumerId']?.toString() ?? '') ?? 0,
      consumerName: json['consumerName']?.toString(),
      aadharCardNo: json['aadharCardNo']?.toString() ?? '',
      isEditable: json['isEditable'] is int
          ? json['isEditable'] as int
          : int.tryParse(json['isEditable']?.toString() ?? '') ?? 0,
      gutNo: json['gutNo']?.toString(),
      workOrderNo: json['workOrderNo']?.toString(),
      createdBy: json['createdBy'] is int
          ? json['createdBy'] as int
          : int.tryParse(json['createdBy']?.toString() ?? '') ?? 0,
      flag: json['flag']?.toString(),
      isCompleted: json['isCompleted'] is int
          ? json['isCompleted'] as int
          : int.tryParse(json['isCompleted']?.toString() ?? '') ?? 0,
      status: json['status'] is int
          ? json['status'] as int
          : int.tryParse(json['status']?.toString() ?? '') ?? 0,
      remark: json['remark']?.toString(),
      approvedQuantity: json['approvedQuantity'] is num
          ? (json['approvedQuantity'] as num).toDouble()
          : double.tryParse(json['approvedQuantity']?.toString() ?? '') ?? 0.0,
      getDocument: docs,
    );
  }
}

class ConsumerProjectApiResponse {
  final String statusCode;
  final String statusMessage;
  final List<ConsumerProjectItem> projects;
  final int pageNo;
  final int pageCount;
  final String totalCount;
  final dynamic responseData;

  const ConsumerProjectApiResponse({
    required this.statusCode,
    required this.statusMessage,
    required this.projects,
    required this.pageNo,
    required this.pageCount,
    required this.totalCount,
    this.responseData,
  });

  bool get isSuccess => statusCode == '200' || statusCode == '200.0';

  ConsumerProjectItem? get project => projects.isNotEmpty ? projects.first : null;

  factory ConsumerProjectApiResponse.fromJson(Map<String, dynamic> json) {
    List<ConsumerProjectItem> list = [];
    int pNo = 1;
    int pCount = 1;
    String totCount = '0';
    final rawResponseData = json['responseData'];

    if (rawResponseData != null) {
      if (rawResponseData is List) {
        list = rawResponseData
            .whereType<Map<String, dynamic>>()
            .map((item) => ConsumerProjectItem.fromJson(item))
            .toList();
        totCount = list.length.toString();
      } else if (rawResponseData is Map<String, dynamic>) {
        if (rawResponseData['data'] != null && rawResponseData['data'] is List) {
          list = (rawResponseData['data'] as List)
              .whereType<Map<String, dynamic>>()
              .map((item) => ConsumerProjectItem.fromJson(item))
              .toList();
        } else if (rawResponseData.containsKey('id') ||
            rawResponseData.containsKey('projectName') ||
            rawResponseData.containsKey('projectCode')) {
          list = [ConsumerProjectItem.fromJson(rawResponseData)];
        }
        pNo = rawResponseData['pageno'] is int
            ? rawResponseData['pageno'] as int
            : int.tryParse(rawResponseData['pageno']?.toString() ?? '') ?? 1;
        pCount = rawResponseData['pageCount'] is int
            ? rawResponseData['pageCount'] as int
            : int.tryParse(rawResponseData['pageCount']?.toString() ?? '') ?? 1;
        totCount = rawResponseData['totalCount']?.toString() ?? list.length.toString();
      }
    }

    return ConsumerProjectApiResponse(
      statusCode: json['statusCode']?.toString() ?? '500',
      statusMessage: json['statusMessage']?.toString() ?? 'Failed to fetch project details',
      projects: list,
      pageNo: pNo,
      pageCount: pCount,
      totalCount: totCount,
      responseData: rawResponseData,
    );
  }
}

class OrganizationModel {
  final int id;
  final String name;

  const OrganizationModel({
    required this.id,
    required this.name,
  });

  factory OrganizationModel.fromJson(Map<String, dynamic> json) {
    return OrganizationModel(
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id']?.toString() ?? '') ?? 0,
      name: json['name']?.toString().trim() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OrganizationModel && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}

class OrganizationApiResponse {
  final String statusCode;
  final String statusMessage;
  final List<OrganizationModel> organizations;

  const OrganizationApiResponse({
    required this.statusCode,
    required this.statusMessage,
    this.organizations = const [],
  });

  bool get isSuccess => statusCode == '200' || statusCode == '200.0';

  factory OrganizationApiResponse.fromJson(Map<String, dynamic> json) {
    final raw = json['responseData'];
    List<OrganizationModel> list = [];
    if (raw is List) {
      list = raw
          .whereType<Map>()
          .map((item) => OrganizationModel.fromJson(Map<String, dynamic>.from(item)))
          .where((o) => o.id > 0 && o.name.isNotEmpty)
          .toList();
    }

    return OrganizationApiResponse(
      statusCode: json['statusCode']?.toString() ?? '500',
      statusMessage: json['statusMessage']?.toString() ?? '',
      organizations: list,
    );
  }
}

class DepartmentModel {
  final int id;
  final String name;
  final int divisionId;
  final int districtId;
  final String division;
  final String district;

  const DepartmentModel({
    required this.id,
    required this.name,
    required this.divisionId,
    required this.districtId,
    required this.division,
    required this.district,
  });

  factory DepartmentModel.fromJson(Map<String, dynamic> json) {
    return DepartmentModel(
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id']?.toString() ?? '') ?? 0,
      name: json['name']?.toString().trim() ?? '',
      divisionId: json['divisionId'] is int
          ? json['divisionId'] as int
          : int.tryParse(json['divisionId']?.toString() ?? '') ?? 0,
      districtId: json['districtId'] is int
          ? json['districtId'] as int
          : int.tryParse(json['districtId']?.toString() ?? '') ?? 0,
      division: json['division']?.toString().trim() ?? '',
      district: json['district']?.toString().trim() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'divisionId': divisionId,
    'districtId': districtId,
    'division': division,
    'district': district,
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DepartmentModel && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}

class DepartmentApiResponse {
  final String statusCode;
  final String statusMessage;
  final List<DepartmentModel> departments;

  const DepartmentApiResponse({
    required this.statusCode,
    required this.statusMessage,
    this.departments = const [],
  });

  bool get isSuccess => statusCode == '200' || statusCode == '200.0';

  factory DepartmentApiResponse.fromJson(Map<String, dynamic> json) {
    final raw = json['responseData'];
    List<DepartmentModel> list = [];
    if (raw is List) {
      list = raw
          .whereType<Map>()
          .map((item) => DepartmentModel.fromJson(Map<String, dynamic>.from(item)))
          .where((d) => d.id > 0 && d.name.isNotEmpty)
          .toList();
    }

    return DepartmentApiResponse(
      statusCode: json['statusCode']?.toString() ?? '500',
      statusMessage: json['statusMessage']?.toString() ?? '',
      departments: list,
    );
  }
}
