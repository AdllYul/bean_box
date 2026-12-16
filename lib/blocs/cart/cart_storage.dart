import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../models/product.dart';

/// Saves the cart to disk so it survives "Kill App & Restart".
/// Same idea as the LW11 notes: List -> toJson -> jsonEncode -> one String.
class CartStorage {
  static const String cartKey = 'cart_items_json';

  final SharedPreferences _prefs;

  CartStorage(this._prefs);

  List<Product> load() {
    final jsonString = _prefs.getString(cartKey);
    if (jsonString == null || jsonString.isEmpty) return [];
    try {
      final decoded = jsonDecode(jsonString) as List<dynamic>;
      return decoded
          .map((item) => Product.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return []; // corrupted data must not crash the app
    }
  }

  Future<void> save(List<Product> items) {
    final jsonString = jsonEncode(items.map((p) => p.toJson()).toList());
    return _prefs.setString(cartKey, jsonString);
  }
}
