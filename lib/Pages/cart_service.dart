import 'package:flutter/material.dart';

class CartService {
  // Singleton instance
  static final CartService _instance = CartService._internal();

  factory CartService() => _instance;

  CartService._internal();

  // Internal cart storage
  final List<Map<String, dynamic>> _cartItems = [];

  // Access cart items
  List<Map<String, dynamic>> get cartItems => _cartItems;

  /// Adds an item to the cart. If it already exists, update quantity.
  void addItem(Map<String, dynamic> item) {
    final index = _cartItems.indexWhere((e) => e['name'] == item['name']);
    if (index != -1) {
      _cartItems[index]['quantity'] += item['quantity'];
      _cartItems[index]['totalPrice'] =
          _cartItems[index]['price'] * _cartItems[index]['quantity'];
    } else {
      item['timestamp'] = DateTime.now(); // For grouping if needed
      item['totalPrice'] = item['price'] * item['quantity'];
      _cartItems.add(item);
    }
  }

  /// Removes an item by full map
  void removeItem(Map<String, dynamic> item) {
    _cartItems.remove(item);
  }

  /// Removes an item by name
  void removeItemByName(String name) {
    _cartItems.removeWhere((item) => item['name'] == name);
  }

  /// Clears entire cart
  void clearCart() {
    _cartItems.clear();
  }

  /// Total price of cart
  double getTotalPrice() {
    return _cartItems.fold(
      0.0,
          (sum, item) => sum + (item['price'] * item['quantity']),
    );
  }

  /// Group items by 5-minute timestamp for orders (optional)
  List<List<Map<String, dynamic>>> getGroupedItemsByTime() {
    if (_cartItems.isEmpty) return [];

    _cartItems.sort(
            (a, b) => (a['timestamp'] as DateTime).compareTo(b['timestamp'] as DateTime));

    List<List<Map<String, dynamic>>> groups = [];
    List<Map<String, dynamic>> currentGroup = [];
    DateTime groupStart = _cartItems.first['timestamp'];

    for (var item in _cartItems) {
      final DateTime itemTime = item['timestamp'];
      if (itemTime.difference(groupStart).inMinutes >= 5) {
        groups.add(currentGroup);
        currentGroup = [];
        groupStart = itemTime;
      }
      currentGroup.add(item);
    }

    if (currentGroup.isNotEmpty) groups.add(currentGroup);

    return groups;
  }
}
