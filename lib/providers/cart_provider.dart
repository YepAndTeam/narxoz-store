import 'package:flutter/foundation.dart';

import '../models/cart_item.dart';
import '../models/product.dart';
import '../services/storage_service.dart';

class CartProvider extends ChangeNotifier {
  final StorageService _storage;
  final List<CartItem> _items;

  CartProvider({
    required StorageService storage,
    List<CartItem> initialItems = const [],
  }) : _storage = storage,
       _items = List<CartItem>.from(initialItems);

  List<CartItem> get items => List.unmodifiable(_items);

  bool get isEmpty => _items.isEmpty;

  int get totalItemCount =>
      _items.fold<int>(0, (sum, item) => sum + item.quantity);

  double get totalPrice =>
      _items.fold<double>(0.0, (sum, item) => sum + item.subtotal);

  int quantityFor(int productId) {
    for (final item in _items) {
      if (item.product.id == productId) return item.quantity;
    }
    return 0;
  }

  void addProduct(Product product) {
    final index = _items.indexWhere((item) => item.product.id == product.id);
    if (index >= 0) {
      final current = _items[index];
      _items[index] = current.copyWith(quantity: current.quantity + 1);
    } else {
      _items.add(CartItem(product: product, quantity: 1));
    }
    notifyListeners();
    _persist();
  }

  void decrementProduct(int productId) {
    final index = _items.indexWhere((item) => item.product.id == productId);
    if (index < 0) return;

    final current = _items[index];
    if (current.quantity > 1) {
      _items[index] = current.copyWith(quantity: current.quantity - 1);
    } else {
      _items.removeAt(index);
    }
    notifyListeners();
    _persist();
  }

  void removeProduct(int productId) {
    _items.removeWhere((item) => item.product.id == productId);
    notifyListeners();
    _persist();
  }

  void clearCart() {
    if (_items.isEmpty) return;
    _items.clear();
    notifyListeners();
    _persist();
  }

  Future<void> _persist() async {
    await _storage.saveCart(_items);
  }
}
