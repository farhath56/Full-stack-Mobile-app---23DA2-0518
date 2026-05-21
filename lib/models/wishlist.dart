class WishlistItem {
  final String productId;

  WishlistItem({required this.productId});

  factory WishlistItem.fromFirestore(Map<String, dynamic> data) {
    return WishlistItem(
      productId: data['productId'] ?? '',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'productId': productId,
    };
  }
}
