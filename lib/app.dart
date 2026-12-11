import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'core/network/api_client.dart';
import 'core/storage/session_store.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/data/auth_repository.dart';
import 'features/auth/presentation/auth_bloc.dart';
import 'features/auth/presentation/login_page.dart';
import 'features/auth/presentation/splash_page.dart';
import 'features/dashboard/data/dashboard_repository.dart';
import 'features/dashboard/presentation/dashboard_bloc.dart';
import 'features/dashboard/presentation/dashboard_page.dart';
import 'features/dashboard/presentation/status_statistics_page.dart';
import 'features/notifications/data/notification_service.dart';
import 'features/notifications/presentation/notification_cubit.dart';
import 'features/notifications/presentation/notifications_page.dart';
import 'features/orders/data/orders_repository.dart';
import 'features/orders/presentation/order_list_page.dart';
import 'features/orders/presentation/orders_bloc.dart';
import 'features/orders/presentation/orders_home_page.dart';
import 'features/tracking/presentation/tracking_page.dart';

class MerchantApp extends StatefulWidget {
  const MerchantApp({super.key});

  @override
  State<MerchantApp> createState() => _MerchantAppState();
}

class _MerchantAppState extends State<MerchantApp> {
  late final ApiClient _client;
  late final AuthRepository _authRepository;
  late final DashboardRepository _dashboardRepository;
  late final OrdersRepository _ordersRepository;
  late final NotificationService _notifications;
  late final AuthBloc _authBloc;
  late final DashboardBloc _dashboardBloc;
  late final OrdersBloc _ordersBloc;
  late final NotificationCubit _notificationCubit;
  late final GoRouter _router;
  Timer? _poller;

  @override
  void initState() {
    super.initState();
    _client = ApiClient();
    _authRepository = RemoteAuthRepository(_client, SecureSessionStore());
    _dashboardRepository = DashboardRepository(_client);
    _ordersRepository = OrdersRepository(_client);
    _notifications = NotificationService();
    _authBloc = AuthBloc(_authRepository);
    _dashboardBloc = DashboardBloc(_dashboardRepository);
    _ordersBloc = OrdersBloc(_ordersRepository);
    _notificationCubit = NotificationCubit();
    _router = GoRouter(
      initialLocation: '/splash',
      routes: [
        GoRoute(path: '/splash', builder: (context, state) => const SplashPage()),
        GoRoute(path: '/login', builder: (context, state) => const LoginPage()),
        GoRoute(path: '/dashboard', builder: (context, state) => const DashboardPage()),
        GoRoute(path: '/status-statistics', builder: (context, state) => const StatusStatisticsPage()),
        GoRoute(path: '/orders', builder: (context, state) => const OrdersHomePage()),
        GoRoute(
          path: '/orders/list/:status',
          builder: (context, state) => OrderListPage(status: state.pathParameters['status'] ?? 'all'),
        ),
        GoRoute(
          path: '/orders/:id/track',
          builder: (context, state) => TrackingPage(orderId: state.pathParameters['id'] ?? ''),
        ),
        GoRoute(path: '/notifications', builder: (context, state) => const NotificationsPage()),
      ],
    );
    _notifications.initialize();
    _poller = Timer.periodic(const Duration(seconds: 8), (_) => _checkStatusChanges());
  }

  Future<void> _checkStatusChanges() async {
    if (_authBloc.state.status != AuthStatus.authenticated) return;
    try {
      final orders = await _ordersRepository.list();
      final changes = _notifications.detectChanges(orders);
      for (final change in changes) {
        _notificationCubit.add('Order status updated', change);
        await _notifications.show('Order status updated', change);
      }
    } catch (_) {
      // Polling failures should not interrupt the merchant session.
    }
  }

  @override
  void dispose() {
    _poller?.cancel();
    _authBloc.close();
    _dashboardBloc.close();
    _ordersBloc.close();
    _notificationCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: _ordersRepository),
        RepositoryProvider.value(value: _notifications),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider.value(value: _authBloc),
          BlocProvider.value(value: _dashboardBloc),
          BlocProvider.value(value: _ordersBloc),
          BlocProvider.value(value: _notificationCubit),
        ],
        child: MaterialApp.router(
          title: 'Merchant Insights',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          routerConfig: _router,
        ),
      ),
    );
  }
}
