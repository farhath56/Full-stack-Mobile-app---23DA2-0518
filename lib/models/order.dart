import 'package:cloud_firestore/cloud_firestore.dart';

class OrderModel {
  final String id;
  final String userId;
  final double totalAmount;
  final DateTime createdAt;
  final List<OrderItem> items;
  final String status;

  OrderModel({
    required this.id,
    required this.userId,
    required this.totalAmount,
    required this.createdAt,
    required this.items,
    this.status = 'Processing',
  });

  factory OrderModel.fromFirestore(Map<String, dynamic> data, String id) {
    var itemsList = data['items'] as List? ?? [];
    List<OrderItem> parsedItems = itemsList.map((i) => OrderItem.fromMap(i)).toList();

    return OrderModel(
      id: id,
      userId: data['userId'] ?? '',
      totalAmount: (data['totalAmount'] ?? 0).toDouble(),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      items: parsedItems,
      status: data['status'] ?? 'Processing',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'totalAmount': totalAmount,
      'createdAt': Timestamp.fromDate(createdAt),
      'items': items.map((i) => i.toMap()).toList(),
      'status': status,
    };
  }
}

class OrderItem {
  final String productId;
  final String name;
  final int quantity;
  final double price;

  OrderItem({
    required this.productId,
    required this.name,
    required this.quantity,
    required this.price,
  });

  factory OrderItem.fromMap(Map<String, dynamic> data) {
    return OrderItem(
      productId: data['productId'] ?? '',
      name: data['name'] ?? '',
      quantity: data['quantity'] ?? 1,
      price: (data['price'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'name': name,
      'quantity': quantity,
      'price': price,
    };
  }
}
