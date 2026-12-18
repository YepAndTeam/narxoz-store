import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/cart_item.dart';
import '../models/user_note.dart';

class StorageService {
  static const String themeKey = 'is_dark_mode';
  static const String cartKey = 'cached_cart_v1';
  static const String notesKey = 'cached_notes_v1';
  static const String userNameKey = 'user_display_name';

  final SharedPreferences _prefs;

  const StorageService(this._prefs);

  bool loadIsDarkMode() {
    return _prefs.getBool(themeKey) ?? false;
  }

  Future<void> saveIsDarkMode(bool isDark) async {
    await _prefs.setBool(themeKey, isDark);
  }

  List<CartItem> loadCart() {
    final raw = _prefs.getString(cartKey);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((e) => CartItem.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> saveCart(List<CartItem> items) async {
    final encoded = jsonEncode(items.map((item) => item.toJson()).toList());
    await _prefs.setString(cartKey, encoded);
  }

  List<UserNote> loadNotes() {
    final raw = _prefs.getString(notesKey);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((e) => UserNote.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> saveNotes(List<UserNote> notes) async {
    final encoded = jsonEncode(notes.map((note) => note.toJson()).toList());
    await _prefs.setString(notesKey, encoded);
  }

  String loadUserName() {
    return _prefs.getString(userNameKey) ?? 'Narxoz Student';
  }

  Future<void> saveUserName(String name) async {
    await _prefs.setString(userNameKey, name);
  }
}
