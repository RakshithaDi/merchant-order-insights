import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_shell.dart';
import '../domain/dashboard_models.dart';
import 'dashboard_bloc.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  @override
  void initState() {
    super.initState();
    context.read<DashboardBloc>().add(DashboardRequested());
  }

  @override
  Widget build(BuildContext context) {
    return MerchantScaffold(
      title: 'Dashboard',
      body: BlocBuilder<DashboardBloc, DashboardState>(
        builder: (context, state) {
          if (state.status == DashboardStatus.loading ||
              state.status == DashboardStatus.initial) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.status == DashboardStatus.failure) {
            return ErrorView(
              message: state.message ?? 'Unable to load dashboard',
              onRetry: () => context.read<DashboardBloc>().add(DashboardRequested()),
            );
          }
          return RefreshIndicator(
            onRefresh: () async {
              context.read<DashboardBloc>().add(DashboardRequested());
            },
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                _StatCard(
                  title: 'Orders Statistics',
                  children: [
                    _Metric(
                      icon: Icons.inventory_2_outlined,
                      color: const Color(0xFF5B8DEF),
                      value: formatCompact(state.orders?.ordersCount ?? 0),
                      label: 'Orders\nCount',
                    ),
                    _Metric(
                      icon: Icons.payments_outlined,
                      color: const Color(0xFFE07A9A),
                      value: formatCompact(state.orders?.totalDeliveryCharge ?? 0),
                      label: 'Total\nDelivery\nCharge',
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _StatCard(
                  title: 'Finance Statistics',
                  children: [
                    _Metric(
                      icon: Icons.account_balance_wallet_outlined,
                      color: const Color(0xFF3CB371),
                      value: formatCompact(state.finance?.invoiceValue ?? 0),
                      label: 'Invoice\nvalue',
                    ),
                    _Metric(
                      icon: Icons.bar_chart,
                      color: const Color(0xFF5B8DEF),
                      value: formatCompact(state.finance?.pendingInvoice ?? 0),
                      label: 'Pending\nInvoice',
                    ),
                    _Metric(
                      icon: Icons.paid_outlined,
                      color: const Color(0xFFF0A202),
                      value: formatCompact(state.finance?.paidInvoiceValue ?? 0),
                      label: 'Paid\nInvoice\nvalue',
                    ),
                    _Metric(
                      icon: Icons.verified_outlined,
                      color: const Color(0xFF3CB371),
                      value: formatCompact(state.finance?.approvedInvoice ?? 0),
                      label: 'Approved\nInvoice',
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  elevation: 1,
                  shadowColor: Colors.black12,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => context.push('/status-statistics'),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                      child: Row(
                        children: [
                          const Icon(Icons.list_alt, color: AppColors.accent),
                          const SizedBox(width: 10),
                          const Expanded(
                            child: Text(
                              'Status Statistics',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                          Text(
                            'show details',
                            style: TextStyle(color: AppColors.cyan.withValues(alpha: 0.9)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                const Center(
                  child: Text(
                    'Powerd by curfox.lk',
                    style: TextStyle(color: AppColors.muted, fontSize: 12),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Color(0x14000000), blurRadius: 12, offset: Offset(0, 4)),
        ],
      ),
      child: Column(
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: children
                .map((child) => SizedBox(width: (MediaQuery.of(context).size.width - 76) / 2, child: child))
                .toList(),
          ),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(
          radius: 18,
          backgroundColor: color.withValues(alpha: 0.15),
          child: Icon(icon, color: color, size: 18),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
              Text(label, style: const TextStyle(color: AppColors.muted, fontSize: 11, height: 1.2)),
            ],
          ),
        ),
      ],
    );
  }
}
