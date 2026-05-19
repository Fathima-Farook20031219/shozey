import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class Order {
  final String id;
  final String userId;
  final String userEmail;
  final double total;
  final String status;
  final int itemCount;
  final DateTime createdAt;
  final String address;
  final String city;
  final String postalCode;
  final String phone;
  final List<Map<String, dynamic>> items;

  Order({
    required this.id,
    required this.userId,
    required this.userEmail,
    required this.total,
    required this.status,
    required this.itemCount,
    required this.createdAt,
    required this.address,
    required this.city,
    required this.postalCode,
    required this.phone,
    required this.items,
  });

  factory Order.fromMap(String id, Map<String, dynamic> map) {
    final items = <Map<String, dynamic>>[];
    if (map['items'] is List) {
      items.addAll((map['items'] as List).whereType<Map<String, dynamic>>());
    } else {
      debugPrint('[Order.fromMap] Warning: items field is not a List for order $id: ${map['items']?.runtimeType}');
    }

    final itemCount = items.fold<int>(0, (sum, item) {
      final quantity = item['quantity'];
      return sum + (quantity is int ? quantity : int.tryParse(quantity?.toString() ?? '0') ?? 0);
    });

    final createdAtValue = map['createdAt'] ?? map['timestamp'];
    if (createdAtValue == null) {
      debugPrint('[Order.fromMap] Warning: missing createdAt/timestamp for order $id');
    }
    final createdAt = createdAtValue is Timestamp
        ? createdAtValue.toDate()
        : DateTime.tryParse(createdAtValue?.toString() ?? '') ?? DateTime.now();

    return Order(
      id: id,
      userId: map['userId']?.toString() ?? '',
      userEmail: map['userEmail']?.toString() ?? '',
      total: (map['total'] is num)
          ? (map['total'] as num).toDouble()
          : double.tryParse(map['total']?.toString() ?? '0') ?? 0.0,
      status: map['status']?.toString() ?? 'Processing',
      itemCount: itemCount,
      createdAt: createdAt,
      address: map['address']?.toString() ?? '',
      city: map['city']?.toString() ?? '',
      postalCode: map['postalCode']?.toString() ?? '',
      phone: map['phone']?.toString() ?? '',
      items: items,
    );
  }
}
