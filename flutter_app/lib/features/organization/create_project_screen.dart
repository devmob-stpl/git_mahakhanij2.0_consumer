import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../domain/common.dart';
import '../../domain/consumer_project_models.dart';
import '../../domain/project.dart';
import '../../domain/user.dart';
import '../../shared/widgets/app_scaffold.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/app_text_field.dart';
import '../../shared/widgets/location_dropdown_section.dart';
import '../../shared/widgets/searchable_dropdown_field.dart';
import '../../providers/operating_context_provider.dart';
import '../../providers/session_provider.dart';
import '../../data/repositories/consumer_project_repository.dart';
import '../../providers/consumer_profile_provider.dart';
import '../../providers/consumer_projects_provider.dart';
import '../../shared/widgets/map_location_picker_modal.dart';
import '../../core/utils/api_error_localizer.dart';
import 'package:mahakhanij_consumer/l10n/app_localizations.dart';

class CreateProjectScreen extends ConsumerStatefulWidget {
  const CreateProjectScreen({super.key});

  @override
  ConsumerState<CreateProjectScreen> createState() => _CreateProjectScreenState();
}

class _CreateProjectScreenState extends ConsumerState<CreateProjectScreen> {
  final _nameController = TextEditingController();
  final _officeNameController = TextEditingController();
  final _workOrderNoController = TextEditingController();
  final _line1Controller = TextEditingController();
  final _pincodeController = TextEditingController(text: '411001');

  String _projectType = 'PRIVATE'; // 'PRIVATE' | 'GOVERNMENT'
  List<DepartmentModel> _departments = [];
  Map<int, DepartmentModel> _departmentsById = {};
  int? _selectedDepartmentId;
  DepartmentModel? _selectedDepartment;
  bool _isLoadingDepartments = false;
  String? _departmentError;
  int _departmentRequestId = 0;

  String _category = 'RURAL'; // 'URBAN' | 'RURAL'
  String _district = '';
  String _taluka = '';
  String _city = '';
  String _village = '';

  int? _districtId;
  int? _talukaId;
  int? _censusId;

  double? _latitude;
  double? _longitude;

  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    if (_projectType == 'GOVERNMENT') {
      _loadDepartments();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _officeNameController.dispose();
    _workOrderNoController.dispose();
    _line1Controller.dispose();
    _pincodeController.dispose();
    super.dispose();
  }

  Future<({int userId, int organizationId})> _resolveDepartmentQueryParams() async {
    User? user = ref.read(sessionProvider).currentUser;
    user ??= await ref.read(authRepositoryProvider).getCurrentUser();
    final parsedUserId = int.tryParse(user?.id ?? '') ?? 0;
    final userId = parsedUserId > 0 ? parsedUserId : (user?.consumerId ?? 0);

    int orgId = int.tryParse(user?.organizationId ?? '') ?? 0;
    if (orgId <= 0) {
      final opOrgId = int.tryParse(ref.read(operatingContextProvider).organization?.id ?? '') ?? 0;
      if (opOrgId > 0) {
        orgId = opOrgId;
      }
    }
    if (orgId <= 0) {
      final projectOrg = ref
          .read(consumerProjectsProvider)
          .projects
          .where((p) => p.organizationId > 0)
          .firstOrNull;
      if (projectOrg != null) {
        orgId = projectOrg.organizationId;
      }
    }
    if (orgId <= 0 && user != null && user.mobileNumber.trim().isNotEmpty) {
      final cachedProfileOrgId = ref
          .read(consumerProfileProvider(user.mobileNumber.trim()))
          .valueOrNull
          ?.responseData
          ?.organizationId;
      if (cachedProfileOrgId != null && cachedProfileOrgId > 0) {
        orgId = cachedProfileOrgId;
      } else {
        try {
          final profileResp = await ref.read(consumerProfileProvider(user.mobileNumber.trim()).future);
          final fetchedOrgId = profileResp.responseData?.organizationId ?? 0;
          if (fetchedOrgId > 0) {
            orgId = fetchedOrgId;
          }
        } catch (_) {}
      }
    }

    return (userId: userId, organizationId: orgId);
  }

  Future<void> _loadDepartments() async {
    final requestId = ++_departmentRequestId;
    setState(() {
      _isLoadingDepartments = true;
      _departmentError = null;
    });

    try {
      final params = await _resolveDepartmentQueryParams();
      if (!mounted || requestId != _departmentRequestId) return;

      final repo = ref.read(consumerProjectRepositoryProvider);
      final response = await repo.getDepartmentsByOrgId(
        userId: params.userId,
        organizationId: params.organizationId,
      );

      if (!mounted || requestId != _departmentRequestId) return;

      final l10n = AppLocalizations.of(context);
      if (response.isSuccess) {
        final byId = {for (final dept in response.departments) dept.id: dept};
        final retainedDept = _selectedDepartmentId != null ? byId[_selectedDepartmentId!] : null;
        setState(() {
          _departments = response.departments;
          _departmentsById = byId;
          _selectedDepartment = retainedDept;
          _selectedDepartmentId = retainedDept?.id;
          _isLoadingDepartments = false;
          _departmentError = null;
        });
      } else {
        final fallbackErr = l10n?.failedToLoadDepartments ?? 'Failed to load departments. Please try again.';
        final errMsg = response.statusMessage.isNotEmpty
            ? ApiErrorLocalizer.localize(context, response.statusMessage, defaultMessage: fallbackErr)
            : fallbackErr;
        setState(() {
          _departments = [];
          _departmentsById = {};
          _selectedDepartment = null;
          _selectedDepartmentId = null;
          _isLoadingDepartments = false;
          _departmentError = errMsg;
        });
      }
    } catch (e) {
      if (!mounted || requestId != _departmentRequestId) return;
      final l10n = AppLocalizations.of(context);
      final fallbackErr = l10n?.failedToLoadDepartments ?? 'Failed to load departments. Please try again.';
      setState(() {
        _departments = [];
        _departmentsById = {};
        _selectedDepartment = null;
        _selectedDepartmentId = null;
        _isLoadingDepartments = false;
        _departmentError = ApiErrorLocalizer.localize(context, e.toString(), defaultMessage: fallbackErr);
      });
    }
  }

  void _onProjectTypeChanged(String projectType) {
    if (_projectType == projectType) return;
    setState(() => _projectType = projectType);
    if (projectType == 'GOVERNMENT' && !_isLoadingDepartments && (_departments.isEmpty || _departmentError != null)) {
      _loadDepartments();
    }
  }

  void _handleSubmit() async {
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.errEnterProjectName)),
      );
      return;
    }
    if (_projectType == 'GOVERNMENT') {
      if (_selectedDepartmentId == null || _selectedDepartment == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.errSelectGovDept)),
        );
        return;
      }
      if (_officeNameController.text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.errEnterOfficeName)),
        );
        return;
      }
    }
    if (_workOrderNoController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.errEnterWorkOrder)),
      );
      return;
    }
    if (_line1Controller.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.errEnterSiteAddress)),
      );
      return;
    }

    setState(() => _submitting = true);
    final opNotifier = ref.read(operatingContextProvider.notifier);
    final orgRepo = ref.read(organizationRepositoryProvider);
    final consumerProjectRepo = ref.read(consumerProjectRepositoryProvider);
    final user = ref.read(sessionProvider).currentUser;

    final userId = user?.id != null ? (int.tryParse(user!.id) ?? 0) : 0;

    final bool isGovt = _projectType == 'GOVERNMENT';
    final Map<String, dynamic> payload = {
      'id': 0,
      'departmentId': isGovt ? (_selectedDepartmentId ?? 0) : 0,
      'projectCode': _workOrderNoController.text.trim(),
      'projectName': _nameController.text.trim(),
      'projectAddress': _line1Controller.text.trim(),
      'contractorName': '',
      'contractorMobileNo': '',
      'latitude': _latitude ?? 0.0,
      'longitude': _longitude ?? 0.0,
      'createdBy': userId,
      'projectLocation': _line1Controller.text.trim(),
      'estimatedQuantityInTon': 0,
      'projectType': isGovt ? 1 : 0,
      'isDepartmentProject': isGovt,
      'flag': 'I',
      'districtId': _districtId ?? (isGovt ? _selectedDepartment?.districtId : null) ?? 0,
      'talukaId': _talukaId ?? 0,
      'censusId': _censusId ?? 0,
      'office_DeptId': 0,
      'categoryId': 0,
      'consumerId': user?.consumerId ?? 0,
      'gutNo': '',
      'workOrderNo': _workOrderNoController.text.trim(),
      'insertDocuments': <Map<String, dynamic>>[],
    };



    try {
      final response = await consumerProjectRepo.saveUpdateProject(payload);

      if (!mounted) return;

      final l10n = AppLocalizations.of(context);
      if (response.isSuccess) {
        final effectiveDept = isGovt ? _selectedDepartment?.name : null;

        final newProj = Project(
          id: 'proj-${DateTime.now().millisecondsSinceEpoch}',
          organizationId: user?.organizationId ?? '0',
          name: _nameController.text.trim(),
          code: _workOrderNoController.text.trim(),
          description: _projectType == 'GOVERNMENT' ? 'Govt Project ($effectiveDept) · WO: ${_workOrderNoController.text.trim()}' : 'Private Infrastructure Project',
          projectType: _projectType,
          department: effectiveDept,
          officeName: _projectType == 'GOVERNMENT' ? _officeNameController.text.trim() : null,
          workOrderNumber: _workOrderNoController.text.trim(),
          category: _category,
          city: _category == 'URBAN' ? _city : null,
          village: _category == 'RURAL' ? _village : null,
          status: 'ACTIVE',
          startDate: DateTime.now().toIso8601String().split('T')[0],
          location: Address(
            line1: _line1Controller.text.trim(),
            village: _category == 'RURAL' ? _village : _city,
            taluka: _taluka,
            district: _district,
            state: 'Maharashtra',
            pincode: _pincodeController.text.trim(),
          ),
          geo: (_latitude != null && _longitude != null)
              ? GeoPoint(latitude: _latitude!, longitude: _longitude!)
              : const GeoPoint(latitude: 18.5204, longitude: 73.8567),
        );

        await orgRepo.createProject(newProj);
        if (!mounted) return;
        opNotifier.selectProject(newProj);
        ref.read(consumerProjectsProvider.notifier).refresh();

        setState(() => _submitting = false);
        final defaultSuccess = l10n?.projectRegisteredSuccess ?? 'Project registered successfully!';
        final successMsg = response.statusMessage.isNotEmpty
            ? ApiErrorLocalizer.localize(context, response.statusMessage, defaultMessage: defaultSuccess)
            : defaultSuccess;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(successMsg),
            backgroundColor: Colors.green,
          ),
        );
        context.pop();
      } else {
        setState(() => _submitting = false);
        final defaultFail = l10n?.projectRegisterFailed ?? 'Failed to register project.';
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
      setState(() => _submitting = false);
      final l10n = AppLocalizations.of(context);
      final defaultFail = l10n?.projectRegisterFailed ?? 'Failed to register project.';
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
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Create project',
      showBackButton: true,
      bottomActionButton: AppButton(
        label: 'Create project',
        isLoading: _submitting,
        onPressed: _handleSubmit,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Banner (Identical to React prototype)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(
                  top: BorderSide(color: AppColors.line),
                  bottom: BorderSide(color: AppColors.line),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.primary50,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.business, color: AppColors.primary700, size: 20),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'PROJECT REGISTRATION',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                            color: AppColors.inkMuted,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Create project',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.ink),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Register your project to group packages, order minerals, and track work orders seamlessly.',
                          style: TextStyle(fontSize: 13, color: AppColors.inkSecondary, height: 1.35),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            // Form Container
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 0),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(
                  top: BorderSide(color: AppColors.line),
                  bottom: BorderSide(color: AppColors.line),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1) Project Name
                  AppTextField(
                    label: 'Project name *',
                    controller: _nameController,
                    hint: 'e.g. Patel Quarry Site / Highway Package 2',
                  ),
                  const SizedBox(height: 16),

                  // 2) Project Type: Private vs Government
                  const Text('Project type *', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.ink)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () => _onProjectTypeChanged('PRIVATE'),
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            height: 44,
                            decoration: BoxDecoration(
                              color: _projectType == 'PRIVATE' ? const Color(0xFFEFF6FF) : Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: _projectType == 'PRIVATE' ? AppColors.primary700 : AppColors.line,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.business, size: 16, color: _projectType == 'PRIVATE' ? AppColors.primary700 : AppColors.inkSecondary),
                                const SizedBox(width: 8),
                                Text(
                                  'Private',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: _projectType == 'PRIVATE' ? FontWeight.w700 : FontWeight.w600,
                                    color: _projectType == 'PRIVATE' ? AppColors.primary700 : AppColors.inkSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: InkWell(
                          onTap: () => _onProjectTypeChanged('GOVERNMENT'),
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            height: 44,
                            decoration: BoxDecoration(
                              color: _projectType == 'GOVERNMENT' ? const Color(0xFFEFF6FF) : Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: _projectType == 'GOVERNMENT' ? AppColors.primary700 : AppColors.line,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.account_balance, size: 16, color: _projectType == 'GOVERNMENT' ? AppColors.primary700 : AppColors.inkSecondary),
                                const SizedBox(width: 8),
                                Text(
                                  'Government',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: _projectType == 'GOVERNMENT' ? FontWeight.w700 : FontWeight.w600,
                                    color: _projectType == 'GOVERNMENT' ? AppColors.primary700 : AppColors.inkSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  // 3) Department (Only if Government is chosen)
                  if (_projectType == 'GOVERNMENT') ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0F7FF),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFBFDBFE)),
                      ),
                      child: Builder(
                        builder: (context) {
                          final l10n = AppLocalizations.of(context)!;
                          final isEmptyState = !_isLoadingDepartments &&
                              _departmentError == null &&
                              _departments.isEmpty;

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'Department *',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.ink,
                                    ),
                                  ),
                                  if (!_isLoadingDepartments &&
                                      (_departmentError != null || _departments.isEmpty))
                                    TextButton.icon(
                                      style: TextButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                        minimumSize: Size.zero,
                                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                      ),
                                      onPressed: _loadDepartments,
                                      icon: const Icon(Icons.refresh, size: 15, color: AppColors.primary700),
                                      label: Text(
                                        l10n.retryBtn,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.primary700,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              SearchableDropdownField<int>(
                                key: ValueKey(
                                  'searchable_dept_${_selectedDepartmentId}_${_departments.length}_${_departmentError != null}',
                                ),
                                label: 'Department *',
                                value: _departmentsById.containsKey(_selectedDepartmentId)
                                    ? _selectedDepartmentId
                                    : null,
                                hintText: isEmptyState
                                    ? l10n.noDepartmentsAvailable
                                    : l10n.selectDepartmentHint,
                                items: _departments.map((d) => d.id).toList(),
                                itemLabel: (id) => _departmentsById[id]?.name ?? '',
                                itemSubtitle: (id) {
                                  final dept = _departmentsById[id];
                                  if (dept == null) return '';
                                  return [
                                    if (dept.division.isNotEmpty) dept.division,
                                    if (dept.district.isNotEmpty) dept.district,
                                  ].join(' • ');
                                },
                                enabled: !_isLoadingDepartments &&
                                    _departmentError == null &&
                                    _departments.isNotEmpty,
                                isLoading: _isLoadingDepartments,
                                loadingText: l10n.loadingDepartments,
                                errorText: _departmentError,
                                modalTitle: l10n.selectDepartmentHint,
                                searchHint: l10n.searchDepartmentHint,
                                noMatchesText: l10n.noMatchesFound,
                                tryDifferentKeywordsText: l10n.tryDifferentKeywords,
                                onChanged: (selectedId) {
                                  final dept = selectedId != null ? _departmentsById[selectedId] : null;
                                  setState(() {
                                    _selectedDepartmentId = selectedId;
                                    _selectedDepartment = dept;
                                  });
                                },
                              ),
                              if (isEmptyState) ...[
                                const SizedBox(height: 6),
                                Text(
                                  l10n.noDepartmentsAvailable,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.inkSecondary,
                                  ),
                                ),
                              ],
                              if (_selectedDepartment != null &&
                                  (_selectedDepartment!.division.isNotEmpty ||
                                      _selectedDepartment!.district.isNotEmpty)) ...[
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.account_balance_outlined,
                                      size: 14,
                                      color: AppColors.primary700,
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        [
                                          if (_selectedDepartment!.division.isNotEmpty)
                                            _selectedDepartment!.division,
                                          if (_selectedDepartment!.district.isNotEmpty)
                                            _selectedDepartment!.district,
                                        ].join(' • '),
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                          color: AppColors.inkSecondary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                              const SizedBox(height: 12),
                              AppTextField(
                                label: 'Office name *',
                                controller: _officeNameController,
                                hint: 'e.g. Pune Metro Project Division / PWD Executive Office',
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ],

                  const SizedBox(height: 16),
                  // 4) Work Order No
                  AppTextField(
                    label: 'Work order no *',
                    controller: _workOrderNoController,
                    hint: 'e.g. CE/PWD/2026/WO-4819',
                  ),

                  const SizedBox(height: 20),
                  const Divider(height: 1, color: AppColors.line),
                  const SizedBox(height: 16),

                  // Location & Jurisdiction Section
                  const Text(
                    'SITE LOCATION & JURISDICTION',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                      color: AppColors.inkMuted,
                    ),
                  ),
                  const SizedBox(height: 12),

                  LocationDropdownSection(
                    initialCategory: _category,
                    initialDistrict: _district,
                    initialTaluka: _taluka,
                    initialVillageCity: _category == 'URBAN' ? _city : _village,
                    showCategorySelector: true,
                    onChanged: (data) {
                      setState(() {
                        _district = data.districtName;
                        _taluka = data.talukaName;
                        _category = data.category ?? 'URBAN';
                        _districtId = data.district?.id;
                        _talukaId = data.taluka?.id;
                        _censusId = data.villageCity?.id;
                        if (data.category == 'URBAN') {
                          _city = data.villageCityName;
                        } else {
                          _village = data.villageCityName;
                        }
                      });
                    },
                  ),
                  const SizedBox(height: 14),

                  // Site Address with Location Map Pin Icon (Read-only, dynamically populated via Map Pin)
                  AppTextField(
                    label: 'Site address / Landmark *',
                    controller: _line1Controller,
                    readOnly: true,
                    helperText: 'Auto-fetched for map pin coordinates (read-only).',
                    hint: 'Select on Google Maps to fetch address',
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.map_outlined, color: AppColors.primary700, size: 22),
                      tooltip: 'Select on Google Maps',
                      onPressed: () async {
                        final result = await MapLocationPickerModal.show(
                          context,
                          initialLat: _latitude ?? 18.520430,
                          initialLng: _longitude ?? 73.856740,
                          initialAddress: _line1Controller.text.trim(),
                          district: _district,
                          taluka: _taluka,
                          village: _category == 'URBAN' ? _city : _village,
                        );

                        if (result != null) {
                          if (!context.mounted) return;
                          setState(() {
                            _latitude = result.latitude;
                            _longitude = result.longitude;
                            _line1Controller.text = result.address;
                          });
                          final pinMatch = RegExp(r'\b(4\d{5})\b').firstMatch(result.address);
                          if (pinMatch != null && _pincodeController.text.trim().isEmpty) {
                            _pincodeController.text = pinMatch.group(1)!;
                          }
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Coordinates selected: (${result.latitude.toStringAsFixed(5)}, ${result.longitude.toStringAsFixed(5)})'),
                            ),
                          );
                        }

                      },
                    ),
                  ),
                  const SizedBox(height: 14),

                  // PIN Code
                  AppTextField(
                    label: 'PIN code *',
                    controller: _pincodeController,
                    keyboardType: TextInputType.number,
                    hint: '411001',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
