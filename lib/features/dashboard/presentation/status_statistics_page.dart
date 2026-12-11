import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_shell.dart';
import '../domain/dashboard_models.dart';
import 'dashboard_bloc.dart';

class StatusStatisticsPage extends StatefulWidget {
  const StatusStatisticsPage({super.key});

  @override
  State<StatusStatisticsPage> createState() => _StatusStatisticsPageState();
}

class _StatusStatisticsPageState extends State<StatusStatisticsPage> {
  final Set<String> _expanded = {'pickup_rider_assigned'};
  bool _showAll = false;

  @override
  void initState() {
    super.initState();
    if (context.read<DashboardBloc>().state.status != DashboardStatus.success) {
      context.read<DashboardBloc>().add(DashboardRequested());
    }
  }

  @override
  Widget build(BuildContext context) {
    return MerchantScaffold(
      title: 'Status Statistics',
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, size: 18),
        onPressed: () => context.pop(),
      ),
      body: BlocBuilder<DashboardBloc, DashboardState>(
        builder: (context, state) {
          if (state.status != DashboardStatus.success) {
            return const Center(child: CircularProgressIndicator());
          }
          final items = _showAll ? state.statuses : state.statuses.take(6).toList();
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              for (final item in items) _StatusTile(
                stat: item,
                expanded: _expanded.contains(item.status),
                onTap: () {
                  setState(() {
                    if (_expanded.contains(item.status)) {
                      _expanded.remove(item.status);
                    } else {
                      _expanded.add(item.status);
                    }
                  });
                },
                onOpen: () => context.push('/orders/list/${item.status}'),
              ),
              TextButton(
                onPressed: () => setState(() => _showAll = !_showAll),
                child: Text(_showAll ? 'see less' : 'see more'),
              ),
              const Center(
                child: Text(
                  'Powerd by curfox.lk',
                  style: TextStyle(color: AppColors.muted, fontSize: 12),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _StatusTile extends StatelessWidget {
  const _StatusTile({
    required this.stat,
    required this.expanded,
    required this.onTap,
    required this.onOpen,
  });

  final StatusStat stat;
  final bool expanded;
  final VoidCallback onTap;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Color(0x12000000), blurRadius: 10, offset: Offset(0, 3)),
        ],
      ),
      child: Column(
        children: [
          ListTile(
            onTap: onTap,
            leading: CircleAvatar(
              backgroundColor: _color(stat.status),
              child: Icon(_icon(stat.status), color: Colors.white, size: 18),
            ),
            title: Text(stat.label, style: const TextStyle(fontWeight: FontWeight.w600)),
            trailing: Icon(expanded ? Icons.expand_less : Icons.expand_more),
          ),
          if (expanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(child: _MiniStat(label: 'No of Orders', value: '${stat.orderCount}')),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _MiniStat(
                          label: 'Delivery Charge',
                          value: stat.deliveryCharge.toStringAsFixed(2),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Text('Ratio  :  ${stat.ratio}%'),
                      const Spacer(),
                      TextButton(onPressed: onOpen, child: const Text('View orders')),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Color _color(String status) {
    switch (status) {
      case 'pickup_rider_assigned':
        return const Color(0xFF7C6CF0);
      case 'picked_up':
        return const Color(0xFFF0A202);
      case 'confirmed':
        return const Color(0xFF3CB371);
      case 'cancelled':
        return const Color(0xFFE15B64);
      case 'delivered':
        return const Color(0xFF4FD1C5);
      default:
        return AppColors.accent;
    }
  }

  IconData _icon(String status) {
    switch (status) {
      case 'pickup_rider_assigned':
        return Icons.add;
      case 'cancelled':
        return Icons.replay;
      case 'delivered':
      case 'partially_delivered':
        return Icons.check;
      default:
        return Icons.check;
    }
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F8FC),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: AppColors.muted, fontSize: 12)),
          const SizedBox(height: 6),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
