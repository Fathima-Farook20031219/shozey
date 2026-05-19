import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/cart_item.dart';
import '../models/order.dart' as app_models;
import '../models/product.dart';
import 'auth_service.dart';

class FirestoreService {
  FirestoreService._privateConstructor();
  static final FirestoreService _instance = FirestoreService._privateConstructor();
  factory FirestoreService() => _instance;

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  bool usedLocalFallback = false;
  String? fetchErrorMessage;
  bool usedOrderFallback = false;
  String? orderErrorMessage;
  final List<app_models.Order> _localOrders = [];

  CollectionReference<Map<String, dynamic>> get _productsRef => _db.collection('products');
  CollectionReference<Map<String, dynamic>> get _usersRef => _db.collection('users');
  CollectionReference<Map<String, dynamic>> get _ordersRef => _db.collection('orders');

  List<Product> _localProducts() {
    return [...getMenProducts(), ...getWomenProducts(), ...getKidsProducts()];
  }

  Future<void> seedProductsIfEmpty() async {
    try {
      print('Checking if products need seeding...');
      final snapshot = await _productsRef.limit(1).get();
      if (snapshot.docs.isNotEmpty) {
        print('Products already exist, skipping seeding');
        return;
      }

      print('Seeding products...');
      final products = _localProducts();
      final batch = _db.batch();

      for (final product in products) {
        final doc = _productsRef.doc(product.id);
        batch.set(doc, product.toMap());
      }

      await batch.commit();
      print('Seeded ${products.length} products');
    } catch (error) {
      print('Could not seed Firestore products: $error');
    }
  }

  Future<List<Product>> fetchProducts() async {
    usedLocalFallback = false;
    fetchErrorMessage = null;

    try {
      print('Fetching products from Firestore...');
      var snapshot = await _productsRef.get();
      print('Fetched ${snapshot.docs.length} product documents');

      if (snapshot.docs.isEmpty) {
        print('Firestore product collection is empty; seeding from local products...');
        await seedProductsIfEmpty();
        snapshot = await _productsRef.get();
        print('Fetched after seeding: ${snapshot.docs.length} product documents');
      }

      if (snapshot.docs.isEmpty) {
        usedLocalFallback = true;
        fetchErrorMessage = 'Firestore collection is empty after seeding.';
        print('Firestore still empty after seeding; using local fallback');
        return _localProducts();
      }

      return snapshot.docs
          .map((doc) => Product.fromMap(doc.data(), doc.id))
          .toList();
    } catch (error) {
      usedLocalFallback = true;
      fetchErrorMessage = error.toString();
      print('Firestore fetch failed, using local products fallback: $error');
      return _localProducts();
    }
  }

  Future<void> createUserProfile(String uid, String name, String email, String phone) async {
    await _usersRef.doc(uid).set(
      {
        'name': name.trim(),
        'email': email.trim(),
        'phone': phone.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      },
    );
  }

  Future<void> placeOrder({
    required String userId,
    required String userEmail,
    required String customerName,
    required double total,
    required String address,
    required String city,
    required String postalCode,
    required String phone,
    required List<CartItem> items,
  }) async {
    final orderDoc = _ordersRef.doc();
    final now = Timestamp.now();
    final orderData = {
      'userId': userId,
      'userEmail': userEmail,
      'customerName': customerName.trim(),
      'total': total,
      'status': 'Processing',
      'createdAt': now,
      'address': address.trim(),
      'city': city.trim(),
      'postalCode': postalCode.trim(),
      'phone': phone.trim(),
      'items': items.map((item) {
        return {
          'productId': item.product.id,
          'name': item.product.name,
          'price': item.product.price,
          'quantity': item.quantity,
          'size': item.selectedSize,
          'color': item.selectedColor,
          'imageUrl': item.product.imageUrl,
        };
      }).toList(),
    };

    try {
      await orderDoc.set(orderData);
      usedOrderFallback = false;
      orderErrorMessage = null;
      print('[Firestore] Order saved successfully with ID: ${orderDoc.id}');
      print('[Firestore] Order data: userId=${userId}, total=${total}, items=${items.length}');
    } catch (error) {
      usedOrderFallback = true;
      orderErrorMessage = error.toString();
      print('Firestore placeOrder failed, saving local order fallback: $error');

      final localItems = (orderData['items'] as List<dynamic>)
          .map((item) => Map<String, dynamic>.from(item as Map))
          .toList();
      final itemCount = localItems.fold<int>(0, (sum, item) {
        final quantity = item['quantity'];
        return sum + (quantity is int ? quantity : int.tryParse(quantity?.toString() ?? '0') ?? 0);
      });

      _localOrders.add(app_models.Order(
        id: orderDoc.id,
        userId: userId,
        userEmail: userEmail,
        total: total,
        status: 'Processing',
        itemCount: itemCount,
        createdAt: DateTime.now(),
        address: address.trim(),
        city: city.trim(),
        postalCode: postalCode.trim(),
        phone: phone.trim(),
        items: localItems,
      ));
    }
  }

  Stream<List<app_models.Order>> ordersForCurrentUser() {
    final uid = AuthService().currentUser?.uid;
    if (uid == null) {
      return Stream<List<app_models.Order>>.empty();
    }
    return ordersForUser(uid);
  }

  Stream<List<app_models.Order>> ordersForUser(String uid) {
    print('[Firestore] Fetching orders for user: $uid');

    return _ordersRef
        .where('userId', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          print('[Firestore] Query returned ${snapshot.docs.length} order documents for user $uid');
          if (snapshot.docs.isEmpty) {
            print('[Firestore] No order documents found for user $uid');
          }

          final orders = snapshot.docs.map((doc) {
            print('[Firestore] order doc=${doc.id} data=${doc.data()}');
            return app_models.Order.fromMap(doc.id, doc.data());
          }).toList();

          orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          if (orders.isNotEmpty) {
            print('[Firestore] Latest order: ${orders.first.id} - ${orders.first.total}');
          }
          return orders;
        });
  }
}


