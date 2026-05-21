import 'package:flutter/material.dart';
import '../models/product.dart';
import '../repositories/product_repository.dart';

class ProductProvider with ChangeNotifier {
  final ProductRepository _productRepo = ProductRepository();

  List<Product> _products = [];
  bool _isLoading = true;
  String _selectedCategory = 'All';

  List<Product> get products {
    if (_selectedCategory == 'All' || _selectedCategory.isEmpty) {
      return _products;
    }
    return _products.where((p) => p.category.toLowerCase() == _selectedCategory.toLowerCase()).toList();
  }

  List<Product> get featuredProducts {
    final featured = _products.where((p) => p.isFeatured).toList();
    if (_selectedCategory == 'All' || _selectedCategory.isEmpty) {
      return featured;
    }
    return featured.where((p) => p.category.toLowerCase() == _selectedCategory.toLowerCase()).toList();
  }

  bool get isLoading => _isLoading;
  String get selectedCategory => _selectedCategory;

  ProductProvider() {
    _fetchProducts();
  }

  void _fetchProducts() {
    _productRepo.getProducts().listen(
      (List<Product> productList) {
        _products = productList;
        _isLoading = false;
        notifyListeners();
      },
      onError: (error) {
        debugPrint("Firestore products stream error: $error");
        _products = [];
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  void filterByCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  Future<Product?> getProductDetails(String productId) async {
    try {
      final docProduct = await _productRepo.getProductById(productId);
      if (docProduct != null) return docProduct;
    } catch (_) {}
    try {
      return _products.firstWhere((p) => p.id == productId);
    } catch (_) {
      return null;
    }
  }
}
