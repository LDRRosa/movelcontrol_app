import 'package:flutter/foundation.dart';

import '../models/cliente.dart';
import '../models/item.dart';
import '../models/orcamento.dart';
import '../repositories/configuracoes_repository.dart';

class OrcamentoFormViewModel extends ChangeNotifier {
  final int? id;
  final DateTime? _dataCriacao;
  final RascunhoOrcamentoRepository? _rascunho;

  int? _clienteId;
  String? _clienteNome;
  StatusOrcamento _status;
  final List<ItemOrcamento> _linhas;

  OrcamentoFormViewModel({
    Orcamento? orcamento,
    Cliente? clienteInicial,
    RascunhoOrcamentoRepository? rascunho,
  })  : id = orcamento?.id,
        _dataCriacao = orcamento?.dataCriacao,
        _clienteId = orcamento?.clienteId ?? clienteInicial?.id,
        _clienteNome = orcamento?.clienteNome ?? clienteInicial?.nome,
        _status = StatusOrcamento.deValor(orcamento?.status ?? '') ??
            StatusOrcamento.emAndamento,
        _linhas = [...?orcamento?.itens],
        _rascunho = orcamento == null ? rascunho : null;

  bool get editando => id != null;
  int? get clienteId => _clienteId;
  String? get clienteNome => _clienteNome;
  StatusOrcamento get status => _status;
  List<ItemOrcamento> get linhas => List.unmodifiable(_linhas);
  bool get vazio => _clienteId == null && _linhas.isEmpty;

  double get total => _linhas.fold(0, (soma, l) => soma + l.subtotal);
  int get quantidadeTotal => _linhas.fold(0, (soma, l) => soma + l.quantidade);

  void _alterou() {
    notifyListeners();
    _rascunho?.salvar(_paraRascunho());
  }

  void selecionarCliente(Cliente cliente) {
    _clienteId = cliente.id;
    _clienteNome = cliente.nome;
    _alterou();
  }

  void alterarStatus(StatusOrcamento status) {
    _status = status;
    _alterou();
  }

  void adicionarItem(Item item) {
    final indice = _linhas.indexWhere((l) => l.itemId == item.id);
    if (indice >= 0) {
      _linhas[indice] =
          _linhas[indice].comQuantidade(_linhas[indice].quantidade + 1);
    } else {
      _linhas.add(ItemOrcamento(
        itemId: item.id!,
        nome: item.nome,
        precoUnitario: item.precoUnitario,
        quantidade: 1,
      ));
    }
    _alterou();
  }

  void alterarQuantidade(int itemId, int quantidade) {
    if (quantidade < 1) return;
    final indice = _linhas.indexWhere((l) => l.itemId == itemId);
    if (indice < 0) return;
    _linhas[indice] = _linhas[indice].comQuantidade(quantidade);
    _alterou();
  }

  void removerItem(int itemId) {
    _linhas.removeWhere((l) => l.itemId == itemId);
    _alterou();
  }

  String? validarCliente() =>
      _clienteId == null ? 'Selecione o cliente do orçamento' : null;

  String? validarItens() =>
      _linhas.isEmpty ? 'Adicione ao menos um item ao orçamento' : null;

  bool get valido => validarCliente() == null && validarItens() == null;

  Orcamento montarOrcamento() => Orcamento(
        id: id,
        dataCriacao: _dataCriacao,
        status: _status.valor,
        clienteId: _clienteId!,
        clienteNome: _clienteNome ?? '',
        itens: List.of(_linhas),
      );

  Map<String, dynamic> _paraRascunho() => {
        'clienteId': _clienteId,
        'clienteNome': _clienteNome,
        'status': _status.valor,
        'linhas': [
          for (final l in _linhas)
            {
              'itemId': l.itemId,
              'nome': l.nome,
              'precoUnitario': l.precoUnitario,
              'quantidade': l.quantidade,
            }
        ],
      };

  Future<bool> restaurarRascunho() async {
    if (_rascunho == null || !vazio) return false;
    final dados = await _rascunho.ler();
    if (dados == null) return false;

    final linhas = (dados['linhas'] as List? ?? [])
        .whereType<Map<String, dynamic>>()
        .map((l) => ItemOrcamento(
              itemId: (l['itemId'] as num).toInt(),
              nome: l['nome'] ?? '',
              precoUnitario: (l['precoUnitario'] as num?)?.toDouble() ?? 0,
              quantidade: (l['quantidade'] as num?)?.toInt() ?? 1,
            ))
        .toList();
    final clienteId = (dados['clienteId'] as num?)?.toInt();
    if (clienteId == null && linhas.isEmpty) return false;

    _clienteId = clienteId;
    _clienteNome = dados['clienteNome'];
    _status = StatusOrcamento.deValor(dados['status'] ?? '') ??
        StatusOrcamento.emAndamento;
    _linhas
      ..clear()
      ..addAll(linhas);
    notifyListeners();
    return true;
  }

  Future<void> descartarRascunho({bool limparFormulario = false}) async {
    await _rascunho?.limpar();
    if (limparFormulario) {
      _clienteId = null;
      _clienteNome = null;
      _status = StatusOrcamento.emAndamento;
      _linhas.clear();
      notifyListeners();
    }
  }
}
