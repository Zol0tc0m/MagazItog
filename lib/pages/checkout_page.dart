import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../logic/cart_cubit.dart';
import '../logic/order_bloc.dart';
import '../services/notifiation_service.dart';

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final _formKey = GlobalKey<FormState>();
  final _fioController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  
  String _paymentMethod = 'Картой при получении';
  final List<String> _paymentOptions = ['Картой при получении', 'Наличными', 'Онлайн оплата'];

  void _submitOrder() async {
    if (_formKey.currentState!.validate()) {
      final cartCubit = context.read<CartCubit>();
      final cartItems = cartCubit.state;

      double totalSum = cartItems.fold(0, (sum, item) => sum + (item['price'] as double));

      final orderData = {
        'customer': _fioController.text,
        'phone': _phoneController.text,
        'address': _addressController.text,
        'payment': _paymentMethod,
        'items': cartItems,
        'total': totalSum,
        'date': DateTime.now().toIso8601String(),
      };

      context.read<OrderBloc>().add(AddOrder(orderData));

      await NotificationService.showOrderNotification(_fioController.text);

      cartCubit.clearCart();
      if (!mounted) return;
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Заказ успешно оформлен!"), backgroundColor: Colors.green),
      );

      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Оформление заказа")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Контактные данные", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 15),
              TextFormField(
                controller: _fioController,
                decoration: const InputDecoration(labelText: "ФИО получателя", prefixIcon: Icon(Icons.person)),
                validator: (value) => value!.isEmpty ? "Укажите ФИО" : null,
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: "Номер телефона", prefixIcon: Icon(Icons.phone)),
                validator: (value) => (value == null || value.length < 10) ? "Неверный номер" : null,
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: _addressController,
                maxLines: 2,
                decoration: const InputDecoration(labelText: "Адрес доставки", prefixIcon: Icon(Icons.location_on)),
                validator: (value) => value!.isEmpty ? "Укажите адрес" : null,
              ),
              const SizedBox(height: 25),
              const Text("Способ оплаты", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              DropdownButtonFormField<String>(
                value: _paymentMethod,
                decoration: const InputDecoration(border: OutlineInputBorder()),
                items: _paymentOptions.map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
                onChanged: (val) => setState(() => _paymentMethod = val!),
              ),
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo),
                  onPressed: _submitOrder,
                  child: const Text("ПОДТВЕРДИТЬ И ЗАКАЗАТЬ", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _fioController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }
}