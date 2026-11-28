import 'dart:convert';

import '../services/api_client.dart';
import '../services/cache_local_service.dart';

class ResultadoLista<T> {
  final List<T> dados;
  final bool doCache;
  final DateTime? atualizadoEm;

  const ResultadoLista(this.dados, {required this.doCache, this.atualizadoEm});
}

class RepositorioComCache<T> {
  final String chave;
  final CacheLocal _cache;
  final Map<String, dynamic> Function(T) _paraJson;
  final T Function(Map<String, dynamic>) _deJson;

  RepositorioComCache({
    required this.chave,
    required CacheLocal cache,
    required Map<String, dynamic> Function(T) paraJson,
    required T Function(Map<String, dynamic>) deJson,
  })  : _cache = cache,
        _paraJson = paraJson,
        _deJson = deJson;

  Future<ResultadoLista<T>> carregar(
      Future<List<T>> Function() buscarNaApi) async {
    try {
      final dados = await buscarNaApi();
      await _salvar(dados);
      return ResultadoLista(dados,
          doCache: false, atualizadoEm: DateTime.now());
    } on ApiException catch (e) {
      if (e.statusCode != null) rethrow;
      final salvo = await _ler();
      if (salvo == null) rethrow;
      return salvo;
    }
  }

  Future<void> _salvar(List<T> dados) async {
    try {
      await _cache.salvar(chave, jsonEncode(dados.map(_paraJson).toList()));
    } catch (_) {}
  }

  Future<ResultadoLista<T>?> _ler() async {
    try {
      final registro = await _cache.ler(chave);
      if (registro == null) return null;
      final lista = (jsonDecode(registro.json) as List)
          .whereType<Map<String, dynamic>>()
          .map(_deJson)
          .toList();
      return ResultadoLista(lista,
          doCache: true, atualizadoEm: registro.atualizadoEm);
    } catch (_) {
      return null;
    }
  }
}
