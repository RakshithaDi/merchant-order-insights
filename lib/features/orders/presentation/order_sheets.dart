import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/gradient_button.dart';
import '../domain/order_models.dart';
import 'orders_bloc.dart';

Future<void> showOrderDetails(BuildContext context, MerchantOrder order) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => _SheetFrame(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          const Center(
            child: Text('View Order Details', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          ),
          const SizedBox(height: 16),
          _TimelineItem(
            title: order.waybill,
            lines: [
              'COD: Rs.${order.cod.toStringAsFixed(0)}',
              'Weight: ${order.weightKg}kg',
              'Created on: ${order.createdAt}',
            ],
          ),
          _TimelineItem(
            title: 'Merchant Details',
            lines: [
              order.merchantName,
              order.merchantCode,
              'Pickup Address: ${order.pickupAddress}',
              'Origin City: ${order.originCity}',
              'Origin Warehouse: ${order.originWarehouse}',
            ],
          ),
          _TimelineItem(
            title: 'Customer Details',
            lines: [
              order.customerName,
              order.destinationAddress,
              order.customerEmail,
              order.customerPhone,
              'Destination City: ${order.destinationCity}',
              'Destination Warehouse: ${order.destinationWarehouse}',
            ],
          ),
        ],
      ),
    ),
  );
}

Future<void> showOrderHistory(BuildContext context, MerchantOrder order) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => _HistorySheet(order: order),
  );
}

class _HistorySheet extends StatefulWidget {
  const _HistorySheet({required this.order});

  final MerchantOrder order;

  @override
  State<_HistorySheet> createState() => _HistorySheetState();
}

class _HistorySheetState extends State<_HistorySheet> {
  int _tab = 0;
  late Future<List<HistoryEvent>> _history;
  late Future<List<HistoryEvent>> _invoices;
  late Future<List<OrderRemark>> _remarks;
  final _remark = TextEditingController();
  final _tags = TextEditingController();

  @override
  void initState() {
    super.initState();
    final repo = context.read<OrdersBloc>().repository;
    _history = repo.history(widget.order.id);
    _invoices = repo.invoiceHistory(widget.order.id);
    _remarks = repo.remarks(widget.order.id);
  }

  @override
  void dispose() {
    _remark.dispose();
    _tags.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _SheetFrame(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _TabLabel(label: 'Order History', selected: _tab == 0, onTap: () => setState(() => _tab = 0)),
              _TabLabel(label: 'Invoice History', selected: _tab == 1, onTap: () => setState(() => _tab = 1)),
              _TabLabel(label: 'General Remark', selected: _tab == 2, onTap: () => setState(() => _tab = 2)),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(child: _tab == 2 ? _remarksTab() : _historyTab(_tab == 0 ? _history : _invoices)),
        ],
      ),
    );
  }

  Widget _historyTab(Future<List<HistoryEvent>> future) {
    return FutureBuilder<List<HistoryEvent>>(
      future: future,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final events = snapshot.data!;
        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          itemCount: events.length,
          itemBuilder: (context, index) {
            final event = events[index];
            return _TimelineItem(
              title: event.title,
              lines: [
                if (event.detail.isNotEmpty) event.detail,
                event.actor,
                event.role,
              ],
            );
          },
        );
      },
    );
  }

  Widget _remarksTab() {
    return Column(
      children: [
        Expanded(
          child: FutureBuilder<List<OrderRemark>>(
            future: _remarks,
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final remarks = snapshot.data!;
              if (remarks.isEmpty) {
                return const Center(child: Text('No remarks yet'));
              }
              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: remarks.length,
                itemBuilder: (context, index) {
                  final remark = remarks[index];
                  return _TimelineItem(
                    title: 'Remarked By    :  ${remark.remarkedBy}',
                    lines: [
                      'Remark            :  ${remark.remark}',
                      'Tags                :  ${remark.tags}',
                      'Remark Date   :  ${remark.remarkDate}',
                      'Read By           :  ${remark.readBy}',
                    ],
                  );
                },
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(
            children: [
              TextField(
                controller: _remark,
                decoration: const InputDecoration(
                  hintText: 'Add a remark',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _tags,
                decoration: const InputDecoration(
                  hintText: 'Tags (optional)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              GradientButton(
                label: 'Add remark',
                onPressed: () async {
                  final bloc = context.read<OrdersBloc>();
                  bloc.add(OrderRemarkSubmitted(
                    orderId: widget.order.id,
                    remark: _remark.text,
                    tags: _tags.text,
                  ));
                  await Future<void>.delayed(const Duration(milliseconds: 400));
                  if (!mounted) return;
                  setState(() {
                    _remarks = bloc.repository.remarks(widget.order.id);
                    _remark.clear();
                    _tags.clear();
                  });
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SheetFrame extends StatelessWidget {
  const _SheetFrame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.82,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Column(
        children: [
          Align(
            alignment: Alignment.topRight,
            child: IconButton(
              icon: const Icon(Icons.close),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          Expanded(child: child),
        ],
      ),
    );
  }
}

class _TabLabel extends StatelessWidget {
  const _TabLabel({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: selected ? AppColors.text : AppColors.muted,
            ),
          ),
          const SizedBox(height: 4),
          Container(
            height: 2,
            width: 72,
            color: selected ? AppColors.cyan : Colors.transparent,
          ),
        ],
      ),
    );
  }
}

class _TimelineItem extends StatelessWidget {
  const _TimelineItem({required this.title, required this.lines});

  final String title;
  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: const BoxDecoration(color: AppColors.cyan, shape: BoxShape.circle),
              ),
              Container(width: 2, height: 54, color: const Color(0xFFD6E6F5)),
            ],
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
                for (final line in lines)
                  Text(line, style: const TextStyle(color: AppColors.muted, fontSize: 12, height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
