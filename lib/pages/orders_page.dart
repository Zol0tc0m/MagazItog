import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../logic/order_bloc.dart';
import 'dart:io';

class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("История заказов")),
      body: BlocBuilder<OrderBloc, OrderState>(
        builder: (context, state) {
          if (state is OrderLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is OrderLoaded) {
            if (state.orders.isEmpty) {
              return const Center(child: Text("Заказов пока нет"));
            }

            final orders = state.orders;

            return ListView.builder(
              itemCount: orders.length,
              itemBuilder: (context, index) {
                final order = Map<String, dynamic>.from(orders[index]);
                final List items = order['items'] ?? [];

                return Card(
                  margin: const EdgeInsets.all(10),
                  child: ExpansionTile(
                    title: Text("Заказ от ${order['date'].toString().substring(0, 10)}"),
                    subtitle: Text("Сумма: ${order['total']} ₽ • ${order['customer']}"),
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(15.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text("Данные доставки:", style: TextStyle(fontWeight: FontWeight.bold)),
                            Text("Телефон: ${order['phone']}"),
                            Text("Адрес: ${order['address']}"),
                            Text("Оплата: ${order['payment']}"),
                            const Divider(),
                            const Text("Товары:", style: TextStyle(fontWeight: FontWeight.bold)),
                            ...items.map((item) => ListTile(
                              leading: _buildItemImage(item['image']),
                              title: Text(item['name']),
                              trailing: Text("${item['price']} ₽"),
                            )),
                          ],
                        ),
                      )
                    ],
                  ),
                );
              },
            );
          }
          return const SizedBox();
        },
      ),
    );
  }

  Widget _buildItemImage(String path) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: path.startsWith('http')
          ? Image.network(path, width: 40, height: 40, fit: BoxFit.cover)
          : Image.file(File(path), width: 40, height: 40, fit: BoxFit.cover),
    );
  }
}