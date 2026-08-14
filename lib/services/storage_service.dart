import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/cartao.dart';
import '../models/usuario.dart';

class StorageService {
  static const _keyCartoes = 'cartoes';
  static const _keyUsuario = 'usuario';
  static const _keyDicaPersistenciaV1 = 'dica_persistencia_v1';

  Future<List<Cartao>> carregarCartoes() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyCartoes);
    if (raw == null || raw.trim().isEmpty) return [];

    final decoded = jsonDecode(raw);
    if (decoded is! List) return [];

    return decoded
        .whereType<Map>()
        .map((m) => Cartao.fromMap(Map<String, dynamic>.from(m)))
        .toList();
  }

  Future<void> salvarCartoes(List<Cartao> cartoes) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonEncode(cartoes.map((c) => c.toMap()).toList());
    await prefs.setString(_keyCartoes, raw);
  }

  Future<Usuario> carregarUsuario() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyUsuario);
    if (raw == null || raw.trim().isEmpty) return Usuario();

    final decoded = jsonDecode(raw);
    if (decoded is! Map) return Usuario();

    return Usuario.fromMap(Map<String, dynamic>.from(decoded));
  }

  Future<void> salvarUsuario(Usuario usuario) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonEncode(usuario.toMap());
    await prefs.setString(_keyUsuario, raw);
  }

  Future<bool> jaMostrouDicaPersistencia() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyDicaPersistenciaV1) ?? false;
  }

  Future<void> marcarDicaPersistenciaComoMostrada() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyDicaPersistenciaV1, true);
  }
}

