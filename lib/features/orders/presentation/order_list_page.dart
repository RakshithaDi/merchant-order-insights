import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/widgets/app_shell.dart';
import '../../notifications/data/notification_service.dart';
import '../domain/order_models.dart';
import 'order_sheets.dart';
import 'orders_bloc.dart';

class OrderListPage extends StatefulWidget {
  const OrderListPage({super.key, required this.status});

  final String status;

  @override
  State<OrderListPage> createState() => _OrderListPageState();
}

class _OrderListPageState extends State<OrderListPage> {
  @override
  void initState() {
    super.initState();
    context.read<OrdersBloc>().add(OrdersRequested(status: widget.status));
  }

  @override
  Widget build(BuildContext context) {
    return MerchantScaffold(
      title: 'My Orders',
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, size: 18),
        onPressed: () => context.pop(),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.download_outlined),
          onPressed: () => context.read<OrdersBloc>().add(OrdersExportRequested()),
        ),
      ],
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
            child: Text(
              OrderStatus.label(widget.status),
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(
            child: BlocConsumer<OrdersBloc, OrdersState>(
              listener: (context, state) async {
                if (state.exportedPath != null) {
                  final notifications = context.read<NotificationService>();
                  final fileName = state.exportedPath!.split('/').last;
                  final status = state.filter;
                  final rowCount = state.orders.length;
                  await SharePlus.instance.share(
                    ShareParams(files: [XFile(state.exportedPath!)]),
                  );
                  await notifications.storeExport(
                    fileName: fileName,
                    status: status,
                    rowCount: rowCount,
                  );
                } else if (state.message != null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(state.message!)),
                  );
                }
              },
              builder: (context, state) {
                if (state.status == OrdersStatus.loading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state.status == OrdersStatus.failure) {
                  return ErrorView(
                    message: state.message ?? 'Unable to load orders',
                    onRetry: () => context.read<OrdersBloc>().add(
                          OrdersRequested(status: widget.status),
                        ),
                  );
                }
                if (state.orders.isEmpty) {
                  return const Center(child: Text('No orders in this status'));
                }
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  itemCount: state.orders.length,
                  itemBuilder: (context, index) {
                    final order = state.orders[index];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: const [
                          BoxShadow(color: Color(0x10000000), blurRadius: 8, offset: Offset(0, 2)),
                        ],
                      ),
                      child: ListTile(
                        title: Text(order.waybill, style: const TextStyle(fontWeight: FontWeight.w600)),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            StatusChip(
                              status: order.status,
                              label: OrderStatus.label(order.status),
                            ),
                            PopupMenuButton<String>(
                              onSelected: (value) {
                                if (value == 'details') {
                                  showOrderDetails(context, order);
                                } else if (value == 'history') {
                                  showOrderHistory(context, order);
                                } else if (value == 'track') {
                                  context.push('/orders/${order.id}/track');
                                }
                              },
                              itemBuilder: (context) => const [
                                PopupMenuItem(value: 'details', child: Text('View details')),
                                PopupMenuItem(value: 'history', child: Text('History & remarks')),
                                PopupMenuItem(value: 'track', child: Text('Track order')),
                              ],
                            ),
                          ],
                        ),
                        onTap: () => showOrderDetails(context, order),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
