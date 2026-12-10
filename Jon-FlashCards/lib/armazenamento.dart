import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';

/// Salva e carrega os baralhos no shared_preferences como um único JSON.
class Armazenamento {
  static const String _chave = 'flashcards_app';

  /// Carrega os baralhos salvos (lista vazia se não houver nada ou se der erro).
  static Future<List<Baralho>> carregar() async {
    final prefs = await SharedPreferences.getInstance();
    final texto = prefs.getString(_chave);
    if (texto == null) return [];
    try {
      final mapa = jsonDecode(texto) as Map<String, dynamic>;
      return (mapa['baralhos'] as List)
          .map((b) => Baralho.fromJson(b as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return []; // JSON inválido: começa do zero
    }
  }

  /// Salva todos os baralhos.
  static Future<void> salvar(List<Baralho> baralhos) async {
    final prefs = await SharedPreferences.getInstance();
    final texto = jsonEncode({
      'baralhos': baralhos.map((b) => b.toJson()).toList(),
    });
    await prefs.setString(_chave, texto);
  }
}
