import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/network/api_exception.dart';
import '../data/dashboard_repository.dart';
import '../domain/dashboard_models.dart';

abstract class DashboardEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class DashboardRequested extends DashboardEvent {}

enum DashboardStatus { initial, loading, success, failure }

class DashboardState extends Equatable {
  const DashboardState({
    this.status = DashboardStatus.initial,
    this.orders,
    this.finance,
    this.statuses = const [],
    this.buckets = const [],
    this.message,
  });

  final DashboardStatus status;
  final OrderStatistics? orders;
  final FinanceStatistics? finance;
  final List<StatusStat> statuses;
  final List<StatusBucket> buckets;
  final String? message;

  @override
  List<Object?> get props => [status, orders, finance, statuses, buckets, message];
}

class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  DashboardBloc(this._repository) : super(const DashboardState()) {
    on<DashboardRequested>(_onRequested);
  }

  final DashboardRepository _repository;

  Future<void> _onRequested(
    DashboardRequested event,
    Emitter<DashboardState> emit,
  ) async {
    emit(const DashboardState(status: DashboardStatus.loading));
    try {
      final orders = await _repository.orderStatistics();
      final finance = await _repository.financeStatistics();
      final statuses = await _repository.statusStatistics();
      final buckets = await _repository.statusBuckets();
      emit(DashboardState(
        status: DashboardStatus.success,
        orders: orders,
        finance: finance,
        statuses: statuses,
        buckets: buckets,
      ));
    } on ApiException catch (error) {
      emit(DashboardState(status: DashboardStatus.failure, message: error.message));
    } catch (_) {
      emit(const DashboardState(
        status: DashboardStatus.failure,
        message: 'Unable to load dashboard statistics.',
      ));
    }
  }
}
