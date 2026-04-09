import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'logic/catalog_bloc.dart';
import 'logic/order_bloc.dart';
import 'logic/cart_cubit.dart';
import 'pages/catalog_page.dart';
import 'services/notifiation_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  await Hive.openBox('products');
  await Hive.openBox('orders');

  await NotificationService.init();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => CatalogBloc()..add(LoadCatalog())),
        BlocProvider(create: (context) => CartCubit()),
        BlocProvider(create: (context) => OrderBloc()..add(LoadOrders())),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.indigo,
          useMaterial3: true,
        ),
        home: const CatalogPage(),
      ),
    );
  }
}