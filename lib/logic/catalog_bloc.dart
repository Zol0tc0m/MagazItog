import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';

enum SortOption { original, name, priceLow, priceHigh }

abstract class CatalogEvent {}
class LoadCatalog extends CatalogEvent {}
class AddProduct extends CatalogEvent {
  final Map<String, dynamic> product;
  AddProduct(this.product);
}

// НОВОЕ СОБЫТИЕ: Удаление
class DeleteProduct extends CatalogEvent {
  final String id;
  DeleteProduct(this.id);
}

class SortCatalog extends CatalogEvent {
  final SortOption option;
  SortCatalog(this.option);
}

abstract class CatalogState {}
class CatalogLoading extends CatalogState {}
class CatalogLoaded extends CatalogState {
  final List<Map<String, dynamic>> products;
  final SortOption currentSort;
  CatalogLoaded(this.products, {this.currentSort = SortOption.original});
}

class CatalogBloc extends Bloc<CatalogEvent, CatalogState> {
  final _box = Hive.box('products');

  CatalogBloc() : super(CatalogLoading()) {
    on<LoadCatalog>((event, emit) {
      final data = _box.values.map((e) => Map<String, dynamic>.from(e)).toList();
      emit(CatalogLoaded(data, currentSort: SortOption.original));
    });

    on<AddProduct>((event, emit) async {
      await _box.add(event.product);
      add(LoadCatalog());
    });

    // ЛОГИКА УДАЛЕНИЯ
    on<DeleteProduct>((event, emit) async {
      // Находим ключ записи в Hive, у которой поле 'id' совпадает с event.id
      final keyToDelete = _box.keys.firstWhere(
        (k) => _box.get(k)['id'] == event.id,
        orElse: () => null,
      );

      if (keyToDelete != null) {
        await _box.delete(keyToDelete);
        add(LoadCatalog()); // Обновляем список после удаления
      }
    });

    on<SortCatalog>((event, emit) {
      if (state is CatalogLoaded) {
        final rawData = _box.values.map((e) => Map<String, dynamic>.from(e)).toList();
        
        if (event.option == SortOption.original) {
          emit(CatalogLoaded(rawData, currentSort: SortOption.original));
        } else {
          final sortedProducts = List<Map<String, dynamic>>.from(rawData);
          switch (event.option) {
            case SortOption.name:
              sortedProducts.sort((a, b) => a['name'].toString().compareTo(b['name'].toString()));
              break;
            case SortOption.priceLow:
              sortedProducts.sort((a, b) => (a['price'] as num).compareTo(b['price'] as num));
              break;
            case SortOption.priceHigh:
              sortedProducts.sort((a, b) => (b['price'] as num).compareTo(a['price'] as num));
              break;
            default:
              break;
          }
          emit(CatalogLoaded(sortedProducts, currentSort: event.option));
        }
      }
    });
  }
}