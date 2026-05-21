import 'dart:async';
import 'package:flutter/material.dart';
import '../models/wishlist.dart';
import '../repositories/wishlist_repository.dart';

class WishlistProvider with ChangeNotifier {
  final WishlistRepository _wishlistRepo = WishlistRepository();
  List<WishlistItem> _wishlistItems = [];
  bool _isLoading = false;
  StreamSubscription<List<WishlistItem>>? _subscription;

  List<WishlistItem> get wishlistItems => _wishlistItems;
  List<String> get wishlistedProductIds => _wishlistItems.map((item) => item.productId).toList();
  bool get isLoading => _isLoading;

  void initialize(String? userId) {
    _subscription?.cancel();
    if (userId == null) {
      _wishlistItems = [];
      notifyListeners();
      return;
    }

    _setLoading(true);
    _subscription = _wishlistRepo.getUserWishlist(userId).listen((data) {
      _wishlistItems = data;
      _setLoading(false);
    }, onError: (err) {
      _setLoading(false);
    });
  }

  bool isWishlisted(String productId) {
    return _wishlistItems.any((item) => item.productId == productId);
  }

  Future<void> toggleWishlist(String userId, String productId) async {
    _setLoading(true);
    try {
      if (isWishlisted(productId)) {
        await _wishlistRepo.removeFromWishlist(userId, productId);
      } else {
        await _wishlistRepo.addToWishlist(userId, productId);
      }
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool val) {
    _isLoading = val;
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
