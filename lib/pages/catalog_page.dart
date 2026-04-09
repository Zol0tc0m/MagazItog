import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../logic/catalog_bloc.dart';
import '../logic/cart_cubit.dart';
import 'product_detail_page.dart';
import 'cart_page.dart';
import 'orders_page.dart';

class CatalogPage extends StatefulWidget {
  const CatalogPage({super.key});

  @override
  State<CatalogPage> createState() => _CatalogPageState();
}

class _CatalogPageState extends State<CatalogPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.history),
          tooltip: "История заказов",
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const OrdersPage()),
          ),
        ),
        title: const Text('ЭлектроМир', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [
          PopupMenuButton<SortOption>(
            icon: const Icon(Icons.sort),
            onSelected: (SortOption option) {
              context.read<CatalogBloc>().add(SortCatalog(option));
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: SortOption.original,
                child: Row(
                  children: [
                    Icon(Icons.refresh, size: 20, color: Colors.grey),
                    SizedBox(width: 8),
                    Text("По умолчанию"),
                  ],
                ),
              ),
              const PopupMenuItem(value: SortOption.name, child: Text("По названию (А-Я)")),
              const PopupMenuItem(value: SortOption.priceLow, child: Text("Сначала дешевые")),
              const PopupMenuItem(value: SortOption.priceHigh, child: Text("Сначала дорогие")),
            ],
          ),
          BlocBuilder<CartCubit, List<Map<String, dynamic>>>(
            builder: (context, cartItems) {
              return Stack(
                alignment: Alignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.shopping_cart_outlined),
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const CartPage()),
                    ),
                  ),
                  if (cartItems.isNotEmpty)
                    Positioned(
                      right: 8,
                      top: 8,
                      child: CircleAvatar(
                        radius: 8,
                        backgroundColor: Colors.red,
                        child: Text(
                          '${cartItems.length}',
                          style: const TextStyle(color: Colors.white, fontSize: 10),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<CatalogBloc, CatalogState>(
        builder: (context, state) {
          if (state is CatalogLoading) return const Center(child: CircularProgressIndicator());
          
          if (state is CatalogLoaded) {
            if (state.products.isEmpty) {
              return const Center(child: Text("В магазине пока нет товаров."));
            }
            return GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.72,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: state.products.length,
              itemBuilder: (context, index) {
                final item = state.products[index];
                return Card(
                  elevation: 3,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  child: Stack(
                    children: [
                      InkWell(
                        onTap: () => Navigator.push(context, MaterialPageRoute(
                          builder: (_) => ProductDetailPage(product: item),
                        )),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
                                child: Hero(
                                  tag: item['id'],
                                  child: _buildImage(item['image']),
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(8, 8, 8, 2),
                              child: Text(
                                item['name'],
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8.0),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    "${item['price']} ₽",
                                    style: const TextStyle(color: Colors.indigo, fontWeight: FontWeight.bold),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.add_shopping_cart, size: 20, color: Colors.indigo),
                                    onPressed: () {
                                      context.read<CartCubit>().addToCart(item);
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(content: Text("${item['name']} добавлен"), duration: const Duration(seconds: 1)),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Positioned(
                        top: 5,
                        right: 5,
                        child: CircleAvatar(
                          backgroundColor: Colors.white.withAlpha(200),
                          radius: 16,
                          child: IconButton(
                            icon: const Icon(Icons.close, color: Colors.red, size: 16),
                            onPressed: () => _confirmDelete(context, item),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          }
          return const SizedBox();
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        onPressed: () => _showAddProductDialog(context),
        child: const Icon(Icons.add),
      ),
    );
  }
  Widget _buildImage(String path) {
    if (path.startsWith('http')) {
      return Image.network(path, width: double.infinity, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.broken_image));
    } else {
      return Image.file(File(path), width: double.infinity, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.broken_image));
    }
  }

  void _confirmDelete(BuildContext context, Map<String, dynamic> item) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Удалить товар?"),
        content: Text("Вы уверены, что хотите убрать '${item['name']}' из каталога?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Отмена")),
          TextButton(
            onPressed: () {
              context.read<CatalogBloc>().add(DeleteProduct(item['id']));
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Товар удален"), backgroundColor: Colors.red),
              );
            },
            child: const Text("Удалить", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showAddProductDialog(BuildContext context) async {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    File? selectedImage;
    bool imageError = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text("Добавить товар"),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GestureDetector(
                    onTap: () async {
                      final photo = await ImagePicker().pickImage(source: ImageSource.gallery);
                      if (photo != null) {
                        setDialogState(() {
                          selectedImage = File(photo.path);
                          imageError = false;
                        });
                      }
                    },
                    child: Container(
                      height: 120,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: imageError ? Colors.red : Colors.transparent, width: 2),
                      ),
                      child: selectedImage == null 
                        ? const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [Icon(Icons.add_a_photo, size: 40), Text("Выбрать фото", style: TextStyle(fontSize: 12))],
                          ) 
                        : ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.file(selectedImage!, fit: BoxFit.cover)),
                    ),
                  ),
                  const SizedBox(height: 15),
                  TextFormField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(labelText: "Название"),
                    validator: (v) => v!.trim().isEmpty ? "Введите название" : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: priceCtrl,
                    decoration: const InputDecoration(labelText: "Цена (₽)"),
                    keyboardType: TextInputType.number,
                    validator: (v) => (v == null || double.tryParse(v) == null) ? "Введите цену" : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: descCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(labelText: "Описание"),
                    validator: (v) => v!.trim().isEmpty ? "Добавьте описание" : null,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("Отмена")),
            ElevatedButton(
              onPressed: () async {
                bool isFormValid = formKey.currentState!.validate();
                if (selectedImage == null) setDialogState(() => imageError = true);

                if (isFormValid && selectedImage != null) {
                  final appDir = await getApplicationDocumentsDirectory();
                  final fileName = "img_${DateTime.now().millisecondsSinceEpoch}.jpg";
                  final savedImage = await selectedImage!.copy('${appDir.path}/$fileName');

                  final product = {
                    'id': DateTime.now().millisecondsSinceEpoch.toString(),
                    'name': nameCtrl.text.trim(),
                    'price': double.parse(priceCtrl.text),
                    'description': descCtrl.text.trim(),
                    'image': savedImage.path,
                  };

                  if (!context.mounted) return;
                  context.read<CatalogBloc>().add(AddProduct(product));
                  Navigator.pop(context);
                }
              },
              child: const Text("Добавить"),
            ),
          ],
        ),
      ),
    );
  }
}