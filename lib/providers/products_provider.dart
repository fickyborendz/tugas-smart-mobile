import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/database_helper.dart';

class ProductsProvider with ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;

  List<Product> _products = [];
  List<ProductCategory> _categories = [];
  bool _isLoading = false;
  String? _error;

  List<Product> get products => _products;
  List<ProductCategory> get categories => _categories;
  bool get isLoading => _isLoading;
  String? get error => _error;

  List<Product> get activeProducts => _products.where((p) => p.isActive).toList();
  List<Product> get lowStockProducts => _products.where((p) => p.isLowStock && p.isActive).toList();

  ProductsProvider() {
    loadData();
  }

  Future<void> loadData() async {
    _setLoading(true);
    _error = null;

    try {
      _products = await _db.getAllProducts();
      _categories = await _db.getAllCategories();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> addProduct(Product product) async {
    _setLoading(true);
    _error = null;

    try {
      await _db.insertProduct(product);
      _products.add(product);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> updateProduct(Product product) async {
    _setLoading(true);
    _error = null;

    try {
      await _db.updateProduct(product);
      final index = _products.indexWhere((p) => p.id == product.id);
      if (index != -1) {
        _products[index] = product;
        notifyListeners();
      }
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> deleteProduct(String productId) async {
    _setLoading(true);
    _error = null;

    try {
      // Soft delete - mark as inactive
      final product = _products.firstWhere((p) => p.id == productId);
      final updatedProduct = product.copyWith(isActive: false);
      await _db.updateProduct(updatedProduct);

      final index = _products.indexWhere((p) => p.id == productId);
      if (index != -1) {
        _products[index] = updatedProduct;
        notifyListeners();
      }
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> updateStock(String productId, int newStock) async {
    _setLoading(true);
    _error = null;

    try {
      await _db.updateProductStock(productId, newStock);
      final index = _products.indexWhere((p) => p.id == productId);
      if (index != -1) {
        _products[index] = _products[index].copyWith(stock: newStock);
        notifyListeners();
      }
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> addCategory(ProductCategory category) async {
    _setLoading(true);
    _error = null;

    try {
      await _db.insertCategory(category);
      _categories.add(category);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Product? getProductByBarcode(String barcode) {
    try {
      return _products.firstWhere((p) => p.barcode == barcode && p.isActive);
    } catch (e) {
      return null;
    }
  }

  Product? getProductById(String id) {
    try {
      return _products.firstWhere((p) => p.id == id);
    } catch (e) {
      return null;
    }
  }

  ProductCategory? getCategoryById(String id) {
    try {
      return _categories.firstWhere((c) => c.id == id);
    } catch (e) {
      return null;
    }
  }

  List<Product> getProductsByCategory(String categoryId) {
    return _products.where((p) => p.categoryId == categoryId && p.isActive).toList();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
}