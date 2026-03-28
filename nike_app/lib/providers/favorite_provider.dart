import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FavoriteProvider with ChangeNotifier {
  List<String> _favoriteItemIds = [];

  List<String> get favoriteItemIds => _favoriteItemIds;

  FavoriteProvider() {
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    _favoriteItemIds = prefs.getStringList('favorites') ?? [];
    notifyListeners();
  }

  Future<void> toggleFavorite(String productId) async {
    final prefs = await SharedPreferences.getInstance();
    if (_favoriteItemIds.contains(productId)) {
      _favoriteItemIds.remove(productId);
    } else {
      _favoriteItemIds.add(productId);
    }
    await prefs.setStringList('favorites', _favoriteItemIds);
    notifyListeners();
  }

  bool isFavorite(String productId) {
    return _favoriteItemIds.contains(productId);
  }
}
