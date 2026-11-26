import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../providers/consumer_dashboard_count_provider.dart';
import '../../../providers/consumer_digitp_provider.dart';
import '../../../providers/consumer_projects_provider.dart';
import '../../../providers/session_provider.dart';
import '../../../shared/widgets/digitp_modal.dart';
import 'home_header.dart';
import 'delivery_summary_card.dart';

class OrganizationDashboard extends ConsumerWidget {
  const OrganizationDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(sessionProvider).currentUser;
    final userName = (user?.fullName != null && user!.fullName.trim().isNotEmpty)
        ? user.fullName
        : 'Organization';

    final projectsState = ref.watch(consumerProjectsProvider);
    final dashboardCountAsync = ref.watch(consumerDashboardCountProvider);
    final allDigiTpAsync = ref.watch(consumerDigiTpListProvider(0));

    final countData = dashboardCountAsync.valueOrNull?.responseData;
    final inTransitCount = countData?.inTransitCount ?? 0;
    final allItems = allDigiTpAsync.valueOrNull?.items ?? [];
    final totalDigiTpCount = countData?.totalCount ?? allItems.length;
    final projectsCount = projectsState.projects.length;

    // Convert live items to DeliveryItemSummary for recent deliveries
    final List<DeliveryItemSummary> deliveries = [];
    for (final item in allItems) {
      final isDelivered = (item.invoiceStatusId == 3) ||
          (item.invoiceStatus?.toLowerCase() == 'delivered');
      deliveries.add(
        DeliveryItemSummary(
          id: item.invoiceNo,
          code: item.invoiceNo,
          digiTpNumber: item.invoiceNo,
          vehicleNo: item.vehicleNo,
          purchasedFrom: item.plotName ?? item.ownerName ?? '-',
          status: item.invoiceStatus ?? '-',
          destination: item.destination ?? '-',
          mineralName: item.materialType ?? '-',
          quantity: '${item.quantity ?? 0} ${item.mineralUnit ?? '-'}',
          rawItem: item,
          onTrackVehicle: isDelivered
              ? null
              : () => context.push(
                  '/deliveries/${item.invoiceNo}/live-tracking?vehicleNo=${item.vehicleNo ?? item.invoiceNo}'),
          onViewDigiTp: () => showDigiTpPassModal(context, item: item),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: Column(
        children: [
          HomeHeader(
            userName: userName,
            notificationCount: inTransitCount > 0 ? inTransitCount : 0,
            onNotificationClick: () => _showAttentionSheet(context),
          ),
          Expanded(
            child: RefreshIndicator(
              color: AppColors.primary700,
              onRefresh: () async {
                ref.invalidate(consumerDashboardCountProvider);
                ref.invalidate(consumerDigiTpListProvider(0));
                ref.invalidate(consumerProjectsProvider);
                await Future.wait([
                  ref.refresh(consumerDashboardCountProvider.future),
                  ref.refresh(consumerDigiTpListProvider(0).future),
                  ref.read(consumerProjectsProvider.notifier).refresh(),
                ]);
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                  // 1. Stat Cards (3x2 grid = 6 cards)
                  GridView.count(
                    crossAxisCount: 3,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                    childAspectRatio: 1.15,
                    children: [
                      // Projects
                      _buildStatCard(
                        count: projectsCount.toString().padLeft(2, '0'),
                        label: 'Projects',
                        bgColor: const Color(0xFFEEF5FD),
                        borderColor: const Color(0xFFD6E5F8),
                        textColor: const Color(0xFF134280),
                        onTap: () => context.go('/organization/projects'),
                      ),
                      // Pending Application
                      _buildStatCard(
                        count: '00',
                        label: 'Pending\nApplication',
                        bgColor: const Color(0xFFFEF9E7),
                        borderColor: const Color(0xFFFCE8B2),
                        textColor: const Color(0xFFB45309),
                        onTap: () => context.push('/excavation'),
                      ),
                      // Pending Demand note
                      _buildStatCard(
                        count: '00',
                        label: 'Pending\nDemand note',
                        bgColor: const Color(0xFFFDE8E8),
                        borderColor: const Color(0xFFFBCACA),
                        textColor: const Color(0xFFB91C1C),
                        onTap: () => context.push('/excavation'),
                      ),
                      // DigiTP Created
                      _buildStatCard(
                        count: totalDigiTpCount.toString().padLeft(2, '0'),
                        label: 'DigiTP Created',
                        bgColor: const Color(0xFFEEF5FD),
                        borderColor: const Color(0xFFD6E5F8),
                        textColor: const Color(0xFF134280),
                        onTap: () => context.go('/activity'),
                      ),
                      // In Transit
                      _buildStatCard(
                        count: inTransitCount.toString().padLeft(2, '0'),
                        label: 'In Transit',
                        bgColor: const Color(0xFFF7F0FD),
                        borderColor: const Color(0xFFEBD9FB),
                        textColor: const Color(0xFF7E22CE),
                        onTap: () => context.push('/deliveries/in-transit'),
                      ),
                      // Permits
                      _buildStatCard(
                        count: '00',
                        label: 'Permits',
                        bgColor: const Color(0xFFF7F0FD),
                        borderColor: const Color(0xFFEBD9FB),
                        textColor: const Color(0xFF7E22CE),
                        onTap: () => context.push('/excavation'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // 2. Quick Services Header
                  const Text(
                    'QUICK SERVICES',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                      color: Color(0xFF737373),
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Quick Services Box (White card with 7 actions across 4 columns)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFE5E7EB)),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x05000000),
                          blurRadius: 4,
                          offset: Offset(0, 1),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        // Row 1: Register Project, Apply for Permits, Find Mineral Places, Register Supervisor
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: _buildQuickServiceItem(
                                icon: Icons.create_new_folder_outlined,
                                title: 'Register\nProject',
                                onTap: () => context.push('/organization/projects/create'),
                              ),
                            ),
                            Expanded(
                              child: _buildQuickServiceItem(
                                icon: Icons.description_outlined,
                                title: 'Apply for\nPermits',
                                onTap: () => context.push('/excavation/new'),
                              ),
                            ),
                            Expanded(
                              child: _buildQuickServiceItem(
                                icon: Icons.search,
                                title: 'Find Mineral\nPlaces',
                                onTap: () => context.push('/minerals/stock-points'),
                              ),
                            ),
                            Expanded(
                              child: _buildQuickServiceItem(
                                icon: Icons.person_add_alt_outlined,
                                title: 'Register\nSupervisor',
                                onTap: () => context.push('/organization/supervisors/create'),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        // Row 2: Track Vehicle, Scan QR to Receive, Demand Notes + 1 empty spacer column
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: _buildQuickServiceItem(
                                icon: Icons.local_shipping_outlined,
                                title: 'Track Vehicle',
                                onTap: () => context.push('/deliveries/in-transit'),
                              ),
                            ),
                            Expanded(
                              child: _buildQuickServiceItem(
                                icon: Icons.qr_code_scanner,
                                title: 'Scan QR to\nReceive',
                                onTap: () => context.push('/receiving/scan'),
                              ),
                            ),
                            Expanded(
                              child: _buildQuickServiceItem(
                                icon: Icons.access_time_outlined,
                                title: 'Demand\nNotes',
                                onTap: () => context.push('/excavation'),
                              ),
                            ),
                            const Expanded(child: SizedBox()),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // 3. Recent Deliveries Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'RECENT DELIVERIES',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                          color: Color(0xFF737373),
                        ),
                      ),
                      GestureDetector(
                        onTap: () => context.go('/activity'),
                        child: const Row(
                          children: [
                            Text(
                              'View All',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary700,
                              ),
                            ),
                            SizedBox(width: 2),
                            Icon(Icons.arrow_forward, size: 13, color: AppColors.primary700),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Recent Deliveries Cards
                  if (deliveries.isEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFE5E7EB)),
                      ),
                      child: const Column(
                        children: [
                          Icon(Icons.inbox_outlined, size: 36, color: Color(0xFF9CA3AF)),
                          SizedBox(height: 8),
                          Text(
                            'No recent deliveries',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF4B5563),
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Minor mineral deliveries will appear here once passes are issued.',
                            style: TextStyle(fontSize: 12, color: Color(0xFF9CA3AF)),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    )
                  else
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: deliveries.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        return DeliverySummaryCardWidget(item: deliveries[index]);
                      },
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
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              count,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: textColor,
                letterSpacing: -0.5,
              ),
            ),
            Text(
              label,
              style: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w500,
                color: Color(0xFF525252),
                height: 1.1,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickServiceItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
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
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: Color(0xFF334155),
                height: 1.25,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAttentionSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Attention Required',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.ink),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Deliveries, discrepancies, and application notices requiring your action.',
                  style: TextStyle(fontSize: 13, color: AppColors.inkSecondary),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFFBEB),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFFDE68A)),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.warning_amber_rounded, color: Color(0xFFD97706), size: 20),
                      SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Demand Note Payment Due',
                              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.ink),
                            ),
                            Text(
                              'DN-PLG-2024-0312 for ₹1,48,000 is awaiting statutory payment.',
                              style: TextStyle(fontSize: 12, color: Color(0xFF78350F)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
