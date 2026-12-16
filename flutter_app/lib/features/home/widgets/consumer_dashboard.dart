import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/utils/unit_localizer.dart';
import '../../../l10n/app_localizations.dart';
import '../../../core/constants/app_colors.dart';
import '../../../providers/consumer_digitp_provider.dart';
import '../../../providers/consumer_dashboard_count_provider.dart';
import '../../../providers/session_provider.dart';
import '../../../shared/widgets/digitp_modal.dart';
import 'dart:convert';
import 'package:dio/dio.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/services/in_app_update_service.dart';
import 'home_header.dart';
import 'delivery_summary_card.dart';

class ConsumerDashboard extends ConsumerStatefulWidget {
  const ConsumerDashboard({super.key});

  @override
  ConsumerState<ConsumerDashboard> createState() => _ConsumerDashboardState();
}

class _ConsumerDashboardState extends ConsumerState<ConsumerDashboard> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkAppBlockStatus();
      InAppUpdateService.checkForPlayUpdate();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkAppBlockStatus();
      InAppUpdateService.checkForPlayUpdate();
    }
  }

  Future<void> _checkAppBlockStatus() async {
    final user = ref.read(sessionProvider).currentUser;
    if (user == null) return;

    final appId = user.appId ?? 0;

    try {
      final url = ApiEndpoints.getUserAppDetailsUrl(userId: user.id, appId: appId);
      final dio = DioClient().dio;
      final response = await dio.get(url);
      if (response.statusCode == 200) {
        final data = response.data;
        final map = data is String ? jsonDecode(data) : data;
        if (map != null && map['responseData'] != null) {
          final isBlock = map['responseData']['isBlock'] == true;
          if (isBlock && mounted) {
            _showBlockDialogAndLogout();
          }
        }
      }
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionError || 
          e.type == DioExceptionType.unknown || 
          e.type == DioExceptionType.connectionTimeout) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppLocalizations.of(context)!.noInternetConnection),
              behavior: SnackBarBehavior.floating,
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (_) {
      // Ignore other errors to avoid blocking UI
    }
  }

  void _showBlockDialogAndLogout() {
    final loc = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Text(loc.appBlocked),
        content: Text(loc.accountBlockedLogout),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              ref.read(sessionProvider.notifier).logout();
              context.go('/login');
            },
            child: Text(loc.ok),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(consumerDashboardCountProvider, (previous, next) {
      // Trigger when transitioning to a refreshing state (tab switch) 
      // or when it's the very first load
      if ((previous != null && next.isRefreshing && !previous.isRefreshing) || 
          (previous == null)) {
        _checkAppBlockStatus();
      }
    });

    final l10n = AppLocalizations.of(context)!;
    final user = ref.watch(sessionProvider).currentUser;
    final userName = user?.fullName ?? '';

    final dashboardCountAsync = ref.watch(consumerDashboardCountProvider);
    final allAsync = ref.watch(consumerDigiTpListProvider(0));
    final appVersionAsync = ref.watch(appVersionProvider);

    final allItems = allAsync.valueOrNull?.items ?? [];

    final countData = dashboardCountAsync.valueOrNull?.responseData;
    final notReceivedCount = countData?.notReceivedCount ?? 0;
    final inTransitCount = countData?.inTransitCount ?? 0;
    final deliveredCount = countData?.deliveredCount ?? 0;
    final totalCount = countData?.totalCount ?? (notReceivedCount + inTransitCount + deliveredCount);

    // Convert live items to DeliveryItemSummary for recent deliveries
    final List<DeliveryItemSummary> recentDeliveries = [];

    for (final item in allItems) {
      final isDelivered = (item.invoiceStatusId == 3) || (item.invoiceStatus?.toLowerCase() == 'delivered');
      if (isDelivered) {
        recentDeliveries.add(
          DeliveryItemSummary(
            id: item.invoiceNo,
            code: item.invoiceNo,
            digiTpNumber: item.invoiceNo,
            vehicleNo: item.vehicleNo,
            purchasedFrom: item.ownerName ?? item.plotName ?? '-',
            status: item.invoiceStatus ?? '-',
            destination: item.destination ?? '-',
            mineralName: item.materialType ?? '-',
            quantity: '${item.quantity ?? 0} ${UnitLocalizer.localize(item.mineralUnit, l10n.localeName) ?? '-'}',
            rawItem: item,
            onViewDigiTp: () => showDigiTpPassModal(context, item: item),
          ),
        );
      } else {
        recentDeliveries.add(
          DeliveryItemSummary(
            id: item.invoiceNo,
            code: item.invoiceNo,
            digiTpNumber: item.invoiceNo,
            vehicleNo: item.vehicleNo,
            purchasedFrom: item.plotName ?? item.ownerName ?? '-',
            status: item.invoiceStatus ?? '-',
            destination: item.destination ?? '-',
            mineralName: item.materialType ?? '-',
            quantity: '${item.quantity ?? 0} ${UnitLocalizer.localize(item.mineralUnit, l10n.localeName) ?? '-'}',
            onTrackVehicle: () => context.push('/deliveries/${item.invoiceNo}/live-tracking?vehicleNo=${item.vehicleNo ?? item.invoiceNo}'),
            onViewDigiTp: () => showDigiTpPassModal(context, item: item),
          ),
        );
      }
    }

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: Column(
        children: [
          HomeHeader(
            userName: userName,
            notificationCount: inTransitCount > 0 ? inTransitCount : 0,
            onNotificationClick: () {},
          ),
          Expanded(
            child: RefreshIndicator(
              color: AppColors.primary700,
              onRefresh: () async {
                ref.invalidate(consumerDashboardCountProvider);
                ref.invalidate(consumerDigiTpListProvider(0));
                await Future.wait([
                  ref.refresh(consumerDashboardCountProvider.future),
                  ref.refresh(consumerDigiTpListProvider(0).future),
                ]);
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                  // 1. Core Module Stat Cards (3 columns - summary display only)
                  Column(
                    children: [
                      Row(
                        children: [
                          // DigiTP Deliveries (totalCount)
                          Expanded(
                            child: _buildStatCard(
                              count: dashboardCountAsync.isLoading ? '...' : (totalCount == 0 ? '0' : totalCount.toString().padLeft(2, '0')),
                              label: l10n.digitpDeliveries,
                              bgColor: const Color(0xFFEEF5FD),
                              borderColor: const Color(0xFFD6E5F8),
                              textColor: const Color(0xFF134280),
                            ),
                          ),
                          const SizedBox(width: 8),
                          // Received Material (deliveredCount)
                          Expanded(
                            child: _buildStatCard(
                              count: dashboardCountAsync.isLoading ? '...' : (deliveredCount == 0 ? '0' : deliveredCount.toString().padLeft(2, '0')),
                              label: l10n.receivedMaterial,
                              bgColor: const Color(0xFFF0FDF4),
                              borderColor: const Color(0xFFBBF7D0),
                              textColor: const Color(0xFF15803D),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          // In Transit Vehicles (inTransitCount)
                          Expanded(
                            child: _buildStatCard(
                              count: dashboardCountAsync.isLoading ? '...' : (inTransitCount == 0 ? '0' : inTransitCount.toString().padLeft(2, '0')),
                              label: l10n.inTransitVehicles,
                              bgColor: const Color(0xFFF7F0FD),
                              borderColor: const Color(0xFFEBD9FB),
                              textColor: const Color(0xFF7E22CE),
                            ),
                          ),
                          const SizedBox(width: 8),
                          // Not Received (notReceivedCount)
                          Expanded(
                            child: _buildStatCard(
                              count: dashboardCountAsync.isLoading ? '...' : (notReceivedCount == 0 ? '0' : notReceivedCount.toString().padLeft(2, '0')),
                              label: l10n.digitpsNotReceived,
                              bgColor: const Color(0xFFFEF2F2),
                              borderColor: const Color(0xFFFCA5A5),
                              textColor: const Color(0xFFDC2626),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // 2. Core Actions Header
                  Text(
                    l10n.coreServices,

                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                      color: Color(0xFF737373),
                    ),
                  ),

                  // Core Actions Box
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE5E7EB)),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x05000000),
                          blurRadius: 4,
                          offset: Offset(0, 1),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildQuickServiceItem(
                          icon: Icons.assignment_turned_in_outlined,
                          title: l10n.digitpPasses,
                          onTap: () => context.go('/activity'),
                        ),
                        _buildQuickServiceItem(
                          icon: Icons.qr_code_2,
                          title: l10n.receiveMaterialAction,
                          onTap: () => context.push('/receive'),
                        ),
                        _buildQuickServiceItem(
                          icon: Icons.local_shipping_outlined,
                          title: l10n.trackVehicle,
                          onTap: () => context.push('/deliveries/in-transit'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Citizen Services Header (Normal Consumer Allowed Services)
                  Text(
                    l10n.citizenServices,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                      color: Color(0xFF737373),
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Citizen Services Box
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE5E7EB)),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x05000000),
                          blurRadius: 4,
                          offset: Offset(0, 1),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildQuickServiceItem(
                          icon: Icons.domain_add_outlined,
                          title: l10n.registerProject,
                          width: 100,
                          onTap: () => context.push('/consumer/projects'),
                        ),
                        _buildQuickServiceItem(
                          icon: Icons.travel_explore_outlined,
                          title: l10n.findMineralPlaces,
                          width: 110,
                          onTap: () => context.push('/minerals/stock-points'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // 3. Recent DigiTP Deliveries Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l10n.recentDeliveriesHeader,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                          color: Color(0xFF737373),
                        ),
                      ),
                      GestureDetector(
                        onTap: () => context.go('/activity'),
                        child: Row(
                          children: [
                            Text(
                              l10n.viewAll,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary700,
                              ),
                            ),
                            const SizedBox(width: 2),
                            const Icon(Icons.arrow_forward, size: 13, color: AppColors.primary700),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),
                  // Recent Deliveries Cards
                  if (recentDeliveries.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(20),
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE5E7EB)),
                      ),
                      child: Text(
                        l10n.noRecentDeliveries,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 13, color: AppColors.inkSecondary),
                      ),
                    )
                  else
                    ListView.separated(
                      padding: EdgeInsets.zero,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: recentDeliveries.length > 50 ? 50 : recentDeliveries.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        return DeliverySummaryCardWidget(item: recentDeliveries[index]);
                      },
                    ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        'V${appVersionAsync.valueOrNull ?? '...'}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.neutral500,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ],
    ),
  );
}




  Widget _buildStatCard({
    required String count,
    required String label,
    required Color bgColor,
    required Color borderColor,
    required Color textColor,
  }) {
    return Container(
      constraints: const BoxConstraints(minHeight: 76),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Text(
            count,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: textColor,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: Color(0xFF525252),
              height: 1.1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickServiceItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    double width = 76,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: width,
        child: Column(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: const BoxDecoration(
                color: Color(0xFFEEF4FE),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: const Color(0xFF2563EB), size: 22),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: Color(0xFF404040),
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
