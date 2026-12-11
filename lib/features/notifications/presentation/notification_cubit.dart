import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AppNotice extends Equatable {
  const AppNotice({
    required this.title,
    required this.body,
    required this.createdAt,
  });

  final String title;
  final String body;
  final DateTime createdAt;

  @override
  List<Object?> get props => [title, body, createdAt];
}

class NotificationState extends Equatable {
  const NotificationState({this.items = const []});

  final List<AppNotice> items;

  @override
  List<Object?> get props => [items];
}

class NotificationCubit extends Cubit<NotificationState> {
  NotificationCubit() : super(const NotificationState());

  void add(String title, String body) {
    emit(NotificationState(items: [
      AppNotice(title: title, body: body, createdAt: DateTime.now()),
      ...state.items,
    ]));
  }
}
