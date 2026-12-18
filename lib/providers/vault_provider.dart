import 'package:flutter/foundation.dart';

import '../models/user_note.dart';
import '../services/secure_vault_service.dart';
import '../services/storage_service.dart';

class VaultProvider extends ChangeNotifier {
  final StorageService _storage;
  final SecureVaultService _secureVault;

  String _userName;
  final List<UserNote> _notes;
  String? _vipToken;
  bool _isTokenLoading = false;

  VaultProvider({
    required this._storage,
    required this._secureVault,
    required String initialUserName,
    List<UserNote> initialNotes = const [],
    String? initialVipToken,
  }) : _userName = initialUserName,
       _notes = List<UserNote>.from(initialNotes),
       _vipToken = initialVipToken;

  String get userName => _userName;
  List<UserNote> get notes => List.unmodifiable(_notes);
  String? get vipToken => _vipToken;
  bool get hasCampusPass => _vipToken != null && _vipToken!.isNotEmpty;
  double get studentDiscountRate => hasCampusPass ? 0.15 : 0.0;
  bool get isTokenLoading => _isTokenLoading;

  Future<void> loadVipToken() async {
    _isTokenLoading = true;
    notifyListeners();
    try {
      _vipToken = await _secureVault.readVipToken();
    } finally {
      _isTokenLoading = false;
      notifyListeners();
    }
  }

  Future<void> saveVipToken(String token) async {
    final trimmed = token.trim();
    if (trimmed.isEmpty) return;
    await _secureVault.writeVipToken(trimmed);
    _vipToken = trimmed;
    notifyListeners();
  }

  Future<void> deleteVipToken() async {
    await _secureVault.deleteVipToken();
    _vipToken = null;
    notifyListeners();
  }

  Future<void> updateUserName(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _userName = trimmed;
    notifyListeners();
    await _storage.saveUserName(_userName);
  }

  Future<void> addNote(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    final note = UserNote(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      text: trimmed,
    );
    _notes.insert(0, note);
    notifyListeners();
    await _storage.saveNotes(_notes);
  }

  Future<void> toggleNote(String id) async {
    final index = _notes.indexWhere((n) => n.id == id);
    if (index < 0) return;
    _notes[index] = _notes[index].copyWith(isDone: !_notes[index].isDone);
    notifyListeners();
    await _storage.saveNotes(_notes);
  }

  Future<void> deleteNote(String id) async {
    _notes.removeWhere((n) => n.id == id);
    notifyListeners();
    await _storage.saveNotes(_notes);
  }
}
