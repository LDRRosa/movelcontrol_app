import 'package:flutter/foundation.dart';

enum Destino { inicio, orcamentos, cadastros }

enum AbaCadastro { itens, clientes, fornecedores }

class NavegacaoViewModel extends ChangeNotifier {
  Destino _destino = Destino.inicio;
  AbaCadastro _abaCadastro = AbaCadastro.itens;

  Destino get destino => _destino;
  AbaCadastro get abaCadastro => _abaCadastro;

  void irPara(Destino destino) {
    if (_destino == destino) return;
    _destino = destino;
    notifyListeners();
  }

  void abrirCadastro(AbaCadastro aba) {
    _destino = Destino.cadastros;
    _abaCadastro = aba;
    notifyListeners();
  }

  void abaCadastroAlterada(AbaCadastro aba) {
    if (_abaCadastro == aba) return;
    _abaCadastro = aba;
    notifyListeners();
  }
}
