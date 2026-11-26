import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../domain/enquiry.dart';
import '../../shared/widgets/app_scaffold.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_badge.dart';
import '../../shared/widgets/app_button.dart';

// Live enquiries state - returns empty list when no enquiries exist
final enquiriesProvider = StateProvider<List<Enquiry>>((ref) {
  return const [];
});

class EnquiriesScreen extends ConsumerWidget {
  const EnquiriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final enquiries = ref.watch(enquiriesProvider);

    return AppScaffold(
      title: 'Mineral Enquiries',
      showBackButton: true,
      bottomActionButton: AppButton(
        label: '+ Raise Mineral Enquiry',
        onPressed: () => context.push('/enquiries/create'),
      ),
      body: enquiries.isEmpty
          ? const Center(child: Text('No enquiries raised.'))
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: enquiries.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final enq = enquiries[index];

                return AppCard(
                  onTap: () => context.push('/enquiries/detail', extra: enq),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            enq.enquiryNumber,
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.primary700),
                          ),
                          AppBadge(
                            label: enq.status == EnquiryStatus.responded ? 'Quote Ready' : enq.status.value,
                            variant: enq.status == EnquiryStatus.responded ? AppBadgeVariant.success : AppBadgeVariant.warning,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        enq.mineralName,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.ink),
                      ),
                      const SizedBox(height: 4),
                      Text('Quarry: ${enq.stockPointName}', style: const TextStyle(fontSize: 13, color: AppColors.inkSecondary)),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Quantity: ${enq.requiredQuantity.formatted}',
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.ink),
                          ),
                          Text(
                            'Req by: ${enq.requiredByDate}',
                            style: const TextStyle(fontSize: 12, color: AppColors.inkSecondary),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
