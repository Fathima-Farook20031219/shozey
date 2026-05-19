import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';

import 'providers/cart_provider.dart';
import 'screens/go_button_screen.dart';
import 'utils/firebase_config.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/home_screen.dart';
import 'screens/product_details_screen.dart';
import 'screens/cart_screen.dart';
import 'screens/checkout_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/order_history_screen.dart';
import 'models/product.dart';
import 'services/firestore_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    FirebaseConfig.initialized = true;
    FirebaseFirestore.instance.settings = const Settings(persistenceEnabled: false);
    await FirestoreService().seedProductsIfEmpty();
    print('Firebase initialized successfully for project: ${DefaultFirebaseOptions.currentPlatform.projectId}');
  } catch (e) {
    FirebaseConfig.initialized = false;
    print('Firebase initialization failed: $e');
    // Continue running the app even if Firebase fails
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => CartProvider(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'SHOEZY',

        theme: ThemeData(
          primarySwatch: Colors.blue,
          fontFamily: 'Poppins',
        ),

        initialRoute: '/',

        routes: {
          '/': (context) => const GoButtonScreen(),
          '/login': (context) => const LoginScreen(),
          '/register': (context) => const RegisterScreen(),
          '/home': (context) => const HomeScreen(),
          '/cart': (context) => const CartScreen(),
          '/checkout': (context) => const CheckoutScreen(),
          '/profile': (context) => const ProfileScreen(),
          '/orders': (context) => const OrderHistoryScreen(),
        },

        onGenerateRoute: (settings) {
          if (settings.name == '/product') {
            final product = settings.arguments as Product;

            return MaterialPageRoute(
              builder: (context) => ProductDetailScreen(product: product),
            );
          }

          return null;
        },
      ),
    );
  }
}
