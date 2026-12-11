import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/network/api_exception.dart';
import '../data/excel_exporter.dart';
import '../data/orders_repository.dart';
import '../domain/order_models.dart';

abstract class OrdersEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class OrdersRequested extends OrdersEvent {
  OrdersRequested({this.status = OrderStatus.all});
  final String status;

  @override
  List<Object?> get props => [status];
}

class OrderRemarkSubmitted extends OrdersEvent {
  OrderRemarkSubmitted({
    required this.orderId,
    required this.remark,
    this.tags,
  });

  final String orderId;
  final String remark;
  final String? tags;

  @override
  List<Object?> get props => [orderId, remark, tags];
}

class OrdersExportRequested extends OrdersEvent {}

enum OrdersStatus { initial, loading, success, failure }

class OrdersState extends Equatable {
  const OrdersState({
    this.status = OrdersStatus.initial,
    this.filter = OrderStatus.all,
    this.orders = const [],
    this.remarks = const {},
    this.message,
    this.exportedPath,
  });

  final OrdersStatus status;
  final String filter;
  final List<MerchantOrder> orders;
  final Map<String, List<OrderRemark>> remarks;
  final String? message;
  final String? exportedPath;

  OrdersState copyWith({
    OrdersStatus? status,
    String? filter,
    List<MerchantOrder>? orders,
    Map<String, List<OrderRemark>>? remarks,
    String? message,
    String? exportedPath,
  }) {
    return OrdersState(
      status: status ?? this.status,
      filter: filter ?? this.filter,
      orders: orders ?? this.orders,
      remarks: remarks ?? this.remarks,
      message: message,
      exportedPath: exportedPath,
    );
  }

  @override
  List<Object?> get props => [status, filter, orders, remarks, message, exportedPath];
}

class OrdersBloc extends Bloc<OrdersEvent, OrdersState> {
  OrdersBloc(this.repository, {ExcelExporter? exporter})
      : exporter = exporter ?? ExcelExporter(),
        super(const OrdersState()) {
    on<OrdersRequested>(_onRequested);
    on<OrderRemarkSubmitted>(_onRemark);
    on<OrdersExportRequested>(_onExport);
  }

  final OrdersRepository repository;
  final ExcelExporter exporter;

  Future<void> _onRequested(OrdersRequested event, Emitter<OrdersState> emit) async {
    emit(state.copyWith(status: OrdersStatus.loading, filter: event.status, message: null));
    try {
      final orders = await repository.list(status: event.status);
      emit(state.copyWith(
        status: OrdersStatus.success,
        filter: event.status,
        orders: orders,
      ));
    } on ApiException catch (error) {
      emit(state.copyWith(status: OrdersStatus.failure, message: error.message));
    } catch (_) {
      emit(state.copyWith(
        status: OrdersStatus.failure,
        message: 'Unable to load orders.',
      ));
    }
  }

  Future<void> _onRemark(OrderRemarkSubmitted event, Emitter<OrdersState> emit) async {
    if (event.remark.trim().isEmpty) {
      emit(state.copyWith(message: 'Remark cannot be empty'));
      return;
    }
    try {
      await repository.addRemark(event.orderId, event.remark.trim(), tags: event.tags);
      final remarks = await repository.remarks(event.orderId);
      final next = Map<String, List<OrderRemark>>.from(state.remarks);
      next[event.orderId] = remarks;
      emit(state.copyWith(remarks: next, message: 'Remark added'));
    } on ApiException catch (error) {
      emit(state.copyWith(message: error.message));
    }
  }

  Future<void> loadRemarks(String orderId, Emitter<OrdersState> emit) async {
    final remarks = await repository.remarks(orderId);
    final next = Map<String, List<OrderRemark>>.from(state.remarks);
    next[orderId] = remarks;
    emit(state.copyWith(remarks: next));
  }

  Future<List<OrderRemark>> remarksFor(String orderId) => repository.remarks(orderId);

  Future<void> _onExport(OrdersExportRequested event, Emitter<OrdersState> emit) async {
    try {
      final file = await exporter.writeFile(state.orders, status: state.filter);
      emit(state.copyWith(exportedPath: file.path, message: 'Orders exported'));
    } catch (_) {
      emit(state.copyWith(message: 'Unable to export orders.'));
    }
  }
}
