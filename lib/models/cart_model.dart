// lib/models/cart_model.dart
import 'package:flutter/foundation.dart';
import 'product.dart';
import 'cart_item.dart';

class CartModel extends ChangeNotifier {
  // Private state - Map for O(1) lookup
  final Map<String, CartItem> _items = {};
  
  // Discount state
  String? _appliedCoupon;
  double _discountPercent = 0.0;
  
  // Getters
  Map<String, CartItem> get items => _items;
  
  List<CartItem> get itemsList => _items.values.toList();
  
  int get itemCount => _items.length;
  
  int get totalQuantity {
    return _items.values.fold(0, (sum, item) => sum + item.quantity);
  }
  
  double get subtotal {
    return _items.values.fold(0.0, (sum, item) => sum + item.totalPrice);
  }
  
  double get discountAmount {
    return subtotal * (_discountPercent / 100);
  }
  
  double get totalPrice {
    return subtotal - discountAmount;
  }
  
  String? get appliedCoupon => _appliedCoupon;
  double get discountPercent => _discountPercent;
  
  bool get isEmpty => _items.isEmpty;
  
  // Available coupons
  static const Map<String, double> availableCoupons = {
    'DISCOUNT10': 10.0,
    'DISCOUNT20': 20.0,
    'PROMO15': 15.0,
    'WELCOME': 5.0,
  };
  
  // Methods
  void addItem(Product product) {
    if (_items.containsKey(product.id)) {
      // Product already in cart, increase quantity
      _items[product.id]!.quantity++;
    } else {
      // New product, add to cart
      _items[product.id] = CartItem(product: product);
    }
    notifyListeners(); // ← Notify UI!
  }
  
  void removeItem(String productId) {
    _items.remove(productId);
    notifyListeners();
  }
  
  void increaseQuantity(String productId) {
    if (_items.containsKey(productId)) {
      _items[productId]!.quantity++;
      notifyListeners();
    }
  }
  
  void decreaseQuantity(String productId) {
    if (!_items.containsKey(productId)) return;
    
    if (_items[productId]!.quantity > 1) {
      _items[productId]!.quantity--;
    } else {
      // If quantity becomes 0, remove item
      _items.remove(productId);
    }
    notifyListeners();
  }
  
  bool applyCoupon(String couponCode) {
    final upperCode = couponCode.toUpperCase();
    if (availableCoupons.containsKey(upperCode)) {
      _appliedCoupon = upperCode;
      _discountPercent = availableCoupons[upperCode]!;
      notifyListeners();
      return true;
    }
    return false;
  }
  
  void removeCoupon() {
    _appliedCoupon = null;
    _discountPercent = 0.0;
    notifyListeners();
  }
  
  void clear() {
    _items.clear();
    _appliedCoupon = null;
    _discountPercent = 0.0;
    notifyListeners();
  }
}
