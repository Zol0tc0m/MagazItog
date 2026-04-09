import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';

abstract class OrderEvent {}
class LoadOrders extends OrderEvent {}
class AddOrder extends OrderEvent {
  final Map<String, dynamic> orderData;
  AddOrder(this.orderData);
}

abstract class OrderState {}
class OrderLoading extends OrderState {}
class OrderLoaded extends OrderState {
  final List<Map<String, dynamic>> orders;
  OrderLoaded(this.orders);
}

class OrderBloc extends Bloc<OrderEvent, OrderState> {
  final _box = Hive.box('orders');

  OrderBloc() : super(OrderLoading()) {
    on<LoadOrders>((event, emit) {
      final data = _box.values.map((e) => Map<String, dynamic>.from(e)).toList();
      emit(OrderLoaded(data.reversed.toList()));
    });

    on<AddOrder>((event, emit) async {
      await _box.add(event.orderData);
      add(LoadOrders());
    });
  }
}