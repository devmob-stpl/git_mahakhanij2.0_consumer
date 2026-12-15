import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/network/api_endpoints.dart';
import '../../core/network/dio_client.dart';
import '../../core/network/network_checker.dart';
import '../../core/network/release_json.dart';
import '../../core/utils/api_error_localizer.dart';
import '../../domain/consumer_project_models.dart';

class SaveUpdateProjectResponse {
  final String statusCode;
  final String statusMessage;
  final dynamic responseData;

  const SaveUpdateProjectResponse({
    required this.statusCode,
    required this.statusMessage,
    this.responseData,
  });

  bool get isSuccess {
    if (statusCode != '200' && statusCode != '200.0') return false;
    if (responseData is Map) {
      final map = responseData as Map;
      if (map.containsKey('isSuccess')) {
        return map['isSuccess'] == true || map['isSuccess']?.toString().toLowerCase() == 'true';
      }
    }
    return true;
  }

  factory SaveUpdateProjectResponse.fromJson(Map<String, dynamic> json) {
    String msg = json['statusMessage']?.toString() ??
        ApiErrorLocalizer.currentLocalizations.somethingWentWrong;
    final respData = json['responseData'];
    if (respData is Map && respData['msg'] != null && respData['msg'].toString().trim().isNotEmpty) {
      final subMsg = respData['msg'].toString().trim();
      if (respData['isSuccess'] == false || respData['isSuccess']?.toString().toLowerCase() == 'false') {
        msg = subMsg;
      } else if (subMsg.isNotEmpty) {
        msg = subMsg;
      }
    }
    return SaveUpdateProjectResponse(
      statusCode: json['statusCode']?.toString() ?? '500',
      statusMessage: msg,
      responseData: respData,
    );
  }
}

final consumerProjectRepositoryProvider = Provider<ConsumerProjectRepository>((ref) {
  return ConsumerProjectRepositoryImpl();
});

abstract class ConsumerProjectRepository {
  Future<ConsumerProjectApiResponse> getProjectDetails({
    required int userId,
    int? id,
  });

  Future<ConsumerProjectItem?> getProjectById({
    required int userId,
    required int projectId,
  });

  Future<DepartmentApiResponse> getDepartmentsByOrgId({
    required int userId,
    required int organizationId,
  });

  Future<SaveUpdateProjectResponse> saveUpdateProject(Map<String, dynamic> projectData);
}

class ConsumerProjectRepositoryImpl implements ConsumerProjectRepository {
  final Dio _dio;

  ConsumerProjectRepositoryImpl({Dio? dio}) : _dio = dio ?? DioClient.createDio();

  @override
  Future<SaveUpdateProjectResponse> saveUpdateProject(Map<String, dynamic> projectData) async {
    // Pre-flight internet connectivity check
    if (!await NetworkChecker.checkOrNotify()) {
      return SaveUpdateProjectResponse(
        statusCode: 'NoInternet',
        statusMessage: ApiErrorLocalizer.currentLocalizations.noInternetConnection,
      );
    }

    try {
      final response = await _dio.post(
        ApiEndpoints.saveConsumerProject,
        data: projectData,
      );

      final data = asResponseMap(response.data);

      if (data != null) {
        final parsed = SaveUpdateProjectResponse.fromJson(data);
        return SaveUpdateProjectResponse(
          statusCode: parsed.statusCode,
          statusMessage: ApiErrorLocalizer.localizeCurrent(
            parsed.statusMessage,
            defaultMessage: parsed.statusMessage,
          ),
          responseData: parsed.responseData,
        );
      }
      return SaveUpdateProjectResponse(
        statusCode: '200',
        statusMessage: ApiErrorLocalizer.currentLocalizations.projectRegisteredSuccess,
      );
    } catch (e) {
      if (e is DioException) {
        if (e.type == DioExceptionType.connectionError ||
            e.type == DioExceptionType.connectionTimeout) {
          NetworkChecker.showOfflineMessage();
          return SaveUpdateProjectResponse(
            statusCode: 'NoInternet',
            statusMessage: ApiErrorLocalizer.currentLocalizations.noInternetConnection,
          );
        }
        if (e.response?.data != null) {
          try {
            final errData = asResponseMap(e.response!.data);
            if (errData != null) {
              final parsed = SaveUpdateProjectResponse.fromJson(errData);
              return SaveUpdateProjectResponse(
                statusCode: parsed.statusCode,
                statusMessage: ApiErrorLocalizer.localizeCurrent(
                  parsed.statusMessage,
                  defaultMessage: parsed.statusMessage,
                ),
                responseData: parsed.responseData,
              );
            }
          } catch (_) {}
        }
      }
      return SaveUpdateProjectResponse(
        statusCode: '500',
        statusMessage: ApiErrorLocalizer.currentLocalizations.projectRegisterFailed,
      );
    }
  }

  @override
  Future<ConsumerProjectApiResponse> getProjectDetails({
    required int userId,
    int? id,

  }) async {
    // Pre-flight internet connectivity check
    if (!await NetworkChecker.checkOrNotify()) {
      return ConsumerProjectApiResponse(
        statusCode: 'NoInternet',
        statusMessage: ApiErrorLocalizer.currentLocalizations.noInternetConnection,
        projects: [],
        pageNo: 1,
        pageCount: 1,
        totalCount: '0',
      );
    }

    try {
      final url = ApiEndpoints.getConsumerProjectsUrl(
        userId: userId,
        id: id,

      );

      final response = await _dio.get(url);

      final data = asResponseMap(response.data);

      if (data != null) {
        final apiResp = ConsumerProjectApiResponse.fromJson(data);
        if (apiResp.isSuccess) {
          return ConsumerProjectApiResponse(
            statusCode: apiResp.statusCode,
            statusMessage: ApiErrorLocalizer.localizeCurrent(
              apiResp.statusMessage,
              defaultMessage: apiResp.statusMessage,
            ),
            projects: apiResp.projects,
            pageNo: apiResp.pageNo,
            pageCount: apiResp.pageCount,
            totalCount: apiResp.totalCount,
            responseData: apiResp.responseData,
          );
        }
        return ConsumerProjectApiResponse(
          statusCode: apiResp.statusCode,
          statusMessage: ApiErrorLocalizer.localizeCurrent(
            apiResp.statusMessage,
            defaultMessage: apiResp.statusMessage,
          ),
          projects: [],
          pageNo: 1,
          pageCount: 1,
          totalCount: '0',
          responseData: apiResp.responseData,
        );
      }
    } catch (_) {
      // API or network failure
    }

    return ConsumerProjectApiResponse(
      statusCode: '500',
      statusMessage: ApiErrorLocalizer.currentLocalizations.somethingWentWrong,
      projects: [],
      pageNo: 1,
      pageCount: 1,
      totalCount: '0',
    );
  }

  @override
  Future<DepartmentApiResponse> getDepartmentsByOrgId({
    required int userId,
    required int organizationId,
  }) async {
    if (!await NetworkChecker.checkOrNotify()) {
      return DepartmentApiResponse(
        statusCode: 'NoInternet',
        statusMessage: ApiErrorLocalizer.currentLocalizations.noInternetConnection,
      );
    }

    try {
      final url = ApiEndpoints.getDepartmentByOrgIdUrl(
        userId: userId,
        organizationId: organizationId,
      );
      final response = await _dio.get(url);
      final data = asResponseMap(response.data);

      if (data != null) {
        final parsed = DepartmentApiResponse.fromJson(data);
        return DepartmentApiResponse(
          statusCode: parsed.statusCode,
          statusMessage: ApiErrorLocalizer.localizeCurrent(
            parsed.statusMessage,
            defaultMessage: parsed.statusMessage,
          ),
          departments: parsed.isSuccess ? parsed.departments : const [],
        );
      }

      return DepartmentApiResponse(
        statusCode: '500',
        statusMessage: ApiErrorLocalizer.currentLocalizations.invalidResponseFromServer,
      );
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.connectionTimeout) {
        NetworkChecker.showOfflineMessage();
        return DepartmentApiResponse(
          statusCode: 'NoInternet',
          statusMessage: ApiErrorLocalizer.currentLocalizations.noInternetConnection,
        );
      }
      if (e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.sendTimeout) {
        return DepartmentApiResponse(
          statusCode: '408',
          statusMessage: ApiErrorLocalizer.currentLocalizations.connectionTimeout,
        );
      }
      if (e.response?.data != null) {
        try {
          final errData = asResponseMap(e.response!.data);
          if (errData != null) {
            final parsed = DepartmentApiResponse.fromJson(errData);
            return DepartmentApiResponse(
              statusCode: parsed.statusCode,
              statusMessage: ApiErrorLocalizer.localizeCurrent(
                parsed.statusMessage,
                defaultMessage: ApiErrorLocalizer.currentLocalizations.somethingWentWrong,
              ),
            );
          }
        } catch (_) {}
      }
      return DepartmentApiResponse(
        statusCode: e.response?.statusCode?.toString() ?? '500',
        statusMessage: ApiErrorLocalizer.currentLocalizations.serverErrorTryAgain,
      );
    } catch (_) {
      return DepartmentApiResponse(
        statusCode: '500',
        statusMessage: ApiErrorLocalizer.currentLocalizations.somethingWentWrong,
      );
    }
  }

  @override
  Future<ConsumerProjectItem?> getProjectById({
    required int userId,
    required int projectId,
  }) async {
    if (!await NetworkChecker.checkOrNotify()) {
      return null;
    }
    try {
      final url = ApiEndpoints.getConsumerProjectByIdUrl(
        userId: userId,
        projectId: projectId,
      );
      final response = await _dio.get(url);
      final data = asResponseMap(response.data);
      if (data != null) {
        final apiResp = ConsumerProjectApiResponse.fromJson(data);
        if (apiResp.isSuccess && apiResp.projects.isNotEmpty) {
          return apiResp.projects.first;
        }
      }
    } catch (_) {}
    return null;
  }
}
