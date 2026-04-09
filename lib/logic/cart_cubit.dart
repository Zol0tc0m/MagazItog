import 'package:flutter_bloc/flutter_bloc.dart';

class CartCubit extends Cubit<List<Map<String, dynamic>>> {
  CartCubit() : super([]);

  void addToCart(Map<String, dynamic> product) {
    emit([...state, product]);
  }

  void removeFromCart(int index) {
    final newList = List<Map<String, dynamic>>.from(state);
    newList.removeAt(index);
    emit(newList);
  }

  void clearCart() {
    emit([]);
  }
}