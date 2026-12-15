import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/api_error_localizer.dart';
import '../../data/repositories/location_repository.dart';
import '../../domain/location_models.dart';
import '../../providers/session_provider.dart';
import '../../l10n/app_localizations.dart';
import 'searchable_dropdown_field.dart';

class LocationSelectionData {
  final StateModel? state;
  final DistrictModel? district;
  final TalukaModel? taluka;
  final VillageCityModel? villageCity;
  final bool isTown; // false for Rural (Village), true for Urban (City)
  final String? category; // 'RURAL' or 'URBAN'

  const LocationSelectionData({
    this.state,
    this.district,
    this.taluka,
    this.villageCity,
    required this.isTown,
    this.category,
  });

  String get stateName => state?.state ?? '';
  String get districtName => district?.district ?? '';
  String get talukaName => taluka?.taluka ?? '';
  String get villageCityName => villageCity?.name ?? '';
  int? get stateId => state?.id;
  int? get districtId => district?.id;
  int? get talukaId => taluka?.id;
  int? get censusId => villageCity?.id;
}

class LocationDropdownSection extends ConsumerStatefulWidget {
  final String? initialCategory; // 'RURAL' or 'URBAN' or null
  final int? initialStateId;
  final int? initialDistrictId;
  final int? initialTalukaId;
  final int? initialCensusId;
  final String? initialState;
  final String? initialDistrict;
  final String? initialTaluka;
  final String? initialVillageCity;
  final bool showCategorySelector;
  final ValueChanged<LocationSelectionData> onChanged;
  final String? stateError;
  final String? districtError;
  final String? talukaError;
  final String? villageCityError;
  final int plotId;

  const LocationDropdownSection({
    super.key,
    this.initialCategory,
    this.initialStateId,
    this.initialDistrictId,
    this.initialTalukaId,
    this.initialCensusId,
    this.initialState,
    this.initialDistrict,
    this.initialTaluka,
    this.initialVillageCity,
    this.showCategorySelector = true,
    required this.onChanged,
    this.stateError,
    this.districtError,
    this.talukaError,
    this.villageCityError,
    this.plotId = 0,
  });

  @override
  ConsumerState<LocationDropdownSection> createState() =>
      _LocationDropdownSectionState();
}

class _LocationDropdownSectionState
    extends ConsumerState<LocationDropdownSection> {
  String? _category; // 'RURAL' | 'URBAN' | null
  bool get _isTown => _category == 'URBAN'; // Rural -> isTown = false, Urban -> isTown = true
  bool get _isRural => _category == 'RURAL';

  List<StateModel> _states = [];
  List<DistrictModel> _districts = [];
  List<TalukaModel> _talukas = [];
  List<VillageCityModel> _villageCities = [];

  StateModel? _selectedState;
  DistrictModel? _selectedDistrict;
  TalukaModel? _selectedTaluka;
  VillageCityModel? _selectedVillageCity;

  bool _loadingStates = false;
  bool _loadingDistricts = false;
  bool _loadingTalukas = false;
  bool _loadingVillageCities = false;
  String? _villageCityLoadError;
  int _villageCityRequestId = 0;

  @override
  void initState() {
    super.initState();
    _category = widget.initialCategory;
    _loadStates();
  }

  Future<void> _loadStates() async {
    setState(() => _loadingStates = true);
    final repo = ref.read(locationRepositoryProvider);
    final states = await repo.getStates();

    if (!mounted) return;

    StateModel? matchedState;
    if (widget.initialStateId != null && widget.initialStateId! > 0) {
      matchedState = states.firstWhere(
        (s) => s.id == widget.initialStateId,
        orElse: () => states.firstWhere(
          (s) =>
              widget.initialState != null &&
              s.state.trim().toLowerCase() ==
                  widget.initialState!.trim().toLowerCase(),
          orElse: () => states.isNotEmpty
              ? states.firstWhere((s) => s.id == 1, orElse: () => states.first)
              : const StateModel(id: 1, state: 'Maharashtra', stateCode: 11),
        ),
      );
    } else if (widget.initialState != null && widget.initialState!.isNotEmpty) {
      matchedState = states.firstWhere(
        (s) =>
            s.state.trim().toLowerCase() ==
            widget.initialState!.trim().toLowerCase(),
        orElse: () => states.isNotEmpty
            ? states.firstWhere((s) => s.id == 1, orElse: () => states.first)
            : const StateModel(id: 1, state: 'Maharashtra', stateCode: 11),
      );
    } else {
       matchedState = states.isNotEmpty
            ? states.firstWhere((s) => s.id == 1, orElse: () => states.first)
            : const StateModel(id: 1, state: 'Maharashtra', stateCode: 11);
    }

    setState(() {
      _states = states;
      _selectedState = matchedState;
      _loadingStates = false;
    });

    if (_selectedState != null) {
      _loadDistricts(_selectedState!.id);
    }
  }

  Future<void> _loadDistricts(int stateId) async {
    setState(() {
      _loadingDistricts = true;
      _districts = [];
      _selectedDistrict = null;
      _talukas = [];
      _selectedTaluka = null;
      _villageCities = [];
      _selectedVillageCity = null;
      _villageCityLoadError = null;
    });
    final repo = ref.read(locationRepositoryProvider);
    final districts = await repo.getDistricts(stateId);

    if (!mounted) return;

    DistrictModel? matchedDistrict;
    if (widget.initialDistrictId != null && widget.initialDistrictId! > 0) {
      matchedDistrict = districts.firstWhere(
        (d) => d.id == widget.initialDistrictId,
        orElse: () => districts.firstWhere(
          (d) =>
              widget.initialDistrict != null &&
              d.district.trim().toLowerCase() ==
                  widget.initialDistrict!.trim().toLowerCase(),
          orElse: () => districts.isNotEmpty
              ? districts.first
              : const DistrictModel(id: 1, district: 'Pune'),
        ),
      );
    } else if (widget.initialDistrict != null && widget.initialDistrict!.isNotEmpty) {
      matchedDistrict = districts.firstWhere(
        (d) =>
            d.district.trim().toLowerCase() ==
            widget.initialDistrict!.trim().toLowerCase(),
        orElse: () => districts.isNotEmpty
            ? districts.first
            : const DistrictModel(id: 1, district: 'Pune'),
      );
    }


    setState(() {
      _districts = districts;
      _selectedDistrict = matchedDistrict;
      _loadingDistricts = false;
    });

    if (_selectedDistrict != null) {
      _loadTalukas(_selectedDistrict!.id);
    }
  }

  Future<void> _loadTalukas(int districtId) async {
    setState(() {
      _loadingTalukas = true;
      _talukas = [];
      _selectedTaluka = null;
      _villageCities = [];
      _selectedVillageCity = null;
      _villageCityLoadError = null;
    });

    final repo = ref.read(locationRepositoryProvider);
    final talukas = await repo.getTalukas(districtId);

    if (!mounted) return;

    TalukaModel? matchedTaluka;
    try {
      if (widget.initialTalukaId != null && widget.initialTalukaId! > 0) {
        matchedTaluka = talukas.firstWhere((t) => t.id == widget.initialTalukaId);
      } else if (widget.initialTaluka != null && widget.initialTaluka!.isNotEmpty) {
        matchedTaluka = talukas.firstWhere((t) => t.taluka.trim().toLowerCase() == widget.initialTaluka!.trim().toLowerCase());
      }
    } catch (_) {
      matchedTaluka = null;
    }


    setState(() {
      _talukas = talukas;
      _selectedTaluka = matchedTaluka;
      _loadingTalukas = false;
    });

    _notifyChange();

    if (_isTown) {
      if (_selectedDistrict != null) {
        _loadVillageCities(_selectedDistrict!.id, 0, _isTown);
      }
    } else {
      if (_selectedDistrict != null && _selectedTaluka != null) {
        _loadVillageCities(_selectedDistrict!.id, _selectedTaluka!.id, _isTown);
      }
    }
  }

  Future<void> _loadVillageCities(
      int districtId, int talukaId, bool isTown) async {
    final requestId = ++_villageCityRequestId;
    setState(() {
      _loadingVillageCities = true;
      _villageCities = [];
      _selectedVillageCity = null;
      _villageCityLoadError = null;
    });

    var user = ref.read(sessionProvider).currentUser;
    user ??= await ref.read(authRepositoryProvider).getCurrentUser();
    final parsedUserId = int.tryParse(user?.id ?? '') ?? 0;
    final userId = parsedUserId > 0 ? parsedUserId : (user?.consumerId ?? 0);

    final repo = ref.read(locationRepositoryProvider);
    final response = await repo.getCensusVillageTownDetails(
      districtId: districtId,
      talukaId: talukaId,
      isTown: isTown,
      userId: userId,
      plotId: widget.plotId,
    );

    if (!mounted || requestId != _villageCityRequestId) return;

    if (!response.isSuccess) {
      final l10n = AppLocalizations.of(context);
      final errMsg = response.statusMessage.isNotEmpty
          ? ApiErrorLocalizer.localize(
              context,
              response.statusMessage,
              defaultMessage: l10n?.somethingWentWrong ?? 'Something went wrong. Please try again.',
            )
          : (l10n?.somethingWentWrong ?? 'Something went wrong. Please try again.');
      setState(() {
        _villageCities = [];
        _selectedVillageCity = null;
        _loadingVillageCities = false;
        _villageCityLoadError = errMsg;
      });
      _notifyChange();
      return;
    }

    final items = response.itemsForMode(isTown: isTown);

    VillageCityModel? matchedItem;
    try {
      if (widget.initialCensusId != null && widget.initialCensusId! > 0) {
        matchedItem = items.firstWhere((v) => v.id == widget.initialCensusId);
      } else if (widget.initialVillageCity != null && widget.initialVillageCity!.isNotEmpty) {
        matchedItem = items.firstWhere((v) => v.name.trim().toLowerCase() == widget.initialVillageCity!.trim().toLowerCase());
      }
    } catch (_) {
      matchedItem = null;
    }

    setState(() {
      _villageCities = items;
      _selectedVillageCity = matchedItem;
      _loadingVillageCities = false;
      _villageCityLoadError = null;
    });

    _notifyChange();
  }

  void _retryLoadVillageCities() {
    if (_selectedDistrict == null) return;
    if (_isTown) {
      _loadVillageCities(_selectedDistrict!.id, 0, _isTown);
    } else if (_selectedTaluka != null) {
      _loadVillageCities(_selectedDistrict!.id, _selectedTaluka!.id, _isTown);
    }
  }

  void _onCategoryChanged(String newCat) {
    if (_category == newCat) return;
    setState(() {
      _category = newCat;
      _selectedVillageCity = null;
      _villageCities = [];
      _selectedTaluka = null;
      _villageCityLoadError = null;
    });

    if (_isTown) {
      if (_selectedDistrict != null) {
        _loadVillageCities(_selectedDistrict!.id, 0, _isTown);
      } else {
        _notifyChange();
      }
    } else {
      if (_selectedDistrict != null) {
        _loadTalukas(_selectedDistrict!.id);
      } else {
        _notifyChange();
      }
    }
  }

  void _notifyChange() {
    widget.onChanged(
      LocationSelectionData(
        state: _selectedState,
        district: _selectedDistrict,
        taluka: _selectedTaluka,
        villageCity: _selectedVillageCity,
        isTown: _isTown,
        category: _category,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final villageCityLabel = _isTown ? l10n.cityCorporationLabel : l10n.villageRuralLabel;
    final villageCityHint =
        _isTown ? l10n.cityCorporationHint : l10n.villageRuralHint;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Urban / Rural Pill Selector
        if (widget.showCategorySelector) ...[
          Text(l10n.areaClassificationLabel,
              style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.ink)),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => _onCategoryChanged('URBAN'),
                  borderRadius: BorderRadius.circular(24),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: _isTown
                          ? const Color(0xFFEFF6FF)
                          : const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: _isTown
                            ? const Color(0xFF2563EB)
                            : const Color(0xFFCBD5E1),
                        width: _isTown ? 1.5 : 1,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.location_city_outlined,
                            size: 16,
                            color: _isTown
                                ? const Color(0xFF2563EB)
                                : const Color(0xFF64748B)),
                        const SizedBox(width: 6),
                        Text(
                          l10n.urbanCity,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: _isTown
                                ? const Color(0xFF2563EB)
                                : const Color(0xFF64748B),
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
                  onTap: () => _onCategoryChanged('RURAL'),
                  borderRadius: BorderRadius.circular(24),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: _isRural
                          ? const Color(0xFFEFF6FF)
                          : const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: _isRural
                            ? const Color(0xFF2563EB)
                            : const Color(0xFFCBD5E1),
                        width: _isRural ? 1.5 : 1,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.holiday_village_outlined,
                            size: 16,
                            color: _isRural
                                ? const Color(0xFF2563EB)
                                : const Color(0xFF64748B)),
                        const SizedBox(width: 6),
                        Text(
                          l10n.ruralVillage,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: _isRural
                                ? const Color(0xFF2563EB)
                                : const Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],

        // State Dropdown
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.stateLabel,
                style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink)),
            const SizedBox(height: 6),
            SearchableDropdownField<StateModel>(
              key: ValueKey('searchable_state_${_selectedState?.id}'),
              label: l10n.stateLabel,
              value: _selectedState,
              hintText: l10n.selectStateHint,
              items: _states,
              itemLabel: (s) => s.state,
              isLoading: _loadingStates,
              loadingText: l10n.loadingStates,
              errorText: widget.stateError,
              modalTitle: l10n.selectStateHint,
              searchHint: l10n.searchStateHint,
              noMatchesText: l10n.noMatchesFound,
              tryDifferentKeywordsText: l10n.tryDifferentKeywords,
              onChanged: (StateModel? newValue) {
                setState(() {
                  _selectedState = newValue;
                  _selectedDistrict = null;
                  _selectedTaluka = null;
                  _selectedVillageCity = null;
                });
                if (newValue != null) {
                  _loadDistricts(newValue.id);
                }
                _notifyChange();
              },
            ),
          ],
        ),
        const SizedBox(height: 16),

        // District Dropdown
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.districtLabel,
                style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink)),
            const SizedBox(height: 6),
            SearchableDropdownField<DistrictModel>(
              key: ValueKey('searchable_district_${_selectedState?.id}_${_selectedDistrict?.id}'),
              label: l10n.districtLabel,
              value: _selectedDistrict,
              hintText: l10n.selectDistrictHint,
              items: _districts,
              itemLabel: (d) => d.district,
              isLoading: _loadingDistricts,
              loadingText: l10n.loadingDistricts,
              errorText: widget.districtError,
              modalTitle: l10n.selectDistrictHint,
              searchHint: l10n.searchDistrictHint,
              noMatchesText: l10n.noMatchesFound,
              tryDifferentKeywordsText: l10n.tryDifferentKeywords,
              onChanged: (newDistrict) {
                if (newDistrict == null ||
                    newDistrict == _selectedDistrict) { return; }
                setState(() {
                  _selectedDistrict = newDistrict;
                  _selectedTaluka = null;
                  _selectedVillageCity = null;
                  _talukas = [];
                  _villageCities = [];
                });
                if (_isTown) {
                  _loadVillageCities(newDistrict.id, 0, _isTown);
                } else {
                  _loadTalukas(newDistrict.id);
                }
              },
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Taluka & Village/City Dropdowns Row
        Builder(
          builder: (context) {
            final isTalukaDisabled = _selectedDistrict == null;
            final isVillageCityDisabled = _isTown
                ? (_selectedDistrict == null)
                : (_selectedDistrict == null || _selectedTaluka == null);

            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Taluka Dropdown
                if (!_isTown) ...[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.talukaLabel,
                            style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.ink)),
                        const SizedBox(height: 6),
                        SearchableDropdownField<TalukaModel>(
                          key: ValueKey('searchable_taluka_${_category}_${_selectedDistrict?.id}_${_selectedTaluka?.id}'),
                          label: l10n.talukaLabel,
                          value: isTalukaDisabled ? null : _selectedTaluka,
                          hintText: l10n.talukaHint,
                          items: isTalukaDisabled ? [] : _talukas,
                          itemLabel: (t) => t.taluka,
                          enabled: !isTalukaDisabled,
                          isLoading: _loadingTalukas,
                          loadingText: l10n.loading,
                          errorText: widget.talukaError,
                          modalTitle: l10n.talukaHint,
                          searchHint: l10n.searchTalukaHint,
                          noMatchesText: l10n.noMatchesFound,
                          tryDifferentKeywordsText: l10n.tryDifferentKeywords,
                          onChanged: isTalukaDisabled
                              ? null
                              : (newTaluka) {
                                  if (newTaluka == null ||
                                      newTaluka == _selectedTaluka) { return; }
                                  setState(() {
                                    _selectedTaluka = newTaluka;
                                    _selectedVillageCity = null;
                                    _villageCities = [];
                                  });
                                  if (_selectedDistrict != null) {
                                    _loadVillageCities(
                                        _selectedDistrict!.id, newTaluka.id, _isTown);
                                  }
                                },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                ],

                // Village / City Dropdown
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Text(
                              villageCityLabel,
                              style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.ink),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (!isVillageCityDisabled &&
                              !_loadingVillageCities &&
                              (_villageCityLoadError != null || _villageCities.isEmpty))
                            TextButton(
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              onPressed: _retryLoadVillageCities,
                              child: Text(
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
                      Builder(
                        builder: (context) {
                          final isVillageCityEmpty = !isVillageCityDisabled &&
                              !_loadingVillageCities &&
                              _villageCityLoadError == null &&
                              _villageCities.isEmpty;
                          final canSelectVillageCity = !isVillageCityDisabled &&
                              !_loadingVillageCities &&
                              _villageCityLoadError == null &&
                              _villageCities.isNotEmpty;

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SearchableDropdownField<VillageCityModel>(
                                key: ValueKey(
                                  'searchable_village_city_${_category}_${_selectedDistrict?.id}_${_selectedTaluka?.id}_${_selectedVillageCity?.id}_${_villageCities.length}_${_villageCityLoadError != null}_$isVillageCityDisabled',
                                ),
                                label: villageCityLabel,
                                value: isVillageCityDisabled ? null : _selectedVillageCity,
                                hintText: isVillageCityEmpty
                                    ? l10n.noDataAvailable
                                    : villageCityHint,
                                items: isVillageCityDisabled ? [] : _villageCities,
                                itemLabel: (v) => v.name,
                                enabled: canSelectVillageCity,
                                isLoading: _loadingVillageCities,
                                loadingText: l10n.loading,
                                errorText: widget.villageCityError ?? _villageCityLoadError,
                                modalTitle: villageCityHint,
                                searchHint: _isTown ? l10n.searchCityHint : l10n.searchVillageHint,
                                noMatchesText: l10n.noMatchesFound,
                                tryDifferentKeywordsText: l10n.tryDifferentKeywords,
                                onChanged: canSelectVillageCity
                                    ? (newVc) {
                                        if (newVc == null) return;
                                        setState(() => _selectedVillageCity = newVc);
                                        _notifyChange();
                                      }
                                    : null,
                              ),
                              if (isVillageCityEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  l10n.noDataAvailable,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.inkMuted,
                                  ),
                                ),
                              ],
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}
