import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_shell.dart';
import '../../dashboard/domain/dashboard_models.dart';
import '../../dashboard/presentation/dashboard_bloc.dart';
import '../domain/order_models.dart';

class OrdersHomePage extends StatefulWidget {
  const OrdersHomePage({super.key});

  @override
  State<OrdersHomePage> createState() => _OrdersHomePageState();
}

class _OrdersHomePageState extends State<OrdersHomePage> {
  @override
  void initState() {
    super.initState();
    context.read<DashboardBloc>().add(DashboardRequested());
  }

  @override
  Widget build(BuildContext context) {
    return MerchantScaffold(
      title: 'My Orders',
      body: BlocBuilder<DashboardBloc, DashboardState>(
        builder: (context, state) {
          if (state.status != DashboardStatus.success) {
            if (state.status == DashboardStatus.failure) {
              return ErrorView(
                message: state.message ?? 'Unable to load orders',
                onRetry: () => context.read<DashboardBloc>().add(DashboardRequested()),
              );
            }
            return const Center(child: CircularProgressIndicator());
          }
          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.05,
            ),
            itemCount: state.buckets.length,
            itemBuilder: (context, index) {
              final bucket = state.buckets[index];
              return InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => context.push('/orders/list/${bucket.status}'),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: const [
                      BoxShadow(color: Color(0x12000000), blurRadius: 10, offset: Offset(0, 3)),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(_icon(bucket.status), color: AppColors.accent),
                      const Spacer(),
                      Text(
                        formatCompact(bucket.amount),
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
                      ),
                      Text(
                        bucket.label,
                        style: const TextStyle(color: AppColors.muted, fontSize: 12),
                      ),
                      Text(
                        '${bucket.count} orders',
                        style: const TextStyle(fontSize: 11, color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  IconData _icon(String status) {
    switch (status) {
      case OrderStatus.all:
        return Icons.inventory_2_outlined;
      case OrderStatus.draft:
        return Icons.edit_note;
      case OrderStatus.confirmed:
        return Icons.card_giftcard;
      case OrderStatus.cancelled:
        return Icons.local_shipping_outlined;
      case OrderStatus.delivered:
        return Icons.paid_outlined;
      case OrderStatus.partiallyDelivered:
        return Icons.verified;
      case OrderStatus.rescheduled:
        return Icons.schedule;
      default:
        return Icons.error_outline;
    }
  }
}
