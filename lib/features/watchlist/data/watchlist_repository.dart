
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/watchlist_model.dart';

class WatchlistRepository {
  static const String _storageKey = 'trading_watchlists';

  Future<Map<String, dynamic>?> load() async {
    final prefs = await SharedPreferences.getInstance();

    final rawData = prefs.getString(_storageKey);

    if (rawData == null) return null;

    try {
      return jsonDecode(rawData) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  Future<void> save({
    required List<WatchlistModel> watchlists,
    required String selectedId,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    final data = {
      'selectedId': selectedId,
      'watchlists': watchlists.map((e) => e.toJson()).toList(),
    };

    await prefs.setString(
      _storageKey,
      jsonEncode(data),
    );
  }
}
